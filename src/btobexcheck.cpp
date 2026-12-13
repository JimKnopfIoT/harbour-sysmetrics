// Bluetooth object exchange and audio routing, as far as the app user can see
// them. Sources: BlueZ over D-Bus (ObjectManager), systemd --user for
// obex.service, logind via loginctl, the active console from sysfs, the
// running obexd's command line, /etc/obexd/noplugins and PulseAudio via pactl.
//
// bluetoothctl is deliberately not used: it ships in bluez5-tools, which a
// stock Sailfish install does not have.
#include "btobexcheck.h"
#include "diagfinding.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMap>
#include <QProcess>
#include <QProcessEnvironment>
#include <QSet>
#include <QStringList>

#include <unistd.h>

namespace {

QString readTrim(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text))
        return QString();
    return QString::fromUtf8(f.readAll()).trimmed();
}

// Runs a tool with the C locale: pactl and friends translate their labels,
// and a German "Spüle" is not a "Sink".
QString runC(const QString &prog, const QStringList &args, int ms = 2500)
{
    QProcess p;
    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    env.insert(QStringLiteral("LC_ALL"), QStringLiteral("C"));
    env.remove(QStringLiteral("LANGUAGE"));
    p.setProcessEnvironment(env);
    p.start(prog, args);
    if (!p.waitForFinished(ms)) {
        p.kill();
        p.waitForFinished(300);
        return QString();
    }
    return QString::fromUtf8(p.readAllStandardOutput());
}

QMap<QString, QString> props(const QString &text)
{
    QMap<QString, QString> m;
    for (const QString &l : text.split(QLatin1Char('\n'))) {
        const int eq = l.indexOf(QLatin1Char('='));
        if (eq > 0)
            m.insert(l.left(eq).trimmed(), l.mid(eq + 1).trimmed());
    }
    return m;
}

QString shortUuid(const QString &uuid) { return uuid.left(8).toLower(); }

struct Dev {
    QString name, address;
    bool connected = false;
    QSet<QString> uuids;
};

struct Bluez {
    bool adapter = false;
    QSet<QString> uuids;
    QList<Dev> paired;
};

Bluez readBluez()
{
    Bluez b;
    QDBusMessage call = QDBusMessage::createMethodCall(
        QStringLiteral("org.bluez"), QStringLiteral("/"),
        QStringLiteral("org.freedesktop.DBus.ObjectManager"),
        QStringLiteral("GetManagedObjects"));
    const QDBusMessage reply = QDBusConnection::systemBus().call(call, QDBus::Block, 2000);
    if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().isEmpty())
        return b;
    const QDBusArgument arg = reply.arguments().first().value<QDBusArgument>();
    arg.beginMap();
    while (!arg.atEnd()) {
        arg.beginMapEntry();
        QDBusObjectPath path;
        arg >> path;
        QMap<QString, QVariantMap> ifaces;
        const QDBusArgument ifArg = qvariant_cast<QDBusArgument>(arg.asVariant());
        ifArg.beginMap();
        while (!ifArg.atEnd()) {
            ifArg.beginMapEntry();
            QString iface;
            QVariantMap p;
            ifArg >> iface >> p;
            ifaces.insert(iface, p);
            ifArg.endMapEntry();
        }
        ifArg.endMap();
        arg.endMapEntry();

        if (ifaces.contains(QStringLiteral("org.bluez.Adapter1")) && !b.adapter) {
            b.adapter = true;
            for (const QString &u : ifaces.value(QStringLiteral("org.bluez.Adapter1"))
                                         .value(QStringLiteral("UUIDs")).toStringList())
                b.uuids.insert(shortUuid(u));
        }
        if (ifaces.contains(QStringLiteral("org.bluez.Device1"))) {
            const QVariantMap p = ifaces.value(QStringLiteral("org.bluez.Device1"));
            if (!p.value(QStringLiteral("Paired")).toBool()
                && !p.value(QStringLiteral("Bonded")).toBool())
                continue;
            Dev d;
            d.address = p.value(QStringLiteral("Address")).toString();
            d.name = p.value(QStringLiteral("Alias")).toString();
            if (d.name.isEmpty())
                d.name = p.value(QStringLiteral("Name")).toString();
            if (d.name.isEmpty())
                d.name = d.address;
            d.connected = p.value(QStringLiteral("Connected")).toBool();
            for (const QString &u : p.value(QStringLiteral("UUIDs")).toStringList())
                d.uuids.insert(shortUuid(u));
            b.paired.append(d);
        }
    }
    arg.endMap();
    return b;
}

// Plugins obexd runs without: from the running process, else from the
// directory obexd-wrapper builds the --noplugin list from.
QSet<QString> disabledPlugins(const QString &pid)
{
    QSet<QString> off;
    if (!pid.isEmpty() && pid != QLatin1String("0")) {
        QFile f(QStringLiteral("/proc/%1/cmdline").arg(pid));
        if (f.open(QIODevice::ReadOnly)) {
            const QList<QByteArray> args = f.readAll().split('\0');
            if (args.size() > 1) {
                for (const QByteArray &a : args)
                    if (a.startsWith("--noplugin="))
                        for (const QString &n : QString::fromUtf8(a.mid(11)).split(QLatin1Char(',')))
                            off.insert(n);
                return off;
            }
        }
    }
    for (const QString &n : QDir(QStringLiteral("/etc/obexd/noplugins")).entryList(QDir::Files))
        off.insert(n);
    return off;
}

struct Session {
    bool known = false, active = false;
    QString state, vt, activeVt;
};

Session readSession()
{
    Session s;
    const QMap<QString, QString> u = props(runC(QStringLiteral("loginctl"),
        QStringList() << QStringLiteral("show-user") << QString::number(getuid())
                      << QStringLiteral("-p") << QStringLiteral("State")
                      << QStringLiteral("-p") << QStringLiteral("Display")));
    s.state = u.value(QStringLiteral("State"));
    s.known = !s.state.isEmpty();
    const QString display = u.value(QStringLiteral("Display"));
    if (!display.isEmpty()) {
        const QMap<QString, QString> m = props(runC(QStringLiteral("loginctl"),
            QStringList() << QStringLiteral("show-session") << display
                          << QStringLiteral("-p") << QStringLiteral("Active")
                          << QStringLiteral("-p") << QStringLiteral("VTNr")));
        s.active = m.value(QStringLiteral("Active")) == QLatin1String("yes");
        if (!m.value(QStringLiteral("VTNr")).isEmpty()
            && m.value(QStringLiteral("VTNr")) != QLatin1String("0"))
            s.vt = QStringLiteral("tty") + m.value(QStringLiteral("VTNr"));
    }
    s.activeVt = readTrim(QStringLiteral("/sys/class/tty/tty0/active"));
    return s;
}

const char *const kAudioSinkUuid = "0000110b";   // the other side takes music
const char *const kMnsUuid = "00001133";         // the other side wants messages

} // namespace

// bluez5-tools: not needed by the phone, but the way to look deeper. Stated in
// both states, so a reader learns what it would add before installing it.
void BtObexCheck::checkTools(QVariantList &out)
{
    const bool have = QFileInfo::exists(QStringLiteral("/usr/bin/bluetoothctl"));
    QVariantList det;
    det.append(detail(QStringLiteral("bluez5-tools"), have ? tr("installed") : tr("not installed"),
                      have ? QStringLiteral("ok") : QString()));
    out.append(finding(QStringLiteral("bt-tools"),
        tr("Bluetooth command-line tools"), 0,
        have ? tr("bluez5-tools is installed.")
             : tr("bluez5-tools is not installed. The phone does not need it; with it, devices can be paired and removed in the terminal, every property read, and the traffic to the Bluetooth chip recorded."),
        det, QString()));
}

void BtObexCheck::run(QVariantList &out)
{
    const Bluez bz = readBluez();
    if (!bz.adapter)
        return;                                   // no Bluetooth, nothing to say
    checkTools(out);

    // ---------------------------------------------------------------- obexd
    const QMap<QString, QString> svc = props(runC(QStringLiteral("systemctl"),
        QStringList() << QStringLiteral("--user") << QStringLiteral("show")
                      << QStringLiteral("obex.service")
                      << QStringLiteral("-p") << QStringLiteral("ActiveState")
                      << QStringLiteral("-p") << QStringLiteral("SubState")
                      << QStringLiteral("-p") << QStringLiteral("NRestarts")
                      << QStringLiteral("-p") << QStringLiteral("Restart")
                      << QStringLiteral("-p") << QStringLiteral("MainPID")
                      << QStringLiteral("-p") << QStringLiteral("LoadState")));
    if (svc.value(QStringLiteral("LoadState")) != QLatin1String("loaded"))
        return;                                   // no obexd on this system
    const QString active = svc.value(QStringLiteral("ActiveState"));
    const QString sub = svc.value(QStringLiteral("SubState"));
    const int restarts = svc.value(QStringLiteral("NRestarts")).toInt();
    const QString restartPolicy = svc.value(QStringLiteral("Restart"));
    const bool running = active == QLatin1String("active");
    const Session ses = readSession();
    const bool vtMismatch = !ses.vt.isEmpty() && !ses.activeVt.isEmpty()
                            && ses.vt != ses.activeVt;

    QVariantList det;
    det.append(detail(tr("obex.service"), active + QLatin1Char('/') + sub,
                      running ? QStringLiteral("ok") : QStringLiteral("bad")));
    det.append(detail(tr("Restarts since boot"), QString::number(restarts)));
    det.append(detail(tr("Restart after a failure"),
                      restartPolicy.isEmpty() ? QStringLiteral("no") : restartPolicy));
    if (ses.known) {
        det.append(detail(tr("Session in logind"),
                          ses.active ? tr("active") : tr("not active (%1)").arg(ses.state),
                          ses.active ? QStringLiteral("ok") : QStringLiteral("bad")));
        if (!ses.vt.isEmpty())
            det.append(detail(tr("Console of the session"), ses.vt));
        if (!ses.activeVt.isEmpty())
            det.append(detail(tr("Active console"), ses.activeVt,
                              vtMismatch ? QStringLiteral("bad") : QString()));
    }

    int level = 0;
    QString verdict;
    if (ses.known && !ses.active) {
        level = 2;
        verdict = vtMismatch
            ? tr("logind does not count the session as active: the screen is on %1, the session lives on %2. obexd cannot offer anything while that lasts, and restarting it does not help.").arg(ses.activeVt, ses.vt)
            : tr("logind does not count the session as active. obexd cannot offer anything while that lasts, and restarting it does not help.");
    } else if (active == QLatin1String("activating")) {
        level = 1;
        verdict = tr("obexd is being started again after it exited.");
    } else if (!running) {
        level = 2;
        verdict = tr("obexd is not running (%1). The phone receives no files and offers no phone book until something starts it again.").arg(active);
    } else if (restarts > 0) {
        level = 1;
        verdict = tr("obexd is running; systemd has restarted it %n time(s) since boot.", "", restarts);
    } else {
        verdict = tr("obexd is running.");
    }

    out.append(finding(QStringLiteral("bt-obexd"),
        tr("Bluetooth object exchange (obexd)"), level, verdict, det,
        QString()));

    // ------------------------------------------------------- OBEX services
    struct Service { const char *plugin, *uuid; QString name; };
    const QList<Service> services = {
        { "opp",  "00001105", tr("Receive files (OPP)") },
        { "pbap", "0000112f", tr("Phone book for a car (PBAP)") },
        { "mas",  "00001132", tr("Messages for a car (MAP)") },
        { "ftp",  "00001106", tr("File access (FTP)") },
        { "irmc", "00001104", tr("Synchronisation (IrMC)") },
    };
    const QSet<QString> off = disabledPlugins(svc.value(QStringLiteral("MainPID")));
    QVariantList sdet;
    int offered = 0, enabled = 0;
    QStringList missing;
    for (const Service &s : services) {
        const QString plugin = QString::fromLatin1(s.plugin);
        if (off.contains(plugin)) {
            sdet.append(detail(s.name, tr("switched off by the system (%1)").arg(plugin)));
            continue;
        }
        ++enabled;
        if (bz.uuids.contains(QString::fromLatin1(s.uuid))) {
            ++offered;
            sdet.append(detail(s.name, tr("offered"), QStringLiteral("ok")));
        } else {
            missing << s.name;
            sdet.append(detail(s.name, tr("not offered"), QStringLiteral("bad")));
        }
    }
    for (const Dev &d : bz.paired)
        if (d.uuids.contains(QString::fromLatin1(kMnsUuid)))
            sdet.append(detail(d.name, off.contains(QStringLiteral("mas"))
                                           ? tr("asks for messages (MAP), which are switched off")
                                           : tr("asks for messages (MAP)")));
    out.append(finding(QStringLiteral("bt-obex-services"),
        tr("Services offered to other devices"), missing.isEmpty() ? 0 : 2,
        missing.isEmpty()
            ? tr("All %n service(s) obexd runs with are offered.", "", enabled)
            : tr("Not offered although obexd runs with them: %1.").arg(missing.join(QStringLiteral(", "))),
        sdet,
        QString()));

    // --------------------------------------------------------- audio route
    const QString cards = runC(QStringLiteral("pactl"), QStringList() << QStringLiteral("list") << QStringLiteral("cards"));
    const QString inputs = runC(QStringLiteral("pactl"), QStringList() << QStringLiteral("list") << QStringLiteral("sink-inputs"));
    const QString sinks = runC(QStringLiteral("pactl"), QStringList() << QStringLiteral("list") << QStringLiteral("short") << QStringLiteral("sinks"));
    if (cards.isEmpty() && sinks.isEmpty())
        return;                                   // no sound server reachable

    QMap<QString, QString> profileByMac;          // bluez_card.<MAC> -> active profile
    {
        QString name;
        for (const QString &raw : cards.split(QLatin1Char('\n'))) {
            const QString l = raw.trimmed();
            if (l.startsWith(QLatin1String("Card #")))
                name.clear();
            else if (l.startsWith(QLatin1String("Name:")))
                name = l.mid(5).trimmed();
            else if (l.startsWith(QLatin1String("Active Profile:"))
                     && name.startsWith(QLatin1String("bluez_card.")))
                profileByMac.insert(name.mid(11).replace(QLatin1Char('_'), QLatin1Char(':')).toUpper(),
                                    l.mid(15).trimmed());
        }
    }
    QMap<QString, QString> sinkByIndex;
    for (const QString &l : sinks.split(QLatin1Char('\n'))) {
        const QStringList t = l.split(QLatin1Char('\t'));
        if (t.size() >= 2)
            sinkByIndex.insert(t.at(0), t.at(1));
    }
    auto sinkLabel = [&](const QString &sink) -> QString {
        if (sink == QLatin1String("sink.null"))
            return tr("null output");
        if (sink.startsWith(QLatin1String("bluez_sink."))) {
            const QString mac = sink.mid(11).section(QLatin1Char('.'), 0, 0)
                                    .replace(QLatin1Char('_'), QLatin1Char(':')).toUpper();
            for (const Dev &d : bz.paired)
                if (d.address.toUpper() == mac)
                    return d.name;
            return mac;
        }
        if (sink.startsWith(QLatin1String("sink.")))
            return tr("phone (%1)").arg(sink);
        return sink;
    };

    struct Stream { QString app, sink; };
    QList<Stream> playing;
    {
        QString app, sink;
        bool corked = false, in = false;
        auto flush = [&]() {
            if (in && !corked)
                playing.append({ app.isEmpty() ? QStringLiteral("?") : app, sink });
        };
        for (const QString &raw : inputs.split(QLatin1Char('\n'))) {
            const QString l = raw.trimmed();
            if (l.startsWith(QLatin1String("Sink Input #"))) {
                flush();
                in = true; corked = false; app.clear(); sink.clear();
            } else if (l.startsWith(QLatin1String("Sink:"))) {
                sink = sinkByIndex.value(l.mid(5).trimmed());
            } else if (l.startsWith(QLatin1String("Corked:"))) {
                corked = l.mid(7).trimmed() == QLatin1String("yes");
            } else if (l.startsWith(QLatin1String("application.name = "))) {
                app = l.mid(19).trimmed().remove(QLatin1Char('"'));
            }
        }
        flush();
    }

    QVariantList adet;
    int alevel = 0;
    QString averdict;
    bool anyAudioDev = false;
    for (const Dev &d : bz.paired) {
        if (!d.connected || !d.uuids.contains(QString::fromLatin1(kAudioSinkUuid)))
            continue;
        anyAudioDev = true;
        const QString prof = profileByMac.value(d.address.toUpper());
        if (prof.startsWith(QLatin1String("a2dp"))) {
            adet.append(detail(d.name, tr("music profile (A2DP) active"), QStringLiteral("ok")));
            if (averdict.isEmpty())
                averdict = tr("%1 is connected for music (A2DP).").arg(d.name);
        } else {
            adet.append(detail(d.name, prof.isEmpty() ? tr("connected, no music profile")
                                                      : tr("music profile off (%1)").arg(prof),
                               QStringLiteral("warn")));
            if (alevel < 1) {
                alevel = 1;
                averdict = tr("%1 is connected, but not for music: playback stays on the phone.").arg(d.name);
            }
        }
    }
    bool toNull = false;
    for (const Stream &s : playing) {
        const bool isNull = s.sink == QLatin1String("sink.null");
        adet.append(detail(tr("Playing: %1").arg(s.app), sinkLabel(s.sink),
                           isNull ? QStringLiteral("bad") : QString()));
        if (isNull && !toNull) {
            toNull = true;
            alevel = 2;
            averdict = tr("%1 plays into the null output, which discards the sound: it is heard neither on the phone nor on a Bluetooth device.").arg(s.app);
        }
        if (!toNull && alevel == 0 && s.sink.startsWith(QLatin1String("bluez_sink.")))
            averdict = tr("%1 goes out over Bluetooth to %2.").arg(s.app, sinkLabel(s.sink));
    }
    if (!anyAudioDev && !toNull)
        return;                                   // nothing connected, nothing lost

    out.append(finding(QStringLiteral("bt-audio-route"),
        tr("Where Bluetooth audio goes"), alevel, averdict, adet,
        QString()));
}
