// Bluetooth beyond the radio: whether the phone offers what other devices ask
// for. Four read-only findings:
//
//   bt-obexd          obexd (file receive, phone book, messages) and the logind
//                     session it depends on
//   bt-obex-services  which OBEX services the adapter offers, and which ones
//                     the system starts obexd without
//   bt-audio-route    the music profile of connected devices and the output
//                     each running stream is attached to
//   bt-tools          whether bluez5-tools is installed and what it adds
//
// Informs, never repairs: the fix for obexd is named, not applied.
#pragma once

#include <QCoreApplication>
#include <QVariantList>

class BtObexCheck
{
    Q_DECLARE_TR_FUNCTIONS(BtObexCheck)
public:
    static void run(QVariantList &out);

private:
    static void checkTools(QVariantList &out);
};
