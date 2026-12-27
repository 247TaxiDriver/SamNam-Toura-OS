// SPDX-License-Identifier: GPL-3.0-or-later | Author: Sami Slman Toura (QOSAMI_CORE) <TOURASAMI@quantum.os>
#!/usr/bin/env bash
for s in scripts/tourasami17/[0-9]*.sh; do echo ==$s; bash $s; done; echo TOURASAMI_SEQUENCE_OK
