# SDSFCLI

A command-line interface utility to query the z/OS System Display and Search Facility (SDSF).


![Live Demo](examples/demo.gif)

---

## Table of Contents

- [Overview](#overview)
- [Quick Start](#quick-start)
- [Introduction](#introduction)
  - [Why this exists](#why-this-exists)
  - [What this ships](#what-this-ships)
- [Requirements](#requirements)
- [Development Information](#development-information)
  - [Static Inclusion](#static-inclusion)
- [Use Cases](#use-cases)
- [Installation](#installation)
- [Usage](#usage)
  - [From TSO and ISPF](#from-tso-and-ispf)
  - [From UNIX](#from-unix)
  - [CSV to JSON](#csv-to-json)
- [Examples](#examples)
  - [Basics](#basics)
  - [One-liners](#one-liners)
  - [Ansible integration](#ansible-integration)
- [Debugging Infrastructure](#debugging-infrastructure)
- [Scope](#scope)
- [Known limitations](#known-limitations)
- [License](#license)
- [Sources and Reference Material](#source-and-reference-material)
- [See Also](#see-also)

---

## Overview

SDSFCLI is a command-line tool for performing read-only operations to interact with data hosted by the z/OS System Display and Search Facility (SDSF). This project includes both the executable command-line program for performing direct operations from a terminal ([sdsfcli](./sdsfcli.rexx)), and a wrapper library for building tools or adding additional functions ([libsdsf](lib/libsdsf.rexx)).

Both the executable program and the library are written in MVS-compatible REXX, require no external dependencies other than a REXX interpreter, and operate with nearly complete abstraction between multiple different z/OS user environments. The utility can be executed via TSO/E, ISPF, or UNIX (USS/OMVS) almost universally, and can be integrated with tools such as z/OSMF and Ansible.

> [!WARNING]
> This utility is under active development. Functionality and integration may vary depending on your version of z/OS or due to other factors. Please report any bugs, issues, or desirable features in the [issues](https://github.com/openjx/sdsfcli/issues) tab.

> [!IMPORTANT]
> This is not an officially supported IBM product and is not affiliated with, endorsed by, or supported by IBM. SDSF, z/OS, TSO/E, ISPF, and all related components referenced throughout this project are proprietary products owned and operated by IBM. This project is independently maintained based on the generally-available z/OS SDSF APIs and z/OS information, and is available as free and open-source software. See [License](#license) for the full disclaimer and more information.

## Quick Start
#### Clone this repository to the mainframe
```sh
git clone https://github.com/openjx/sdsfcli.git
```

#### Install the executable commands and manual to the environment
```sh
./install.sh
```

#### Display the help menu
```sh
sdsfcli --help
```

#### Retrieve data from the SDSF ST panel
```sh
sdsfcli -p=ST --verbose
```

#### Execute the command directly without installing
```sh
chmod +x sdsfcli.rexx; ./sdsfcli.rexx --help
```

#### Execute from TSO or ISPF as a SYSEXEC
```rexx
TSO SDSFCLI HELP
```

#### Retrieve data from the SDSF ST panel
```rexx
TSO SDSFCLI PANEL=ST
```

> [!NOTE]
> - See [Installation](#installation) for copying `sdsfcli.rexx` onto z/OS;
> - See [Usage](#usage) for the full command reference.
> - See the [Examples](#examples) section below for some simple and more complex examples of operations that can be performed using this utility.

## Introduction
### Why this exists

Before many of the amazing tools and mainframe modernization packages like Python for Z, ZOAU, and Zowe became available, I found that as a beginner and a command-line administrator, there was some technical overhead and general difficulties when trying to perform programmatic operations against SDSF panel data, specifically from the OMVS shells. There were several moments where I either needed to or wanted to pull and parse SDSF data using shell tools such as `grep`, `awk` and `sed` but there was a significant amount of abstraction to actually access data that SDSF provides in a parsable format. Additionally, there were several ease-of-use components that are included in the SDSF REXX APIs which I wanted to wrap into a single command or group of commands to directly execute. I developed this utility and library for both beginners and experienced administrators alike as a standard, programmatic way to query any SDSF panel and render panel data in CSV format, all from a command line or in an automation script while abstracting away from some of the complex REXX SDSF API calls.

Although many modern tools now exist to perform many of the same types of operations (e.g. [Zowe's CLI client](https://docs.zowe.org/stable/user-guide/cli-installcli/), ZOAU, etc), this utility provides access to any supported SDSF panel, so retrieving all of the data that SDSF natively provides is significantly easier in many specific cases, beyond only job output or the system console messages.

### What this ships

- **`sdsfcli.rexx`** — the CLI utility. A single, fully self-contained file (no other files required at runtime) that you can drop onto a z/OS system and run directly from either TSO or USS.
- **`lib/libsdsf.rexx`** — the same underlying SDSF wrapper functions provided as a standalone library, for other REXX programs to build on or modify as necessary. This is a documented, independently-reusable copy of the core functions embedded in `sdsfcli.rexx`, *not* a runtime dependency of it.
- **`lib/libzostd.rexx`** — a vendored copy of [libzostd](https://github.com/openjx/libzostd), a required foundation library that is a statically-included dependency.
- **`install.sh`** — POSIX `sh` installer for USS. Sets up `sdsfcli` and `sdsfcli-json` (see [CSV to JSON](#csv-to-json)) as runnable commands straight from this repository — no files copied elsewhere on the mainframe.
- **`bin/`** — created by `install.sh`; contains *only* symlinks (`sdsfcli`, `sdsfcli-json`) so it's the public, PATH-facing interface.
- **`scripts/`** — the real implementation behind `sdsfcli-json` (`sdsfcli-json.sh` and its `csv2json.jq` filter) plus other helper scripts. `csv2json.jq` deliberately has no `bin/` symlink of its own — it's a `jq` filter file, not a standalone executable.

> [!NOTE]
> As of z/OS v3.1, the `jq` command was added to OMVS / USS so the capability to parse and filter JSON is now possible. The `sdsfcli-json` wrapper program and the underlying `csv2json.jq` script both require this to be installed and on `PATH` to use these capabilities (independent of `sdsfcli`).

---

## Requirements

**To run `sdsfcli.rexx`:** The only required piece is to have a REXX interpreter installed on the mainframe/MVS system, no other external files or software are needed. It is fully self-contained and all necessary code and libraries are statically-included.

**To add `libsdsf.rexx` into an existing REXX program:** Copy and paste the contents of [libzostd](lib/libzostd.rexx) (first) and [libsdsf](lib/libsdsf.rexx) at the bottom of your existing code (exactly as-is). For example:

```rexx
/* Begin Libraries */
/* ... contents of lib/libzostd.rexx ... */
/* ... contents of lib/libsdsf.rexx  ... */
/* End Libraries */
```

> [!TIP]
> `sdsfcli.rexx` itself is a real, working example of how to implement the library in your own code — see its own "Begin Libraries" / "End Libraries" markers for what the embedded result looks like in practice.

---

## Development Information

This tool was built using a simple, statically-linked REXX foundation library named [libzostd](https://github.com/openjx/libzostd) which provides interoperable functions that are able to execute in different environments, such as TSO/E, ISPF, and OMVS (UNIX). The multi-operational design structure comes from a usability requirement specifically for being able to integrate this program or library into modern automation tools and pipelines such as Ansible for Z or bash shell scripts, but also execute naturally from the ISPF environment via TSO/E (as a SYSEXEC). See the tip below for more information about this library.

Additionally, because this utility is built in moderately-to-highly compatible MVS REXX, it can run in potentially restrictive environments easily.

> [!TIP]
> If you would like to build your own REXX tools and libraries using these interoperability features and structure, you should instead seek the library that comes attached to this project [libsdsf.rexx](lib/libsdsf.rexx) and the adjacent REXX library project: [libzostd](https://github.com/openjx/libzostd) - a simple, beginner-friendly REXX library for developing multi-environment, portable, and modern z/OS programs. Find more information about this supporting library in the [See Also](#see-also) section below.

### Static Inclusion

REXX for MVS (as far as I'm aware) has no import or include mechanism. Libraries in this ecosystem are distributed as source and **statically included** — the library source is copied directly into the consuming REXX file. This means:

- `sdsfcli.rexx` is the "built" artifact: a single file containing the main program and all its dependencies pasted in below the main entry point.
- [libsdsf](lib/libsdsf.rexx) and [libzostd](lib/libzostd.rexx) are the **source components** — the authoritative copies to read, modify, and copy from. They stay clean and readable; `sdsfcli.rexx` is what you actually deploy.

When you need to update to a newer version of [libzostd](https://github.com/openjx/libzostd), replace `lib/libzostd.rexx` with the new version, then re-paste it into `sdsfcli.rexx` in place of the old copy. Essentially, overlay (via copy and paste) the new version of each library in your code, as needed.

---

## Use Cases

Below are some example use cases specifically for the command-line utility. Although there are many different purposes that this tool could serve, these are some of the most common for both daily use and one-off tasks:

- **Query the contents of an SDSF panel** (DA, ST, SYM, SYS, RAC, APF, LNK, and many others) either from TSO, ISPF, in a UNIX shell (OMVS), or over an SSH connection (where the SDSF panel interface itself might not be accessible).
- **Retrieve the condition code (CC) of a specified job** — useful for scripted pass/fail checks after submitting batch jobs.
- **Filter panel data down by SDSF column name or value fields** (e.g., `KEYWORD=JNAME` to pull only job names from the ST panel) rather than retrieving everything. Especially useful in TSO/E environment where utilities such as `grep` and `awk` are not available for advanced filtering or parsing.
- **Display SDSF panel data in CSV format**, either for programmatic parsing, converting into other data exchange formats (e.g. JSON, YAML, XML, etc), or just building interesting spreadsheets based on panel data. Additionally, a `jq` script is included to then convert the CSV output to JSON for consumption by downstream automation, dashboards, or other APIs.
- **Perform any of the above against another user's jobs or data** by supplying `-u`/`--userid` (subject to your own RACF/security-product authority) — useful for automation that needs to inspect jobs it doesn't own, or all jobs on the system.

---

## Installation

- [Step 1](#step-1)
- [Step 2](#step-2)
- [Step 3](#step-3)

### Step 1
To download, either clone this repository directly using:
```sh
git clone https://github.com/openjx/sdsfcli
```

or download the `.tar.gz` source code and FTP it to your target system(s).

> [!TIP]
> **Preface:** Although the install script is recommended for easy use, you don't need `install.sh` at all — `sdsfcli.rexx` is a single, fully self-contained file with no companion files required at runtime. It can be copied into another `bin/` directory such as `/usr/local/bin` to add it to the environment PATH for execution. See below for more information.

### Step 2
The `install.sh` script is recommended, specifically for USS use.

```sh
./install.sh
```

> [!NOTE]
> This sets up `bin/sdsfcli` and `bin/sdsfcli-json` as symlinks straight into this repository — nothing is copied anywhere else, and no new directories are created outside the repo itself. If `bin/` isn't already on your `$PATH`, it offers to add one line to `$HOME/.profile` for you (asks first, y/N). Pass `--no-profile` to skip that prompt and just print the line to add yourself instead.
>
> This is plain POSIX `sh` (no bashisms — it runs under z/OS USS's default shell, not just bash). Run `./install.sh --help` for details.

### Step 3
At this point, the `sdsfcli` utility should be able to execute directly from the command line (for example, try: `sdsfcli -p=SYS`).

> [!NOTE]
> If the install.sh script fails or you wish to install the executable program elsewhere on the system (such as in `/usr/local/bin`), the `sdsfcli.rexx` is available directly in the repository for manual copy, it can be directly executed with `./sdsfcli.rexx [OPTIONS]...` or copied and renamed elsewhere.

#### Copy the REXX executable to a SYSEXEC PDS member
```sh
cp ./sdsfcli.rexx "//'YOUR.SYSEXEC.LIB(SDSFCLI)'"
```

#### Setup the command as a USS script
```sh
cp sdsfcli.rexx /path/to/somewhere/on/your/PATH/sdsfcli
chmod +x /path/to/somewhere/on/your/PATH/sdsfcli
```

#### Setting up the library
`lib/libsdsf.rexx` — for use in your own programs

- Paste [libzostd](lib/libzostd.rexx) followed by [libsdsf](lib/libsdsf.rexx) into your own program, below your main entry point, in that order — see [Requirements](#requirements) above for the exact inclusion pattern.

- If you are adding [libsdsf](lib/libsdsf.rexx) to an existing program that _already uses_ [libzostd](lib/libzostd.rexx), only paste the contents of `lib/libsdsf.rexx` after the existing `libzostd.rexx` block.

---

## Usage

- [From TSO and ISPF](#from-tso-and-ispf)
- [From UNIX](#from-unix)
- [CSV to JSON](#csv-to-json)

### From TSO and ISPF

> [!NOTE]
> To execute the utility as a TSO command, you must first ensure that you have a **SYSEXEC** dataset configured and that the REXX utility is copied into that SYSEXEC dataset. See the previous section [Copy the REXX executable to a SYSEXEC PDS member](#copy-the-rexx-executable-to-a-sysexec-pds-member) for doing the latter.

#### Show the help menu
```rexx
TSO SDSFCLI HELP
```

#### Show a panel
```rexx
TSO SDSFCLI PANEL=ST
```

#### Show panel output in tabular format
```rexx
TSO SDSFCLI P=LINE VIEW=TALL
```

#### Show panel output in CSV format
```rexx
TSO SDSFCLI P=SYM CSV
```

#### Filter panel for a specified keyword or pattern
```rexx
TSO SDSFCLI P=SYS KEYWORD=LOADPARM
```

#### Read the output log for a job
```rexx
TSO SDSFCLI READ JOBNAME='TESTJOB'
```

```rexx
TSO SDSFCLI READ JOBNAME='JOB01234'
```

#### Query jobs for a specified owner
```rexx
TSO SDSFCLI PANEL=ST USERID=IBMUSER2
```

#### Query jobs for no specified owner
```rexx
TSO SDSFCLI PANEL=ST USERID='*'
```

### From UNIX

#### Show the help menu
```sh
sdsfcli --help
```

#### Show a panel
```sh
sdsfcli --panel=SYM
```

#### Show panel output in tabular format
```sh
sdsfcli -p=LINE --view=tall
```

#### Show panel output in CSV format
```sh
sdsfcli -p=SYM -c
```

#### Filter panel for a specified keyword or pattern
```sh
sdsfcli -p=SYS -k="LOADPARM"
```

#### Query jobs for a specified owner
```sh
sdsfcli -p=ST -u=IBMUSER2
```

#### Query jobs for no specified owner
```sh
sdsfcli -p=ST -u='*'
```

### CSV to JSON

The `--csv` option provides output that can be piped into `jq` to produce JSON suitable for Ansible `register` variables, REST APIs, or dashboards. This requires that your system is setup and configured with [IBM Open Enterprise Foundation for z/OS (FOZ)](https://www.ibm.com/products/open-enterprise-foundation-zos) and that `jq` is in your environment's `$PATH` before anything.

> [!TIP]
> `sdsfcli-json.sh` wraps this capability into a single script — it runs `sdsfcli` in CSV mode and pipes the result through `csv2json.jq` (a standard `jq` script), to avoid having to manually pipe commands. `install.sh` puts this on your PATH as `sdsfcli-json`.

#### Show panel output in JSON format
```sh
sdsfcli-json ST
```

#### Show panel output in JSON format by running the wrapper script directly
```sh
scripts/sdsfcli-json.sh ST
```

Alternatively, if the script either:
1. has issues;

  - **Or**

2. you can't or don't want to execute it;

You can always run the following command chain to emulate the same operation  and produce the same results that the script would otherwise perform, manually:

#### Show panel output in JSON format by executing the jq script directly
```sh
sdsfcli -p=<PANEL> --csv | jq -R -M -s -f scripts/csv2json.jq
```

---

## Examples

- [Basics](#basics)
- [One-liners](#one-liners)
- [Ansible integration](#ansible-integration)

Included below is a collection of various practical examples for basic command usage — see the [Usage](#usage) section above specifically for the command syntax reference.

### Basics

![Live Demo 02](examples/demo_02.gif)

#### Show jobs for the current user with verbose output
```sh
sdsfcli -p=ST --verbose
```
```rexx
TSO SDSFCLI PANEL=ST VERBOSE
```

#### Show authorized program facility information in CSV format
```sh
sdsfcli -p=APF --csv
```
```rexx
TSO SDSFCLI P=APF CSV
```

#### Get the condition code for the specified job
```sh
sdsfcli --maxrc --jobname=TESTJOB
```
```rexx
TSO SDSFCLI MAXRC JOBNAME=TESTJOB
```

#### Show system information matching keyword PARMLIB in CSV format
```sh
sdsfcli -p=SYS -k=PARMLIB --csv
```
```rexx
TSO SDSFCLI P=SYS K=PARMLIB C
```

#### List job names for the current user
```sh
sdsfcli -p=ST -k=JNAME
```
```rexx
TSO SDSFCLI PANEL=ST KEYWORD=JNAME
```

#### Read and display all JES log output for a job
```rexx
TSO SDSFCLI READ JOBNAME=TESTJOB
```

#### Show jobs for the current user in JSON format
```sh
sdsfcli-json ST
```

### One-liners

![Live Demo 03](examples/demo_03.gif)

Below are several common, useful, and advanced one-liners that can be easily copied/pasted to the terminal or used for reference when scripting.

> [!NOTE]
> Although several of the one-liners below do include examples for both TSO/E and z/OS UNIX (USS), most of them are generally more useful and practical when used in the UNIX environment with command redirection and piping.

#### Show all names of jobs in enqueue contention sorted in reverse
```sh
sdsfcli -p=ENQC -k=JOBNAME | sort -r
```

#### Show system catalog and IODEF information
```sh
sdsfcli -p=SYS -i=tall | grep -Ei '.*CAT|IOD.*'
```

#### Get the return code of the specified job regardless of owner
```sh
sdsfcli -p=ST --maxrc -u='*' -j=JOB01234
```
```rexx
TSO SDSFCLI P=ST MAXRC U='*' J=JOB01234
```

#### Show active JES installation information
```sh
sdsfcli -p=SYS --view=tall -c | grep 'JES'
```

#### Show all defined node numbers or node names
```sh
sdsfcli -p=NODE --view=tall -k=NUMBER
```
```rexx
TSO SDSFCLI P=NODE VIEW=tall K=NODENAME
```

#### Write all z/OSMF started task information to a spreadsheet
```sh
sdsfcli -p=DA -u='*' -c | grep "IZU" | tee spreadsheet.csv
```

#### Show WLM policies set by user IBMUSER
```sh
$ sdsfcli -p=WLM -c | grep -i IBMUSER | awk -F',' '{ print $1, $2 }'
```

#### Show active initiators only
```sh
sdsfcli -p=INIT -c | grep -Ei '[^IN]ACTIVE' | awk -F',' '{ print $1, $2 }'"
```

### Ansible integration

Because `sdsfcli.rexx` can be executed from within USS (z/OS UNIX), it can be called from Ansible using the `shell` or `command` module against a z/OS target.

> [!NOTE]
> In future updates to this project, there will be a companion Ansible role or module to perform these operations more naturally in automation pipelines.

Below is a basic sample of ansible playbook configurations and tasks to execute the utility:

> [!TIP]
> Use the `--csv` flag and pipe through `sdsfcli-json`/`scripts/sdsfcli-json.sh` (or ZOAU/Python) to parse the output in your playbook's `register` variables. The `--keyword` flag lets you filter to just the fields your playbook needs rather than processing the whole panel.


```yaml
  # --- CONFIGURATION ---
  vars:
    panel_name: "{{ sdsf_panel }}"
    view_mode: "{{ sdsf_view_mode }}"
    filter: "{{ sdsf_keyword }}"

  # --- PLAYBOOK LOGIC ---
  tasks:
  - name: Verify that parameters were provided by the survey
    ansible.builtin.assert:
      that:
        - panel_name is defined and panel_name | length > 0
      fail_msg: "Required parameters were not provided."

  - name: Display output from SDSF command
    ansible.builtin.command:
      cmd: sdsfcli "-p={{ panel_name }} -c --view={{ view_mode }}"
    register: panel_output_csv
```

---

## Debugging Infrastructure

A significant portion of this codebase is dedicated to a clear, consistent debugging infrastructure — the `log_debug`/`log_verbose`/`log_warning`/`log_error` family from [libzostd](https://github.com/openjx/libzostd), called throughout `sdsfcli.rexx` and `lib/libsdsf.rexx`.

This exists for two reasons: it's what actually powers the `--debug` and `--verbose` flags (rather than each function inventing its own ad-hoc tracing or integrating complex REXX tracing), and it keeps a single, predictable place to add tracing when diagnosing a problem in a large, single-file, statically-linked program where a stack trace isn't available.

- `--verbose` — prints normal operational messages and additional output (what the tool is doing, one line per meaningful step).
- `--debug` — implies `--verbose` and adds detailed internal state (parsed argument values, intermediate variables, SDSF return codes) useful for troubleshooting.

> [!IMPORTANT]
> See the [Contributing](#contributing) guidelines below for what's expected when adding new functions that need to participate in this same logging scheme.

---

## Scope

It is worth mentioning that SDSFCLI and the library are **not** "full-fledged" SDSF API interfaces, and they aren't trying to be one. In its current state, it's strictly a programmatic, scriptable way to query data *out of* SDSF (read-only) — query a panel, filter it, get it back as text, CSV, or JSON, and aggregate the data.

It doesn't do everything the ISPF SDSF panels or the full SDSF REXX API can do (such as issuing and executing commands to the system), and a few gaps are worth calling out directly:

1. It does **not** read or display the SDSF `LOG` panel (see [Known limitations](#known-limitations)).
  - **Why?:** This is because IBM already provides this functionality natively with the [ZOAU](https://www.ibm.com/products/z-open-automation-utilities) product/package via the `pcon` command and various Python modules that can be used programmatically to achieve the same result in a more stable way.

2. It does **not** issue operator or console commands.
  - **Why?:** This is because IBM already provides this functionality natively with the [ZOAU](https://www.ibm.com/products/z-open-automation-utilities) product/package via the `opercmd` command and various Python modules that can be used programmatically to achieve the same result in a more stable way.

3. It does **not** let you reorganize, filter-define, or otherwise customize SDSF panels the way you can interactively in ISPF.
  - **Why?:** It is meant to be a programmatic retrieval tool used to queries panel data as-is. It *does* allow you to filter data based on the SDSF panel's column names and various fields to limit the output that is returned for targeted data retrieval (see [Usage](#usage) for examples of this).

> [!TIP]
> If what you actually need is to *act* on the system — issue an operator command, submit/manage jobs, automate broader z/OS operational tasks — tools like **Zowe**, **ZOAU**, or the **z/OSMF REST API** directly are the better fit. `sdsfcli` is it's own standalone utility and works complementary to those, but it is not a replacement. In the traditional UNIX philosophy, it's meant to one specific job well, which is retrieving SDSF panel data into a shape you can actually use via standard output streams.

---

## Known limitations

- This library has not been tested against every possible SDSF panel configuration or authorization model due to limitations with mainframe access. Behavior against non-standard panel setups may need adjustment or may not work as expected. Please report all bugs and unexpected results to the [issues](https://github.com/openjx/sdsfcli/issues) tab.
- SDSF panel structure information that is required to perform API calls (field names/column names) is statically-embedded within [libsdsf](./lib/libsdsf.rexx) and is based on z/OS version 3.1 - updates to SDSF (e.g. new panels added, new fields added to existing panels) may not be present in this version of the code if your z/OS system is higher than version 3.1. In future releases, this structure may change or be improved.

---

## License

Apache License 2.0 — see the license header in each file, or [LICENSE](./LICENSE).

> [!IMPORTANT]
> Not an officially supported IBM product; code and materials are provided as-is. z/OS and all related components are proprietary products owned and provided by IBM. See the disclaimer at the top of this document and review the [LICENSE](#LICENSE) for more information.

---

## Source and Reference Material

> [!NOTE]
> The following sources listed below are links directly to IBM's own firsthand documentation. Relevant information and query results may differ depending on which version of z/OS you are running and which version of the documentation you are viewing.

- [SDSF - IBM z/OS Documentation](https://www.ibm.com/docs/en/zos/3.1.0?topic=sdsf)
- [Using SDSF with the REXX programming language - IBM z/OS Documentation](https://www.ibm.com/docs/en/zos/3.1.0?topic=guide-using-sdsf-rexx-programming-language)
- [Using SDSF with the Python programming language - IBM z/OS Documentation](https://www.ibm.com/docs/en/zos/3.1.0?topic=guide-using-sdsf-python-programming-language)
- [Using SDSF in batch](https://www.ibm.com/docs/en/zos/3.1.0?topic=guide-using-sdsf-in-batch)
- [SDSF command reference - IBM z/OS Documentation](https://www.ibm.com/docs/en/zos/3.1.0?topic=guide-sdsf-command-reference)

## See Also

[libzostd](https://github.com/openjx/libzostd)
