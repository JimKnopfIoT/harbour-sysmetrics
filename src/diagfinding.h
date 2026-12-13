// Building blocks of a diagnostics finding, shared by every check class.
// A finding is a verdict with a level, the measured details behind it, a note
// that explains the mechanism and, where one exists, a fix that is named or
// linked -- never applied.
#pragma once

#include <QString>
#include <QVariantList>
#include <QVariantMap>

// color: "" (neutral), "ok" (green -- the system already has a fix/mitigation),
// "warn" (yellow), "bad" (red -- actually vulnerable/broken)
inline QVariantMap detail(const QString &label, const QString &value,
                          const QString &color = QString())
{
    QVariantMap d;
    d.insert(QStringLiteral("label"), label);
    d.insert(QStringLiteral("value"), value);
    d.insert(QStringLiteral("color"), color);
    return d;
}

// level: 0 fine, 1 worth knowing, 2 broken
inline QVariantMap finding(const QString &id, const QString &title, int level,
                           const QString &verdict, const QVariantList &details,
                           const QString &note = QString(),
                           const QString &fixLabel = QString(),
                           const QString &fixUrl = QString())
{
    QVariantMap m;
    m.insert(QStringLiteral("id"), id);
    m.insert(QStringLiteral("title"), title);
    m.insert(QStringLiteral("level"), level);
    m.insert(QStringLiteral("verdict"), verdict);
    m.insert(QStringLiteral("details"), details);
    m.insert(QStringLiteral("note"), note);
    m.insert(QStringLiteral("fixLabel"), fixLabel);
    m.insert(QStringLiteral("fixUrl"), fixUrl);
    return m;
}
