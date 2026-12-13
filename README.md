# SysMetrics

System diagnostics for Sailfish OS. htop-class process monitor plus system,
network, device and battery inspection — and read-only diagnostics that
recognise documented device issues and explain their fixes.

## Features

- Process list: CPU%, RSS, state, threads, nice, user; sort by any key;
  text search; filters for apps / system / kernel threads.
- Process detail: CPU history, PSS/USS/swap, I/O rates, context-switch and
  page-fault rates, open files with mode, accessed /dev nodes with full
  sysfs identification (vendor, product, serial, driver), network sockets
  with live activity indication, threads, cgroup, estimated power share,
  rule-based load/drain assessment.
- Actions: SIGTERM, SIGKILL, SIGSTOP/SIGCONT, renice (lowering only).
- System overview: per-core load and frequency, memory, network and disk
  rates, thermal zones, battery (current, voltage, power, health),
  Bluetooth connections (BlueZ).
- Record mode: accumulates per-process CPU time over a session and ranks
  the consumers.
- Home screen redraw check: whether lipstick keeps drawing on an idle
  screen, and why. Measured from its own threads (render-thread wakeups,
  main against render thread), display frames where an interrupt has been
  seen at zero while idle, the composer's share and any app handing in
  frames in step. A background watch marks lipstick in the process list when
  it redraws without touch for longer than the stated threshold and lists
  what came just before the onset (notifications with their sender and
  number of buttons, never their text; screenshots). A guided counter-test
  sends one notification without and one with action buttons and measures
  after each. Known defects are matched with file, line and the exact edit;
  the app never restarts or changes anything.
- Diagnostics on every subsystem page (facts first, findings at the end):
  CPU hardware vulnerabilities (only issues that can affect this
  architecture; green = kernel mitigation active), cpufreq governor health
  and tuning assessment, per-touch CPU boost, GPU idle floor,
  frequency-residency energy headroom, D-state-inflated load average,
  MediaTek core-hotplug health, duplicate-BT-adapter/rfkill artifacts,
  Bluetooth object exchange (obexd running, restarts, logind session and
  active console — a session logind does not count as active stops file
  receiving and the car's phone book), the OBEX services offered vs. switched
  off by the system, where Bluetooth audio goes (A2DP profile of connected
  devices, output of each running stream, null output flagged), WLAN
  regulatory domain and firmware-crash counters, the Xperia 10 III
  camera-provider crash (missing HAL library, detected incl. installed
  fix) and the too-quiet-recordings camcorder gain. Verdict up front,
  measured details behind a tap, known fixes named as plain text —
  informs only, never changes the system. The overview cards carry a dot
  when their subsystem has a finding.
- Chipset identity: WLAN/BT combo chip from driver, device tree and
  firmware (Qualcomm and MediaTek patterns), USB controller (UDC, DT
  compatible, speeds, Type-C roles), SoC part number from /sys/devices/soc0,
  registered Android HAL services via binder.
- Android base under System & CPU: Android version, security patch level,
  vendor build and fingerprint of the HAL layer.
- Binder traffic (the IPC the Android side of the system runs on), read from
  the kernel's own counters: calls and replies per process and per domain,
  the domains with the configuration file that declares each one, failing
  calls with the driver's answer decoded (BR_DEAD_REPLY and the errno behind
  it), thread pools with nothing left to answer with, one-way buffers running
  out, and calls that have not come back between two readings. Which process
  serves a registered service is established by the liveness ping every binder
  service must answer, read back out of the kernel's transaction log — never
  guessed from a name; a spinning `binder:<pid>_<n>` thread resolves to the
  process that owns the pool. Orphaned nodes name the processes that still
  hold a reference to them, and the driver's last 32 log lines stand there
  verbatim. Every figure is the kernel's, every threshold that turns one into
  a verdict is named beside it.
- Accessory connector (TOH) on the Jolla Phone (2026): the state of the
  interrupt line, the voltage at the identify contact and the 5 V output,
  read live from the pogo-pin controller and drawn onto the connector —
  grey is what a contact is for, orange what the device reports right now.
  Whether the board carrying the contacts supports I²C only or I³C as well,
  as the boot loader reports it (yft_sub_board_type).
  The memory chip in an attached cover is read over I²C and taken apart:
  vendor and product, the CBOR payload naming the cover, the checksum
  recomputed, the chip's size and address width measured on the bus, the
  raw block byte for byte. The block is fingerprinted against the official
  covers, whose content is rebuilt from the sources the maker publishes.
  Read-only throughout — the 5 V output is never switched.
- Bug reports page: copy-ready device summary (with a fill-in skeleton for
  the reporter's part) and a log-info generator — name a component and get
  its exact package versions, running processes and, with root mode,
  matching journal/kernel-log lines as one copyable block.
- Glossary explaining every figure, including the technical background of
  the vulnerability classes and the camera-crash fix.
- Optional root helper (off by default) unlocks debugfs details such as the
  WLAN firmware identity, the kernel charger log and journal excerpts. Reads
  are limited to a fixed allow-list; the only write operations are signals and
  renice on a single process, which the process detail page offers anyway.

Everything is read from /proc, /sys, D-Bus and rpm on the device. The base
app never talks to the network.

## Screenshots

<table>
<tr>
<td align="center" width="25%"><a href="screenshots/01.png"><img src="screenshots/01.png" width="200"></a><br><sub><b>1</b> · Process list</sub></td>
<td align="center" width="25%"><a href="screenshots/02.png"><img src="screenshots/02.png" width="200"></a><br><sub><b>2</b> · System overview</sub></td>
<td align="center" width="25%"><a href="screenshots/03.png"><img src="screenshots/03.png" width="200"></a><br><sub><b>3</b> · System &amp; CPU</sub></td>
<td align="center" width="25%"><a href="screenshots/04.png"><img src="screenshots/04.png" width="200"></a><br><sub><b>4</b> · Subsystem cards</sub></td>
</tr>
<tr>
<td align="center"><a href="screenshots/05.png"><img src="screenshots/05.png" width="200"></a><br><sub><b>5</b> · Storage</sub></td>
<td align="center"><a href="screenshots/06.png"><img src="screenshots/06.png" width="200"></a><br><sub><b>6</b> · Partitions &amp; microSD</sub></td>
<td align="center"><a href="screenshots/07_Bat1.png"><img src="screenshots/07_Bat1.png" width="200"></a><br><sub><b>7</b> · Battery &amp; thermal</sub></td>
<td align="center"><a href="screenshots/08_Bat2.png"><img src="screenshots/08_Bat2.png" width="200"></a><br><sub><b>8</b> · Charger handshake</sub></td>
</tr>
<tr>
<td align="center"><a href="screenshots/09_USB.png"><img src="screenshots/09_USB.png" width="200"></a><br><sub><b>9</b> · USB — charging</sub></td>
<td align="center"><a href="screenshots/10_USB2.png"><img src="screenshots/10_USB2.png" width="200"></a><br><sub><b>10</b> · USB — connected device</sub></td>
<td align="center"><a href="screenshots/12_Cam1.png"><img src="screenshots/12_Cam1.png" width="200"></a><br><sub><b>11</b> · Camera sensors</sub></td>
<td align="center"><a href="screenshots/13_Cam2.png"><img src="screenshots/13_Cam2.png" width="200"></a><br><sub><b>12</b> · Camera diagnosis</sub></td>
</tr>
<tr>
<td align="center"><a href="screenshots/14_Audio.png"><img src="screenshots/14_Audio.png" width="200"></a><br><sub><b>13</b> · Audio diagnosis</sub></td>
<td align="center"><a href="screenshots/15_Bugrepo1.png"><img src="screenshots/15_Bugrepo1.png" width="200"></a><br><sub><b>14</b> · Bug reports</sub></td>
<td align="center"><a href="screenshots/16_Bugrepo2.png"><img src="screenshots/16_Bugrepo2.png" width="200"></a><br><sub><b>15</b> · Device summary &amp; log info</sub></td>
<td align="center"><a href="screenshots/17_Ram1.png"><img src="screenshots/17_Ram1.png" width="200"></a><br><sub><b>16</b> · RAM</sub></td>
</tr>
<tr>
<td align="center"><a href="screenshots/19_TOH1.png"><img src="screenshots/19_TOH1.png" width="200"></a><br><sub><b>17</b> · Pogo pins — cover on</sub></td>
<td align="center"><a href="screenshots/20_TOH2.png"><img src="screenshots/20_TOH2.png" width="200"></a><br><sub><b>18</b> · Pogo pins — cover off</sub></td>
<td></td>
<td></td>
</tr>
</table>

## Build

    mb2 -t SailfishOS-5.0.0.62-aarch64 build

### Ultimate variant (self-built)

    mb2 -t SailfishOS-5.0.0.62-aarch64 build -- --with ultimate

Adds an online CVE search to the diagnosis blocks — the only feature that
talks to the network, which is why it stays out of default builds. It
queries the ENISA EUVD and flags hits against the CISA known-exploited
catalog. Search presets are context-aware (the network page seeds the radio
chip and its stack, the CPU page kernel/SoC/Android, …), every page starts
with an empty query, and each result carries a local fix verdict: ✔ not
affected or fixed (rpm changelog names the CVE, or the installed version
lies above the affected range stated in the CVE), ✘ probably affected
(version inside the range, or the package predates the CVE), ▢ unknown.

LLM assisted development

## License

GPL-3.0-or-later
