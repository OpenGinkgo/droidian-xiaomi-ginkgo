# Catching a crash

The phone sometimes resets or freezes without leaving a record: the Bluetooth freeze and the Waydroid
`kernel BUG at mm/usercopy.c:72` (see [waydroid.md](waydroid.md)) both vanished with the reboot. Two
small settings in `adaptation-ginkgo-configs` make the next one readable. Evidence tags are explained in
[README.md](README.md).

## What is set

| File | Setting | Why |
| --- | --- | --- |
| `etc/sysctl.d/90-ginkgo-panic-on-oops.conf` | `kernel.panic_on_oops = 1` | An oops becomes a panic, which is written to pstore with the full stack trace. Without it the oops can leave the kernel half alive until the watchdog resets it, and nothing is saved **[hypothesis]**. Stock Android sets the same value |
| `usr/lib/systemd/journald.conf.d/10-ginkgo-persistent.conf` | `Storage=persistent`, `SystemMaxUse=64M` | `journalctl -b -1` works after a reset; on the test phone there was no persistent journal **[device]** |

Cost: any oops now restarts the phone (after `CONFIG_PANIC_TIMEOUT=5` seconds **[source]**), including ones that
would have been harmless. That is the intended trade while the port is being debugged.

## Where the record ends up

The kernel has `CONFIG_PSTORE_RAM`, `CONFIG_PSTORE_CONSOLE` and a `ramoops` region **[source]**. After a
panic the files are in `/sys/fs/pstore/`, or in `/var/lib/systemd/pstore/` if `systemd-pstore` archived
them at boot (confirmed: the records were there, `console-ramoops-0`, `dmesg-ramoops-0/1` and `pmsg-ramoops-0` **[device]**).

```
sudo ls -laR /sys/fs/pstore/ /var/lib/systemd/pstore/
sudo cat /sys/fs/pstore/console-ramoops* | tail -150
```

## Reading the previous boot

```
sudo journalctl -b -1 -o short-monotonic --no-pager | tail -100
sudo journalctl -b -1 -k --no-pager | tail -100
```

The system clock jumps during boot, so use `short-monotonic` (or `-k`, the kernel log) to order lines.

## Streaming the log to the PC

A stream survives a reset only as far as it got out before the reset:

```
ssh droidian@<ip> 'sudo dmesg -w' | tee dmesg.txt
```

## A result

The first use of these settings found the Waydroid bug: the panic record and the streamed log held the whole
stack, see [waydroid.md](waydroid.md).

## Limits

A reset the kernel does not see (a power or hardware reset, or a CPU stuck with interrupts off that
trips the watchdog) still leaves nothing in pstore.
