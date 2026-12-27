// SPDX-License-Identifier: GPL-3.0-or-later | Author: Sami Slman Toura (QOSAMI_CORE) <TOURASAMI@quantum.os>
#!/usr/bin/env bash
# QOSAMI deep scan: hidden partitions, volumes, devices. Read-only.
diskutil list; diskutil apfs list; ls /Volumes; arp -a | wc -l; echo devices-above
