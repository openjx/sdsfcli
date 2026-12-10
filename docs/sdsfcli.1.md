---
title: SDSFCLI
section: 1
header: User Commands
footer: sdsfcli 1.0
date: December 2026
---

<!--
Man page source (devdoc template). Build with:

    devdoc.py THIS_FILE.md            edit, check, then write the pages
    devdoc.py -n -f THIS_FILE.md      write without the editor or prompt

Fill in every placeholder and delete sections that don't apply. The
section order below is the usual one (closing as GNU coreutils pages do:
AUTHOR, BUGS, COPYRIGHT, SEE ALSO): readers expect man pages to follow
this shape, so don't reorder sections without a real reason.

Reminders (see guide/MARKDOWN_DOCS_GUIDE.md for why):
  - No pipe tables anywhere in this file: use bullet/definition lists.
  - No GitHub-only [!NOTE]-style callouts: plain prose or blockquotes.
  - Don't skip heading levels.
  - HTML comments like this one are left out of the man page.
-->

# NAME

sdsfcli - interface utility to query the z/OS System Display and Search Facility (SDSF).

# SYNOPSIS

**sdsfcli** **-p** *PANEL* [**-k** *KEYWORD*] [**-u** *USERID*] [**-i** *wide*\|*tall*] [**-c**] [**-v**] [**-x**]

**sdsfcli** **-l** [**-v**] [**-x**]

**sdsfcli** **-r** **-j** *JOBNAME* [**-o** *DATASET*] [**-u** *USERID*] [**-v**] [**-x**]

**sdsfcli** **-m** **-j** *JOBNAME* [**-u** *USERID*] [**-c**] [**-v**] [**-x**]

**sdsfcli** **-z**

**sdsfcli** **-h**

<!--
Synopsis conventions:
  **bold**       literal text the user types exactly
  *italic*       a placeholder the user replaces with a real value
  [brackets]     optional
  no brackets    required
  ...            repeatable
-->

# DESCRIPTION

**sdsfcli** is a command-line tool for performing read-only operations to interact with data hosted by the z/OS System Display and Search Facility (SDSF). This utility provides an interface to most supported SDSF panels and can query SDSF panel data, retrieve job return codes, read job output, and format SDSF output into a common parsing structure.

- **Query the contents of an SDSF panel** (DA, ST, SYM, SYS, RAC, APF, LNK, and many others) either from TSO, ISPF, in a UNIX shell (OMVS), or over an SSH connection (where the SDSF panel interface itself might not be accessible).
- **Retrieve the condition code (CC) of a specified job** for scripted pass/fail checks after submitting batch jobs.
- **Filter panel data down by SDSF column name or value fields** rather than retrieving everything. Especially useful in TSO/E environment where utilities such as **grep**(1) and **awk**(1) are not available for advanced filtering or parsing.
- **Display SDSF panel data in CSV format**, either for programmatic parsing, converting into other data exchange formats (e.g. JSON, YAML, XML, etc), or just building interesting spreadsheets based on panel data. Additionally, a **jq**(1) script is included to then convert the CSV output to JSON for consumption by downstream automation, dashboards, or other APIs.
- **Perform any of the above against another user's jobs or data** (subject to your own RACF/security-product authority) for automation that needs to inspect jobs it doesn't own, or all jobs on the system.

# OPTIONS

**sdsfcli** takes one operation-selecting flag per invocation - **-p** (query a panel), **-l** (list recognized panels), **-r** (read a job's output), **-m** (get a job's return code), **-z** (print version), or **-h** (show help) - plus whichever of the remaining options apply to that specific operation. If more than one operation flag is given, **-h**/**--help** always wins, followed by **-z**, then **-r**, then **-l**, then **-m**, then **-p**. If none of them are given at all, **sdsfcli** exits with an error rather than falling back to any default behavior.

Output goes to standard output as human-readable text by default. Add **-c**/**--csv** (supported for panel queries and **-m**/**--maxrc**) for CSV output format. See **sdsfcli-json**(1) to get JSON instead of CSV.

  - Due to the method used to parse arguments in a format that is acceptable by both TSO/E on MVS and UNIX, the arguments must take their values separated by a '=' character, spaces can _not_ be used as delimiters between option flags and their values. This is to keep portability and usability between the TSO/E environment and the UNIX environment.

**-p** *PANEL*, **--panel**=*PANEL*
: Query the named SDSF panel (e.g. `ST`, `DA`, `SYM`, `SYS`, `RAC`, `APF`,
  `LNK`, and many others - run **sdsfcli -l** for the full list this build
  recognizes). Invalid panel names are rejected before any SDSF call is
  made.

**-l**, **--list**
: List every SDSF panel name **sdsfcli** recognizes, then exit. Takes no
  other operation-specific arguments.

**-r**, **--read**
: Read a job's output from the JES output queue (the SDSF `ST` panel
  equivalent of selecting a job and viewing its spool output). Requires
  **-j**/**--jobname**.

**-m**, **--maxrc**
: Retrieve just the condition code (CC) of a completed batch job, for
  scripted pass/fail checks. Requires **-j**/**--jobname**.

**-z**, **--version**
: Print the version number and exit.

**-h**, **--help**
: Show a usage summary and exit. Always takes priority over every other
  flag - safe to combine with anything.

**-k** *KEYWORD*, **--keyword**=*KEYWORD*
: Filter panel results to rows matching *KEYWORD* (e.g. `KEYWORD=JNAME` to
  pull just job names from the `ST` panel) instead of returning every row.
  Applies to **-p**/**--panel** queries.

**-j** *JOBNAME*, **--jobname**=*JOBNAME*
: JES job name or job ID to act on. Required by **-r**/**--read** and
  **-m**/**--maxrc**; has no effect otherwise.

**-o** *DATASET*, **--output**=*DATASET*
: With **-r**/**--read**, write the job's output to *DATASET* (a sequential
  dataset or PDS member) instead of standard output.

**-u** *USERID*, **--userid**=*USERID*
: Perform the operation against another user's jobs/data instead of your
  own, subject to your own RACF/security-product authority. Use \* to
  specify ownership for all users (show all), as would be done in SDSF
  itself at the command line. Applies to **-p**, **-r**, and **-m**.

**-i** *wide*\|*tall*, **--view**=*wide*\|*tall*
: Display mode for **-p**/**--panel** queries: *wide* (condensed, default)
  or *tall* (expanded). `condensed`/`expanded` are accepted as aliases for
  `wide`/`tall` respectively; unrecognized values fall back to *wide* with
  a warning.

**-c**, **--csv**
: Render output as CSV instead of human-readable text. Applies to
  **-p**/**--panel** and **-m**/**--maxrc**.

**-v**, **--verbose**
: Print normal operational messages (what the tool is doing, one line per
  meaningful step) in addition to the requested output.

**-x**, **--debug**
: Implies **-v**/**--verbose** and adds detailed internal state (parsed
  argument values, intermediate variables, SDSF return codes) useful for
  troubleshooting. Not needed for normal use.

## Supported Panels

This SDSF panel list was referenced directly from z/OS version 3.1, future updates and current version may change these options. Generally, these panels (sub panels) do not change so significantly other than the occasional new panel additions or new features/data being added.

```
NAME     Description              Group    Status
DA       Active users             Jobs
I        Input queue              Jobs
O        Output queue             Output
H        Held output queue        Output
ST       Status of jobs           Jobs
J0       Job zero                 JES
JG       Job groups               JES
SYM      System symbols           System
SR       System requests          Log
MAS      Members in the MAS       JES
JC       Job classes              JES
SE       Scheduling environments  WLM
RES      WLM resources            WLM
ENC      Enclaves                 WLM
PS       Processes                OMVS
SYS      System information       System
ENQ      Enqueues                 System
ENQC     Enqueue contention       System
ENQD     Enqueued data sets       Sysplex
DYNX     Dynamic exits            System
AS       Address space memory     Jobs
INIT     Initiators               JES
PR       Printers                 JES
PUN      Punches                  JES
RDR      Readers                  JES
LINE     Lines                    Network
NODE     Nodes                    Network
SO       Spool offload            JES
SP       Spool volumes            JES
NS       Network servers          Network
NC       Network connections      Network
RM       Resource monitor         JES
CK       Health checker           System
LNK      Link list data sets      System
LPA      Link pack data sets      System
APF      APF data sets            System
PAG      Page data sets           System
PARM     Parmlib data sets        System
PROC     Proclib data sets        JES
SSI      Subsystem information    System
CFC      CF connections           Sysplex
CFS      CF structures            Sysplex
VMAP     Virtual storage map      Memory
SMSG     SMS storage groups       Devices
SMSV     SMS volumes              Devices
FS       File systems             OMVS
CSR      Common storage remaining Memory
GT       Generic tracker          System
NA       Network activity         Network
DEV      Device activity          Devices
EMCS     Extended consoles        Sysplex
BPXO     OMVS options             OMVS
LPD      Link pack directory      Program
XCFM     XCF groups and members   Sysplex
WLM      WLM policy data          WLM
SRVC     Service classes          WLM
REPC     WLM report classes       WLM
RGRP     WLM resource groups      WLM
WKLD     WLM workloads            WLM
RMA      Resource monitor alerts  JES
JES      Job entry subsystems     JES
JRI      JES resource information JES
JRJ      JES resource by job      JES
LLS      Link list sets           System
MEM      Memory contents          Memory
CFD      Couple data sets         Sysplex
SVC      SVC routines             Program
SYSP     System parameters        System
CS       Common storage subpools  Memory
PC       PC routines              Program
AD       Address space diagnostic Jobs
MFM      Module fetch statistics  Program
MFD      Module fetch data sets   Program
MFJ      Module fetch jobnames    Program
RAC      RACF classes             Security
RACP     RACF profiles            Security
RACU     RACF users               Security
RACG     RACF groups              Security
RACO     RACF options             Security
PROD     Product enablement       Program
LPAR     Logical partitions       System
PLEX     Sysplex information      Sysplex
CF       Coupling facilities      Sysplex
CFSA     CF structure activity    Sysplex
XCFA     XCF application servers  Sysplex
XCFP     XCF signaling paths      Sysplex
UCB      Unit control blocks      Devices
EDT      Eligible device table    Devices
PPT      Program properties       Program
JRG      JES resource groups      JES
JRJC     JES class resource limit JES
SMFO     SMF options              System
SMFD     SMF data sets            System
SMFS     SMF subsystems           System
DASH     Dashboard                System
ELOG     Event log                System
ULOG     User session log         Log
```

# EXAMPLES

## Basic usage

Show the help menu

```
$ sdsfcli --help
```

Show jobs for the current user with verbose output

```
$ sdsfcli -p=ST --verbose
```

Show authorized program facility information in CSV format

```
$ sdsfcli -p=APF --csv
```

Get the condition code for the specified job

```
$ sdsfcli --maxrc --jobname=TESTJOB
```

Show system information matching keyword PARMLIB in CSV format

```
$ sdsfcli -p=SYS -k=PARMLIB --csv
```

## Advanced usage and one-liners

Show all names of jobs in enqueue contention sorted in reverse

```
$ sdsfcli -p=ENQC -k=JOBNAME | sort -r
```

Show system catalog and IODEF information

```
$ sdsfcli -p=SYS -i=tall | grep -Ei '.*CAT|IOD.*'
```

Write all z/OSMF started task information to a spreadsheet

```
$ sdsfcli -p=DA -u='*' -c | grep "IZU" | tee spreadsheet.csv
```

Show active JES installation information

```
$ sdsfcli -p=SYS --view=tall -c | grep 'JES'
```

Show WLM policies set by user IBMUSER

```
$ sdsfcli -p=WLM -c | grep -i IBMUSER | awk -F',' '{ print $1, $2 }'
```

Show active initiators only

```
$ sdsfcli -p=INIT -c | grep -Ei '[^IN]ACTIVE' | awk -F',' '{ print $1, $2 }'"
```

# EXIT STATUS

**0**
: Success.

**8**
: General error - an SDSF call failed, a required option for the selected
  operation was missing (e.g. **-r** without **-j**), or no
  operation-selecting flag was given at all.

**12**
: Invalid input - a supplied argument failed validation (an unrecognized
  panel name, an invalid user ID, a keyword/output value over the internal
  length limit).

# AUTHOR

JX - dev@jamfoss.com, <https://github.com/openjx>

# BUGS

Please report all bugs, issues and other findings in the 'issues' tab of the project repository, hosted on GitHub: <https://github.com/jamfoss/sdsfcli/issues>.

# COPYRIGHT

Copyright 2026 jamfoss.com. For all license information, see file 'LICENSE' included in the source code repository for more information, located here: <https://github.com/openjx/sdsfcli/LICENSE>.

**sdsfcli is not an officially supported IBM product and is not affiliated with, endorsed by, or supported by IBM**. SDSF, z/OS, TSO/E, and ISPF are proprietary products of IBM Corporation.

# SEE ALSO

**grep**(1), **awk**(1), **jq**(1), **ssh**(1), **csv2json.jq**(1), **sdsfcli-json**(1)

**IBM z/OS SDSF Documentation**
: https://www.ibm.com/docs/en/zos/3.1.0?topic=sdsf

**IBM z/OS Documentation - Using SDSF with the REXX programming language**
: https://www.ibm.com/docs/en/zos/3.1.0?topic=guide-using-sdsf-rexx-programming-language

Full codebase and documentation are available in the source code repository <https://github.com/openjx/sdsfcli>
