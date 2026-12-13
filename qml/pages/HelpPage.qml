import QtQuick 2.0
import Sailfish.Silica 1.0
import "../components"

// Glossary attached to the right of the main pages (swipe left to reach it).
// Term tokens stay literal; explanations go through qsTr for translation.
Page {
    id: page
    allowedOrientations: Orientation.All

    property var topics: []
    function shownGroups() {
        if (!topics || topics.length === 0) return groups
        var out = []
        for (var i = 0; i < groups.length; ++i)
            if (topics.indexOf(groups[i].key) >= 0) out.push(groups[i])
        return out
    }
    property var groups: [
        {
            title: qsTr("Processor"), key: "cpu",
            items: [
                { t: "CPU %", d: qsTr("Share of one CPU core a process uses. 100 % = one core fully busy; on 8 cores the ceiling is 800 %.") },
                { t: qsTr("System CPU %"), d: qsTr("Total busy time across all cores, 0–100 %, from user + nice + system + irq + softirq + steal jiffies.") },
                { t: qsTr("Cores used"), d: qsTr("How many distinct cores a process actually ran on during the last interval — shows real parallelism.") },
                { t: qsTr("Load average"), d: qsTr("Average number of runnable + waiting tasks over 1/5/15 minutes. Above the core count means the queue is backing up.") },
                { t: qsTr("Frequency"), d: qsTr("Current clock of each core in MHz. Cores scale down when idle to save power.") },
                { t: qsTr("Nice"), d: qsTr("Scheduling politeness, -20 (greedy) to 19 (yielding). Higher nice = less CPU. Lowering it needs privilege.") },
                { t: qsTr("Priority"), d: qsTr("Kernel scheduling priority derived from nice; lower runs sooner.") },
                { t: qsTr("CPU affinity"), d: qsTr("The set of cores a process is allowed to run on.") },
                { t: qsTr("Share of busy CPU"), d: qsTr("How much of all the work the CPU did in the interval was this one process.") },
                { t: qsTr("CPU time since boot"), d: qsTr("The kernel tallies every tick of every core into user, kernel, idle and waiting. Summed over all cores, which is why the total exceeds the uptime — eight cores accumulate eight seconds per second.") },
                { t: qsTr("Waiting for storage"), d: qsTr("Time a core sat idle only because a read or write had not come back yet. Constantly high means storage, not the processor, is the limit.") }
            ]
        },
        {
            title: qsTr("Process states"), key: "procstate",
            items: [
                { t: "R — " + qsTr("running"), d: qsTr("On a CPU or ready to run right now.") },
                { t: "S — " + qsTr("sleeping"), d: qsTr("Idle, waiting for an event (the normal resting state).") },
                { t: "D — " + qsTr("uninterruptible"), d: qsTr("Blocked in the kernel, usually on I/O, and cannot be interrupted. Many D processes point to storage stalls.") },
                { t: "Z — " + qsTr("zombie"), d: qsTr("Finished but not yet reaped by its parent; holds only a slot in the table.") },
                { t: "T — " + qsTr("stopped"), d: qsTr("Suspended by a signal (SIGSTOP); resumes on SIGCONT.") },
                { t: "I — " + qsTr("idle"), d: qsTr("An idle kernel thread; does not count toward load.") }
            ]
        },
        {
            title: qsTr("Scheduling & faults"), key: "sched",
            items: [
                { t: qsTr("Context switches"), d: qsTr("Times the process was swapped on/off a core. Voluntary = it waited for something; involuntary = the scheduler preempted it.") },
                { t: qsTr("Wakeups/s"), d: qsTr("How often the process leaves sleep per second. A high rate keeps the CPU from sleeping and drains the battery even at low CPU %.") },
                { t: qsTr("Page faults"), d: qsTr("Minor = a memory page was mapped without disk. Major = it had to be read from storage; frequent majors mean memory pressure or heavy mmap I/O.") }
            ]
        },
        {
            title: qsTr("Memory"), key: "mem",
            items: [
                { t: "RSS", d: qsTr("Resident Set Size — physical RAM the process holds, shared libraries counted in full for every user.") },
                { t: "PSS", d: qsTr("Proportional Set Size — like RSS but shared pages are split across the processes sharing them. The fairest single number for real footprint.") },
                { t: "USS", d: qsTr("Unique Set Size — memory private to this process, freed entirely when it exits.") },
                { t: qsTr("Virtual (VmSize)"), d: qsTr("Total address space reserved, most of it never backed by RAM. Almost always much larger than RSS.") },
                { t: "Swap", d: qsTr("Process memory pushed out to swap/zram under pressure.") },
                { t: qsTr("Available"), d: qsTr("RAM that can be handed out without swapping (MemAvailable) — the honest 'free' figure, unlike raw MemFree.") },
                { t: qsTr("Cached"), d: qsTr("File contents kept in RAM to speed re-reads; reclaimable on demand.") },
                { t: qsTr("LPDDR"), d: qsTr("Low-Power DDR — the mobile DRAM standard. The type (e.g. LPDDR4X, LPDDR5) fixes the clock range, bus width and command set. Read here from the bootloader's device-tree entry.") },
                { t: qsTr("Mode registers (MR5–MR8)"), d: qsTr("Small on-die registers a DRAM reports at boot: MR5 = manufacturer, MR6 = revision, MR8 = density and I/O width. The bootloader reads them into SMEM, but this platform does not surface them to software — so maker and organisation stay unknown.") },
                { t: qsTr("Ranks / channels / banks"), d: qsTr("How the DRAM is built: a package holds one or more channels (independent buses), each channel one or more ranks (sets of dies selected together), each die a fixed number of banks. This organisation is a JEDEC/datasheet property of the part, not a runtime-readable value here.") },
                { t: qsTr("Physical memory map"), d: qsTr("The address regions the kernel maps, carved around firmware-reserved areas. It reflects how RAM sits in the address space — not the chip's internal rank/channel layout.") },
                { t: qsTr("Swapped in / out"), d: qsTr("The running total of memory pages moved between RAM and storage since the last start. Swapped out is what left, swapped back in is what had to be fetched again — the round trip costs time and write cycles.") },
                { t: qsTr("Killed for memory"), d: qsTr("The out-of-memory killer ends a process when RAM runs out, to keep the system usable. Any number above zero means the phone was at its limit.") }
            ]
        },
        {
            title: qsTr("I/O & energy"), key: "ioenergy",
            items: [
                { t: qsTr("Disk read/write"), d: qsTr("Bytes per second the process moves to and from storage (actual device I/O, not cache hits).") },
                { t: qsTr("Power draw"), d: qsTr("Current times voltage from the fuel gauge, for the whole device. While the phone is charging this is what flows into the cell and not what the device is using — the row says so by changing its own label. There is no per-process figure here: attributing watts to a process would mean assuming a program costs what its CPU share costs, which is wrong by a wide margin for anything that keeps the screen or the radio busy.") }
            ]
        },
        {
            title: qsTr("Process identity"), key: "procid",
            items: [
                { t: "PID / PPID", d: qsTr("Process ID and the ID of its parent (who started it).") },
                { t: "cgroup", d: qsTr("The control group the process belongs to — how the system groups and limits it (a service, an app, a session).") },
                { t: qsTr("OOM score"), d: qsTr("How attractive the process is to the out-of-memory killer under pressure; higher is killed sooner.") },
                { t: qsTr("File descriptors (fds)"), d: qsTr("Open handles the process holds: files, sockets, pipes, devices, timers.") },
                { t: "timerfd", d: qsTr("A timer held as a file descriptor. Many of them means many periodic wake-ups.") },
                { t: qsTr("Executable / cwd"), d: qsTr("The binary on disk that is running, and the process's current working directory.") },
                { t: qsTr("Threads"), d: qsTr("Independent lines of execution inside one process, sharing its memory.") }
            ]
        },
        {
            title: qsTr("Devices"), key: "devices",
            items: [
                { t: qsTr("Node"), d: qsTr("The /dev entry the process opened (a camera, sensor, GPU, serial port, block device …).") },
                { t: qsTr("Subsystem"), d: qsTr("The kernel class the device belongs to (input, sound, block, tty, usb …).") },
                { t: qsTr("Driver"), d: qsTr("The kernel module driving the device.") },
                { t: qsTr("Vendor / Product / Serial"), d: qsTr("Identity read from sysfs by walking up the device tree, when the hardware exposes it.") }
            ]
        },
        {
            title: qsTr("Connections"), key: "conn",
            items: [
                { t: "TCP / UDP", d: qsTr("Connection-oriented vs. datagram transport. v6 marks IPv6.") },
                { t: qsTr("Local / remote endpoint"), d: qsTr("Address and port on this device, and at the other end of the connection.") },
                { t: qsTr("Direction — inbound"), d: qsTr("The other side opened the connection to a listening port on this device (this device is the server).") },
                { t: qsTr("Direction — outbound"), d: qsTr("This device opened the connection to a remote service (this device is the client).") },
                { t: qsTr("Direction — listening"), d: qsTr("An open port waiting for connections; nobody is connected yet.") },
                { t: "ESTABLISHED", d: qsTr("An open, active connection.") },
                { t: "LISTEN", d: qsTr("A server socket accepting new connections.") },
                { t: "TIME_WAIT / CLOSE_WAIT", d: qsTr("A connection being torn down; briefly lingers before the socket is freed.") },
                { t: qsTr("Activity dot"), d: qsTr("Lit when data currently sits in the socket's send/receive queue — the connection is exchanging data now.") },
                { t: qsTr("Socket owner"), d: qsTr("The process holding the socket, found by matching the socket's inode to a process's open handles. Needs root for other users' sockets.") },
                { t: qsTr("Default route"), d: qsTr("The way out. A phone has several interfaces up at once — Wi-Fi, mobile data, tunnels — and the routing table decides which one a packet takes when no more specific rule applies: the default route. That is the interface actually carrying your traffic, which is why the network card names it. With Wi-Fi and mobile data both connected, each offers a default route and the one with the lower metric wins; on Sailfish that is normally Wi-Fi. It changes by itself when you leave the house.") },
                { t: qsTr("Traffic per interface"), d: qsTr("Bytes an interface has carried since it was created — not since the phone started. The counter belongs to the network device and lives exactly as long as that device does. Switching the radio off is not enough to reset it: on the Xperia 10 III up to SFOS 5.1.0.11, flight mode left both the interface and its total untouched. It starts over only when the device itself is torn down and built anew, as after a driver reload or a firmware crash. Whether the mobile data interfaces behave that way depends on the port: on one phone here all twenty-one of them are created at boot and keep their totals across connections, on another they come and go with the connection and count from the moment they appeared. The line beside each figure says which case it is. Linux keeps no counter that sums network volume across the whole uptime, which is why none is offered here.") }
            ]
        },
        {
            title: qsTr("Threat assessment"), key: "threat",
            items: [
                { t: qsTr("Public vs. private"), d: qsTr("Remote addresses are classified: private (10.x, 192.168.x, …), loopback, link-local, or public (routable on the internet).") },
                { t: qsTr("Critical (red)"), d: qsTr("SSH (port 22), unencrypted services (telnet/ftp), or inbound connections from public addresses.") },
                { t: qsTr("Elevated (amber)"), d: qsTr("Outbound connections to public addresses.") },
                { t: qsTr("Watch (violet)"), d: qsTr("Ports listening on all interfaces, reachable from the network.") },
                { t: qsTr("SSH is always red"), d: qsTr("A remote shell is the highest-value target, so any SSH connection is flagged critical regardless of who opened it.") }
            ]
        },
        {
            title: qsTr("Access monitor"), key: "access",
            items: [
                { t: qsTr("Traced by"), d: qsTr("Another process is attached as a debugger (ptrace) and can read this process's memory.") },
                { t: qsTr("Watchers"), d: qsTr("Other processes that hold open handles into this process's /proc entry — i.e. are inspecting it.") }
            ]
        },
        {
            title: qsTr("Thermal"), key: "thermal",
            items: [
                { t: qsTr("Thermal zone"), d: qsTr("A temperature sensor the kernel exposes. Phones have many — one per SoC block (CPU clusters, GPU, modem), plus battery, PMIC and skin sensors.") },
                { t: qsTr("Zone names"), d: qsTr("The labels (e.g. cpu-0-0-usr, mtktscpu, gpu, battery, pmic) come straight from the device's kernel and are SoC-specific — not every one maps to something you'd recognise.") },
                { t: qsTr("Not every zone is a sensor"), d: qsTr("Qualcomm registers its battery watchdogs in the same thermal framework, because throttling runs through it — so their reading carries milliamps, millivolts or percent, which the framework then labels °C. Verified against the fuel gauge on the Xperia 10 III: pm7250b-vbat-lvl* is the battery voltage, pm7250b-ibat-lvl* the battery current, soc the charge level. This app leaves them out of the list; they are on the battery card, in their own units.") },
                { t: qsTr("Corrected readings (*)"), d: qsTr("An asterisk marks a figure this app recomputed instead of passing the kernel's through unchanged. There is currently one such case. On the Xperia 10 III the zone camera-therm-usr is the thermistor beside the rear flash LED, and its voltage divider uses a 400 kOhm pull-up while the PMIC's ADC driver applies its 100 kOhm lookup table. The measured resistance therefore comes out four times too low, which the table turns into roughly 35 K too much: the zone reports about 63 °C on a phone lying idle at room temperature. Because the mistake is a pure shift in 1/T on the table's B=4250 curve, it can be undone exactly rather than estimated. Checked with a radiometric camera against the glass above the LED, with the flash as the heat source: 41 and 42 °C measured, 40.2 and 42.7 °C after correction, against 75.9 and 79.0 °C as the kernel exports them. The real fix belongs in the kernel's ADC channel table; until it lands there, this app corrects the figure and says so.") },
                { t: qsTr("Max °C"), d: qsTr("The card headline is the hottest zone right now — the number that actually governs throttling.") },
                { t: qsTr("Throttling"), d: qsTr("When a zone gets too hot the kernel lowers CPU/GPU frequencies to cool down, which shows up as reduced clocks and slower performance.") },
                { t: qsTr("Trip point"), d: qsTr("The temperature at which the kernel is supposed to act on a zone. A passive trip asks for throttling, an active trip starts a fan, a critical trip shuts the device down. Trips around 115 °C are silicon emergency stops, not operating limits — where they are the only ones a zone has, everyday regulation happens somewhere else, or not at all.") },
                { t: qsTr("Cooling device"), d: qsTr("Something the kernel can turn down to shed heat: a CPU frequency cap, the backlight, the charging current. It is shown as the current step out of the highest step, so 0/14 means fifteen levels available and none in use.") },
                { t: qsTr("Bound to a zone"), d: qsTr("A cooling device only does anything when a thermal zone binds it. An unbound one is a lever nothing pulls — the kernel's governor cannot reach it. On the Jolla Phone (2026) not a single cooling device is bound to any zone, and the device still throttles its charging at about 45 °C: the vendor's charger driver does it internally, where the thermal framework never sees it. So a cooling device resting at zero is not evidence that nothing is being limited.") },
                { t: qsTr("A zone is not the part it is named after"), d: qsTr("The distance between a zone and the thing it is named for is not a constant — it grows with the power going through the device. Measured on a Sony Xperia 10 III while charging: the zone beside the charger sat 21.6 K above the cell above 2 A, 7.6 K between 0.5 and 2 A, and 5.7 K below that. At idle, unplugged, it was 1 K. On the Jolla Phone (2026) under load the hottest SoC zone stood 45 K above the radio zone in the same phone. So a zone named after a component tells you what its own sensor reads, and any conclusion about the component itself needs to account for a gap that changes with load.") },
                { t: qsTr("Marked ⚠"), d: qsTr("A zone sitting near freezing while the rest of the board is clearly warm, by a margin wider than any spread this project has measured. A working sensor on a warm board does not do that; a node carrying millivolts, registered in the thermal framework and then labelled °C by it, does — a reading of 4400 among readings of 33000 comes out as a believable 4.4 °C. The mark is a hint and nothing more: the reading stays on the page with its raw figure beside it, because a rule of thumb does not get to delete a measurement. Compare the raw number against its neighbours and decide.") },
                { t: qsTr("Zones without a reading"), d: qsTr("A registered zone that answers with nothing, or with zero. Empty usually means a sensor the board never wired up — fourteen of the fifty-six zones on the Jolla Phone (2026) are like that, the camera and virtual-skin ones. Zero usually means a stage that is not powered, not a zone at freezing point. Both are listed on the thermal page with the reason, because the kernel does register them.") }
            ]
        },
        {
            title: qsTr("Battery"), key: "battery",
            items: [
                { t: qsTr("Capacity"), d: qsTr("Current charge level in percent.") },
                { t: qsTr("State of health"), d: qsTr("Usable capacity versus the design capacity when new. Taken from the fuel gauge's own value when it reports one, otherwise computed from charge_full ÷ charge_full_design.") },
                { t: qsTr("Quality — our reading"), d: qsTr("The word beside the battery is not something the battery reports; it is this app's reading of the state of health. The lines are drawn at 90 % (as new), 80 % (good), 65 % (aged) and 50 % (worn), and below that it suggests considering a replacement. Because the basis matters, the line says where the number came from: a state of health the gauge stands behind, or one computed from charge_full ÷ charge_full_design. Where there is no state of health at all, the wording falls back to the cycle count alone — under 300, 600, 1000 — and says so. That last case is the weakest of the three: cells age very differently for the same number of cycles.") },
                { t: qsTr("Capacity measurements"), d: qsTr("How often the gauge has completed a learning pass and derived a capacity of its own. At zero it has never measured one, and the full capacity it reports comes from the battery profile rather than from this cell — which decides whether a health percentage means ageing or merely compares two catalogue figures.") },
                { t: qsTr("On a phone this app has not seen"), d: qsTr("The battery figures on this page do not come from one place. Every phone's kernel decides which registers it publishes, under which names and in which units, and how faithfully they describe the cell fitted. This app was measured against three phones — two MediaTek, one Qualcomm — and on those three each figure was checked against the node behind it. Everywhere else it reads the same nodes and applies the same plausibility rules, which catches a wrong scale but not a register that confidently reports the wrong thing. So on a phone that was not tested, treat a figure that looks odd as probably odd: compare capacity against what the phone is sold with, and current against whether it is charging. Where two sources contradict each other this page says so rather than picking one — but where only one source exists and it is wrong, nothing here can tell. That is a limit of reading a kernel from outside, not something a future version quietly fixes.") },
                { t: qsTr("Design capacity"), d: qsTr("What the kernel reports as the capacity of the cell when new, from charge_full_design in the power-supply interface. Normally that is the datasheet figure of the cell fitted, and it is delivered correctly: on the Xperia 10 III it reads 4529 mAh where the phone is sold with 4500 mAh, and the gauge behind it works with the same number. It is not a measurement even then — it is an entry the platform ships — but it describes the right cell.\n\nOn the Jolla Phone it does not. Its MediaTek battery-manager driver hands out 3760 mAh, which is the constant first column of the QMAX table in the kernel's device tree (g-q-max) rather than the capacity of the cell: the fuel gauge on the same phone divides by about 5584 mAh, and the pack is sold as 5450 mAh. That is a fault in the platform's kernel driver, and nothing in this app can correct it — an app that quietly substituted another number would be inventing a measurement. So all three figures are shown, the driver's one is marked, and no state of health is calculated from it. This is one platform's driver and not a trait of the chip vendor: the other MediaTek phone measured here publishes no capacity register at all, which is the honest version of the same gap — the rows stay empty instead of carrying a number that describes a different cell.") },
                { t: qsTr("Charge target (charger register)"), d: qsTr("The constant-charge voltage the charging algorithm has programmed into the charger, read from constant_charge_voltage. It is what the regulator holds at its own output, and that is not the same as the voltage arriving at the cell: the target is normally set above the cell's own end-of-charge voltage by roughly the drop across the path between them, which grows with the charging current. Measured on one phone: a register target of 4.52 V with the cell at 4.447 V while 1.2 A still flowed. So read this as the ceiling the charger regulates to, not as what the cell is taken to. The figure the cell actually ends at can only be read once it is full and the current has tapered away. High-voltage cells charged to 4.45 V and beyond are ordinary today; what ages them is that voltage combined with heat, not the number by itself.") },
                { t: qsTr("QMAX — what the gauge calls full"), d: qsTr("The charge the gauge currently treats as a full cell, and the number it divides by to arrive at the percentage. Read as: \"I am calculating this cell as full at 5583.6 mAh\" — not \"this cell holds 5583.6 mAh\". It is interpolated from the profile tables for the present temperature and load, so it moves through the day: three readings within a quarter of an hour gave 5577.8, 5583.6 and 5781.9 mAh on the same phone. A gauge that learns shifts it from real full-to-empty passes; one that does not never leaves the table, and then it says as little about the installed cell as the design capacity does. Vendors expose it in whichever register slot is free — on the MediaTek gauge in ENERGY_FULL_DESIGN, in units of 0.1 mAh, although that name promises an energy in microwatt-hours. A figure whose unit contradicts its name is only worth showing once the scale has been confirmed against the driver, which is why it appears on some phones and not on others.") },
                { t: qsTr("Battery profile"), d: qsTr("The identifier of the parameter set the gauge loaded for the installed cell: nominal capacity, voltage curve, resistance. A replacement cell can bring a different profile, and with it different nominal figures than the original.") },
                { t: qsTr("soh register"), d: qsTr("A value the gauge offers as \"state of health\" — but in the Qualcomm driver it is not measured at all: the register is written from outside, by whatever component claims to know better, and simply returned on read. Where nothing ever writes it, it keeps its initial value, which is why a flat 100 is so common. It is shown as its own line rather than as the health figure, so it can be compared with the capacities instead of standing in for them.") },
                { t: qsTr("Ageing profile"), d: qsTr("Some devices ship several battery profiles, one per stage of ageing, and the gauge switches to a later one as the cell wears — a lower end-of-charge voltage, a different voltage curve. The number is the index of the profile in use, counted from zero; how many exist is fixed in the device tree of that phone, so \"step 0\" means the original profile and not a score out of anything.") },
                { t: qsTr("Internal resistance (ESR)"), d: qsTr("The equivalent series resistance the gauge last measured, in milliohm. It is what makes the voltage sag under load, and it rises as a cell ages — the most direct wear signal the gauge offers. Measured in pulses rather than continuously, so it does not follow the current draw from moment to moment. Useful as a trend on one device; the absolute figure depends on the cell type.") },
                { t: qsTr("Total resistance (stored)"), d: qsTr("A calibration figure held in the gauge's persistent storage, covering the whole path — cell plus contacts and wiring — and written there by the platform rather than measured by the gauge itself. It therefore sits higher than the cell's own ESR and does not move as the cell ages. Comparing the two numbers says nothing: one is what was filed away about the whole path, the other is what was just measured across the cell. Only the ESR is worth watching over time.") },
                { t: qsTr("Battery ID resistor"), d: qsTr("A resistor in the battery pack, in ohm, that tells the phone which cell is fitted so the right profile is loaded. It identifies the battery and says nothing about its condition.") },
                { t: qsTr("Full cycles"), d: qsTr("Equivalent full charge/discharge cycles counted by the gauge — accumulated charge throughput, not the number of times you plugged in, so it is lower than expected.") },
                { t: qsTr("Current / Voltage"), d: qsTr("Momentary current (mA) and pack voltage from the gauge. The sign is the driver's convention rather than a rule: on both phones this app was measured against it is negative while discharging and positive while charging. Read the direction from the status beside it, not from the sign.") },
                { t: qsTr("At the charger, current is not consumption"), d: qsTr("The current the gauge reports is the current through the cell, not what the device is drawing. On the cable both happen at once: the charger feeds the system and fills the cell from the same input, the two branches part at the charging node, and the gauge only ever sees the one into the cell. A phone charging under full load can therefore report the same battery current as one lying idle — the difference goes past the gauge, not through it. Separating them would mean input voltage times input current times the efficiency of the converter, and no vendor publishes that efficiency; at 5 A in, an assumption five points off is already a 250 mA error. So while charging this page shows the rate into the battery and no consumption figure. It becomes readable again after unplugging, and even then only once the gauge has turned its sign around and refilled its internal average, which takes seconds to a minute depending on the chip. There is one case where the input does measure consumption: a cell already full. With nothing going into it, what comes in is what the device is using.") },
                { t: qsTr("Health flag"), d: qsTr("The driver's own verdict (Good, Overheat, Cold, Over voltage, Dead …).") },
                { t: qsTr("Charging protocol"), d: qsTr("How the charger and phone negotiate power. DCP = simple 5 V charger; CDP = charging USB port; Quick Charge / HVDCP = Qualcomm high-voltage; USB Power Delivery (PD) = the modern standard negotiating higher voltages and currents.") },
                { t: qsTr("USB Power Delivery (PD)"), d: qsTr("A protocol where charger and device agree on a voltage/current profile (e.g. 9 V / 3 A), enabling fast charging well beyond standard USB's 2.5 W.") },
                { t: qsTr("Charging power"), d: qsTr("The actual watts flowing into the battery right now — battery charge current times battery voltage. Lower than the charger's rating due to losses and thermal limits.") },
                { t: qsTr("Charge type"), d: qsTr("The charging phase: Fast (constant current, bulk of the charge), Taper (constant voltage, slowing as it fills), Trickle (topping off / protecting a low battery).") },
                { t: qsTr("Where these battery figures come from"), d: qsTr("Each value on the battery page is a register of the kernel's power-supply interface, and what it means is fixed by the driver behind it. On Qualcomm phones that is the QG gauge, drivers/power/supply/qcom/qpnp-qg.c — readable in any copyleft kernel release for the device. There: RESISTANCE_NOW hands out esr_last, the resistance computed in qg_esr_estimate() as ΔV·1000 ÷ ΔI from a measurement pulse and then filtered, in milliohm. RESISTANCE hands out the RBAT value from the gauge's persistent store multiplied by 1000, so microohm, and it covers the whole path including contacts. RESISTANCE_ID hands out batt_id_ohm, the identification resistor, in ohm. SOH hands back whatever was last written into that register — the driver measures nothing for it. ESR_ACTUAL and ESR_NOMINAL answer -22, which is -EINVAL passed through, whenever they were never set. Other chips use other drivers, so this holds for Qualcomm gauges and not for every phone.") }
            ]
        },
        {
            title: qsTr("Binder"), key: "binder",
            items: [
                { t: "Binder", d: qsTr("The IPC the Android side of the system is built on — what D-Bus is to the Sailfish side. Same purpose, different build. D-Bus relays through a daemon in user space and copies every message twice; binder is a driver in the kernel. The caller makes one ioctl, the driver copies the message once, straight into a memory region the receiver mapped when it opened the device, and wakes one thread of its pool. That is why Android sends every camera frame and every sensor reading across it — and why the driver, sitting in the middle, can count every single call and hand the tally out for free. This page reads that tally and nothing else.") },
                { t: qsTr("What runs over it here"), d: qsTr("Two things that have nothing to do with each other. First the hardware: camera, GPS, sensors, radio, lights and bluetooth are Android services from the device maker, and Sailfish talks to them through the gbinder library — without binder a port has no camera. Second App Support, which brings binder domains of its own and carries the traffic of every Android app in them. Everything else on the phone — ofono, mce, the fingerprint daemon — runs on D-Bus and does not appear here at all.") },
                { t: qsTr("Domain (context)"), d: qsTr("One binder device with a registry of its own. Processes on different domains cannot reach each other. The usual three are binder (framework), vndbinder (vendor) and hwbinder (hardware layers); App Support installs its own. Which domain is whose is read from the configuration files in /etc/gbinder.conf and /etc/gbinder.d — never guessed from the name.") },
                { t: qsTr("Node"), d: qsTr("A service object inside the process that owns it. The number is handed out by the driver and holds only until the next boot. It is the honest key to who serves what: the kernel prints every node in the section of its owner, so a node that moved to another process cannot keep an old claim.") },
                { t: qsTr("Handle"), d: qsTr("The number by which a caller addresses somebody else's node. The same service has a different handle in every process that holds it — which is why a handle alone never names a service.") },
                { t: qsTr("Service manager (handle 0)"), d: qsTr("The phone book of a domain, always reachable at handle 0. A service registers its name there; a caller asks for a name and gets back a handle. It is the one address every process knows in advance, which is what makes the rest work. A dead reply on handle 0 therefore does not mean one service is missing — it means nothing is answering for the whole domain.") },
                { t: qsTr("Reference"), d: qsTr("A hold one process keeps on another process's node. The driver counts them and keeps the node alive as long as one is left. The nodes/references figure is that tally for the whole device: how many service objects exist, and how many holds there are on them.") },
                { t: qsTr("Transaction"), d: qsTr("One call, or its reply. Normally it is finished in microseconds. A call that is still in flight on the next reading is reported as not returning — the time given for it is the gap between the two readings and therefore a lower bound.") },
                { t: qsTr("One-way call"), d: qsTr("A call the sender does not wait for. The driver parks it in a fixed buffer belonging to the receiver; when that buffer fills, further one-way calls are refused. The remaining space is the kernel's own figure, the point at which this app calls it tight (64 KiB) is not.") },
                { t: qsTr("Thread pool"), d: qsTr("Every process that answers binder calls keeps a pool of threads for them and tells the driver how large it may grow. Threads at that maximum with none ready means the next caller waits. The threads are named binder:<pid>_<n> after the process that owns the pool — that pid is what turns a spinning nameless thread into a process with a name.") },
                { t: qsTr("Death notification"), d: qsTr("A standing request to the driver: tell me when the process behind this handle dies. It is how a client learns that the service it holds is gone, instead of finding out at its next call. The counter says how many such requests are in force right now.") },
                { t: "BR_DEAD_REPLY", d: qsTr("The driver's answer when the target was gone or the handle was invalid: the call never reached a service. One of these now and then is ordinary; a steady rate of them is a caller talking to something that no longer exists.") },
                { t: "BR_FAILED_REPLY", d: qsTr("The driver refused the transaction before delivering it — a bad reference in the payload, a size the receiver would not take, a security check. The negative number beside it is the errno (-22 = EINVAL).") },
                { t: "BR_FROZEN_REPLY", d: qsTr("The target process is frozen, so the call was not taken. Expected while an App Support container sleeps.") },
                { t: qsTr("Transaction ring"), d: qsTr("The driver remembers the last 32 transactions and the last 32 failures, and nothing older. Every rate taken from it is therefore a lower bound, and this app says so wherever it prints one.") },
                { t: qsTr("Ping"), d: qsTr("The liveness check every binder service must answer. It runs no code of the service beyond the answer, changes nothing, and is what makes it possible to say which process serves a name: the kernel logs the transaction, and the log entry — not the name — is the proof.") },
                { t: qsTr("Orphaned node"), d: qsTr("A node whose owning process has ended while another process still holds a reference to it. The next call on that reference gets a dead reply. Read on request only: it comes out of the driver state dump, which prints every node of every process and takes the driver locks while doing it.") },
                { t: qsTr("Where the figures come from"), d: qsTr("/dev/binderfs/binder_logs on a current port, where the files are world readable and no privilege is needed; /sys/kernel/debug/binder on older ones, where they usually belong to root and the helper reads them. Both carry the same figures, printed differently — a kernel from before binderfs names no domain and counts no pages.") }
            ]
        },
        {
            title: qsTr("Kernel surface"), key: "raw",
            items: [
                { t: qsTr("Raw nodes"), d: qsTr("Everything a subsystem exports in sysfs or procfs, listed attribute by attribute exactly as the kernel wrote it. The sections above them are curated — each row there is a value whose meaning was established first. This is the remainder: the vendor additions nobody wrote a label for. Nothing in it is converted or interpreted.") },
                { t: qsTr("Units are not uniform"), d: qsTr("The same attribute name can carry different units on different nodes of the same device. On the Jolla Phone (2026) the battery reports its current in microamps while the charger driver's ADC beside it reports milliamps — a factor of a thousand, with nothing in sysfs to announce it. That is why raw values are shown raw: a converted figure would have to guess, and a wrong unit is worse than none.") },
                { t: "-1", d: qsTr("On vendor charger nodes -1 usually means unset, not minus one. A driver that holds no override writes -1 rather than leaving the file empty.") },
                { t: qsTr("Device tree"), d: qsTr("The table the bootloader hands the kernel to describe the board. Every chip that gets a driver appears in it as a node with a compatible string — the vendor's own name for the part — which makes it the phone's parts list, and the only place some hardware is named at all: amplifiers on I2C, the fingerprint reader on SPI, the regulators inside each PMIC. Nodes marked disabled are silicon the SoC has and this device does not wire up.") },
                { t: qsTr("Module version"), d: qsTr("A kernel module may carry a version string of its own. For the Mali graphics driver it is the only place an ordinary process can read the driver release — the GPU device directory has no version node, and the call that would answer needs the GPU opened. That release name is what the GPU vendor's security advisories are written against.") },
                { t: qsTr("Catalogue figures"), d: qsTr("Specifications published by the chip vendor for the part, carried inside this app because the kernel does not hold them: the device tree names the SoC and stops. They are not measurements of this device, and every row says who published it. Where the vendor published nothing, the row says so instead of borrowing a number from a spec database.") }
            ]
        },
        {
            title: qsTr("Firmware & risk"), key: "firmware",
            items: [
                { t: qsTr("There is no one firmware version"), d: qsTr("A phone is a dozen computers. The kernel has a version, every kernel module may have one, every radio loads a blob of its own, and the storage, the charger, each USB device and the modem each run software inside their own controller with a release nobody else knows about. That is why these figures sit beside the hardware they belong to instead of on one page: the version of the Wi-Fi firmware is a fact about the Wi-Fi.") },
                { t: qsTr("Driver version and build hash"), d: qsTr("A kernel module may state a release name, or only the hash of the source it was built from, or neither. The hash is worth showing: it cannot be read as a version, but it tells two builds apart, which is exactly the question when a vendor ships an update without renaming anything.") },
                { t: qsTr("Out of tree, unsigned"), d: qsTr("What the kernel records about where a module came from. Out-of-tree means it is not part of the Linux source; unsigned means the kernel did not verify a signature on it. On a vendor phone kernel almost every driver is both, because that is how such kernels are built — it is the normal case here, not a fault, and it is shown because the kernel bothers to track it.") },
                { t: qsTr("USB release number"), d: qsTr("Every USB device reports a release number of its own, and it is the closest thing such a device has to a firmware version. It is the manufacturer's own numbering, not a date, so it means something only against another unit of the same product.") },
                { t: qsTr("Controller firmware"), d: qsTr("Storage is a small computer. A UFS or eMMC part runs firmware inside the chip and reports a revision for it, which is separate from the health of the flash memory it manages — a controller update does not make worn cells young.") },
                { t: qsTr("Firmware files on disk"), d: qsTr("The images the kernel would load into a radio, a signal processor or a sensor when it starts them. The names carry the chip family and the dates say when the vendor last touched them. Their presence says what is available to load; it is not proof that any of it was loaded.") },
                { t: qsTr("Security patch level"), d: qsTr("The month of fixes the Android base under this system was built with. It matters because chipset advisories — the baseband and driver fixes a phone receives — land in that base and not in the system on top of it, and nothing on the device reports them one by one. Its age is shown rather than a verdict: a port is frozen at the base its maker built against, and a fix can be backported without moving the date.") },
                { t: qsTr("How exposed the kernel is"), d: qsTr("A handful of switches that each decide whether a whole class of local attack is available at all: whether kernel addresses are hidden, whether the kernel log can be read, whether one process may debug another, whether the address space is randomised. A phone distribution deliberately relaxes several of them so that ordinary tools keep working, so a value in amber means worth knowing, not broken. The safer setting is named beside each one.") },
                { t: qsTr("World-writable control node"), d: qsTr("A file in sysfs that any process on the device may write, where the rest of its directory belongs to root. This app never writes any of them; it reports them because a control over charging or power that anything can reach is worth knowing about, and the permission is a fact that can be read without touching anything.") },
                { t: qsTr("A version is not a verdict"), d: qsTr("Where this app places a driver release inside a published advisory range, it is saying exactly that and nothing more. Vendors fork drivers and backport fixes without renaming the release, so the name places the driver in the range while only the vendor's changelog can say whether the fix is in. The advisory, the range and the release are shown side by side so the reader can draw the conclusion.") },
                { t: qsTr("Reads that are not reads"), d: qsTr("A few vendor files do work when they are read. One starts a memory test, one sleeps inside the kernel, one clears the fault latches of the camera flash controller — that last is how the chip is re-armed after it shuts itself off. An exhaustive dump has to know where to stop, so this app keeps a list of files it will never open, no matter what its permissions say.") }
            ]
        },
        {
            title: qsTr("Diagnosis"), key: "diagnosis",
            items: [
                { t: qsTr("Mitigation vs. Vulnerable"), d: qsTr("The kernel reports each speculative-execution issue per CPU: 'Mitigation: …' names the active countermeasure (fix in place, shown green), 'Vulnerable' means this kernel build carries no fix (red), 'Not affected' means the CPU's microarchitecture cannot express the attack at all — such entries are not listed on the diagnosis card.") },
                { t: "Spectre v1 / v2", d: qsTr("Speculative execution runs code past unresolved branches and leaves traces in the caches. v1 (bounds-check bypass) tricks speculation past an array bounds check; v2 (branch target injection) poisons the branch predictor to steer speculation into attacker-chosen code. Both affect out-of-order ARM cores (A72, A76, A77 …); mitigations are pointer sanitization (v1) and predictor hardening/CSV2+BHB (v2).") },
                { t: qsTr("Spectre-BHB"), d: qsTr("A v2 refinement: the branch *history* buffer is poisoned instead of the target buffer, bypassing the first round of v2 hardware fixes. Affects newer ARM cores (Cortex-A77 and later); mitigated with history-clearing loop sequences in the kernel.") },
                { t: qsTr("Speculative Store Bypass (v4)"), d: qsTr("The CPU speculatively lets a load run before an older store to the same address is resolved, briefly exposing stale data. Mitigated per process (prctl/SSBS) rather than globally, because the global fix is expensive.") },
                { t: "Meltdown", d: qsTr("Rogue data cache load: on affected CPUs, a user-space access to kernel memory is only faulted *after* speculation already fetched the data into the cache. Broadly an Intel issue; among ARM cores essentially only Cortex-A75. In-order cores (A53, A55) and post-A75 designs (A76, A77 …) fault before the fetch — they are structurally not affected.") },
                { t: qsTr("x86-only classes (MDS, L1TF, TAA, SRBDS …)"), d: qsTr("Several listed classes exploit Intel-specific microarchitecture and cannot occur on ARM SoCs: MDS/TAA sample stale data from fill/store buffers shared between hyper-threads (these SoCs have no SMT); L1TF abuses Intel's handling of not-present page-table entries; TAA needs the TSX transactional-memory extension (ARM has none); SRBDS leaks the on-chip RNG through a shared microcode buffer; iTLB multihit and MMIO stale data target Intel TLB and chipset behavior. The kernel prints 'Not affected' for them; the diagnosis card therefore omits them.") }
            ]
        },
        {
            title: qsTr("Monitoring"), key: "monitoring",
            items: [
                { t: qsTr("Sampling interval"), d: qsTr("How often the app re-reads /proc and /sys. Shorter is more responsive but uses more CPU.") },
                { t: qsTr("Record mode"), d: qsTr("Accumulates CPU time per process over a session and ranks the consumers, catching short-lived processes an instant view misses.") },
                { t: qsTr("Root mode"), d: qsTr("An optional root helper that lets the app inspect processes of other users (system daemons) fully, read the kernel charger log, pull journal excerpts for a bug report and switch indicator LEDs for the LED test where they belong to the system. Reading is limited to a fixed list of files; signals and renice reach one named process, the same ones the process detail page offers without root; LED writes reach indicator LEDs only, never one a trigger drives.") },
                { t: qsTr("Colour scale"), d: qsTr("Green, amber and red are this app's grading, not a signal from the device. Processor load turns amber at 50 % and red at 80 %. A filesystem turns amber above 75 % and red above 90 %. Battery charge turns red below 20 %. State of health turns amber below 80 % and red below 65 %. Where a colour stands next to a figure, the figure is the evidence and the colour only the opinion about it.") }
            ]
        },
        {
            title: qsTr("Display"), key: "display",
            items: [
                { t: qsTr("Panel"), d: qsTr("The glass and its controller — an OLED or LCD module bought as a part, with a controller chip whose name (e.g. VTDR6126, NT36672E) is what identifies it. A phone model is often built with panels from more than one supplier, which is why the device tree lists several and only one of them is fitted.") },
                { t: qsTr("Panel driver"), d: qsTr("The kernel driver the DSI host bound to the panel actually fitted. Its name is the most specific identity software can reach without root, and on a MediaTek adaptation it carries more than the part: how the panel is wired, the mode it runs in, the rate it was built for and often the glass maker.") },
                { t: "MIPI DSI", d: qsTr("Display Serial Interface — the short, fast serial link from the SoC to the panel. Video mode (vdo) streams every frame continuously; command mode (cmd) writes into the panel's own memory and lets the link idle. D-PHY and C-PHY are the two physical layers it can run over.") },
                { t: "DRM " + qsTr("connector"), d: qsTr("The kernel's handle on one display output. Its status says whether anything is attached, its modes are the timings the driver will accept, and dpms says whether the output is powered right now.") },
                { t: "EDID", d: qsTr("The identification block an external monitor sends over its cable — maker, model, supported timings. A built-in phone panel has no cable and no EDID; its properties come from the device tree instead. An empty EDID here is normal, not a fault.") },
                { t: qsTr("Backlight steps"), d: qsTr("The brightness figure is a step on the driver's own scale, and the scale differs per device — 2047 steps on one, 255 on another. It is shown against its own maximum. Nits are not readable from software: nothing in the kernel knows how much light the panel actually emits.") },
                { t: qsTr("Refresh rate"), d: qsTr("How often the panel is redrawn per second. What the panel is doing at this moment is not exposed to an unprivileged process on either platform here — the figure shown is what the display host is configured to be able to switch to, which is a property of the wiring and says nothing about the rate on screen now.") }
            ]
        },
        {
            title: qsTr("Buttons"), key: "buttons",
            items: [
                { t: qsTr("Input device"), d: qsTr("Every button, switch and touch surface reaches the system as an input device with a name the driver chose. Buttons wired straight to a GPIO pin appear as one device, buttons on the power-management chip as another, and the fingerprint reader registers a third for its own gestures.") },
                { t: qsTr("Key code"), d: qsTr("The number the kernel puts on the wire when a button is pressed, and the name it carries in the kernel's own list — 116 is POWER, 115 VOLUMEUP, 114 VOLUMEDOWN. What the system then does with it is a separate decision made further up.") },
                { t: qsTr("Declared, not fitted"), d: qsTr("A driver registers every key code it could ever send, and a keypad driver registers its whole matrix. So a code listed here means the driver would send it — not that there is a button on this phone that does. Only a press proves a button exists; a code that stays unlit was not pressed, which is not the same as missing.") },
                { t: qsTr("Switch"), d: qsTr("A state rather than an event: a lid open or shut, a headphone plug in or out, a cover closed. The kernel keeps the current position and reports every change, so its value can be read out at any time.") },
                { t: qsTr("Reading without taking"), d: qsTr("The test opens the event nodes read-only and never grabs them, so every press still reaches the system as usual — volume still changes, the power key still blanks the screen. That is deliberate: the test proves the button reached the kernel, it does not take the button away.") }
            ]
        },
        {
            title: qsTr("Fingerprint"), key: "fingerprint",
            items: [
                { t: qsTr("Reader"), d: qsTr("A capacitive or optical sensor on its own SPI bus, named in the device tree by its maker (Goodix, FPC, Egis and others). The image never leaves it in the clear: matching happens inside the secure environment, and the system only learns yes or no.") },
                { t: qsTr("Fingerprint daemon"), d: qsTr("sailfish-fpd owns the reader and is the only way to it. Any application may ask it to identify a finger — that much its bus policy allows — but enrolling, removing and everything to do with the device lock stay out of reach.") },
                { t: qsTr("Identify"), d: qsTr("Ask the reader whether the finger on it is one of the enrolled ones. The answer is a name or a no; nothing about the fingerprint itself is handed out, and nothing is unlocked by it.") },
                { t: qsTr("Enrolled fingers"), d: qsTr("The templates stored for this user. They are listed here by the names the daemon keeps them under. This page never adds one and never deletes one.") },
                { t: qsTr("Already identifying"), d: qsTr("When the lock screen is armed, the daemon is already identifying for it and answers a second request with a refusal. That refusal is itself proof the reader and the daemon are alive — but the finger goes to the lock screen, not to this test.") }
            ]
        },
        {
            title: qsTr("FM radio"), key: "fmradio",
            items: [
                { t: qsTr("Receiver"), d: qsTr("On the Jolla Phone (2026) the FM receiver hangs off the same connectivity driver (conninfra) as Wi-Fi, Bluetooth and GPS, and is reached through /dev/fm.") },
                { t: qsTr("Antenna"), d: qsTr("With nothing plugged in, no station was audible on the Jolla Phone (2026). There a USB-C cable plugged into the phone serves as the antenna, and only one that carries all wires: fully wired USB 3 and USB4 cables work, charging and USB 2.0 cables do not. Tested with a 1.3 m USB4 cable. Hanging straight it receives better than coiled; a laptop on the other end adds noise.") },
                { t: qsTr("Sweep"), d: qsTr("The test powers the chip up muted, asks for the level of every 100 kHz channel from 87.5 to 108 MHz and powers it down again. The level is the chip's own figure: its raw value times 3/8 gives dBm, checked against the driver's single-channel reading to within 1 dB. No sound is played and no audio route is changed.") },
                { t: qsTr("Floor and peaks"), d: qsTr("The floor is the level 20 % of the channels stay under. A peak is a channel at least 8 dB above it, or one the chip itself flags as a station. That flag is the chip's judgement, not ours, and it is shown as such.") },
                { t: qsTr("In use"), d: qsTr("There is one chip, tuned to one frequency at a time, for every program that opens /dev/fm. If a radio app holds it, the test does not start, because switching the chip off at the end would cut that app off.") }
            ]
        },
        {
            title: qsTr("Bluetooth"), key: "bluetooth",
            items: [
                { t: "bluez5-tools", d: qsTr("Command-line tools for Bluetooth from Jolla's repositories, about 3.5 MB. The phone does not need them; they make a deeper look possible: bluetoothctl pairs, connects, trusts and removes devices and reads every property, btmon records the whole traffic to the Bluetooth chip (root), sdptool lists the services another device announces, l2ping checks whether a device answers, bluetooth-player controls playback on a connected device (AVRCP); hciconfig and hcitool are older adapter tools, deprecated in BlueZ.") },
                { t: qsTr("Install"), d: qsTr("In the terminal, as root (devel-su):") + "\npkcon install bluez5-tools" },
                { t: qsTr("Remove"), d: qsTr("In the terminal, as root (devel-su):") + "\npkcon remove bluez5-tools" },
                { t: qsTr("Who may change settings"), d: qsTr("Reading works as the normal user. Changing anything over BlueZ, from switching Bluetooth on to removing a device, is allowed only to the groups in /etc/bluetooth/jolla.conf (DBusAuthorizedGroups), in practice root.") },
                { t: "obexd", d: qsTr("obexd serves file receiving (OPP), the phone book for a car (PBAP) and, where enabled, messages (MAP). Since BlueZ 5.79 it registers its Bluetooth transport only while the user's logind session is active (obexd/src/logind.c); if it starts while the session is not, it exits with status 1. Sailfish's obex.service has no Restart=, so it then stays down until something calls it over D-Bus: sending a file does, receiving one does not.\n\nMeasured on the Jolla Phone with Sailfish OS 5.2.0.22: every suspend attempt switches the kernel to console 63 for a moment (pm_prepare_console), and logind counts the session as not active while it does, about every 2 seconds when idle.\n\nA restart without root: create ~/.config/systemd/user/obex.service.d/restart.conf containing\n[Unit]\nStartLimitIntervalSec=0\n[Service]\nRestart=on-failure\nRestartSec=15\nand run systemctl --user daemon-reload. When the active console differs from the session's, a restart cannot help; a reboot of the phone does.") },
                { t: qsTr("Services offered to other devices"), d: qsTr("A service counts as offered when it is in the adapter's UUID list, where obexd registers it with BlueZ. The system starts obexd without the plugins named in /etc/obexd/noplugins; these are not faults of this phone but a choice of the system, read here from the running obexd.") },
                { t: qsTr("Jolla's guides"), d: qsTr("Pairing, and clearing a device list the settings cannot clear, with bluetoothctl:") + "\ndocs.sailfishos.org/Support/Help_Articles/Bluetooth_Pairing/\n" + qsTr("A full capture for Jolla Care; it needs further packages (bluez5-hcidump, bluez5-tracing):") + "\ndocs.sailfishos.org/Support/Help_Articles/Collecting_Logs/Collect_Bluetooth_Logs/" }
            ]
        },
        {
            title: qsTr("Bluetooth audio"), key: "btaudio",
            items: [
                { t: qsTr("Where Bluetooth audio goes"), d: qsTr("Sailfish attaches each stream to an output by policy; PulseAudio's default output is the null output and says nothing about where sound goes. What counts is the output each running stream is attached to (pactl list sink-inputs). The null output (module-null-sink) discards whatever it gets.\n\nWhen music goes out over Bluetooth and nothing is heard, the receiver decides: a car plays it only while Bluetooth audio is its selected source.\n\nCalls do not appear here: PulseAudio's Bluetooth module runs with headset=droid, and hands-free audio goes through oFono and the Android audio HAL.") }
            ]
        },
        {
            title: qsTr("LEDs"), key: "leds",
            items: [
                { t: qsTr("Indicator LED"), d: qsTr("A node in /sys/class/leds whose name names a colour or a status light. The same class also holds the display backlight, the camera flash and, on some phones, the vibration motor; the test leaves those alone.") },
                { t: qsTr("Trigger"), d: qsTr("A kernel source that drives the LED by itself, e.g. charging or storage activity. Writing brightness detaches it, and putting it back takes rights this app does not have — so the test skips a channel a trigger drives.") },
                { t: qsTr("Test"), d: qsTr("Each channel lights alone at full brightness, then all together. Whether it lit is for the eye to judge. Afterwards the previous value is written back — unless another program, such as the notification service, wrote the channel during the test; then its newer value stays and the result says so.") },
                { t: qsTr("Who may switch it"), d: qsTr("On the Jolla Phone (2026) brightness of red, green and blue is writable by every program, no root needed. On the Xperia 10 III it belongs to system and only the root helper can switch it.") },
                { t: qsTr("Chip pattern"), d: qsTr("Some LED controllers run a pattern of their own once told to, in the chip and without the processor — the Awinic chip of the Jolla Phone (2026) through blink, the Qualcomm tri-led through breath. The switch belongs to root; with the root helper the test turns it on for 6 s and off again.") },
                { t: qsTr("Vibration"), d: qsTr("Some phones list the vibration motor as an LED. The test sets duration to 150 ms and writes activate, three times, then puts duration back. Under the kernel's transient trigger, as on the Jolla Phone (2026), state must be 1 as well, or the pulse runs with the motor off; the test sets it and restores it afterwards. No root is needed where the files belong to the input group, of which the device user is a member.") },
                { t: qsTr("What is not read"), d: qsTr("Attribute values beyond the maximum, the trigger and the brightness of indicator and backlight nodes. On some drivers reading is a register access, and a flash controller clears its fault latch when read. Owner and mode are shown instead.") }
            ]
        },
        {
            title: qsTr("Sensors"), key: "sensors",
            items: [
                { t: qsTr("Accelerometer"), d: qsTr("Measures linear acceleration on three axes (m/s²), including gravity — how the device is tilted and moved.") },
                { t: qsTr("Gyroscope"), d: qsTr("Measures angular velocity (°/s) — how fast the device is rotating around each axis.") },
                { t: qsTr("Magnetometer / Compass"), d: qsTr("Measures the magnetic field (µT); combined with the accelerometer it yields the compass heading (azimuth).") },
                { t: qsTr("Proximity"), d: qsTr("A short-range sensor near the earpiece; reports near/far, used to blank the screen during calls.") },
                { t: qsTr("Ambient light"), d: qsTr("Measures surrounding brightness; drives automatic display brightness.") },
                { t: qsTr("GPS fix / TTFF"), d: qsTr("A fix is a computed position from enough satellites. TTFF (time to first fix) is how long the receiver needed from cold start — seconds with a clear sky, longer indoors.") },
                { t: qsTr("Accuracy"), d: qsTr("The estimated horizontal error radius of the position, in metres — smaller is better.") }
            ]
        },
        {
            title: qsTr("Camera"), key: "camera",
            items: [
                { t: qsTr("Image sensor"), d: qsTr("The photodiode array that converts light to charge. Identified here by part number (e.g. Sony IMX486) read from the vendor camera modules.") },
                { t: qsTr("Bayer CFA (RGGB)"), d: qsTr("Colour-filter array over the pixels: a repeating 2×2 of red, two greens, one blue. Each pixel captures one primary; the ISP interpolates the rest (demosaicing). Three primaries → full RGB.") },
                { t: qsTr("Bit depth"), d: qsTr("Bits per pixel in the raw readout, typically 10-bit (1024 levels per channel) on mobile sensors, before tone-mapping to 8-bit output.") },
                { t: qsTr("Optical format"), d: qsTr("The sensor's diagonal size as a fraction of an inch (e.g. 1/2.9\"). With the pixel count it gives the pixel pitch. A datasheet spec of the part — not queryable from the device.") },
                { t: qsTr("ISP"), d: qsTr("Image Signal Processor — the SoC block that demosaics, denoises, white-balances and encodes the sensor stream.") },
                { t: qsTr("CAMSS / cam-req-mgr"), d: qsTr("Qualcomm's camera subsystem in the kernel. It exposes control nodes (cam-req-mgr, cam_sync), not per-camera capture devices — capture runs through the userspace HAL (camx). Other chipsets name their nodes differently (MediaTek: camera-isp, camera-dip); the rule that the kernel shows control nodes and not cameras is the same.") },
                { t: qsTr("EEPROM (calibration)"), d: qsTr("A small memory beside each module holding per-unit factory calibration: lens shading, autofocus range, colour.") },
                { t: qsTr("Capture mode"), d: qsTr("A sensor output configuration (resolution + frame rate + binning). Modes live in the HAL and are enumerable only on a running camera, not via V4L2.") },
                { t: qsTr("Camera provider crash (Xperia 10 III)"), d: qsTr("Defect: stopping a video recording crashes the Android camera service — CamX dlopens libswregistrationalgo.so from /odm/lib64, which the Sailfish port does not ship (sonyxperiadev bug #761, known since 2022). Fix — extract the proprietary library from the device's own Android firmware, then one of two ways: (1) copy it straight into /odm/lib64 (remount rw; simple, but gone after a reflash of odm), or (2) keep it in /data and bind-mount it over /odm/lib64 via a boot unit (survives OS updates). Both are system-wide, every camera app benefits. Step-by-step details in the README (GitHub only):\ngithub.com/JimKnopfIoT/harbour-advanced-camera") }
            ]
        },
        {
            title: qsTr("Modem / SIM"), key: "modem",
            items: [
                { t: qsTr("IMEI"), d: qsTr("International Mobile Equipment Identity — the modem's unique 15-digit hardware serial. Identifies the device on the network, independent of the SIM.") },
                { t: qsTr("IMSI"), d: qsTr("International Mobile Subscriber Identity — the subscriber ID stored on the SIM. Begins with the MCC+MNC of the home network.") },
                { t: qsTr("ICCID"), d: qsTr("The SIM card's own serial number, printed on the card. Identifies the physical SIM, not the subscriber.") },
                { t: qsTr("MCC / MNC"), d: qsTr("Mobile Country Code + Mobile Network Code — together they name the operator (e.g. 262/01 = Germany, Telekom). Present both on the SIM (home) and from the network (serving).") },
                { t: qsTr("APN"), d: qsTr("Access Point Name — the gateway name the modem uses to open a mobile-data (packet) connection to the operator.") },
                { t: qsTr("Radio technology"), d: qsTr("The active air interface: GSM (2G), UMTS (3G), LTE (4G), NR (5G). Determines throughput and latency.") },
                { t: qsTr("Cell ID / LAC / TAC"), d: qsTr("The identifier of the serving base station cell, and the Location/Tracking Area it belongs to. Used for paging and, roughly, for locating the device.") },
                { t: qsTr("Signal strength"), d: qsTr("The received signal quality as a percentage from ofono. Underlying metric is RSRP/RSSI in dBm depending on technology.") },
                { t: qsTr("PIN / PUK"), d: qsTr("PIN locks the SIM at power-on; after three wrong PINs the SIM blocks and needs the longer PUK to unlock.") },
                { t: qsTr("ofono"), d: qsTr("The telephony daemon on Sailfish OS. It talks to the modem over RIL and exposes modem, SIM, network and data state on D-Bus — the source of everything on this page.") }
            ]
        },
        {
            title: qsTr("USB & charging"), key: "usb",
            items: [
                { t: qsTr("USB-C / CC"), d: qsTr("The Configuration Channel pins on a USB-C plug. They detect attach, cable orientation and the advertised current, and carry the Power Delivery messages.") },
                { t: qsTr("Type-C current advertisement"), d: qsTr("Before any negotiation, a resistor (Rp) on CC signals how much the port offers: 500 mA (default USB), 1.5 A or 3.0 A. Purely analog — no protocol.") },
                { t: qsTr("USB Power Delivery (PD)"), d: qsTr("A negotiation protocol over CC: source and sink agree on a voltage/current contract (5–48 V, up to 240 W in PD 3.1). Governs fast charging on modern devices.") },
                { t: qsTr("Explicit / implicit contract"), d: qsTr("The specification's word for the agreed supply — shown here as \"Negotiated\", because that is what it says. Implicit: not a single PD message has been exchanged, 5 V applies from the CC resistors alone. Explicit: the source offered its objects, the sink requested one, the source accepted. Both sides are bound from then on — the source to deliver that voltage, the sink not to draw more than it asked for.") },
                { t: qsTr("Quick Charge"), d: qsTr("Qualcomm's proprietary fast-charge scheme. Older versions signal on the D+/D− data lines; QC4+ rides on PD. Negotiated between charger and PMIC.") },
                { t: qsTr("Data role (DFP/UFP/DRP)"), d: qsTr("DFP = host (downstream-facing), UFP = device (upstream-facing), DRP = dual-role that can be either. A phone is usually UFP to a PC and DFP to a stick.") },
                { t: qsTr("VCONN"), d: qsTr("Power (on the unused CC2 pin) that feeds the active chip inside an electronically-marked cable, so it can answer identity queries.") },
                { t: qsTr("e-marker"), d: qsTr("A chip built into higher-rated USB-C cables that declares the cable's current rating, data speed and a coarse length. Read over PD, not from the wires.") },
                { t: qsTr("SOP / SOP′ / SOP″"), d: qsTr("PD packet targets: SOP addresses the device at the far end, SOP′/SOP″ address the cable's plugs (the e-markers). Discover Identity on SOP′ reads the cable.") },
                { t: qsTr("TDR"), d: qsTr("Time-Domain Reflectometry: send a fast edge and time its reflection to compute cable length and locate faults. Needs PHY support; phone USB PHYs expose none, so length is not measurable here.") },
                { t: qsTr("Cable data on this device"), d: qsTr("Where the charger stack exposes no cable node — the Qualcomm PMIC's qpnp-pdphy does not — an e-marker's rating, length and speed cannot be read, because Discover Identity/SOP′ is not surfaced. A kernel with the mainline tcpm driver has the typec class and shows what it knows; even there the cable directory is only present if the port driver populates it. For real cable data, a dedicated USB-C PD analyzer / cable tester reads the e-marker independently of the phone.") },
                { t: qsTr("Open-ended cable"), d: qsTr("USB-C detects an attachment from the far end's CC resistors. A cable with nothing plugged into its other end is electrically invisible — the port reports no partner.") },
                { t: qsTr("Readable PD/Type-C state"), d: qsTr("What this device does expose — the CC current advertisement, PD/Type-C revision and VCONN — appears under Battery → Charging when a charger is attached.") }
            ]
        },
        {
            title: qsTr("Storage"), key: "storage",
            items: [
                { t: qsTr("UFS"), d: qsTr("Universal Flash Storage — the current phone storage standard. Full-duplex serial link, command queueing; faster than the older eMMC.") },
                { t: qsTr("SCSI / LUN"), d: qsTr("UFS speaks the SCSI command set. The chip presents several Logical Units (LUNs): one large user area plus small boot and RPMB units. The capacity shown is the user LUN.") },
                { t: qsTr("Raw vs usable capacity"), d: qsTr("Marketing capacity counts raw NAND in powers of ten (64 GB = 64·10⁹). The OS counts usable space in powers of two (GiB) after over-provisioning and metadata, so 64 GB shows as ~59.6 GiB.") },
                { t: qsTr("Over-provisioning"), d: qsTr("Spare NAND the controller keeps hidden for wear-levelling and bad-block replacement — part of why raw and usable differ.") },
                { t: qsTr("Wear / lifetime"), d: qsTr("UFS and eMMC report a health estimate (bDeviceLifeTimeEst) from the program/erase cycles used — not a percentage, but a step: 0x01 is 0–10 % used, 0x0A is 90–100 %, and 0x0B means the estimated lifetime is exceeded, with no upper figure attached. The percentage shown is the lower edge of the reported band; the exceeded step is named instead of converted.") },
                { t: qsTr("Spare blocks (pre-EOL)"), d: qsTr("A second, independent register: the controller keeps reserve blocks to replace worn ones, and reports whether under 80 %, 80 % or 90 % of them are consumed. It is the more telling of the two — if the lifetime estimate claims to be exhausted while the spare blocks still read normal, the chip contradicts itself and the estimate should not be trusted.") },
                { t: qsTr("Assessment — our reading"), d: qsTr("Not a value the chip reports but this app's summary of the two registers above. Urgent when the chip calls its lifetime exceeded or 90 % of the spare blocks consumed; warning at 80 % of spare blocks or from wear step 8 of 11, which is 70 % of the estimated endurance; good below that. The two registers are the better evidence — this line only saves reading them.") },
                { t: qsTr("Block / erase block"), d: qsTr("NAND is read/written in pages but erased in larger blocks. Logical blocks (sectors, usually 4 KiB) are the unit the filesystem addresses.") },
                { t: qsTr("RPMB"), d: qsTr("Replay-Protected Memory Block — a small authenticated LUN for anti-rollback and secure counters, not general storage.") },
                { t: qsTr("Data moved"), d: qsTr("Bytes read from and written to a storage device, counted by the kernel from the moment it registered that device — not from the start of the phone. For built-in storage the two are seconds apart; a memory card counts from when it was inserted, and starts again if it is taken out and put back. Only requests that reached the device are counted: anything served from the cache never appears, so the figure is lower than what programs asked for.") },
                { t: qsTr("Backup"), d: qsTr("Better to have it and not need it than to need it and not have it. A regular backup — a copy of your data on a second medium — protects you from losing what matters when storage fails, the phone goes missing or something is deleted by mistake. Flash gives no warning before it goes; the copy has to exist beforehand.") }
            ]
        },
        {
            title: qsTr("Since boot"), key: "sinceboot",
            items: [
                { t: qsTr("Uptime"), d: qsTr("Time since the last start, deep sleep included — the phone counts it even while suspended.") },
                { t: qsTr("Awake"), d: qsTr("The part of the uptime the system was really running. Two kernel clocks make it visible: one stops during suspend, the other keeps going, and the gap between them is sleep.") },
                { t: qsTr("Deep sleep"), d: qsTr("The part of the uptime that passed with the system suspended. Which kind of suspend depends on the phone, and /sys/power/mem_sleep names it: with suspend-to-RAM (S3) the CPU is off and only a wakeup source brings it back; with suspend-to-idle (s2idle) the CPU stays powered in its deepest idle state while everything else is frozen. Both stop the clock this figure is measured with, the second saves less energy. Either way this is where a phone spends most of its day.") },
                { t: qsTr("Screen-on time"), d: qsTr("How long the display was up since the last start. MCE, the Sailfish power daemon, holds a wakelock for exactly that period and the kernel sums it — so the figure exists without anything recording it. It runs a few seconds over per switch-off, because the lock is released after the display is already dark.") },
                { t: qsTr("Wakelock"), d: qsTr("A request that keeps the system from suspending, held by a driver or a program for as long as it needs the phone awake. The kernel counts how often each one was taken and how long it was held.") },
                { t: qsTr("Wake source"), d: qsTr("Hardware or a driver that can end deep sleep: an incoming packet, the modem, a timer, a key. The count says how often it did, not whether it was justified.") },
                { t: qsTr("Suspend attempt"), d: qsTr("The kernel tries to go down whenever nothing holds it awake. Each try either succeeds or is abandoned — a wakeup arriving mid-attempt is enough to abort it, which is why failed attempts are ordinary and not a defect in themselves.") },
                { t: qsTr("Freezing tasks"), d: qsTr("First step of a suspend: all processes are halted at a safe point. If one refuses or a driver is still busy, the attempt stops right there and the step is recorded.") },
                { t: qsTr("EBUSY (-16)"), d: qsTr("The error a driver returns when it cannot be put to sleep at that moment because it is still working. It names the device that blocked the attempt.") }
            ]
        }
    ]

    DiagBackground {}

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height

        Column {
            id: content
            width: page.width
            spacing: Theme.paddingMedium

            PageHeader { title: qsTr("Glossary") }

            Label {
                x: Theme.horizontalPageMargin
                width: page.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                text: qsTr("Every figure the app shows, explained. Tap a term to reveal its details.")
            }

            // Each term is its own collapsed row; tapping expands the explanation.
            Repeater {
                model: page.shownGroups()
                Column {
                    width: page.width
                    SectionHeader { text: modelData.title }
                    ExpandingSectionGroup {
                        width: page.width
                        Repeater {
                            model: modelData.items
                            ExpandingSection {
                                title: modelData.t
                                content.sourceComponent: Component {
                                    Column {
                                        width: page.width
                                        Label {
                                            x: Theme.horizontalPageMargin
                                            width: page.width - 2 * Theme.horizontalPageMargin
                                            text: modelData.d
                                            font.pixelSize: Theme.fontSizeExtraSmall
                                            color: Theme.primaryColor
                                            wrapMode: Text.Wrap
                                        }
                                        Item { width: 1; height: Theme.paddingMedium }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item { width: 1; height: Theme.paddingLarge }
        }
        VerticalScrollDecorator {}
    }
}
