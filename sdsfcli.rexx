/* REXX */
/*****************************************************************************/
/*                                                                           */
/* Copyright 2025, jamfoss.com                                               */
/*                                                                           */
/*  Licensed under the Apache License, Version 2.0 (the "License");          */
/*  you may not use this file except in compliance with the License.         */
/*  You may obtain a copy of the License at                                  */
/*                                                                           */
/*     http://www.apache.org/licenses/LICENSE-2.0                            */
/*                                                                           */
/*  Unless required by applicable law or agreed to in writing,               */
/*  software distributed under the License is distributed on an              */
/*  "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND,             */
/*  either express or implied. See the License for the specific              */
/*  language governing permissions and limitations under the                 */
/*  License.                                                                 */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Disclaimer of Warranties:                                                 */
/*                                                                           */
/*   The following enclosed code is NOT officially provided by               */
/*   IBM Corporation nor any subsidiary, and provides no warranty.           */
/*   This sample code is not part of any standard IBM product and            */
/*   is provided to you solely for the purpose of assisting you in           */
/*   the development of your applications on IBM platforms.                  */
/*   The code is provided "AS IS", without warranty of any kind.             */
/*   IBM shall not be liable for any damages arising out of your             */
/*   use of the sample code, even if they have been advised of               */
/*   the possibility of such damages.                                        */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Program: SDSF Rexx Wrapper Library and Command Utility   Date: 2025-12-10 */
/* Version: 1.0.0                                                            */
/* File: sdsfcli.rexx                                                        */
/* Author: JX, dev@jamfoss.com                                               */
/*                                                                           */
/* Purpose: Rexx wrapper library and interface utility for z/OS SDSF.        */
/*                                                                           */
/* Features: (Stable)                                                        */
/*   v1.0.0                                                                  */
/*     - Comprehensive output debugging                                      */
/*     - Enable Cross-compatibility with TSO, ISPF, UNIX/OMVS (USS), MVS     */
/*     - Simple interface, easily interact with SDSF and integrate library   */
/*     - Integrated cored libraries and utility functions                    */
/*                                                                           */
/* Usage Examples:                                                           */
/*   USS:  ./sdsfcli.rexx --help                                             */
/*         ./sdsfcli.rexx --verbose --panel=ST --csv                         */
/*         ./sdsfcli.rexx --debug --list                                     */
/*                                                                           */
/*   TSO:  EXEC 'YOUR.REXX.LIB(SDSFCLI)' 'HELP'                              */
/*         EXEC 'YOUR.REXX.LIB(SDSFCLI)' 'VERBOSE PANEL=LOG'                 */
/*         EXEC 'YOUR.REXX.LIB(SDSFCLI)' 'DEBUG LIST'                        */
/*                                                                           */
/* Customization:                                                            */
/*         n/a                                                               */
/*                                                                           */
/* Debug Features:                                                           */
/*   --debug flag shows comprehensive argument parsing state,                */
/*   internal parser information, and processing step details                */
/*                                                                           */
/* Return Codes:                                                             */
/*   0  - Success                                                            */
/*   4  - Warning (help displayed or user interrupt)                         */
/*   8  - User error (invalid arguments or validation failure)               */
/*   12 - System error (fatal program error)                                 */
/*   16 - Syntax error (REXX syntax issues)                                  */
/*                                                                           */
/* Dependencies: libzostd (built-in): zoscore, zosargp, global_vars          */
/* Compatibility: z/OS TSO/ISPF, USS/OMVS                                    */
/*                                                                           */
/* See the attached `README.md` file for this project for more information.  */
/*---------------------------------------------------------------------------*/

/*---------------------------------------------------------------------------*/
/* GLOBAL CONFIGURATIONS                                                     */
/*---------------------------------------------------------------------------*/

/* All constants, return codes, and configuration in one global stem */
GLOBAL.RC_SUCCESS = 0
GLOBAL.RC_ERROR = 8
GLOBAL.RC_NOTFOUND = 16
GLOBAL.RC_INVALIDINPUT = 12
GLOBAL.RC_TIMEOUT = 4

/* Security limits */
GLOBAL.LIMITS_MAX_DATASET_NAME_LEN = 44
GLOBAL.LIMITS_MAX_USERID_LEN = 8
GLOBAL.LIMITS_MAX_DEBUG_FLAG_LEN = 10
GLOBAL.LIMITS_MAX_PARSE_SOURCE_LEN = 1024
GLOBAL.LIMITS_MAX_COMMAND_OUTPUT_LINES = 1000
GLOBAL.LIMITS_MAX_STRING_LEN = 255
GLOBAL.LIMITS_MAX_LOOP_ITERATIONS = 10000

/* Timing constants */
GLOBAL.LIMITS_MAX_SLEEP_SECS = 3600
GLOBAL.LIMITS_MIN_SLEEP_SECS = 1
GLOBAL.LIMITS_DEFAULT_SLEEP_SECS = 5
GLOBAL.LIMITS_DEFAULT_WAIT_TIME = 60
GLOBAL.LIMITS_SLEEP_INTERVAL = 10
GLOBAL.LIMITS_MAX_WAIT_TIME = 86400
GLOBAL.LIMITS_MIN_WAIT_TIME = 1

/* Character validation sets */
GLOBAL.CHARS_SAFE_DATASET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.@#$()'

/* Safe user ID includes '*' specifically for SDSF */
GLOBAL.CHARS_SAFE_USERID = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$*'
GLOBAL.CHARS_SAFE_DEBUG = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
GLOBAL.CHARS_UPPERCASE = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
GLOBAL.CHARS_LOWERCASE = 'abcdefghijklmnopqrstuvwxyz'

/* Aliases for backwards compatibility */
SAFE_DATASET_CHARS = GLOBAL.CHARS_SAFE_DATASET
SAFE_USERID_CHARS = GLOBAL.CHARS_SAFE_USERID
SAFE_DEBUG_CHARS = GLOBAL.CHARS_SAFE_DEBUG

/* ArgParse library specific for options and parameters */
SAFE_OPT_CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
SAFE_OPT_CHARS = SAFE_OPT_CHARS || 'abcdefghijklmnopqrstuvwxyz'
SAFE_OPT_CHARS = SAFE_OPT_CHARS || '0123456789-_'

/* Program mode constants */
DEBUG = 0 + 0
VERBOSE = 0 + 0

/* Metadata constants */
PROGRAM_VERSION = 1.0
PROGRAM_NAME = 'SDSFCLI'
PROGRAM_DESC = 'A command-line utility to interface with the z/OS System Display and Search Facility (SDSF)'
PROGRAM_LOGO.0 = 8
PROGRAM_LOGO.1 = ' .d8888b.  8888888b.   .d8888b.  8888888888       888    888'
PROGRAM_LOGO.2 = 'd88P  Y88b 888  "Y88b d88P  Y88b 888              888    888'
PROGRAM_LOGO.3 = 'Y88b.      888    888 Y88b.      888              888       '
PROGRAM_LOGO.4 = ' "Y888b.   888    888  "Y888b.   8888888  .d8888b 888    888'
PROGRAM_LOGO.5 = '    "Y88b. 888    888     "Y88b. 888     d88P"    888    888'
PROGRAM_LOGO.6 = '      "888 888    888       "888 888     888      888    888'
PROGRAM_LOGO.7 = 'Y88b  d88P 888  .d88P Y88b  d88P 888     Y88b.    Y88b.  888'
PROGRAM_LOGO.8 = ' "Y8888P"  8888888P"   "Y8888P"  888      "Y8888P  "Y888 888'


main:
  signal on error name error_handler
  signal on halt name halt_handler
  signal on syntax name syntax_handler

  /* Initialize */
  call argparse_init

  /* Add options with error checking */
  if argparse_addoption('k', 'keyword', 'STRING', '', ,
                        'Filter results using a keyword or pattern', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('i', 'view', 'STRING', 'wide', ,
                        'Display mode: wide (condensed) or tall (expanded)', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('o', 'output', 'STRING', '', ,
                        'Write JES job output to dataset; Use with -r', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('j', 'jobname', 'STRING', '', ,
                        'Specify a JES job name or job id', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('u', 'userid', 'STRING', '', ,
                        'Perform operations using an alternate user ID', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('m', 'maxrc', 'FLAG', '', ,
                        'Retrieve the return code of job(s); Use with -j', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('c', 'csv', 'FLAG', '', ,
                        'Display data in CSV format', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('l', 'list', 'FLAG', '', ,
                        'List all available SDSF panels', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('p', 'panel', 'STRING', '', ,
                        'Display specified SDSF panel data', ,
                        'Y') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('r', 'read', 'FLAG', '', ,
                        'Read job output data from JES output queue', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('v', 'verbose', 'FLAG', '', ,
                        'Enable verbose mode', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('z', 'version', 'FLAG', '', ,
                        'Display version info', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  if argparse_addoption('x', 'debug', 'FLAG', '', ,
                        'Enable debug mode', ,
                        'N') \= GLOBAL.RC_SUCCESS then
    exit GLOBAL.RC_INVALIDINPUT

  /* Parse arguments */
  parse arg input_args

  if input_args = '' then
  do
    nop
  end

  error_count = argparse_parse(input_args)

  if error_count > 0 then
  do
    call argparse_geterrors
    exit GLOBAL.RC_ERROR
  end

  /* If debug is specified, enable verbose by default */
  if argparse_getvalue('debug') = 'Y' then
  do
    DEBUG = 1
    VERBOSE = 1
    call log_debug 'Debug mode enabled.', DEBUG
  end

  /* Show argument debugging information */
  if DEBUG = 1 then
  do
    call log_debug 'Parsed values:', DEBUG
    say '  userid      =' argparse_getvalue('userid')
    say '  maxrc       =' argparse_getvalue('maxrc')
    say '  view        =' argparse_getvalue('view')
    say '  keyword     =' argparse_getvalue('keyword')
    say '  jobname     =' argparse_getvalue('jobname')
    say '  csv         =' argparse_getvalue('csv')
    say '  list        =' argparse_getvalue('list')
    say '  read        =' argparse_getvalue('read')
    say '  panel       =' argparse_getvalue('panel')
    say '  verbose     =' argparse_getvalue('verbose')
    say '  version     =' argparse_getvalue('version')
    say '  debug       =' argparse_getvalue('debug')
  end

  check_environment = environment_getaddress(DEBUG)
  check_location = environment_currentlocation(DEBUG)

  /* Determine and set operational modes */
  if argparse_getvalue('verbose') = 'Y' then
  do
    VERBOSE = 1
  end

  /* Begin processing requested data */
  if argparse_getvalue('version') = 'Y' then
  do
    say PROGRAM_VERSION
    call argparse_cleanup
    exit GLOBAL.RC_SUCCESS
  end

  if argparse_getvalue('csv') = 'Y' then
  do
    CSV = 1
    call log_debug 'CSV output mode:' CSV, DEBUG
  end
  else
  do
    CSV = 0
  end

  /* Current logged-in user, kept separate from `uid` (the user ID that
     operations actually run as) so the "does this match your login"
     check below stays meaningful even after `uid` is overridden by
     -u/--userid. */
  current_user_uid = safe_userid()

  /* User provided an alternate user ID to filter jobs by */
  if argparse_getvalue('userid') \= '' & ,
     argparse_getvalue('userid') \= ' ' then
  do
    provided_uid = argparse_getvalue('userid')
    call log_debug 'Parameter: User ID:' provided_uid, DEBUG

    if verify(provided_uid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
    do
      call log_error 'Invalid argument:' provided_uid
      call argparse_showhelp
      call argparse_cleanup
      exit GLOBAL.RC_INVALIDINPUT
    end
    else
    do
      /* This is the actual fix: previously `uid` was unconditionally
         set to safe_userid() above and never reassigned here, so a
         validated -u/--userid value was compared and logged but never
         actually used - every operation silently ran as the current
         user regardless of what was passed in. */
      call log_debug 'Provided user ID validated:' provided_uid, DEBUG
      uid = provided_uid
    end

    if provided_uid = current_user_uid then
    do
      call log_debug 'Provided UID matches current user:',
                     provided_uid, DEBUG
    end
    else
    do
      call log_debug 'Provided UID is different than current UID:',
                     provided_uid '!=' current_user_uid, DEBUG
    end
  end
  else
  do
    uid = current_user_uid
  end

  /* Determine if keyword filtering was specified */
  if argparse_getvalue('keyword') \= '' & ,
     argparse_getvalue('keyword') \= ' ' then
  do
    keyword = argparse_getvalue('keyword')
    call log_debug 'User provided filter keyword:' keyword, DEBUG

    if length(keyword) > GLOBAL.LIMITS_MAX_STRING_LEN then
    do
      call log_error 'Invalid argument:' keyword
      call argparse_cleanup
      exit GLOBAL.RC_INVALIDINPUT
    end
  end
  else
  do
    keyword = 'NULL'
    call log_debug 'Keyword parameter initialized to value "NULL"', DEBUG
  end

  /* Determine if jobname or jobid was specified */
  if argparse_getvalue('jobname') \= '' & ,
     argparse_getvalue('jobname') \= ' ' then
  do
    jobname = argparse_getvalue('jobname')
    call log_debug 'User provided jobname:' jobname, DEBUG

    /* Max userid and max job name length are the same (8 char) */
    if length(jobname) > GLOBAL.LIMITS_MAX_USERID_LEN then
    do
      call log_error 'Invalid argument:' jobname
      call argparse_cleanup
      exit GLOBAL.RC_INVALIDINPUT
    end
  end
  else
  do
    jobname = 'NULL'
    call log_debug 'Jobname parameter initialized to value "NULL"', DEBUG
  end

  /* Check if alternate viewing mode was specified */
  view_type = argparse_getvalue('view')
  view_type = strip(view_type)

  if view_type = '' | ,
     view_type = ' ' | ,
     view_type = 'view_type' | ,
     view_type = 'VIEW_TYPE' | ,
     length(view_type) > GLOBAL.LIMITS_MAX_STRING_LEN then
  do
    view_type = 'wide'
    call log_error 'Invalid argument:' view_type', resorting to default value'
  end

  /* Check for alternate operations - list, read */
  if argparse_getvalue('read') = 'Y' then READ_JOB = 1
  else READ_JOB = 0

  call log_debug 'Parameters: READ='READ_JOB, DEBUG

  /* More checks needed */

  if READ_JOB = 1 then
  do
    /* Determine if job output should be written to a dataset */
    if argparse_getvalue('output') \= '' & ,
       argparse_getvalue('output') \= ' ' then
    do
      output_dataset = argparse_getvalue('output')
      call log_debug 'User provided output dataset:' output_dataset, DEBUG

      /* User specified action without providing the job name or ID */
      if jobname = 'NULL' then
      do
        call log_error 'Missing parameter for operation: job name (READ)'
        say 'help: Use -j, --jobname, or jobname to filter by job name'
        call argparse_showhelp
        call argparse_cleanup
        exit GLOBAL.RC_INVALIDINPUT
      end

      /* Validate output dataset when provided */
      /* In UNIX, only validate dataset syntax, otherwise test dataset */
      if check_environment = 'SH' | check_environment = 'OMVS' then
      do
        if dataset_validateinput(output_dataset, ,
                                 DEBUG) \= GLOBAL.RC_SUCCESS then
        do
          call log_error 'Invalid dataset name:' output_dataset
          call argparse_cleanup
          exit GLOBAL.RC_INVALIDINPUT
        end
      end
      else
      do
        /* When the dataset is a PDS member, don't bother testing, */
        /* because the member test will fail (uncreated members) */
        if dataset_ismember(output_dataset) \= 1 then
        do
          if dataset_testexistence(output_dataset, DEBUG) \= 1 then
          do
            call log_error 'Dataset does not exist or is being held:',
                           output_dataset
            call argparse_cleanup
            exit GLOBAL.RC_ERROR
          end
        end
        else
        do
          call log_debug 'Output dataset has member reference', DEBUG
        end
      end
    end
    else
    do
      output_dataset = 'NULL'
      call log_debug 'Output dataset initialized to value: "NULL"', DEBUG
    end

    call log_debug 'Performing job output READ operation:' keyword, DEBUG
    call SDSF_readjob uid, jobname, output_dataset, VERBOSE, DEBUG

    if RC \= GLOBAL.RC_SUCCESS then
    do
      call argparse_cleanup
      exit GLOBAL.RC_ERROR
    end
    else
    do
      call argparse_cleanup
      exit GLOBAL.RC_SUCCESS
    end
  end

  /* Check whether list or read operation was specified first */
  if argparse_getvalue('list') = 'Y' then
  do
    if SDSF_listpanels('NULL', VERBOSE, DEBUG) = GLOBAL.RC_SUCCESS then
    do
      call argparse_cleanup
      exit GLOBAL.RC_SUCCESS
    end
    else
    do
      call argparse_cleanup
      exit GLOBAL.RC_ERROR
    end
  end

  /* Parse and return the specified job MAX-RC from SDSF */
  if argparse_getvalue('maxrc') = 'Y' then
  do
    if SDSF_getjobcc(uid, jobname, CSV, VERBOSE, DEBUG) = GLOBAL.RC_SUCCESS then
    do
      call argparse_cleanup
      exit GLOBAL.RC_SUCCESS
    end
    else
    do
      call argparse_cleanup
      exit GLOBAL.RC_ERROR
    end
  end

  /* If neither LIST nor READ operations, display panel output */
  if argparse_getvalue('panel') \= '' & ,
     argparse_getvalue('panel') \= ' ' then
  do
    panel = argparse_getvalue('panel')
    call log_debug 'Panel set:' panel, DEBUG

    /* Input validation for verifying panel names */
    if SDSF_listpanels(panel, VERBOSE, DEBUG) \= GLOBAL.RC_SUCCESS then
    do
      call log_error 'Invalid panel specified:' panel
      call argparse_showhelp panel
      call argparse_cleanup
      exit GLOBAL.RC_INVALIDINPUT
    end

    call log_debug 'Validation complete, loading panel:' panel, DEBUG
    call SDSF_interface panel, 'full', uid, keyword, view_type, ,
                        CSV, VERBOSE, DEBUG

    if RC \= GLOBAL.RC_SUCCESS then
    do
      call argparse_cleanup
      exit GLOBAL.RC_ERROR
    end
    else
    do
      call argparse_cleanup
      exit GLOBAL.RC_SUCCESS
    end
  end

  /* Nothing was done, error exit */
  call log_error 'No operation or panel specified'
  call argparse_showhelp panel
  call argparse_cleanup
  exit GLOBAL.RC_ERROR

error_handler:
  say 'FATAL ERROR at line' sigl
  exit 12

halt_handler:
  say 'Halted'
  exit 4

syntax_handler:
  say 'SYNTAX ERROR at line' sigl
  exit 12

/* Begin Libraries (statically-linked) */

/*****************************************************************************/
/*                                                                           */
/* Copyright 2025, jamfoss.com                                               */
/*                                                                           */
/*  Licensed under the Apache License, Version 2.0 (the "License");          */
/*  you may not use this file except in compliance with the License.         */
/*  You may obtain a copy of the License at                                  */
/*                                                                           */
/*     http://www.apache.org/licenses/LICENSE-2.0                            */
/*                                                                           */
/*  Unless required by applicable law or agreed to in writing,               */
/*  software distributed under the License is distributed on an              */
/*  "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND,             */
/*  either express or implied. See the License for the specific              */
/*  language governing permissions and limitations under the                 */
/*  License.                                                                 */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Disclaimer of Warranties:                                                 */
/*                                                                           */
/*   The following enclosed code is NOT officially provided by               */
/*   IBM Corporation nor any subsidiary, and provides no warranty.           */
/*   This sample code is not part of any standard IBM product and            */
/*   is provided to you solely for the purpose of assisting you in           */
/*   the development of your applications on IBM platforms.                  */
/*   The code is provided "AS IS", without warranty of any kind.             */
/*   IBM shall not be liable for any damages arising out of your             */
/*   use of the sample code, even if they have been advised of               */
/*   the possibility of such damages.                                        */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Disclaimer of Warranties:                                                 */
/*                                                                           */
/*   The following enclosed code is NOT officially provided by               */
/*   IBM Corporation nor any subsidiary, and provides no warranty.           */
/*   This sample code is not part of any standard IBM product and            */
/*   is provided to you solely for the purpose of assisting you in           */
/*   the development of your applications on IBM platforms.                  */
/*   The code is provided "AS IS", without warranty of any kind.             */
/*   IBM shall not be liable for any damages arising out of your             */
/*   use of the sample code, even if they have been advised of               */
/*   the possibility of such damages.                                        */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Program: libzostd                                        Date: 2026-07-12 */
/* Version: 2.0.0                                                            */
/* File: libzostd.rexx                                                       */
/* Author: JX, dev@jamfoss.com                                               */
/*                                                                           */
/* Purpose: z/OS REXX standard library, see README file for more info.       */
/*                                                                           */
/* Components:                                                               */
/*   SECTION 1 - global_vars : return codes, limits, char sets               */
/*   SECTION 2 - zoscore     : environment, datasets, jobs, logging          */
/*   SECTION 3 - zosargp     : argument parsing (depends on zoscore)         */
/*                                                                           */
/* Usage (static inclusion — copy-paste pattern):                            */
/*   Place global var assignments at the TOP of your script.                 */
/*   Place library subroutines AFTER your main: exit statement.              */
/*   See sample/template.rexx for a complete working example.                */
/*                                                                           */
/* PDS member names (8-char limit):                                          */
/*   LIBZOSTD - this combined file                                           */
/*   GLBLVARS - global_vars.rexx                                             */
/*   ZOSCORE  - zoscore.rexx                                                 */
/*   ZOSARGP  - zosargp.rexx                                                 */
/*                                                                           */
/* See the attached `README.md` file for this project for more information.  */
/*****************************************************************************/

/*===========================================================================*/
/* GLOBAL VARIABLE DEFINITIONS (global_vars.rexx)                            */

/* Standard return codes */
GLOBAL.RC_SUCCESS = 0
GLOBAL.RC_ERROR = 8
GLOBAL.RC_NOTFOUND = 16
GLOBAL.RC_INVALIDINPUT = 12
GLOBAL.RC_TIMEOUT = 4

/* Security limits */
GLOBAL.LIMITS_MAX_DATASET_NAME_LEN = 44
GLOBAL.LIMITS_MAX_USERID_LEN = 8
GLOBAL.LIMITS_MAX_DEBUG_FLAG_LEN = 10
GLOBAL.LIMITS_MAX_PARSE_SOURCE_LEN = 1024
GLOBAL.LIMITS_MAX_COMMAND_OUTPUT_LINES = 1000
GLOBAL.LIMITS_MAX_STRING_LEN = 255
GLOBAL.LIMITS_MAX_LOOP_ITERATIONS = 10000

/* Timing constants */
GLOBAL.LIMITS_MAX_SLEEP_SECS = 3600
GLOBAL.LIMITS_MIN_SLEEP_SECS = 1
GLOBAL.LIMITS_DEFAULT_SLEEP_SECS = 5
GLOBAL.LIMITS_DEFAULT_WAIT_TIME = 60
GLOBAL.LIMITS_SLEEP_INTERVAL = 10
GLOBAL.LIMITS_MAX_WAIT_TIME = 86400
GLOBAL.LIMITS_MIN_WAIT_TIME = 1

/* Character validation sets */
GLOBAL.CHARS_SAFE_DATASET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.@#$()'
GLOBAL.CHARS_SAFE_USERID = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$'
GLOBAL.CHARS_SAFE_DEBUG = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
GLOBAL.CHARS_UPPERCASE = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
GLOBAL.CHARS_LOWERCASE = 'abcdefghijklmnopqrstuvwxyz'

/* Aliases for backwards compatibility */
SAFE_DATASET_CHARS = GLOBAL.CHARS_SAFE_DATASET
SAFE_USERID_CHARS = GLOBAL.CHARS_SAFE_USERID
SAFE_DEBUG_CHARS = GLOBAL.CHARS_SAFE_DEBUG

/* Valid characters for argument option names (used by zosargp) */
SAFE_OPT_CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
SAFE_OPT_CHARS = SAFE_OPT_CHARS || 'abcdefghijklmnopqrstuvwxyz'
SAFE_OPT_CHARS = SAFE_OPT_CHARS || '0123456789-_'

/* PROGRAM MODE FLAGS */
/* Override these in your consumer script after including global_vars.rexx */
DEBUG = 0 + 0
VERBOSE = 0 + 0

/* END GLOBAL VARIABLE DEFINITIONS                                           */
/*===========================================================================*/


/* DEVELOPER: Add custom internal functions or other code libraries HERE */
/* ... */


/* Begin static library inclusions */

/*===========================================================================*/
/* ZOSTD Library                                                             */

/*===========================================================================*/
/*   ZOSARGP Library (zosargp.rexx)                                          */

/*---------------------------------------------------------------------------*/
/* Function: argparse_init                                                   */
/* Purpose: Initialize with maximum paranoia.                                */
/* Parameters: None                                                          */
/* Returns: 0 always                                                         */
/* Example: call argparse_init                                               */
/*---------------------------------------------------------------------------*/
argparse_init:
  /* COMPATIBILITY SWITCHES - Set to 'N' to disable features */
  ARGPARSE_ENABLE_VALIDATION = 'Y'     /* Input validation layer */
  ARGPARSE_CASE_SENSITIVE = 'N'        /* Case sensitive matching */

  /*
   * Drop every stem so a stale value from a previous call (or a
   * previous program run, in a persistent REXX environment) can never
   * leak through and be mistaken for real option state.
   */
  drop ARGPARSE_COUNT ARGPARSE_ERRORS
  drop ARGPARSE_SHORT. ARGPARSE_LONG. ARGPARSE_TYPE.
  drop ARGPARSE_VALUE. ARGPARSE_PROVIDED. ARGPARSE_HELP.
  drop ARGPARSE_REQUIRED. ARGPARSE_ERROR.
  drop i

  /* Force numeric initialization */
  ARGPARSE_COUNT = 0 + 0      /* Guaranteed numeric */
  ARGPARSE_ERRORS = 0 + 0     /* Guaranteed numeric */
  ARGPARSE_INITIALIZED = 'YES'

  /* Initialize arrays to known state */
  do i = 1 to 20
    ARGPARSE_SHORT.i = ''
    ARGPARSE_LONG.i = ''
    ARGPARSE_TYPE.i = ''
    ARGPARSE_VALUE.i = ''
    ARGPARSE_PROVIDED.i = 'N'
    ARGPARSE_REQUIRED.i = 'N'
    ARGPARSE_HELP.i = ''
    ARGPARSE_ERROR.i = ''
  end

  /* Set tail to prevent expansion */
  ARGPARSE_SHORT.0 = 0
  ARGPARSE_LONG.0 = 0
  ARGPARSE_TYPE.0 = 0
  ARGPARSE_VALUE.0 = 0
  ARGPARSE_PROVIDED.0 = 0
  ARGPARSE_REQUIRED.0 = 0
  ARGPARSE_HELP.0 = 0
  ARGPARSE_ERROR.0 = 0

  /* Add help option */
  call argparse_addoption 'h', 'help', 'FLAG', '', 'Show help', 'N'

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: argparse_addoption                                              */
/* Purpose: Add option with paranoid validation.                             */
/* Parameters: short, long, type, default, help, required                    */
/* Returns: Standard SUCCESS or ERROR return codes                           */
/* Example:                                                                  */
/*   rc = argparse_addoption('f', 'file', 'STRING','', 'Input file', 'Y')    */
/*---------------------------------------------------------------------------*/
argparse_addoption:
  parse arg short, long, type, default, help, required

  /* Paranoid state check */
  if ARGPARSE_INITIALIZED \= 'YES' then
  do
    call log_error 'ArgParse not initialized'
    return GLOBAL.RC_ERROR
  end

  /* Force numeric conversion for safety */
  current_count = ARGPARSE_COUNT + 0

  /* Validate inputs with extreme paranoia */
  if short = '' & long = '' then
  do
    call log_error 'Must specify short or long name'
    return GLOBAL.RC_INVALIDINPUT
  end

  if short \= '' then
  do
    if length(short) \= 1 then
    do
      call log_error 'Short name must be 1 character, got:' length(short)
      return GLOBAL.RC_ERROR
    end

    /* Check if it's actually a printable character */
    if \datatype(short, 'A') then
    do
      say 'Short name must be alphanumeric'
      return GLOBAL.RC_ERROR
    end
  end

  if long \= '' then
  do
    if length(long) < 1 | length(long) > 20 then
    do
      call log_error 'Long name must be 1-20 characters'
      return GLOBAL.RC_INVALIDINPUT
    end

    /* Validate long name characters */
    if verify(long, SAFE_OPT_CHARS) > 0 then
    do
      call log_error 'Invalid characters in long name'
      return GLOBAL.RC_INVALIDINPUT
    end
  end

  /* Validate type with explicit list */
  select
    when type = 'FLAG' then nop
    when type = 'STRING' then nop
    when type = 'INTEGER' then nop
    otherwise do
      call log_error 'Type must be FLAG, STRING, or INTEGER'
      return GLOBAL.RC_INVALIDINPUT
    end
  end

  /* Validate required flag */
  if required \= 'Y' & required \= 'N' then
  do
    call log_error 'Required must be Y or N'
    return GLOBAL.RC_INVALIDINPUT
  end

  /* Check capacity */
  if current_count >= 19 then
  do
    call log_error 'Maximum 19 options supported'
    return GLOBAL.RC_INVALIDINPUT
  end

  /* Check for duplicates with paranoid loop */
  drop i
  do i = 1 to current_count
    if short \= '' & ARGPARSE_SHORT.i = short then
    do
      call log_error 'Duplicate short option:' short
      return GLOBAL.RC_INVALIDINPUT
    end

    if long \= '' & ARGPARSE_LONG.i = long then
    do
      call log_error 'Duplicate long option:' long
      return GLOBAL.RC_INVALIDINPUT
    end
  end

  /* Add option with paranoid assignment */
  ARGPARSE_COUNT = current_count + 1
  new_index = ARGPARSE_COUNT + 0  /* Force numeric */

  ARGPARSE_SHORT.new_index = short
  ARGPARSE_LONG.new_index = long
  ARGPARSE_TYPE.new_index = type
  ARGPARSE_VALUE.new_index = default
  ARGPARSE_PROVIDED.new_index = 'N'
  /* This was the actual bug: `required` was validated above (rejected
     if it wasn't 'Y' or 'N') but never stored anywhere, so
     argparse_checkrequired()'s ARGPARSE_REQUIRED.i lookup always hit
     an uninitialized stem element instead of the caller's real value
     - silently disabling required-option enforcement entirely. */
  ARGPARSE_REQUIRED.new_index = required
  ARGPARSE_HELP.new_index = help

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: argparse_parse                                                  */
/* Purpose: Parse arguments with simple logic.                               */
/* Parameters: args - Argument string                                        */
/* Returns: Number of errors (guaranteed numeric)                            */
/* Example: error_count = argparse_parse('file=test.txt verbose')            */
/*---------------------------------------------------------------------------*/
argparse_parse:
  parse arg args

  /* Reset error count paranoidly */
  ARGPARSE_ERRORS = 0 + 0

  /* Handle empty input */
  if args = '' | args = ' ' then
  do
    call argparse_checkrequired
    return ARGPARSE_ERRORS + 0
  end

  /* Optional input validation */
  if argparse_validateinput(args) \= 0 then return ARGPARSE_ERRORS + 0

  /* Walk the argument string one space-delimited token at a time,
     handing each non-empty token off to argparse_processarg below. */
  remaining = strip(args)

  do while remaining \= ''
    /* Extract next argument */
    space_pos = pos(' ', remaining)
    if space_pos = 0 then
    do
      current_arg = remaining
      remaining = ''
    end
    else
    do
      current_arg = strip(left(remaining, space_pos - 1))
      remaining = strip(substr(remaining, space_pos + 1))
    end

    /* Process non-empty arguments */
    if current_arg \= '' then
    do
      call argparse_processarg current_arg
    end
  end

  /* Check required options */
  call argparse_checkrequired

  return ARGPARSE_ERRORS + 0

/*---------------------------------------------------------------------------*/
/* Function: argparse_processarg                                             */
/* Purpose: Process single argument.                                         */
/* Parameters: arg - Single argument                                         */
/* Returns: None (updates global state)                                      */
/* Example: call argparse_processarg 'file=test.txt'                         */
/*---------------------------------------------------------------------------*/
argparse_processarg:
  parse arg arg

  /* Paranoid input validation */
  if arg = '' then return
  if length(arg) > 100 then
  do
    call argparse_adderror 'Argument too long (>100 chars)'
    return
  end

  /* Remove prefixes paranoidly */
  clean_arg = arg
  if length(clean_arg) >= 2 & substr(clean_arg, 1, 2) = '--' then
  do
    clean_arg = substr(clean_arg, 3)
  end
  else
  do
    if length(clean_arg) >= 1 & substr(clean_arg, 1, 1) = '-' then
    do
      clean_arg = substr(clean_arg, 2)
    end
  end

  /* Handle help with case-insensitive comparison */
  clean_arg_upper = translate(clean_arg)
  if clean_arg_upper = 'HELP' | clean_arg_upper = 'H' then
  do
    call argparse_showhelp
    exit GLOBAL.RC_SUCCESS
  end

  /* Split on = paranoidly */
  eq_pos = pos('=', clean_arg)
  if eq_pos > 0 then
  do
    if eq_pos = 1 then
    do
      call argparse_adderror 'Empty option name before ='
      return
    end
    opt_name = left(clean_arg, eq_pos - 1)
    opt_value = substr(clean_arg, eq_pos + 1)
  end
  else
  do
    opt_name = clean_arg
    opt_value = 'Y'
  end

  /* Validate option name */
  if opt_name = '' then
  do
    call argparse_adderror 'Empty option name'
    return
  end

  /* Case-insensitive option matching */
  found_index = 0
  current_count = ARGPARSE_COUNT + 0
  opt_name_upper = translate(opt_name)

  do i = 1 to current_count
    short_upper = translate(ARGPARSE_SHORT.i)
    long_upper = translate(ARGPARSE_LONG.i)

    if short_upper = opt_name_upper | long_upper = opt_name_upper then
    do
      found_index = i + 0  /* Force numeric */
      leave
    end
  end

  if found_index = 0 then
  do
    call argparse_adderror 'Unknown option:' opt_name
    return
  end

  /* Validate value based on type */
  option_type = ARGPARSE_TYPE.found_index
  select
    when option_type = 'FLAG' then
    do
      /* Flags don't need values, but accept Y/N */
      if opt_value \= 'Y' & opt_value \= 'N' & opt_value \= '' then
      do
        opt_value = 'Y'  /* Default for flags */
      end
    end

    when option_type = 'INTEGER' then
    do
      if opt_value = '' then
      do
        call argparse_adderror 'Option' opt_name 'requires integer value'
        return
      end

      if \datatype(opt_value, 'W') then
      do
        call argparse_adderror 'Invalid integer for' opt_name':' opt_value
        return
      end

      /* Check reasonable range */
      if opt_value < -999999 | opt_value > 999999 then
      do
        call argparse_adderror 'Integer out of range for' opt_name':' opt_value
        return
      end
    end

    when option_type = 'STRING' then
    do
      /* Strings are always valid, but check length */
      if length(opt_value) > 200 then
      do
        call argparse_adderror 'String too long for' opt_name '(>200 chars)'
        return
      end
    end

    otherwise
    do
      call argparse_adderror 'Internal error: unknown type' option_type
      return
    end
  end

  /* Set value paranoidly */
  ARGPARSE_VALUE.found_index = opt_value
  ARGPARSE_PROVIDED.found_index = 'Y'

  return

/*---------------------------------------------------------------------------*/
/* Function: argparse_showhelp                                               */
/* Purpose: Display help with paranoid safety.                               */
/* Parameters: None                                                          */
/* Returns: Standard SUCCESS or ERROR return codes                           */
/* Example: call argparse_showhelp                                           */
/*---------------------------------------------------------------------------*/
argparse_showhelp:
  if PROGRAM_NAME = 'PROGRAM_NAME' | PROGRAM_NAME = '' then
  do
    call log_error 'Program name is not defined - help menu unavailable'
    return GLOBAL.RC_ERROR
  end

  PROGRAM_NAME_LOWERCASE = translate(PROGRAM_NAME, ,
                                     GLOBAL.CHARS_LOWERCASE, ,
                                     GLOBAL.CHARS_UPPERCASE)

  say 'Usage:' PROGRAM_NAME '[options]'
  say ''

  do i = 1 to PROGRAM_LOGO.0
    say PROGRAM_NAME.i
  end
  say ''

  if PROGRAM_DESC = 'PROGRAM_DESC' | PROGRAM_DESC = '' then
  do
    nop
  end
  else
  do
    say 'Description:' PROGRAM_DESC
    say ''
  end

  /* Paranoid help display */
  current_count = ARGPARSE_COUNT + 0
  if current_count = 0 then
  do
    say '  No options defined'
    return GLOBAL.RC_SUCCESS
  end

  drop i
  do i = 1 to current_count
    /* Build option line paranoidly */
    opt_line = '  '

    /* Add short option if exists */
    if ARGPARSE_SHORT.i \= '' then
    do
      opt_line = opt_line || '-' || ARGPARSE_SHORT.i
    end

    /* Add comma if both short and long exist */
    if ARGPARSE_SHORT.i \= '' & ARGPARSE_LONG.i \= '' then
    do
      opt_line = opt_line || ', '
    end

    /* Add long option if exists */
    if ARGPARSE_LONG.i \= '' then
    do
      opt_line = opt_line || '--' || ARGPARSE_LONG.i
    end

    /* Add =VALUE for non-flags */
    if ARGPARSE_TYPE.i \= 'FLAG' then
    do
      opt_line = opt_line || '=VALUE'
    end

    /* Ensure line isn't too long */
    if length(opt_line) > 20 then
    do
      opt_line = left(opt_line, 17) || '...'
    end

    /* Display with help text */
    help_text = ARGPARSE_HELP.i
    if help_text = '' then help_text = '(no description)'

    say left(opt_line, 20) help_text
  end

  /* Edit and change HELP examples as necessary */
  say ''
  say 'Examples:'
  say '  USS:  ./'PROGRAM_NAME_LOWERCASE'.rexx --help'
  say '        ./'PROGRAM_NAME_LOWERCASE'.rexx --verbose',
      '--file=input.txt --count=500'

  say '        ./'PROGRAM_NAME_LOWERCASE'.rexx --debug',
      '--format=JSON --message="test"'

  say ''

  /* TSO, ISPF, MVS examples */
  say "  TSO:  EXEC 'YOUR.REXX.LIB("PROGRAM_NAME")' 'HELP'"
  say "        EXEC 'YOUR.REXX.LIB("PROGRAM_NAME")' 'VERBOSE",
      "FILE=input.txt'"

  say "        EXEC 'YOUR.REXX.LIB("PROGRAM_NAME")' 'DEBUG FORMAT=JSON'"
  say ''
  say 'Syntax Guide: (universal)'
  say '  TSO | ISPF | MVS:'
  say '      'PROGRAM_NAME' O=value'
  say '      'PROGRAM_NAME' OPTION=value'
  say ''
  say '  UNIX | OMVS | BPXUNIX: (POSIX)'
  say '      'PROGRAM_NAME_LOWERCASE' -o=value'
  say '      'PROGRAM_NAME_LOWERCASE' --option=value'
  say ''

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: argparse_getvalue                                               */
/* Purpose: Get option value with paranoid safety.                           */
/* Parameters: name - Option name (short or long)                            */
/* Returns: Value or empty string                                            */
/* Example: filename = argparse_getvalue('file')                             */
/*---------------------------------------------------------------------------*/
argparse_getvalue:
  parse arg name

  /* Paranoid input validation */
  if name = '' then return ''

  /* Search with paranoid bounds */
  current_count = ARGPARSE_COUNT + 0
  if current_count = 0 then return ''

  do i = 1 to current_count
    if ARGPARSE_SHORT.i = name | ARGPARSE_LONG.i = name then
    do
      return ARGPARSE_VALUE.i
    end
  end

  return ''

/*---------------------------------------------------------------------------*/
/* Function: argparse_isprovided                                             */
/* Purpose: Check if option was provided with paranoid safety.               */
/* Parameters: name - Option name                                            */
/* Returns: (BOOL) 1 if provided, 0 if not                                   */
/* Example: if argparse_isprovided('verbose') then...                        */
/*---------------------------------------------------------------------------*/
argparse_isprovided:
  parse arg name

  /* Paranoid input validation */
  if name = '' then return 0

  /* Search with paranoid bounds */
  current_count = ARGPARSE_COUNT + 0
  if current_count = 0 then return 0

  drop i
  do i = 1 to current_count
    if ARGPARSE_SHORT.i = name | ARGPARSE_LONG.i = name then
    do
      if ARGPARSE_PROVIDED.i = 'Y' then return 1
      else return 0
    end
  end

  return 0

/*---------------------------------------------------------------------------*/
/* Function: argparse_geterrors                                              */
/* Purpose: Display errors with paranoid safety.                             */
/* Parameters: None                                                          */
/* Returns: Error count (guaranteed numeric)                                 */
/* Example: error_count = argparse_geterrors()                               */
/*---------------------------------------------------------------------------*/
argparse_geterrors:
  /* Paranoid error count handling */
  current_errors = ARGPARSE_ERRORS + 0

  if current_errors = 0 then return 0

  say 'Argument parsing errors:'

  do i = 1 to current_errors
    if ARGPARSE_ERROR.i \= '' then call log_error ARGPARSE_ERROR.i
  end

  say ''
  say 'Hints:'
  say '  - Use format: option=value'
  say '  - Use --help to see all options'
  say '  - Quote values with spaces: option="value with spaces"'

  return current_errors

/*---------------------------------------------------------------------------*/
/* Function: argparse_cleanup                                                */
/* Purpose: Clean up all data with paranoid thoroughness.                    */
/* Parameters: None                                                          */
/* Returns: 0 always                                                         */
/* Example: call argparse_cleanup                                            */
/*---------------------------------------------------------------------------*/
argparse_cleanup:
  /* Paranoid cleanup */
  drop ARGPARSE_COUNT ARGPARSE_ERRORS ARGPARSE_INITIALIZED
  drop ARGPARSE_SHORT. ARGPARSE_LONG. ARGPARSE_TYPE.
  drop ARGPARSE_VALUE. ARGPARSE_PROVIDED. ARGPARSE_HELP.
  drop ARGPARSE_REQUIRED. ARGPARSE_ERROR.

  return GLOBAL.RC_SUCCESS

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: INTERNAL HELPER FUNCTIONS                                         */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: argparse_checkrequired                                          */
/* Purpose: Check required options with paranoid validation.                 */
/* Parameters: None                                                          */
/* Returns: None (adds errors if needed)                                     */
/* Example: call argparse_checkrequired                                      */
/*---------------------------------------------------------------------------*/
argparse_checkrequired:
  /* Paranoid required checking */
  current_count = ARGPARSE_COUNT + 0
  if current_count = 0 then return

  drop i
  do i = 1 to current_count
    /* Check if this option is required but not provided */
    if ARGPARSE_REQUIRED.i = 'Y' & ARGPARSE_PROVIDED.i \= 'Y' then
    do
      /* Build descriptive name */
      opt_name = ARGPARSE_LONG.i
      if opt_name = '' then opt_name = ARGPARSE_SHORT.i
      if opt_name = '' then opt_name = 'option' i

      call argparse_adderror 'Required option missing:' opt_name
    end
  end

  return

/*---------------------------------------------------------------------------*/
/* Function: argparse_adderror                                               */
/* Purpose: Add error message with paranoid validation.                      */
/* Parameters: msg - Error message                                           */
/* Returns: None                                                             */
/* Example: call argparse_adderror 'Something went wrong'                    */
/*---------------------------------------------------------------------------*/
argparse_adderror:
  parse arg msg

  /* Paranoid error handling */
  if msg = '' then msg = 'Unknown error'

  /* Truncate extremely long messages */
  if length(msg) > 100 then msg = left(msg, 97) || '...'

  /* Ensure we don't exceed error array bounds */
  current_errors = ARGPARSE_ERRORS + 0

  /* Don't add more errors, we're already in trouble */
  if current_errors >= 10 then return

  /* Add error */
  ARGPARSE_ERRORS = current_errors + 1
  ARGPARSE_ERROR.ARGPARSE_ERRORS = msg

  return

/*---------------------------------------------------------------------------*/
/* Function: argparse_validateinput                                          */
/* Purpose: Optional input validation layer (easily removable).              */
/* Parameters: input - Raw input string to validate                          */
/* Returns: Standard SUCCESS or ERROR return codes                           */
/* Example: if argparse_validateinput(args) \= 0 then return 8               */
/*---------------------------------------------------------------------------*/
argparse_validateinput:
  parse arg input

  /* SAFETY SWITCH: Set to 'N' to disable all validation */
  ARGPARSE_ENABLE_VALIDATION = 'Y'
  if ARGPARSE_ENABLE_VALIDATION \= 'Y' then return 0

  /* Basic length validation */
  if length(input) > 500 then
  do
    call argparse_adderror 'Command line too long (>500 chars)'
    return GLOBAL.RC_INVALIDINPUT
  end

  /* Detect potential basic injection patterns */
  if pos('$(', input) > 0 then
  do
    call argparse_adderror 'Potentially unsafe characters detected'
    return GLOBAL.RC_INVALIDINPUT
  end

  /* Check for excessive special characters */
  special_count = 0

  drop i
  do i = 1 to length(input)
    char = substr(input, i, 1)
    if \datatype(char, 'A') & ,
       char \= '=' & ,
       char \= '-' & ,
       char \= ' ' & ,
       char \= '.' then
    do
      special_count = special_count + 1
    end
  end

  if special_count > length(input) / 4 then
  do
    call argparse_adderror 'Too many special characters in input'
    return GLOBAL.RC_INVALIDINPUT
  end

  return GLOBAL.RC_SUCCESS

/*   END OF LIBRARY: ZOSARGP                                                 */
/*===========================================================================*/


/*===========================================================================*/
/*   ZOSCORE Library (zoscore.rexx)                                          */

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: ENVIRONMENT DETECTION                                             */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: environment_getaddress                                          */
/* Purpose: Determine current address space execution environment.           */
/* Parameters: debug_flag - Print debug information to output stream         */
/* Returns: (STRING) Address space symbol (SH, ISPEXEC, TSO, MVS) or 'ERROR' */
/* Example: env = environment_environment_getaddress('DEBUG')                */
/*---------------------------------------------------------------------------*/
environment_getaddress: procedure expose GLOBAL.
  parse arg debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Get environment information with error handling */
  signal on syntax name env_syntax_error
  parse source env_info
  signal off syntax

  /* Validate parse source length for security */
  if length(env_info) > GLOBAL.LIMITS_MAX_PARSE_SOURCE_LEN then
  do
    call log_error 'Parse source information exceeds maximum length'
    return 'ERROR'
  end

  if env_info = '' then
  do
    call log_error 'Unable to determine environment information'
    return 'ERROR'
  end

  parse var env_info hl_env cmd exec_name path_or_tds cwd unknown1 ,
                     env_addr env env_prog unknown2

  /* Debug output if requested */
  if use_debug = 1 then
  do
    call environment_debug_parsesource env_info, hl_env, cmd, ,
                                       exec_name, path_or_tds, cwd, ,
                                       unknown1, env_addr, env, ,
                                       env_prog, unknown2
  end

  call log_debug 'Environment Address Type:' env_addr env, use_debug

  /* Check for USS/OMVS/UNIX environment */
  if env = 'OMVS' | ,
     env_addr = 'SH' | ,
     env_prog = 'OpenMVS' | ,
     env_prog = 'OPENMVS' then
  do
    if path_or_tds = 'PATH' | path_or_tds = 'path' | pos('./', cwd) > 0 then
    do
      call log_debug 'USS/OMVS dir/file path:' path_or_tds cwd, use_debug
    end

    return 'SH'
  end

  /* Check for ISPF environment */
  if env_addr = 'TSO' & env = 'ISPF' then
  do
    if use_debug = 1 then
    do
      call environment_debug_datasetinfo path_or_tds, cwd
    end

    return 'ISPEXEC'
  end

  /* Check for standard TSO environment */
  if env_addr = 'TSO' | env = 'TSO' then
  do
    if use_debug = 1 then
    do
      call environment_debug_datasetinfo path_or_tds, cwd
    end

    return 'TSO'
  end

  /* Check for MVS batch environment */
  if env_addr = 'MVS' | env = 'MVS' then
  do
    if use_debug = 1 then
    do
      call environment_debug_datasetinfo path_or_tds, cwd
    end

    return 'MVS'
  end

  /* Unrecognized environment */
  call log_warning 'Unrecognized environment:' env_addr env
  return 'ERROR'

env_syntax_error:
  call log_error 'A syntax error occurred while determining environment'
  return 'ERROR'

/*---------------------------------------------------------------------------*/
/* Function: environment_currentlocation                                     */
/* Purpose: Determine current working directory or dataset.                  */
/* Parameters: debug_flag - Print debug information to output stream         */
/* Returns: (STRING) Current working directory/dataset or ERROR              */
/* Example: location = environment_currentlocation('DEBUG')                  */
/*---------------------------------------------------------------------------*/
environment_currentlocation: procedure expose GLOBAL.
  parse arg debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Get environment information with error handling */
  /* signal on syntax name loc_syntax_error */
  parse source location_info
  /* signal off syntax */

  /* Validate parse source length for security */
  if length(location_info) > GLOBAL.LIMITS_MAX_PARSE_SOURCE_LEN then
  do
    call log_error 'Parse source information exceeds maximum length'
    return 'ERROR'
  end

  if location_info = '' then
  do
    call log_error 'Unable to determine location information'
    return 'ERROR'
  end

  parse var location_info hl_env cmd exec_name path_or_tds cwd unknown1 ,
                          env_addr env env_prog unknown2

  call log_debug 'Full source:' location_info, use_debug
  call log_debug 'Path or DS:' path_or_tds, use_debug

  /* Get current environment type */
  current_env = environment_getaddress(debug_flag)
  if current_env = 'ERROR' then
  do
    call log_error 'Unable to determine environment for location detection'
    return 'ERROR'
  end

  /* Handle mainframe environments (TSO, MVS, ISPF) */
  if current_env = 'TSO' | current_env = 'MVS' | ,
     current_env = 'ISPF' | current_env = 'ISPEXEC' then
  do
    if path_or_tds = 'SYSEXEC' then
    do
      call log_debug 'TSO/MVS executing from (' || path_or_tds || ')', ,
                     use_debug

      return path_or_tds
    end
    else
    do
      call log_debug 'Member file:' exec_name, use_debug
      call log_debug 'Dataset:' cwd, use_debug
      return cwd
    end
  end

  /* Handle USS/OMVS environment */
  if current_env = 'SH' | current_env = 'OMVS' then
  do
    call log_debug 'USS file:' exec_name, use_debug
    call log_debug 'Directory/Path:' cwd, use_debug
    return cwd
  end

  /* Error condition */
  call log_error 'Unable to determine location for environment:' current_env
  return 'ERROR'

loc_syntax_error:
  call log_error 'Syntax error determining location'
  return 'ERROR'

/*---------------------------------------------------------------------------*/
/* Function: environment_debug_parsesource                                   */
/* Purpose: Display detailed parse source debug information.                 */
/* Parameters: All parsed components from PARSE SOURCE                       */
/* Returns: Nothing (debug output only)                                      */
/*---------------------------------------------------------------------------*/
environment_debug_parsesource: procedure expose GLOBAL.
  parse arg env_info, hl_env, cmd, exec_name, path_or_tds, cwd, ,
            unknown1, env_addr, env, env_prog, unknown2

  say ''
  call log_debug 'ENVIRONMENT INFORMATION:', 1
  call log_debug ' Returned values from PARSE SOURCE:', 1
  call log_debug '   ENVINFO (FULL):' left(env_info, 60) || '...', 1
  call log_debug '     HLENV:       ' hl_env, 1
  call log_debug '     CMD:         ' cmd, 1
  call log_debug '     EXECNAME:    ' exec_name, 1
  call log_debug '     PATHORTDS:   ' path_or_tds, 1
  call log_debug '     CWD:         ' cwd, 1
  call log_debug '     UNKNOWN1:    ' unknown1, 1
  call log_debug '     ENVADDR:     ' env_addr, 1
  call log_debug '     ENV:         ' env, 1
  call log_debug '     ENVPROG:     ' env_prog, 1
  call log_debug '     UNKNOWN2:    ' unknown2, 1
  say ''
  return

/*---------------------------------------------------------------------------*/
/* Function: environment_debug_datasetinfo                                   */
/* Purpose: Display dataset/path debug information.                          */
/* Parameters: path_or_tds - Path type or dataset indicator                  */
/*             cwd - Current working directory or dataset                    */
/*                                                                           */
/* Returns: Nothing (debug output only)                                      */
/*---------------------------------------------------------------------------*/
environment_debug_datasetinfo: procedure expose GLOBAL.
  parse arg path_or_tds, cwd

  if path_or_tds = 'SYSEXEC' then
  do
    call log_debug ' TSO/MVS executing from (' || path_or_tds || ')', 1
  end
  else
  do
    call log_debug ' TSO/MVS working dataset:' path_or_tds cwd, 1
  end
  return

/*---------------------------------------------------------------------------*/
/* Function: environment_onlyin_posix                                        */
/* Purpose: Set program limitation to only execute in UNIX environments.     */
/* Parameters: environment - (STRING) Current environment                    */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (INT) Standard global success and error codes                    */
/*---------------------------------------------------------------------------*/
environment_onlyin_posix: procedure expose GLOBAL.
  parse arg environment, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate current environment was passed */
  if environment = '' | environment = ' ' | environment = 'environment' then
  do
    call log_error 'Unknown execution environment'
    return GLOBAL.RC_ERROR
  end

  if environment = 'SH' | environment = 'OMVS' then
  do
    call log_debug 'Verified execution environment requirement', use_debug
    return GLOBAL.RC_SUCCESS
  end
  else
  do
    call log_error 'Invalid address space execution environment:' environment
    call log_warning 'Program cannot run in the current address space.',
                     'Change to a UNIX|USS|OMVS address space and re-run.'
    return GLOBAL.RC_ERROR
  end

/*---------------------------------------------------------------------------*/
/* Function: environment_onlyin_mvs                                          */
/* Purpose: Set program to only execute in TSO/ISPF environments.            */
/* Parameters: environment - (STRING) Current environment                    */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (INT) Standard global success and error codes                    */
/*---------------------------------------------------------------------------*/
environment_onlyin_mvs: procedure expose GLOBAL.
  parse arg environment, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate current environment was passed */
  if environment = '' | environment = ' ' | environment = 'environment' then
  do
    call log_warning 'Unknown execution environment'
    return GLOBAL.RC_ERROR
  end

  if environment = 'TSO' | environment = 'ISPF' | ,
     environment = 'ISPEXEC' | environment = 'MVS' then
  do
    call log_debug 'Verified execution environment requirement', use_debug
    return GLOBAL.RC_SUCCESS
  end
  else
  do
    call log_error 'Invalid address space execution environment:', environment
    call log_warning 'Program cannot run in the current address space.',
                     'Change to a TSO|ISPF address space and re-run.'
    return GLOBAL.RC_ERROR
  end

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: DATASET VALIDATION                                                */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: dataset_validateinput                                           */
/* Purpose: Comprehensive dataset name input validation.                     */
/* Parameters: dataset_name - Dataset name to validate                       */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (INT) Standard global success and error codes                    */
/* Example: rc = dataset_validateinput('SYS1.PARMLIB(MEMBER)')               */
/*---------------------------------------------------------------------------*/
dataset_validateinput: procedure expose GLOBAL.
  parse arg dataset_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Check for empty or invalid input */
  if dataset_name = '' | dataset_name = ' ' then
  do
    call log_error 'Dataset name cannot be empty' dataset_name
    return GLOBAL.RC_ERROR
  end

  /* Security: Check for numeric input (invalid dataset name) */
  if datatype(dataset_name, 'N') then
  do
    call log_error 'Dataset name cannot be purely numeric:' dataset_name
    return GLOBAL.RC_ERROR
  end

  /* Security: Basic length validation */
  if length(dataset_name) > GLOBAL.LIMITS_MAX_DATASET_NAME_LEN then
  do
    call log_error 'Dataset name too long (max:',
                   GLOBAL.LIMITS_MAX_DATASET_NAME_LEN 'chars):',
                   dataset_name
    return GLOBAL.RC_ERROR
  end

  /* Security: Check for dangerous characters */
  if pos(';', dataset_name) > 0 | ,
     pos('^', dataset_name) > 0 | ,
     pos('|', dataset_name) > 0 then
  do
    call log_error 'Invalid characters detected in dataset name:' dataset_name
    return GLOBAL.RC_ERROR
  end

  /* Security: Check for control characters */
  /* Note: Removed for causing too many inconsistent failures
  do char_pos = 1 to length(dataset_name)
    char_code = c2d(substr(dataset_name, char_pos, 1))
    if char_code < 32 | char_code > 126 then do
      if char_code \= 39 then do  /* Allow single quote */
        call log_error 'Control character detected in dataset at position', ,
                        char_pos

        return GLOBAL.RC_ERROR
      end
    end
  end
  */

  /* Validate standard dataset characters */
  clean_name = strip(dataset_name)
  call log_debug 'Data set clean name:' clean_name, use_debug

  /* Remove quotes for validation */
  if left(clean_name, 1) = "'" & right(clean_name, 1) = "'" then
  do
    if length(clean_name) < 3 then
    do
      call log_error 'Empty quoted dataset name'
      return GLOBAL.RC_ERROR
    end

    test_name = substr(clean_name, 2, length(clean_name) - 2)
  end
  else
  do
    test_name = clean_name
  end

  call log_debug 'Data set name (quotes removed):' test_name, use_debug

  if verify(test_name, GLOBAL.CHARS_SAFE_DATASET) \= 0 then
  do
    call log_error 'Invalid characters in dataset name:' test_name
    return GLOBAL.RC_ERROR
  end

  call log_debug 'Function call to dataset_validateformat', use_debug

  /* Additional dataset name format validation */
  if dataset_validateformat(test_name) \= GLOBAL.RC_SUCCESS then
  do
    return GLOBAL.RC_ERROR
  end

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: dataset_validateformat                                          */
/* Purpose: Validate dataset name follows MVS naming conventions.            */
/* Parameters: dataset_name - Clean dataset name (no quotes)                 */
/* Returns: (INT) Standard global success and error codes                    */
/*---------------------------------------------------------------------------*/
dataset_validateformat: procedure expose GLOBAL.
  parse arg dataset_name

  /* Check for proper qualifier structure */
  if left(dataset_name, 1) = '.' | right(dataset_name, 1) = '.' then
  do
    call log_error 'Dataset name cannot start or end with period'
    return GLOBAL.RC_ERROR
  end

  /* Check for consecutive periods */
  if pos('..', dataset_name) > 0 then
  do
    call log_error 'Dataset name cannot contain consecutive periods'
    return GLOBAL.RC_ERROR
  end

  /* Validate each qualifier */
  qualifier_count = 0
  remaining_name = dataset_name

  do while remaining_name \= ''
    qualifier_count = qualifier_count + 1

    /* Security: Prevent infinite loops */
    if qualifier_count > 22 then
    do
      call log_error 'Too many qualifiers in dataset name (max 22)'
      return GLOBAL.RC_ERROR
    end

    if pos('.', remaining_name) > 0 then
    do
      parse var remaining_name current_qualifier '.' remaining_name
    end
    else
    do
      current_qualifier = remaining_name
      remaining_name = ''
    end

    /* Validate individual qualifier */
    if dataset_validatequalifier(current_qualifier) \= GLOBAL.RC_SUCCESS then
    do
      return GLOBAL.RC_ERROR
    end
  end

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: dataset_validatequalifier                                       */
/* Purpose: Validate individual dataset qualifier.                           */
/* Parameters: qualifier - Single qualifier to validate                      */
/* Returns: (INT) Standard global success and error codes                    */
/*---------------------------------------------------------------------------*/
dataset_validatequalifier: procedure expose GLOBAL.
  parse arg qualifier

  /* Check length */
  if length(qualifier) < 1 | length(qualifier) > 8 then
  do
    /* Check for member references within provided data set */
    if pos('(', qualifier) > 0 & ,
       pos(')', qualifier) > 0 & ,
       length(qualifier) >= 3 then
    do
      nop
    end
    else
    do
      call log_error 'Qualifier length must be 1-8 characters:' qualifier
      return GLOBAL.RC_ERROR
    end
  end

  /* First character must be alphabetic or national */
  first_char = left(qualifier, 1)
  if verify(first_char, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ@#$') \= 0 then
  do
    call log_error 'Qualifier must start with letter or national character:',
                   qualifier
    return GLOBAL.RC_ERROR
  end

  /* Remaining characters can be alphanumeric or national */
  if length(qualifier) > 1 then
  do
    remaining_chars = substr(qualifier, 2)
    if verify(remaining_chars, GLOBAL.CHARS_SAFE_DATASET) \= 0 then
    do
      call log_error 'Invalid characters in qualifier:' qualifier
      return GLOBAL.RC_ERROR
    end
  end

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: dataset_parsetype                                               */
/* Purpose: Determine dataset type and member information.                   */
/* Parameters: dataset_name - Dataset name to analyze                        */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (STRING) Type (PDS_MEMBER, PDS, SEQUENTIAL, VSAM) or UNKNOWN     */
/* Example: type = dataset_parsetype('SYS1.PARMLIB(MEMBER)')                 */
/*---------------------------------------------------------------------------*/
dataset_parsetype: procedure expose GLOBAL.
  parse arg dataset_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate input */
  if dataset_validateinput(dataset_name, ,
                           use_debug) \= GLOBAL.RC_SUCCESS then
  do
    return 'UNKNOWN'
  end

  clean_name = strip(dataset_name)

  /* Remove quotes if present */
  if left(clean_name, 1) = "'" & right(clean_name, 1) = "'" then
  do
    clean_name = substr(clean_name, 2, length(clean_name) - 2)
  end

  call log_debug 'Data set cleaned name:' clean_name, use_debug

  /* Check for member reference */
  if dataset_ismember(clean_name) then
  do
    call log_debug 'Data set is a member reference:' clean_name, use_debug
    return 'PDS_MEMBER'
  end

  /* Basic type detection based on naming patterns */
  upper_name = translate(clean_name)

  /* VSAM indicators */
  if pos('.VSAM.', upper_name) > 0 | ,
     pos('.CLUSTER', upper_name) > 0 | ,
     pos('.DATA', upper_name) > 0 | ,
     pos('.INDEX', upper_name) > 0 then
  do
    return 'VSAM'
  end

  /* PDS indicators (common naming patterns) */
  if pos('.LIB', upper_name) > 0 | ,
     pos('.LOAD', upper_name) > 0 | ,
     pos('.PROC', upper_name) > 0 | ,
     pos('.SAMP', upper_name) > 0 | ,
     pos('.CNTL', upper_name) > 0 | ,
     pos('.COPY', upper_name) > 0 then
  do
    return 'PDS'
  end

  /* Default to sequential */
  return 'SEQUENTIAL'

/*---------------------------------------------------------------------------*/
/* Function: dataset_ismember                                                */
/* Purpose: Determine if dataset name includes member reference.             */
/* Parameters: dataset_name - Dataset name to check                          */
/* Returns: (BOOL) 1: is member reference, 0: is dataset only                */
/* Example: is_member = dataset_ismember('DS(MEMBER)')                       */
/*---------------------------------------------------------------------------*/
dataset_ismember: procedure expose GLOBAL.
  parse arg dataset_name

  /* Check for both opening and closing parentheses */
  has_open_paren = pos('(', dataset_name) > 0
  has_close_paren = pos(')', dataset_name) > 0

  /* Validate proper member syntax */
  if has_open_paren & has_close_paren then
  do
    open_pos = pos('(', dataset_name)
    close_pos = pos(')', dataset_name)

    /* Ensure proper order and non-empty member name */
    if open_pos < close_pos & (close_pos - open_pos) > 1 then
    do
      /* Validate member name format */
      member_name = substr(dataset_name, ,
                           open_pos + 1, close_pos - open_pos - 1)

      if dataset_validatequalifier(member_name) = GLOBAL.RC_SUCCESS then
      do
        return 1
      end
    end
  end

  return 0

/*---------------------------------------------------------------------------*/
/* Function: dataset_extractmember                                           */
/* Purpose: Extract member name from 'dataset(member)' format.               */
/* Parameters: dataset_name - Full dataset(member) name                      */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (STRING) Member name, or empty string if dataset is not a member */
/* Example: member_name = dataset_extractmember('DS(MEMBER)')                */
/*---------------------------------------------------------------------------*/
dataset_extractmember: procedure expose GLOBAL.
  parse arg dataset_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate input */
  if dataset_name = '' then return ''

  clean_name = strip(dataset_name)

  /* Remove quotes if present */
  if left(clean_name, 1) = "'" & right(clean_name, 1) = "'" then
  do
    clean_name = substr(clean_name, 2, length(clean_name) - 2)
  end

  call log_debug 'Data set cleaned name:' clean_name, use_debug
  call log_debug 'Begin function call: dataset_ismember', use_debug

  /* Check if it's a member reference */
  if \dataset_ismember(clean_name) then return ''

  /* Extract member name */
  open_pos = pos('(', clean_name)
  close_pos = pos(')', clean_name)

  if open_pos > 0 & close_pos > open_pos then
  do
    member_name = substr(clean_name, ,
                         open_pos + 1, close_pos - open_pos - 1)

    call log_debug 'returning extracted member name:' member_name, use_debug
    return strip(member_name)
  end

  return ''

/*---------------------------------------------------------------------------*/
/* Function: dataset_extractname                                             */
/* Purpose: Extract dataset name without member from full reference.         */
/* Parameters: dataset_name - Full dataset(member) name                      */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (STRING) Dataset name without member, original name if no member */
/* Example: ds_name = dataset_extractname('DS(MEMBER)')                      */
/*---------------------------------------------------------------------------*/
dataset_extractname: procedure expose GLOBAL.
  parse arg dataset_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate input */
  if dataset_name = '' then return ''

  clean_name = strip(dataset_name)

  /* Remove quotes if present */
  if left(clean_name, 1) = "'" & right(clean_name, 1) = "'" then
  do
    clean_name = substr(clean_name, 2, length(clean_name) - 2)
  end

  call log_debug 'Data set cleaned name:' clean_name, use_debug
  call log_debug 'Begin function call: dataset_ismember', use_debug

  /* If no member reference, return as-is */
  if \dataset_ismember(clean_name) then return clean_name

  /* Extract dataset portion */
  open_pos = pos('(', clean_name)
  if open_pos > 1 then return left(clean_name, open_pos - 1)

  call log_debug 'returning data set name:' clean_name, use_debug
  return clean_name

/*---------------------------------------------------------------------------*/
/* Function: dataset_normalizename                                           */
/* Purpose: Add quotes to dataset name if not already present.               */
/* Parameters: dataset_name - Dataset name to normalize                      */
/* Returns: (STRING) Properly quoted dataset name                            */
/* Example: norm_name = dataset_normalizename('SYS1.PARMLIB')                */
/*---------------------------------------------------------------------------*/
dataset_normalizename: procedure
  parse arg dataset_name

  if dataset_name = '' then return ''

  clean_name = strip(dataset_name)

  /* Add quotes if not already present */
  if left(clean_name, 1) \= "'" then return "'" || clean_name || "'"
  return clean_name

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: DATASET TESTING GROUP                                             */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: dataset_testexistence                                           */
/* Purpose: Enhanced wrapper for MVS SYSDSN to test dataset/member           */
/*          existence with comprehensive error handling.                     */
/* Parameters: dataset_name - Dataset or member to test                      */
/*             debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 0=Not found, 1=Found, (INT) 2<=Error [code]              */
/* Example: exists = dataset_testexistence('SYS1.PARMLIB(IEASYS00)')         */
/*---------------------------------------------------------------------------*/
dataset_testexistence: procedure expose GLOBAL.
  parse arg dataset_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  call log_debug 'Function call dataset_validateinput', use_debug

  /* Input validation and sanitization */
  if dataset_validateinput(dataset_name, ,
                           use_debug) \= GLOBAL.RC_SUCCESS then
  do
    return 2  /* Invalid input error */
  end

  call log_debug 'Normalizing data set name:' dataset_name, use_debug

  /* Normalize dataset name (add quotes if needed) */
  normalized_name = dataset_normalizename(dataset_name)
  call log_debug 'Normalized data set name:' normalized_name, use_debug

  /* Determine if testing member or dataset */
  if dataset_ismember(dataset_name) then
  do
    call log_debug 'Data set' dataset_name 'has a member reference', use_debug
    return dataset_testmember(normalized_name, ,
                              dataset_name, use_debug)
  end
  else
  do
    call log_debug 'Data set' dataset_name 'has no member reference', use_debug
    return dataset_testdataset(normalized_name, dataset_name, use_debug)
  end

/*---------------------------------------------------------------------------*/
/* Function: dataset_testmember                                              */
/* Purpose: Test existence of a dataset member.                              */
/* Parameters: normalized_name - Quoted dataset(member) name                 */
/*             original_name - Original unquoted name for messages           */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 0=Not found, 1=Found, (INT) 3<=Error [code]               */
/*---------------------------------------------------------------------------*/
dataset_testmember: procedure expose GLOBAL.
  parse arg normalized_name, original_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Execute SYSDSN check with error handling */
  signal on syntax name sysdsn_error
  sysdsn_result = sysdsn(normalized_name)
  signal off syntax

  /* Process results with enhanced error handling */
  select
    when sysdsn_result = 'OK' then
    do
      call log_debug 'Member found:' original_name, use_debug
      return 1
    end
    when sysdsn_result = 'MEMBER NOT FOUND' then
    do
      call log_debug 'Member not found:' original_name, use_debug
      return 0
    end
    when sysdsn_result = 'DATASET NOT FOUND' then
    do
      call log_debug 'Dataset not found:' original_name, use_debug
      return 0
    end
    when pos('NOT CATALOGED', sysdsn_result) > 0 then
    do
      call log_debug 'Dataset not cataloged:' original_name, use_debug
      return 0
    end
    when pos('INVALID', sysdsn_result) > 0 then
    do
      call log_error 'Invalid dataset name:' original_name
      return 3
    end
    when pos('UNAVAILABLE', sysdsn_result) > 0 then
    do
      call log_warning 'Dataset unavailable:' original_name
      return 4
    end
    otherwise
    do
      call log_warning 'Unexpected SYSDSN result for 'original_name':',
                        sysdsn_result
      return 5
    end
  end

sysdsn_error:
  call log_error 'SYSDSN function failed for:' original_name
  return 6

/*---------------------------------------------------------------------------*/
/* Function: dataset_testdataset                                             */
/* Purpose: Test existence of a dataset (no member).                         */
/* Parameters: normalized_name - Quoted dataset name                         */
/*             original_name - Original unquoted name for messages           */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 0=Not found, 1=Found, 3<=Error [code]                     */
/*---------------------------------------------------------------------------*/
dataset_testdataset: procedure expose GLOBAL.
  parse arg normalized_name, original_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Execute SYSDSN check with error handling */
  signal on syntax name sysdsn_dataset_error
  sysdsn_result = sysdsn(normalized_name)
  signal off syntax

  /* Process results */
  select
    when sysdsn_result = 'OK' then
    do
      call log_debug 'Dataset found:' original_name, use_debug
      return 1
    end
    when pos('NOT FOUND', sysdsn_result) > 0 then
    do
      call log_debug 'Dataset not found:' original_name, use_debug
      return 0
    end
    when pos('NOT CATALOGED', sysdsn_result) > 0 then
    do
      call log_debug 'Dataset not cataloged:' original_name, use_debug
      return 0
    end
    when pos('INVALID', sysdsn_result) > 0 then
    do
      call log_error 'Invalid dataset name:' original_name
      return 3
    end
    when pos('UNAVAILABLE', sysdsn_result) > 0 then
    do
      call log_warning 'Dataset unavailable:' original_name
      return 4
    end
    otherwise
    do
      call log_warning 'Unexpected SYSDSN result for 'original_name':',
                        sysdsn_result
      return 5
    end
  end

sysdsn_dataset_error:
  call log_error 'SYSDSN function failed for dataset:' original_name
  return 6

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: JOB MANAGEMENT                                                    */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: job_waitforcompletion                                           */
/* Purpose: Monitor job status on JES output queue, wait for job completion. */
/* Parameters: job_name - Name of job to monitor                             */
/*  (optional) max_wait - Maximum wait time (in seconds)                     */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 1=job completed, 0=timeout(error)                         */
/* Example: if job_waitforcompletion('MYJOB01', 120, 'DEBUG') = 1 then do... */
/*---------------------------------------------------------------------------*/
job_waitforcompletion: procedure expose GLOBAL.
  parse arg job_name, max_wait, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Input validation and sanitization */
  if job_name = '' then
  do
    call log_error 'Job name is required'
    return 0
  end

  /* Validate job name length and characters */
  job_name = strip(job_name)
  if length(job_name) > 8 then
  do
    call log_error 'Job name exceeds maximum length of 8 characters'
    return 0
  end

  /* Validate job name contains only safe characters */
  if verify(job_name, GLOBAL.CHARS_SAFE_USERID) \= 0 then
  do
    call log_error 'Invalid characters in job name'
    return 0
  end

  /* Validate and set maximum wait time */
  if max_wait = '' then
  do
    max_wait = GLOBAL.LIMITS_DEFAULT_WAIT_TIME
  end
  else
  do
    if \datatype(max_wait, 'WHOLE') then
    do
      call log_warning 'Invalid maximum wait time specified'
      call log_warning 'Using default wait time:',
                       GLOBAL.LIMITS_DEFAULT_WAIT_TIME '(seconds)'

      max_wait = GLOBAL.LIMITS_DEFAULT_WAIT_TIME
    end
    else
    do
      max_wait = max_wait + 0  /* Convert to numeric */
      if max_wait < GLOBAL.LIMITS_MIN_WAIT_TIME | ,
         max_wait > GLOBAL.LIMITS_MAX_WAIT_TIME then
      do
        /* Security: Wait time ranges must fall within limits */
        wait_time_message = GLOBAL.LIMITS_MIN_WAIT_TIME || '-'
        wait_time_message = wait_time_message || GLOBAL.LIMITS_MAX_WAIT_TIME
        max_wait = GLOBAL.LIMITS_DEFAULT_WAIT_TIME
        call log_warning 'Wait time out of valid range ('wait_time_message')'
        call log_warning 'Using default wait time:',
                         GLOBAL.LIMITS_DEFAULT_WAIT_TIME '(seconds)'
      end
    end
  end

  /* Debug output for input parameters */
  if use_debug = 1 then call job_debug_parameters job_name, max_wait

  /* Calculate wait intervals */
  wait_intervals = max_wait % GLOBAL.LIMITS_SLEEP_INTERVAL
  if wait_intervals = 0 then wait_intervals = 1

  if use_debug = 1 then
  do
    call log_debug 'Maximum wait time:' max_wait 'seconds', use_debug
    call log_debug 'Wait intervals:' wait_intervals, use_debug
    call log_debug 'Sleep interval:' GLOBAL.LIMITS_SLEEP_INTERVAL 'seconds', ,
                   use_debug
  end

  /* Monitor job status */
  job_found = 0
  do interval = 1 to wait_intervals
    if job_found = 1 then return job_found

    /* Check job status using STATUS command */
    status_result = job_checkstatus(job_name, use_debug)
    if status_result = 1 then
    do
      job_found = 1
      return job_found
    end

    /* Wait before next check (except on last iteration) */
    if interval < wait_intervals then
    do
      if use_debug = 1 then
      do
        call log_debug 'Waiting' GLOBAL.LIMITS_SLEEP_INTERVAL,
                       'seconds before next check', use_debug
      end

      call sleep GLOBAL.LIMITS_SLEEP_INTERVAL, use_debug
    end
  end

  /* Timeout occurred */
  call log_error 'Timeout occurred after' max_wait '(seconds)'
  return job_found

/*---------------------------------------------------------------------------*/
/* Function: job_checkstatus                                                 */
/* Purpose: Check current status of specified job using TSO STATUS command.  */
/* Parameters: job_name - Job name to check                                  */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 1=job found on output queue, 0=not found|executing        */
/*---------------------------------------------------------------------------*/
job_checkstatus: procedure expose GLOBAL.
  parse arg job_name, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Initialize status check */
  status_found = 0

  /* Security: Initialize arrays */
  drop status_lines.
  status_lines. = ''
  status_lines.0 = 0

  /* Trap STATUS command output */
  signal on syntax name status_trap_error
  trap_rc = outtrap('status_lines.')
  signal off syntax

  /* Logic here is broken, to be patched
  if trap_rc < 0 then do
    call log_error 'Failed to initialize output trap'
    return 0
  end
  */

  /* Execute STATUS command with error handling */
  signal on syntax name status_cmd_error
  address tso "STATUS" job_name
  status_rc = rc
  signal off syntax

  /* Turn off output trap */
  trap_rc = outtrap('OFF')

  /* Check command execution result */
  if status_rc \= 0 then
  do
    if use_debug = 1 then
    do
      call log_debug 'STATUS command failed with RC:' status_rc, use_debug
    end

    return 0
  end

  /* Validate output for security */
  if status_lines.0 > GLOBAL.LIMITS_MAX_COMMAND_OUTPUT_LINES then
  do
    call log_error 'STATUS output exceeds maximum allowed lines'
    return 0
  end

  /* Process status output lines */
  if use_debug = 1 then
  do
    call log_debug 'Processing' status_lines.0 'status lines', use_debug
  end

  do line_num = 1 to status_lines.0
    /* Security: Validate line length */
    if length(status_lines.line_num) > GLOBAL.LIMITS_MAX_STRING_LEN then
    do
      call log_warning 'Status line exceeds maximum length, skipping'
      iterate
    end

    parse var status_lines.line_num . 'JOB' status_name '(' status_num ')',
                                    status_state

    status_name = strip(status_name)
    call log_debug 'Line' line_num ':' left(status_lines.line_num, 50),
                   '...', use_debug

    call log_debug 'Parsed> Name:' status_name 'Num:' status_num 'State:',
                   status_state, use_debug

    /* Check if job is on output queue */
    if status_state = 'ON OUTPUT QUEUE' then
    do
      status_found = 1
      call log_debug 'Job completed (' || job_name || '):',
                     left(status_lines.line_num, 60) || '...', use_debug
      leave
    end
    else
    do
      call log_debug 'Job status (' || job_name || '): (',
                     status_name status_num status_state || ')', use_debug
    end
  end

  return status_found

status_trap_error:
  call log_error 'Error setting up STATUS command output trap'
  return 0

status_cmd_error:
  call log_error 'Error executing STATUS command'
  trap_rc = outtrap('OFF')
  return 0

/*---------------------------------------------------------------------------*/
/* Function: job_debug_parameters                                            */
/* Purpose: Display debug information for job monitoring parameters.         */
/* Parameters: job_name - Job name being monitored                           */
/*             max_wait - Maximum wait time                                  */
/*                                                                           */
/* Returns: Nothing (debug output only)                                      */
/*---------------------------------------------------------------------------*/
job_debug_parameters: procedure
  parse arg job_name, max_wait

  call log_debug ' Job monitoring function parameters:', 1
  call log_debug '   Job Name:' job_name, 1
  call log_debug '   Max Wait:' max_wait 'seconds', 1
  return

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: GENERAL UTILITY FUNCTIONS                                         */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: sleep                                                           */
/* Purpose: Cross-platform sleep function using TIME() for accuracy.         */
/* Parameters: sleep_seconds - Number of seconds to pause                    */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (INT) Standard global success and error codes                    */
/* Example: call sleep 10                                                    */
/*---------------------------------------------------------------------------*/
sleep: procedure expose GLOBAL.
  parse arg sleep_seconds, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Input validation */
  if sleep_seconds = '' | sleep_seconds = ' ' then
  do
    sleep_seconds = GLOBAL.LIMITS_DEFAULT_SLEEP_SECS
    call log_warning 'No sleep duration specified. Using default:',
                     sleep_seconds
  end

  /* Validate sleep duration is numeric */
  if \datatype(sleep_seconds, 'NUM') then
  do
    call log_error 'Sleep duration must be numeric'
    return GLOBAL.RC_ERROR
  end

  /* Convert to numeric and validate range */
  sleep_seconds = sleep_seconds + 0
  if sleep_seconds <= 0 then
  do
    sleep_seconds = GLOBAL.LIMITS_DEFAULT_SLEEP_SECS
    call log_warning 'Sleep duration must be positive. Using default:',
                     sleep_seconds
  end

  if sleep_seconds > GLOBAL.LIMITS_MAX_SLEEP_SECS then
  do
    sleep_seconds = GLOBAL.LIMITS_MAX_SLEEP_SECS
    call log_warning 'Sleep duration exceeds maximum',
                     '('GLOBAL.LIMITS_MAX_SLEEP_SECS's)'
  end

  call log_debug 'sleep seconds parameter is set:' sleep_seconds, use_debug
  call log_debug 'Initializing time variables for loop...', use_debug

  /* Execute time-based sleep with error handling */
  signal on syntax name sleep_error
  time_difference = 0
  start_time = time('S')
  loop_count = 0

  /* Handle potential TIME() rollover at midnight */
  do until time_difference >= sleep_seconds
    current_time = time('S')

    /* Security: Prevent infinite loops */
    loop_count = loop_count + 1
    if loop_count > GLOBAL.LIMITS_MAX_LOOP_ITERATIONS then
    do
      call log_error 'Sleep function exceeded maximum iterations'
      return GLOBAL.RC_ERROR
    end

    /* Check for midnight rollover */
    if current_time < start_time then
    do
      /* Midnight occurred, adjust calculation */
      time_difference = (86400 - start_time) + current_time
    end
    else
    do
      time_difference = current_time - start_time
    end

    /* Small delay to prevent excessive CPU usage */
    call microdelay
  end

  signal off syntax
  return GLOBAL.RC_SUCCESS

sleep_error:
  call log_error 'Error in sleep function'
  return GLOBAL.RC_ERROR

/*---------------------------------------------------------------------------*/
/* Function: microdelay                                                      */
/* Purpose: Create small delay to reduce CPU usage during sleep.             */
/* Parameters: None                                                          */
/* Returns: Nothing                                                          */
/*---------------------------------------------------------------------------*/
microdelay: procedure
  do micro_loop = 1 to 1000
    nop
  end
  return

/*---------------------------------------------------------------------------*/
/* Function: validate_flag                                                   */
/* Purpose: Validate and process a generic flag parameter.                   */
/* Parameters: flag - Flag to validate                                       */
/* Returns: (BOOL) 1=flag on, 0=flag off, -1=error                           */
/*---------------------------------------------------------------------------*/
validate_flag: procedure expose GLOBAL.
  parse arg flag

  if flag = '' | flag = ' ' then return 0

  if length(flag) > GLOBAL.LIMITS_MAX_DEBUG_FLAG_LEN then
  do
    call log_error 'Flag parameter too long:' flag
    return -1
  end

  if verify(flag, GLOBAL.CHARS_SAFE_DEBUG) \= 0 then
  do
    call log_error 'Invalid characters in flag:' flag
    return -1
  end

  if flag = '1' | flag = 1 then return 1

  /* Catch-all for verbose/debug flags passed as a descriptive string
     rather than a bare 1/0 - this checks the function's own `flag`
     parameter, not separate verbose_flag/debug_flag variables. Those
     were never set by any caller, which silently made this catch-all
     dead code: an uninitialized simple REXX variable evaluates to its
     own uppercased name as a literal string, so the comparison could
     never actually match. */
  if flag = 'VERBOSE' | flag = 'verbose' | ,
     flag = 'DEBUG' | flag = 'debug' | flag = 'dbg' then
  do
    return 1
  end

  return 0

/*---------------------------------------------------------------------------*/
/* Function: safe_userid                                                     */
/* Purpose: Get current user ID with validation for edge cases/non-detection */
/* Parameters: None                                                          */
/* Returns: (STRING) Current user ID, or empty string on error               */
/*---------------------------------------------------------------------------*/
safe_userid: procedure expose GLOBAL.
  signal on syntax name userid_error
  current_userid = userid()
  signal off syntax

  if current_userid = '' then
  do
    call log_error 'Could not determine current user ID'
    return ''
  end

  if length(current_userid) > GLOBAL.LIMITS_MAX_USERID_LEN then
  do
    call log_error 'Detected User ID exceeds maximum length'
    return ''
  end

  if verify(current_userid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
  do
    call log_error 'Invalid characters in user ID'
    return ''
  end

  return current_userid

userid_error:
  call log_error 'Error executing USERID() function'
  return ''

/*---------------------------------------------------------------------------*/
/* Function: prompt_confirm                                                  */
/* Purpose: Prompt user generally for confirmations, or bypass using force.  */
/* Parameters: message - A message to prompt with                            */
/*  (optional) force_flag - Force bypass of prompts and confirm              */
/*  (optional) debug_flag - Print debug information to output stream         */
/*                                                                           */
/* Returns: (BOOL) 0=unconfirmed, 1=confirm                                  */
/* Example: if prompt_confirm(message, FORCE, DEBUG) = 1 then do             */
/*---------------------------------------------------------------------------*/
prompt_confirm: procedure expose GLOBAL.
  parse arg message, force_flag, debug_flag

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'Debug flag: mode enabled as the result of an error'
  end

  /* Validate force flag using shared validation */
  /* Force flag is DISABLED in error-cases for safety */
  use_force = validate_flag(force_flag)
  if use_force = -1 then
  do
    use_force = 0
    call log_error 'Force flag: mode disabled as a result of an error'
  end

  if use_force = 1 then
  do
    call log_debug 'FORCE enabled, bypassing prompt', use_debug
    return 1
  end

  /* Security: check for message input length */
  if length(message) >= GLOBAL.LIMITS_MAX_STRING_LEN then
  do
    message = 'Enter "CONFIRM" or "YES" to proceed>'
    call log_debug 'Invalid message, setting default:' message, use_debug
    call log_warning 'Message string over length limit, setting default'
  end

  /* Check if the user provided anything for the message */
  if message = '' | message = 'NULL' | message = 'message' then
  do
    message = 'Enter "CONFIRM" or "YES" to proceed>'
    call log_debug 'Invalid message, setting default:' message, use_debug
  end

  call log_debug 'Prompting with message:' message, use_debug

  say message
  drop answer_me
  parse pull answer_me

  call log_debug 'User response:' answer_me, use_debug

  /* Require an exact (case-insensitive) match against a known
     confirmation word rather than a substring search - pos('Y',
     answer_me) > 0 would previously match "ny", "any", or anything
     else merely containing the letter Y anywhere, which is not a
     safe way to gate a destructive confirmation prompt. */
  answer_upper = translate(strip(answer_me))
  if answer_upper = 'CONFIRM' | answer_upper = 'YES' | answer_upper = 'Y' then
  do
    call log_debug 'User has CONFIRMED operation', use_debug
    return 1
  end
  else
  do
    call log_debug 'User has DECLINED/CANCELLED operation', use_debug
    say 'Operation cancelled by user ('safe_userid()').'
    return 0
  end

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: OUTPUT LOGGING                                                    */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: log_info                                                        */
/* Purpose: Display verbose informational message with consistent formatting.*/
/* Parameters: message - Message to display                                  */
/* Returns: Nothing                                                          */
/* Example: call log_info 'Operation completed successfully'                 */
/*---------------------------------------------------------------------------*/
log_info: procedure expose GLOBAL.
  parse arg message, verbose_flag

  if verbose_flag = 1 | verbose_flag = 'VERBOSE' then
  do
    /* Security: Validate message length */
    if length(message) > GLOBAL.LIMITS_MAX_STRING_LEN then
    do
      message = left(message, GLOBAL.LIMITS_MAX_STRING_LEN - 3) || '...'
    end

    say 'INFO:' message
  end

  return

/*---------------------------------------------------------------------------*/
/* Function: log_warning                                                     */
/* Purpose: Display warning message with consistent formatting.              */
/* Parameters: message - Message to display                                  */
/* Returns: Nothing                                                          */
/* Example: call log_warning 'Configuration file not found'                  */
/*---------------------------------------------------------------------------*/
log_warning: procedure expose GLOBAL.
  parse arg message

  /* Security: Validate message length */
  if length(message) > GLOBAL.LIMITS_MAX_STRING_LEN then
  do
    message = left(message, GLOBAL.LIMITS_MAX_STRING_LEN - 3) || '...'
  end

  say 'WARNING:' message
  return

/*---------------------------------------------------------------------------*/
/* Function: log_error                                                       */
/* Purpose: Display error message with consistent formatting.                */
/* Parameters: message - Message to display                                  */
/* Returns: Nothing                                                          */
/* Example: call log_error 'Invalid input parameter'                         */
/*---------------------------------------------------------------------------*/
log_error: procedure expose GLOBAL.
  parse arg message

  /* Security: Validate message length */
  if length(message) > GLOBAL.LIMITS_MAX_STRING_LEN then
  do
    message = left(message, GLOBAL.LIMITS_MAX_STRING_LEN - 3) || '...'
  end

  say 'ERROR:' message
  return

/*---------------------------------------------------------------------------*/
/* Function: log_verbose                                                     */
/* Purpose: Display verbose messages with consistent formatting.             */
/* Parameters: message - Message to display                                  */
/*             verbose_flag - Only display if debug enabled                  */
/*                                                                           */
/* Returns: Nothing                                                          */
/* Example: call log_verbose 'Processing step 1', use_verbose                */
/*---------------------------------------------------------------------------*/
log_verbose: procedure expose GLOBAL.
  parse arg message, verbose_flag

  if verbose_flag = 1 | verbose_flag = 'VERBOSE' then
  do
    /* Security: Validate message length */
    if length(message) > GLOBAL.LIMITS_MAX_STRING_LEN then
    do
      message = left(message, GLOBAL.LIMITS_MAX_STRING_LEN - 3) || '...'
    end

    say message
  end
  return

/*---------------------------------------------------------------------------*/
/* Function: log_debug                                                       */
/* Purpose: Display debug message with consistent formatting                 */
/* Parameters: message - Message to display                                  */
/*             debug_flag - Only display if debug enabled                    */
/*                                                                           */
/* Returns: Nothing                                                          */
/* Example: call log_debug 'Processing step 1', use_debug                    */
/*---------------------------------------------------------------------------*/
log_debug: procedure expose GLOBAL.
  parse arg message, debug_flag

  if debug_flag = 1 | debug_flag = 'DEBUG' then
  do
    /* Security: Validate message length */
    if length(message) > GLOBAL.LIMITS_MAX_STRING_LEN then
    do
      message = left(message, GLOBAL.LIMITS_MAX_STRING_LEN - 3) || '...'
    end

    say '_> DEBUG:' message
  end
  return

/*   END OF LIBRARY: ZOSBASE                                                 */
/*===========================================================================*/

/* END OF LIBZOSTD                                                           */
/*===========================================================================*/

/*****************************************************************************/
/*                                                                           */
/* Copyright 2025, jamfoss.com                                               */
/*                                                                           */
/*  Licensed under the Apache License, Version 2.0 (the "License");          */
/*  you may not use this file except in compliance with the License.         */
/*  You may obtain a copy of the License at                                  */
/*                                                                           */
/*     http://www.apache.org/licenses/LICENSE-2.0                            */
/*                                                                           */
/*  Unless required by applicable law or agreed to in writing,               */
/*  software distributed under the License is distributed on an              */
/*  "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND,             */
/*  either express or implied. See the License for the specific              */
/*  language governing permissions and limitations under the                 */
/*  License.                                                                 */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Disclaimer of Warranties:                                                 */
/*                                                                           */
/*   The following enclosed code is NOT officially provided by               */
/*   IBM Corporation nor any subsidiary, and provides no warranty.           */
/*   This sample code is not part of any standard IBM product and            */
/*   is provided to you solely for the purpose of assisting you in           */
/*   the development of your applications on IBM platforms.                  */
/*   The code is provided "AS IS", without warranty of any kind.             */
/*   IBM shall not be liable for any damages arising out of your             */
/*   use of the sample code, even if they have been advised of               */
/*   the possibility of such damages.                                        */
/*                                                                           */
/*---------------------------------------------------------------------------*/
/* Program: libsdsf                                         Date: 2025-11-05 */
/* Version: 1.3.0                                                            */
/* File: libsdsf.rexx                                                        */
/* Author: JX, dev@jamfoss.com                                               */
/*                                                                           */
/* Purpose: Rexx wrapper library providing a simple SDSF interface API.      */
/*                                                                           */
/* Requires: rexx-libzostd (libzostd.rexx) — calls validate_flag(),          */
/*   safe_userid(), prompt_confirm(), environment_getaddress(), and the      */
/*   log_*() family without redefining them. Include libzostd.rexx before   */
/*   this file. See the rexx-libzostd README for details.                   */
/*                                                                           */
/* Features: (Stable)                                                        */
/*   v1.0.0                                                                  */
/*     - Comprehensive output debugging                                      */
/*     - Enable Cross-compatibility with TSO, ISPF, UNIX/OMVS (USS), MVS     */
/*                                                                           */
/* See the attached `README.md` file for this project for more information.  */
/*****************************************************************************/

/*---------------------------------------------------------------------------*/

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: SDSF INTERFACE                                                    */
/*___________________________________________________________________________*/
/* Function: SDSF_listpanels                                                 */
/* Purpose: Display all SDSF available panels.                               */
/*                                                                           */
/* Required Arguments: panel - Test whether panel name provided is valid     */
/* Optional Arguments: verbose_flag - Print verbose output                   */
/*                     debug_flag - Print debug information to output stream */
/*                                                                           */
/* Return: standard exit code                                                */
/* Example: call SDSF_ST_interface 'full', userid(), 'NULL', 0, 1, 0         */
/*---------------------------------------------------------------------------*/
SDSF_listpanels:
  parse arg panel, verbose_flag, debug_flag

  use_verbose = validate_flag(verbose_flag)
  if use_verbose = -1 then
  do
    use_verbose = 1
    call log_error 'verbose flag: mode enabled as the result of an error'
  end

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'debug flag: mode enabled as the result of an error'
  end

  /* For completely missing or invalid input, init to 'NULL' */
  if panel = '' | ,
     panel = ' ' | ,
     panel = 'panel' | ,
     length(panel) < 1 | ,
     length(panel) > 5 then
  do
    call log_debug 'Invalid parameter syntax: panel:' panel, use_debug
    panel = 'NULL'
  end

  panel_list.0 = 99
  panel_list.1 = "DA"
  panel_list.2 = "I"
  panel_list.3 = "O"
  panel_list.4 = "H"
  panel_list.5 = "ST"
  panel_list.6 = "JG"
  panel_list.7 = "SYM"
  panel_list.8 = "LOG"
  panel_list.9 = "SR"
  panel_list.10 = "MAS"
  panel_list.11 = "JC"
  panel_list.12 = "SE"
  panel_list.13 = "RES"
  panel_list.14 = "ENC"
  panel_list.15 = "PS"
  panel_list.16 = "SYS"
  panel_list.17 = "ENQ"
  panel_list.18 = "ENQC"
  panel_list.19 = "ENQD"
  panel_list.20 = "DYNX"
  panel_list.21 = "AS"
  panel_list.22 = "INIT"
  panel_list.23 = "CK"
  panel_list.24 = "LNK"
  panel_list.25 = "LPA"
  panel_list.26 = "APF"
  panel_list.27 = "PAG"
  panel_list.28 = "PARM"
  panel_list.29 = "PROC"
  panel_list.30 = "SSI"
  panel_list.31 = "CFC"
  panel_list.32 = "CFS"
  panel_list.33 = "VMAP"
  panel_list.34 = "SMSG"
  panel_list.35 = "SMSV"
  panel_list.36 = "FS"
  panel_list.37 = "CSR"
  panel_list.38 = "GT"
  panel_list.39 = "NA"
  panel_list.40 = "DEV"
  panel_list.41 = "EMCS"
  panel_list.42 = "BPXO"
  panel_list.43 = "LPD"
  panel_list.44 = "XCFM"
  panel_list.45 = "WLM"
  panel_list.46 = "SRVC"
  panel_list.47 = "REPC"
  panel_list.48 = "RGRP"
  panel_list.49 = "WKLD"
  panel_list.50 = "RMA"
  panel_list.51 = "JES"
  panel_list.52 = "DASH"
  panel_list.53 = "JRI"
  panel_list.54 = "JRJ"
  panel_list.55 = "LLS"
  panel_list.56 = "MEM"
  panel_list.57 = "CFD"
  panel_list.58 = "SVC"
  panel_list.59 = "SYSP"
  panel_list.60 = "CS"
  panel_list.61 = "PC"
  panel_list.62 = "AD"
  panel_list.63 = "MFM"
  panel_list.64 = "MFD"
  panel_list.65 = "MFJ"
  panel_list.66 = "RAC"
  panel_list.67 = "ELOG"
  panel_list.68 = "PR"
  panel_list.69 = "PUN"
  panel_list.70 = "RDR"
  panel_list.71 = "PROD"
  panel_list.72 = "LPAR"
  panel_list.73 = "PLEX"
  panel_list.74 = "CF"
  panel_list.75 = "SO"
  panel_list.76 = "SP"
  panel_list.77 = "LINE"
  panel_list.78 = "NODE"
  panel_list.79 = "NS"
  panel_list.80 = "NC"
  panel_list.81 = "RM"
  panel_list.82 = "RACP"
  panel_list.83 = "RACU"
  panel_list.84 = "RACG"
  panel_list.85 = "CFSA"
  panel_list.86 = "XCFA"
  panel_list.87 = "XCFP"
  panel_list.88 = "UCB"
  panel_list.89 = "EDT"
  panel_list.90 = "PPT"
  panel_list.91 = "JRG"
  panel_list.92 = "JRJC"
  panel_list.93 = "SMFO"
  panel_list.94 = "SMFD"
  panel_list.95 = "SMFS"
  panel_list.96 = "DASH"
  panel_list.97 = "ELOG"
  panel_list.98 = "ULOG"
  panel_list.99 = "HELP"

  /* No panel was specified - display list */
  if panel = 'NULL' then
  do
    drop i
    do i = 1 to panel_list.0
      if use_verbose = 1 then say 'Panel:' panel_list.i
      else say panel_list.i
    end

    return GLOBAL.RC_SUCCESS
  end
  else do /* Panel was specified - test if it exists within the list */
    panel = strip(panel)

    drop i
    do i = 1 to panel_list.0
      if panel = panel_list.i then return GLOBAL.RC_SUCCESS
    end
  end

  return GLOBAL.RC_ERROR

/*---------------------------------------------------------------------------*/
/* Function: SDSF_interface                                                  */
/* Purpose: A wrapper interface to retreive data from SDSF panels and        */
/*          and display entries.                                             */
/*                                                                           */
/* Required Arguments: panel - target SDSF panel name                        */
/*                     mode - function mode (help, full)                     */
/*                     uid - filter jobs by user id, passed to SDSF          */
/* Optional Arguments: csv_flag - enable CSV formatted output                */
/*                     keyword - filter data using keyword                   */
/*                     view - specify different formats for printable output */
/*                     verbose_flag - Print verbose output                   */
/*                     debug_flag - Print debug information to output stream */
/*                                                                           */
/* Return: standard exit code                                                */
/* Example: call SDSF_ST_interface 'full', userid(), 'NULL', 0, 1, 0         */
/*---------------------------------------------------------------------------*/
SDSF_interface:
  parse arg panel, mode, uid, keyword, view, csv_flag, verbose_flag, debug_flag

  output_csv = validate_flag(csv_flag)
  if output_csv = -1 then
  do
    output_csv = 1
    call log_error 'CSV flag: mode enabled as the result of an error'
  end

  use_verbose = validate_flag(verbose_flag)
  if use_verbose = -1 then
  do
    use_verbose = 1
    call log_error 'verbose flag: mode enabled as the result of an error'
  end

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'debug flag: mode enabled as the result of an error'
  end

  /* Validate the panel, note that this is also verified in main */
  if panel = '' | ,
     panel = ' ' | ,
     panel = 'panel' | ,
     length(panel) > 5 then
  do
    call log_error 'Invalid panel provided:' panel
  end
  else
do
    call log_debug 'Validated input variable: panel ->' panel, use_debug
  end

  /* Help mode will display data similar to the SDSF 'COLSHELP' */
  if mode = '?' | ,
     mode = 'help' | ,
     mode = 'HELP' | ,
     pos('h', mode) > 0 then
  do
    mode = 'help'
  end
  else
do
    mode = 'full'
  end

  call log_debug 'Mode:' mode, use_debug

  /* 'NULL' should be used to specifically bypass parameter */
  if keyword = '' | ,
     keyword = ' ' | ,
     keyword = 'NULL' | ,
     keyword = 'null' | ,
     keyword = 'keyword' | ,
     keyword = 'KEYWORD' then
  do
    keyword = 'NULL'
    call log_debug 'Keyword was not provided, initialized to "NULL"', ,
                   use_debug
  end
  else
do
    call log_debug 'Keyword parameter set:' keyword, use_debug
  end

  if uid = '' | ,
     uid = ' ' | ,
     uid = 'uid' | ,
     uid = 'NULL' then
  do
    uid = userid()
  end
  else
  do
    if length(uid) > 8 | verify(uid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
    do
      call log_error 'Invalid user ID:' uid
      return GLOBAL.RC_ERROR
    end
  end

  /* 'NULL' should be used to specifically bypass parameter */
  if view = '' | ,
     view = ' ' | ,
     view = 'NULL' | ,
     view = 'null' | ,
     view = 'view' | ,
     view = 'VIEW' then
  do
    view = 'wide' /* condensed/wide (default), expanded/tall */
    call log_debug 'View was not provided, initialized to "NULL"', use_debug
  end
  else
do
    select
      when view = 'condensed' then view = 'wide'
      when view = 'CONDENSED' then view = 'wide'
      when view = 'expanded' then view = 'tall'
      when view = 'EXPANDED' then view = 'TALL'
      when view = 'wide' then view = 'wide'
      when view = 'WIDE' then view = 'wide'
      when view = 'tall' then view = 'tall'
      when view = 'TALL' then view = 'tall'
      otherwise
      do
        call log_error 'Invalid display parameter value specified:' view
        say 'Resorting to default value: "wide"'
        view = 'wide'
      end
    end

    call log_debug 'View parameter set:' view, use_debug
  end

  call log_debug 'User ID:' uid, use_debug
  call log_debug 'Panel set:' panel, use_debug
  call log_debug 'View format:' view, use_debug
  call log_debug 'Initializing SDSF column selector field variables', use_debug

  address TSO "DELSTACK"

  ISFOWNER = uid
  ISFPREFIX = "*" /* Always return all data, and perform local filtering */

  /* DA PANEL (ACTIVE USERS) */
  if panel = 'DA' | panel = 'da' then
  do
    ISFCOLS = "JNAME STEPN PROCS JOBID",
              "OWNERID JCLASS POS DP",
              "REAL PAGING EXCPRT CPUPR",
              "ASID ASIDX EXCP CPU",
              "SWAPR DOMAIN STATUS SYSNAME",
              "SPAGING SCPU WORKLOAD SRVCLASS",
              "PERIOD RESGROUP SERVER QUIESCE",
              "ECPU ECPUPR CPUCRIT STORCRIT",
              "RPTCLASS MEMLIMIT TRANACT TRANRES",
              "SPIN SECLABEL GCPTIME ZAAPTIME",
              "ZAAPCPTM GCPUSE ZAAPUSE SZAAP",
              "SZIIP PROMOTED JTYPE ZAAPNTIM",
              "ZIIPTIME ZIIPCPTM ZIIPNTIM ZIIPUSE",
              "SLCPU IOPRIOGRP JOBCORR TRESGROUP",
              "ESRB CPULIMIT REUS SYSLEVEL",
              "XCFGROUP SSNAME PAGAUX STDATE",
              "ELAPSED OUTTIME BOOSTENABLED JNUM"
  end

  /* I PANEL (INPUT QUEUE) */
  if panel = 'I' | panel = 'i' then
  do
    ISFCOLS = "JNAME JOBID OWNERID JPRIO",
              "JCLASS POS PRTDEST ROUTE",
              "NODE SYSAFF ACTSYS STATUS",
              "SECLABEL TGNUM TGPCT ORIGNODE",
              "EXECNODE DEVID SRVCLS WLMPOS",
              "SCHENV DELAY SSMODE SPIN",
              "PHASENAME PHASE JTYPE DELAYRSN",
              "JOBCORR ASID ASIDX SYSNAME",
              "JOBGROUP JOBGRPID JOBSET JGSTATUS",
              "FLUSHACT HOLDUNTIL STARTBY WITH",
              "BEFOREJOB BEFOREJID AFTERJOB AFTERJID",
              "SCHDELAY NETONHOLD NETCNHOLD NETNORM",
              "NETABNORM NETNRCMP NETABCMP NETOPHOLD",
              "BERTNUM JOENUM JOEBERTNUM DUBIOUS",
              "JOBCRDATE RESGROUP JESCANCEL ROOMN",
              "PNAME ACCTN NOTIFY ISYSID",
              "TIMER DATER ESYSID TIMEE",
              "DATEE ICARDS MCLASS TSREC",
              "SUBGROUP SUBUSER DATETIMER DATETIMEE",
              "EMAIL JNUM JOBACCT1 JOBACCT2",
              "JOBACCT3 JOBACCT4 JOBACCT5 GRPNUM"
  end

  /* O PANEL (OUTPUT QUEUE) */
  if panel = 'O' | panel = 'o' then
  do
    ISFCOLS = "JNAME JOBID OWNERID DPRIO",
              "OCLASS FORMS DESTN RECCNT",
              "RECPRT PAGECNT PAGEPRT DEVID",
              "STATUS SECLABEL DSYSID DEST",
              "NODE OGNAME OGID OGID2",
              "JPRIO FCBID UCSID WTRID",
              "FLASHID BURST PRMODE OUTDISP",
              "DSDATE OHREASON OHRSNTXT OFFDEVS",
              "RETCODE JTYPE JOBCORR BERTNUM",
              "JOBCRDATE RESGROUP MAXCC ROOMN",
              "PNAME ACCTN NOTIFY ISYSID",
              "TIMER DATER ESYSID TIMEE",
              "DATEE TIMEN DATEN ICARDS",
              "JCLASS MCLASS SUBGROUP DATETIMER",
              "DATETIMEE DATETIMEN JNUM JOBACCT1",
              "JOBACCT2 JOBACCT3 JOBACCT4 JOBACCT5"
  end

  /* H PANEL (HELD OUTPUT QUEUE) */
  if panel = 'H' | panel = 'h' then
  do
    ISFCOLS = "JNAME JOBID OWNERID DPRIO",
              "OCLASS OUTDISP DESTN RECCNT",
              "PAGECNT FORMS FCBID STATUS",
              "UCSID WTRID FLASHID BURST",
              "PRMODE DEST NODE SECLABEL",
              "OGNAME OGID OGID2 JPRIO",
              "DSDATE OHREASON OHRSNTXT DEVID",
              "DSYSID OFFDEVS RETCODE JTYPE",
              "JOBCORR BERTNUM JOBCRDATE RESGROUP",
              "MAXCC ROOMN PNAME ACCTN",
              "NOTIFY ISYSID TIMER DATER",
              "ESYSID TIMEE DATEE TIMEN",
              "DATEN ICARDS JCLASS MCLASS",
              "SUBGROUP DATETIMER DATETIMEE DATETIMEN",
              "JNUM JOBACCT1 JOBACCT2 JOBACCT3",
              "JOBACCT4 JOBACCT5"
  end

  if panel = 'ST' | panel = 'st' then
  do
    ISFCOLS = "JNAME JOBID OWNERID JPRIO",
              "QUEUE JCLASS POS SYSAFF",
              "ACTSYS STATUS PRTDEST SECLABEL",
              "TGNUM TGPCT ORIGNODE EXECNODE",
              "DEVID OFFDEVS RETCODE SRVCLS",
              "WLMPOS SCHENV DELAY SSMODE",
              "SPIN PHASENAME PHASE JTYPE",
              "DELAYRSN JOBCORR ASID ASIDX",
              "SYSNAME JOBGROUP JOBGRPID JOBSET",
              "JGSTATUS FLUSHACT HOLDUNTIL STARTBY",
              "WITH BEFOREJOB BEFOREJID AFTERJOB",
              "AFTERJID SCHDELAY NETONHOLD NETCNHOLD",
              "NETNORM NETABNORM NETNRCMP NETABCMP",
              "NETOPHOLD BERTNUM JOENUM JOEBERTNUM",
              "DUBIOUS JOBCRDATE RESGROUP MAXCC",
              "JESCANCEL ACCTN NOTIFY ISYSID",
              "TIMER DATER ESYSID TIMEE",
              "DATEE TIMEN DATEN ICARDS",
              "MCLASS TSREC SUBGROUP SUBUSER",
              "DATETIMER DATETIMEE DATETIMEN EMAIL",
              "JNUM  DEST NODE JOBACCT1",
              "JOBACCT2 JOBACCT3 JOBACCT4 JOBACCT5",
              "GRPNUM"
  end

  /* JG PANEL (JOB GROUPS) */
  if panel = 'JG' | panel = 'jg' then
  do
    ISFCOLS = "JOBGROUP JOBGRPID OWNER STATUS",
              "CRETCODE SYSAFF SCHENV ERRSTAT",
              "ERRCOND ONERR SECLABEL MAXCC"
  end

  /* SYM PANEL (SYSTEM SYMBOLS) */
  if panel = 'SYM' | panel = 'sym' then
  do
    ISFCOLS = "SYMBOL VALUE TYPE SYSNAME",
              "SYSLEVEL IEASYM"
  end

  /* SR PANEL (SYSTEM REQUESTS) */
  if panel = 'SR' | panel = 'sr' then
  do
    ISFCOLS = "REPLYID SYSNAME JNAME MSGTEXT",
              "JOBID DATEE TIMEE CONSOLE",
              "ROUTECD DESC MSGTYPE QUEUE",
              "AUTOREPLY AUTODELAY AUTOTIME AUTOTEXT",
              "ELAPSED"
  end

  /* MAS PANEL (MEMBERS IN THE MAS) */
  if panel = 'MAS' | panel = 'mas' then
  do
    ISFCOLS = "NAME STATUS SYSID PREVCKPT",
              "CKPTHOLD ACTHOLD DORMANCY ACTDORM",
              "SYNCTOL SYSMODE RSYSID SYSNAME",
              "VERSION LASTCKPT COMCHAR JESNAME",
              "SLEVEL BOSS GLOBAL COMMAND",
              "TYPE DATEE LASTGCON PTRACK",
              "STRACK WTOLIM WTOINT PCSALIM",
              "PAUXLIM PFIXED USRPAGE SELMNAME",
              "SPARTN MSGPRF MSGDEST CONSTAT",
              "ATTSTAT CKPTLEV ALERT"
  end

  /* JC PANEL (JOB CLASSES) */
  if panel = 'JC' | panel = 'jc' then
  do
    ISFCOLS = "JOBCL JSTATUS MEMBER GROUP",
              "JMODE WAITCNT XEQCNT HOLDCNT",
              "JCODISP QHELD JHOLD XBM",
              "JCLIM TDEPTH JPGN JAUTH",
              "BLP COMMAND JLOG MSGLEVEL",
              "OUTPUT PROCLIB REGION SWA",
              "TIME ACCT COPY JOURNAL",
              "PGMRNAME RESTART SCAN IEFUJP",
              "IEFUSO TYPE6 TYPE26 CONDPURG",
              "JMCLASS SCHENJC JESLOG XBMPROC",
              "DUPJOB SDEPTH PARTNAM PRITRK",
              "SECTRK PRIO JOBRC CLACTIVE",
              "SYSSYM DSENQSHR PROMORT GDGBIAS",
              "SYSNAME SELMODE DESC JESCANCEL",
              "PROCNAME"
  end

  /* SE PANEL (SCHEDULING ENVIRONMENTS) */
  if panel = 'SE' | panel = 'se' then
  do
    ISFCOLS = "SCHENV DESCRIPT SYSTEMS"
  end

  /* RES PANEL (WLM RESOURCES) */
  if panel = 'WLM' | panel = 'wlm' then
  do
    ISFCOLS = "RESOURCE REQSTATE SYS1 SYS2",
              "SYS3 SYS4 SYS5 SYS6",
              "SYS7 SYS8 SYS9 SYS10",
              "SYS11 SYS12 SYS13 SYS14",
              "SYS15 SYS16 SYS17 SYS18",
              "SYS19"
  end

  /* ENC PANEL (ENCLAVES) */
  if panel = 'ENC' | panel = 'enc' then
  do
    ISFCOLS = "NAME SSTYPE STATUS ESRVCLS",
              "PERIOD PGN RPTCLS RESGROUP",
              "CPU OWNSYS JNAME ASID",
              "ASIDX ORIGINAL ESCOPE TYPE",
              "WORKLOAD QUIESCE SYSLEVEL SYSNAME",
              "SUBSYS ZAAPTIME ZAAPCPTM ZIIPTIME",
              "ZIIPCPTM PROMOTED ZAAPNTIM ZIIPNTIM",
              "CPUCRIT ARRTIME ARRINTV IOPRIOGRP",
              "USERID TRESGROUP SCOPE"
  end

  /* PS PANEL (PROCESSES) */
  if panel = 'PS' | panel = 'ps' then
  do
    ISFCOLS = "JNAME JOBID STATUS OWNERID",
              "STATE CPU PID PPID",
              "ASID ASIDX LATCHPID COMMAND",
              "SERVER TYPE ACTFILES MAXFILES",
              "TIMEE DATEE SYSLEVEL SYSNAME",
              "SECLABEL DATETIMEE ZIIPTIME RUID",
              "EUID"
  end

  /* SYS PANEL (System Information) */
  if panel = 'SYS' | panel = 'sys' then
  do
    ISFCOLS = "SYSNAME SYSLEVEL CPUPRSIO AUXPCT CSAPCT",
              "SQAPCT ECSAPCT ESQAPCT UIC SPOOLPCT CADSPCT",
              "PAGERATE REAL REALAFC REALAFCB FIXPCT FIXBPCT",
              "MAXASID FREEASID BADASID STCNUM TSUNUM JOBNUM",
              "WTORNUM SYSPLEX LPAR VMUSER JESNAME JESNODE",
              "SMF IPLVOL IPLUNIT IPLDATE IPLTYPE IPLDAYS",
              "LOADPARM CVTVERID LOADDSN LOADUNIT IEASYS",
              "IEASYM GRS HWNAME CPC MSU SYSMSU AVGMSU",
              "CPUNUM ZAAPNUM ZIIPNUM OSCONFIG EDT NUCLST",
              "IEANUC IODFDSN IODFDATE CATDSN CATVOL MLA",
              "CATTYPE NETID SSCP STATDATE IPLCUNIT IODFUNIT",
              "IODFCUNIT JESTYPE TZOFFSET HCSUCCESS HCSEVLOW",
              "HCSEVMEDIUM HCSEVHIGH BOOST BOOSTTYPE",
              "BOOSTCLASS BOOSTREQ BOOSTDATE BOOSTINT",
              "DMEMSYS DMEM DMEMPCT REALPCT UUID VALIDBOOT"
  end

  /* ENQ PANEL (ENQUEUES) */
  if panel = 'ENQ' | panel = 'enq' then
  do
    ISFCOLS = "MINOR MAJOR REQTYPE JOBNAME",
              "ASID ASIDX LEVEL SMC",
              "SCOPE STATUS OWNERS WAITERS",
              "WAITEXC WAITSHR UNIT USERDATA",
              "REQTIME ENQTOKEN RNAMEL SYSNAME"
  end

  /* ENQC PANEL (ENQUEUE CONTENTION) */
  if panel = 'ENQC' | panel = 'enqc' then
  do
    ISFCOLS = "MINOR MAJOR REQTYPE JOBNAME",
              "ASID ASIDX LEVEL SMC",
              "SCOPE STATUS OWNERS WAITERS",
              "WAITEXC WAITSHR UNIT USERDATA",
              "REQTIME ENQTOKEN RNAMEL SYSNAME"
  end

  /* ENQD PANEL (ENQUEUED DATA SETS) */
  if panel = 'ENQD' | panel = 'enqd' then
  do
    ISFCOLS = "MINOR MAJOR REQTYPE JOBNAME",
              "ASID ASIDX LEVEL SMC",
              "SCOPE STATUS OWNERS WAITERS",
              "WAITEXC WAITSHR UNIT USERDATA",
              "REQTIME ENQTOKEN RNAMEL SYSNAME"
  end

  /* DYNX PANEL (DYNAMIC EXITS) */
  if panel = 'DYNX' | panel = 'dynx' then
  do
    ISFCOLS = "EXITNAME SEQ MODNAME ACTIVE",
              "FASTPATH MODEPA MODLOADPT MODSIZE",
              "JNAME STOKEN ABENDNUM ABENDCON",
              "SEQMAX SYSNAME SYSLEVEL TYPE",
              "ABENDSLEFT"
  end

  /* AS PANEL (ADDRESS SPACE MEMORY) */
  if panel = 'AS' | panel = 'as' then
  do
    ISFCOLS = "JNAME ASIDX REAL FIXED",
              "CSA CSAPCT ECSA ECSAPCT",
              "SQA SQAPCT ESQA ESQAPCT",
              "AUX MEMLIMIT MOBJNUM MOBJ",
              "MOBJHWM HVCOMNUM HVCOM HVCOMHWM",
              "SHRMONUM SHRMO SHRMOHWM FIXEDB",
              "STEPN PROCS JOBID OWNERID",
              "POS SWAPR JTYPE ASID",
              "SUBSYS SYSNAME SYSLEVEL SCSAPCT",
              "SECSAPCT SSQAPCT SESQAPCT AUXPCT",
              "REALAFC PRIV PRIVUSE PRIVPCT",
              "EPRIV EPRIVUSE EPRIVPCT AUXSCM",
              "MOBJREAL MOBJAUX STDATE DMEM",
              "DMEMPCT MEMLIMSRC REAL2GB ELAPSED"
  end

  /* INIT PANEL (INITIATORS) */
  if panel = 'INIT' | panel = 'init' then
  do
    ISFCOLS = "INTNAME STATUS ICLASS JNAME",
              "STEPN PROCS JOBID JCLASS",
              "ASID ASIDX OWNERID SYSNAME",
              "DSYSID JESNAME JESLEVEL SECLABEL",
              "SRVCLASS IMODE GROUP RESTYPE",
              "ICLASS1 ICLASS2 ICLASS3 ICLASS4",
              "ICLASS5 ICLASS6 ICLASS7 ICLASS8",
              "INTNUM JTYPE JNUM"
  end

  /* CK PANEL (HEALTH CHECKER) */
  if panel = 'CK' | panel = 'ck' then
  do
    ISFCOLS = "NAME OWNER STATE STATUS",
              "RESULT DIAG1 DIAG2 DIAGFROM",
              "GLOBAL GLOBALSYS EXCOUNT COUNT",
              "FAIL SEVERITY SEVCODE WTOTYPE",
              "MODIFIED POLSTAT WTONUM NUMCAT",
              "CATEGORY CATEGORY2 CATEGORY3 CATEGORY4",
              "EXITNAME MODNAME MSGNAME USERDATE",
              "DEFDATE DEBUG DATEE INTERVAL",
              "SCHDATE SCHINT LOGDATE DELDATE",
              "PROCNAME STCID REASON UPDREAS",
              "PARMLEN PARM SYSLEVEL SYSNAME",
              "EINTERVAL EXECNAME LOCALE ORIGIN",
              "VERBOSE REXXIN REXXOUT LOGSTREAM",
              "REXXHLQ CATEGORY5 CATEGORY6 CATEGORY7",
              "CATEGORY8 CATEGORY9 CATEGORY10 CATEGORY11",
              "CATEGORY12 CATEGORY13 CATEGORY14 CATEGORY15",
              "CATEGORY16"
  end

  /* LNK PANEL (LINK LIST DATA SETS) */
  if panel = 'LNK' | panel = 'lnk' then
  do
    ISFCOLS = "DSNAME SEQ VOLSER BLKSIZE",
              "EXTENT SMS APF LRECL",
              "DSORG RECFM CRDATE REFDATE",
              "SETNAME SYSNAME SYSLEVEL"
  end

  /* LPA PANEL (LINK PACK DATA SETS) */
  if panel = 'LPA' | panel = 'lpa' then
  do
    ISFCOLS = "DSNAME SEQ VOLSER BLKSIZE",
              "EXTENT SMS APF LRECL",
              "DSORG RECFM CRDATE REFDATE",
              "SYSNAME SYSLEVEL"
  end

  /* APF PANEL (APF DATA SETS) */
  if panel = 'APF' | panel = 'apf' then
  do
    ISFCOLS = "DSNAME SEQ VOLSER STATUS",
              "BLKSIZE EXTENT SMS LRECL",
              "DSORG RECFM DEFVOL CRDATE",
              "REFDATE SYSNAME SYSLEVEL"
  end

  /* PAG PANEL (PAGE DATA SETS) */
  if panel = 'PAG' | panel = 'pag' then
  do
    ISFCOLS = "DSNAME TYPE SLOTS USENUM",
              "USEPCT VOLSER STATUS VIO",
              "TOTERRS SYSNAME SYSLEVEL UNIT",
              "DEVNAME CUNAME SUBCHAN"
  end

  /* PARM PANEL (PARMLIB DATA SETS) */
  if panel = 'PARM' | panel = 'parm' then
  do
    ISFCOLS = "DSNAME SEQ VOLSER BLKSIZE",
              "EXTENT SMS LRECL DSORG",
              "RECFM CRDATE REFDATE SYSNAME",
              "SYSLEVEL"
  end

  /* PROC PANEL (PROCLIB DATA SETS) */
  if panel = 'PROC' | panel = 'proc' then
  do
    ISFCOLS = "DDNAME SEQ DSNAME VOLSER",
              "DEFVOL STATUS TSO STC",
              "STATIC BLKSIZE EXTENT SMS",
              "LRECL DSORG RECFM CRDATE",
              "REFDATE SEQMAX USECOUNT PATH"
  end

  /* SSI PANEL (SUBSYSTEM INFORMATION) */
  if panel = 'SSI' | panel = 'ssi' then
  do
    ISFCOLS = "NAME NAMEX TYPE STATUS",
              "PRIMARY DYNAMIC SETSSI EVENTRTN",
              "SSCT SSCTSUSE SSCTSUS2 SSVT",
              "FC04 FC08 FC09 FC10",
              "FC14 FC50 FC54 FC58",
              "FC78 SEQ SYSNAME SYSLEVEL"
  end

  /* CFC PANEL (CF CONNECTIONS) */
  if panel = 'CFC' | panel = 'cfc' then
  do
    ISFCOLS = "CONNAME CONSTATE STRNAME STRTYPE",
              "STATUS JNAME ASIDX SYSNAME",
              "CONDISP CONID VERSION CFLEVEL",
              "CONNDATA DISCDATA POLICY CFNAME",
              "CFNUM CTOKEN LEVEL STOKEN",
              "CONFLAGS SYSNUM SYSSEQ ASID"
  end

  /* CFS PANEL (CF STRUCTURES) */
  if panel = 'CFS' | panel = 'cfs' then
  do
    ISFCOLS = "STRNAME STRTYPE STATUS DISP",
              "SIZE SIZEPCT USERNUM LISTNUM",
              "ENTPCT ELEMPCT ENTUSED ENTTOT",
              "ENTCHG ENTCPCT ELEMUSED ELEMTOT",
              "ELEMCHG ELEMCPCT LOCKNUM VERSION",
              "DUPLEX ALLOWAA ALLOWRA FULLTHRESH",
              "REBLDPCT POLSIZE INITSIZE MINSIZE",
              "MAXSIZE POLNAME CFNAME ENCRYPT",
              "ENCRTYPE MAXCONN"
  end

  /* VMAP PANEL (VIRTUAL STORAGE MAP) */
  if panel = 'VMAP' | panel = 'vmap' then
  do
    ISFCOLS = "NAME START END SIZE",
              "ALLOC ALLOCPCT ALLOCHWM ALLOCHWMPCT",
              "SEQ SYSNAME SYSLEVEL"
  end

  /* SMSG PANEL (SMS STORAGE GROUPS) */
  if panel = 'SMSG' | panel = 'smsg' then
  do
    ISFCOLS = "STORGRP TYPE STATUS TOTAL",
              "USEDPCT FREE LFREE NUMVOL",
              "NUMONLINE NUMOFFLINE NUMENABLE NUMDISABLE",
              "NUMQUIESCE USERID CHGDATE DESC",
              "SYSNAME SYSLEVEL USED"
  end

  /* SMSV PANEL (SMS VOLUMES) */
  if panel = 'SMSV' | panel = 'smsv' then
  do
    ISFCOLS = "VOLSER STATUS TOTAL USEDPCT",
              "FREE LFREE DEVSTAT UNIT",
              "STORGRP USERID SYSNAME SYSLEVEL",
              "USED"
  end

  /* FS PANEL (FILE SYSTEMS) */
  if panel = 'FS' | panel = 'fs' then
  do
    ISFCOLS = "DEVICE PATH TYPE MODE",
              "OWNER DSNAME STATUS STATUSNUM",
              "AUTOMOVE CLIENT LATCHNUM MOUNTTIME",
              "MOUNTPARM QSYSNAME QJOBNAME QPID",
              "DEVICENUM SYSNAME SYSLEVEL TSPACE",
              "USPACE USEDPCT SETUID"
  end

  /* CSR PANEL (COMMON STORAGE REMAINING) */
  if panel = 'CSR' | panel = 'csr' then
  do
    ISFCOLS = "JNAME JOBID ASID ASIDX",
              "CSA CSAPCT SQA SQAPCT",
              "ECSA ECSAPCT ESQA ESQAPCT",
              "DATE SCSAPCT SECSAPCT SSQAPCT",
              "SESQAPCT AUXPCT REALAFC SYSNAME",
              "SYSLEVEL HVCOM"
  end

  /* GT PANEL (GENERIC TRACKER) */
  if panel = 'GT' | panel = 'gt' then
  do
    ISFCOLS = "OWNER SOURCE PROGRAM PROGOFS",
              "EVENTDESC EVENTDATA EVENTJOB HOMEJOB",
              "EVENTASID HOMEASID AUTH COUNT",
              "FIRST SPATHLEN SOURCEPATH PPATHLEN",
              "PROGRAMPATH SYSNAME SYSLEVEL"
  end

  /* NA PANEL (NETWORK ACTIVITY) */
  if panel = 'NA' | panel = 'na' then
  do
    ISFCOLS = "JNAME STATUS IPADDR PORT",
              "INBUFSZ OUTBUFSZ EXCPCT BYTESIN",
              "BYTESOUT APPL LUNAME CLIENT",
              "APPLDATA STACK ASID ASIDX",
              "RESID STIME LASTTIME SYSNAME",
              "SYSLEVEL IPADDRLOCAL PORTLOCAL"
  end

  /* DEV PANEL (DEVICE ACTIVITY) */
  if panel = 'DEV' | panel = 'dev' then
  do
    ISFCOLS = "VOLSER UNIT STORGRP IOINTENS",
              "QINTENS SSCHRATE RESPONSE IOSQ",
              "CONNECT DISCONN PENDING UTILPCT",
              "RESVPCT PAVNUM SYSNAME SYSLEVEL",
              "SS SSUNIT"
  end

  /* EMCS PANEL (EXTENDED CONSOLES) */
  if panel = 'EMCS' | panel = 'emcs' then
  do
    ISFCOLS = "NAME STATUS KEY JNAME",
              "JOBID QDEPTH QLIMIT QALERTPCT",
              "DSPSIZE DSPMAX ASID ASIDX",
              "TERMID AUTH LEVEL CONSID",
              "CMDSYS AUTOACT MONITOR DOM",
              "HC AUTO INTIDS UNKNIDS",
              "PD SYSCONS MSCOPE ROUTCDE",
              "ROUTCDEX SYSNAME SYSLEVEL"
  end

  /* BPXO PANEL (OMVS OPTIONS) */
  if panel = 'BPXO' | panel = 'bpxo' then
  do
    ISFCOLS = "NAME NUMVALUE VALUE STATUS",
              "SYSNAME SYSLEVEL"
  end

  /* LPD PANEL (LINK PACK DIRECTORY) */
  if panel = 'LPD' | panel = 'lpd' then
  do
    ISFCOLS = "MODNAME MAJOR MODEPA MODLOADPT",
              "LOCATION MODSIZE TYPE AUTHCOD",
              "AMODE APF SEQ SYSNAME",
              "SYSLEVEL"
  end

  /* XCFM PANEL (XCF GROUPS AND MEMBERS) */
  if panel = 'XCFM' | panel = 'xcfm' then
  do
    ISFCOLS = "NAME MEMBER STATUS SYSNAME",
              "JNAME STALLED SENDCNT RECVCNT",
              "FUNCTION CANRECV CANREPLY GT61KMSG",
              "CRITICAL MEMASSOC TERMLEVEL INTERVAL",
              "STATDATE DEFDATE DEACTDATE USERDATA",
              "USERSTATE"
  end

  /* WLM PANEL (WLM POLICY DATA) */
  if panel = 'WLM' | panel = 'wlm' then
  do
    ISFCOLS = "NAME VALUE DATEVALUE"
  end

  /* SRVC PANEL (SERVICE CLASSES) */
  if panel = 'SRVC' | panel = 'srvc' then
  do
    ISFCOLS = "NAME RESGROUP PERIOD DESC",
              "DURATION IMPORTANCE CPUCRIT STORPROT",
              "IOPRIO HONORPRIO MAXPERIOD WORKLOAD",
              "GOAL TRANSS ASIDSS ENCSS",
              "SYSH CRUSER CRDATE UPDUSER",
              "UPDDATE POLNAME POLDESC"
  end

  /* REPC PANEL (WLM REPORT CLASSES) */
  if panel = 'REPC' | panel = 'repc' then
  do
    ISFCOLS = "NAME DESC POLNAME POLDESC",
              "POLACTDATE CRUSER CRDATE UPDUSER",
              "UPDDATE SYSNAME SYSLEVEL TENANT",
              "TENANTNAME"
  end

  /* RGRP PANEL (WLM RESOURCE GROUPS) */
  if panel = 'RGRP' | panel = 'rgrp' then
  do
    ISFCOLS = "NAME DESC POLNAME MINSU",
              "MAXSU MINLPARPCT MAXLPARPCT MINCPUPCT",
              "MAXCPUPCT MINMSUHR MAXMSUHR MEMLIMIT",
              "POLDESC POLACTDATE CRUSER CRDATE",
              "UPDUSER UPDDATE SYSNAME SYSLEVEL",
              "TENANT"
  end

  /* WKLD PANEL (WLM WORKLOADS) */
  if panel = 'WKLD' | panel = 'wkld' then
  do
    ISFCOLS = "NAME DESC POLNAME POLDESC",
              "POLACTDATE CRUSER CRDATE UPDUSER",
              "UPDDATE SYSNAME SYSLEVEL"
  end

  /* RMA PANEL (RESOURCE MONITOR ALERTS) */
  if panel = 'RMA' | panel = 'rma' then
  do
    ISFCOLS = "TYPE MEMBER MSGLINE1 MSGLINE2",
              "MSGLINE3 MSGLINE4 MSGTIME CRITICAL",
              "JESNAME SYSNAME SYSLEVEL"
  end

  /* JES PANEL (JOB ENTRY SUBSYSTEMS) */
  if panel = 'JES' | panel = 'jes' then
  do
    ISFCOLS = "JESNAME JESTYPE PRIMARY MEMBER",
              "EMERGENCY COMCHAR GLOBAL NODE",
              "XCFGROUP STATUS SERVICE VERSION",
              "SSCT SYSNAME SYSLEVEL CKPTLEV"
  end

  /* DASH PANEL (DASHBOARD) */
  if panel = 'DASH' | panel = 'dash' then
  do
    ISFCOLS = "ATTRIBUTE VALUE METRIC MEASURE"
  end

  /* JRI PANEL (JES RESOURCE INFORMATION) */
  if panel = 'JRI' | panel = 'jri' then
  do
    ISFCOLS = "NAME RESSHORT NPRIVSHORT NPRIVMAX",
              "NPRIVUSE NPRIVPCT NPRIVEXH WARNPCT",
              "PRIVSUP RPRIVSUP PRIVMAX PRIVUSE",
              "PRIVPCT EXHAUST SMALLENV RESDESC",
              "SAMPTIME JESNAME SYSNAME SYSLEVEL"
  end

  /* JRJ PANEL (JES RESOURCE BY JOB) */
  if panel = 'JRJ' | panel = 'jrj' then
  do
    ISFCOLS = "JNAME JOBID NAME USE",
              "USEPCT USERATE NPRIVMAX SAMPTIME",
              "MEMBER JESNAME SYSNAME SYSLEVEL"
  end

  /* LLS PANEL (LINK LIST SETS) */
  if panel = 'LLS' | panel = 'lls' then
  do
    ISFCOLS = "SETNAME STATUS NUMASID NUMDATASETS",
              "LLA SEQ SYSNAME SYSLEVEL"
  end

  /* MEM PANEL (MEMORY CONTENTS) */
  if panel = 'MEM' | panel = 'mem' then
  do
    ISFCOLS = "ADDRESS OFFSET CONTENTS EBCDIC",
              "KEY FPROT ASCII JNAME",
              "ASID ASIDX SYSNAME SYSLEVEL"
  end

  /* CFD PANEL (COUPLE DATA SETS) */
  if panel = 'CFD' | panel = 'cfd' then
  do
    ISFCOLS = "DSNAME FUNCTION TYPE VOLSER",
              "DEVICENUM ALLOCTIME MAXSYS MAXGRP",
              "MAXMEM PEAKGRP PEAKMEM"
  end

  /* SVC PANEL (SVC ROUTINES) */
  if panel = 'SVC' | panel = 'svc' then
  do
    ISFCOLS = "NUM NUMX ESRCODE MODULE",
              "MACRO EPA LOCATION AMODE",
              "TYPE APF ESR MAXESR",
              "ASF AR UP NP",
              "LOCKS UPDCNT UPDMETH UPDDATE",
              "OLDMOD OLDEPA OLDTYPE OLDAPF",
              "OLDASF OLDAR OLDNP OLDLOCKS",
              "RETADDR SYSNAME SYSLEVEL"
  end

  /* SYSP PANEL (SYSTEM PARAMETERS) */
  if panel = 'SYSP' | panel = 'sysp' then
  do
    ISFCOLS = "PARM VALUE MEMBER REFNAME",
              "SYSNAME DESCRIPT SYSLEVEL"
  end

  /* CS PANEL (COMMON STORAGE SUBPOOLS) */
  if panel = 'CS' | panel = 'cs' then
  do
    ISFCOLS = "SUBPOOL KEY BBLKS BALLOC",
              "BUSED BFREE BORPHAN ABLKS",
              "AALLOC AUSED AFREE AORPHAN",
              "TYPE FPROT FIXED SELECTKEY",
              "SYSNAME SYSLEVEL"
  end

  /* PC PANEL (PC ROUTINES) */
  if panel = 'PC' | panel = 'pc' then
  do
    ISFCOLS = "PCNUM MODULE EPA DESC",
              "EXECKEY SSWITCH AMODE ASC",
              "TYPE MODE SEQNUM LATENTPARM",
              "AKM EKM PKM EAX",
              "SASN JNAME ASID LOCATION",
              "SYSNAME SYSLEVEL"
  end

  /* AD PANEL (ADDRESS SPACE DIAGNOSTIC) */
  if panel = 'AD' | panel = 'ad' then
  do
    ISFCOLS = "JNAME ASIDX STEPN PROCS",
              "JOBID OWNERID ASCB ASSB",
              "ASXB TCB OUCB JSAB",
              "POS SWAPR JTYPE ASID",
              "SUBSYS CVT ECVT SYSNAME",
              "SYSLEVEL RAX RAX64 STDATE",
              "ELAPSED STOKEN"
  end

  /* MFM PANEL (MODULE FETCH STATISTICS) */
  if panel = 'MFM' | panel = 'mfm' then
  do
    ISFCOLS = "MODULE FETCH TYPE SIZE",
              "AVGDASD MAXDASD AVGVLF MAXVLF",
              "DSNAME APF AUTHCOD AMODE",
              "RMODE RENT REUS FETCHDASD",
              "LASTDASD FIRSTDASD FETCHVLF LASTVLF",
              "FIRSTVLF BYDCB GLOBAL DIRLOAD",
              "SYSNAME SYSLEVEL"
  end

  /* MFD PANEL (MODULE FETCH DATA SETS) */
  if panel = 'MFD' | panel = 'mfd' then
  do
    ISFCOLS = "DSNAME FETCH AVGDASD MAXDASD",
              "AVGVLF MAXVLF FETCHDASD LASTDASD",
              "FIRSTDASD FETCHVLF LASTVLF FIRSTVLF",
              "SYSNAME SYSLEVEL"
  end

  /* MFJ PANEL (MODULE FETCH JOBNAMES) */
  if panel = 'MFJ' | panel = 'mfj' then
  do
    ISFCOLS = "JNAME MODULE FETCH AVGDASD",
              "MAXDASD AVGVLF MAXVLF ASIDX",
              "DSNAME FETCHDASD LASTDASD FIRSTDASD",
              "FETCHVLF LASTVLF FIRSTVLF BYDCB",
              "GLOBAL DIRLOAD SYSNAME SYSLEVEL",
              "STOKEN"
  end

  /* RAC PANEL (RACF CLASSES) */
  if panel = 'RAC' | panel = 'rac' then
  do
    ISFCOLS = "NAME XREF ACTIVE DYNAMIC",
              "MAXLEN DEFAULTRC RACLIST GROUP",
              "UACC OPERATIONS GENLIST SIGNAL",
              "SECLABEL IBM POSIT KEYQUAL",
              "MAC MIXED FIRST OTHER",
              "ORIGLEN PROFILE SYSNAME SYSLEVEL"
  end

  /* ELOG PANEL (EVENT LOG) */
  if panel = 'ELOG' | panel = 'elog' then
  do
    ISFCOLS = "NAME SYSNAME DATEE DESC",
              "CATEGORY SEVERITY SEVLEVEL TYPE",
              "RECNUM SUBTYPE SYSPLEX JNAME",
              "JOBID OWNER EVENTDATA SYSLEVEL",
              "SINCE"
  end

  /* PR PANEL (PRINTERS) */
  if panel = 'PR' | panel = 'pr' then
  do
    ISPFCOLS = "DEVNAME STATUS GROUP SFORMS",
               "SCLASS JNAME JOBID OWNERID",
               "RECCNT RECPRT PAGECNT PAGEPRT",
               "JPRIO DPRIO OCLASS SECLABEL",
               "FORMS FCBID UCSID WTRID",
               "FLASHID DESTN BURST SEP",
               "SEPDS PRMODE SFCBID SUCSID",
               "SWTRID SFLASHID PRTWS SBURST",
               "SPRMODE1 SPRMODE2 SDESTN1 SDESTN2",
               "SDESTN3 SDESTN4 SJOBNAME SOWNER",
               "SRANGE SEPMK NPRO MODE",
               "CKPTLINE CKPTREC CKPTPAGE CKPTSEC",
               "CKPTMODE CPYMOD UNIT PSEL",
               "OGNAME LINELIM PAGELIM DEVFCB",
               "PSETUP COPYMARK PAUSE PSPACE",
               "PTRACE SEPCHARS UCSVERFY FSSNAME",
               "FSSPROC FSATRACE SYSNAME DSYSID",
               "JESNAME JESLEVEL DEVSECLB JTYPE",
               "OGID1 OGID2 DSPNAME DEVTYPE",
               "LINELIML LINELIMH PAGELIML PAGELIMH",
               "DGRPY DYNAMIC OPACTLOG CGS",
               "BURSTPAGE PDEFAULT COPIES CLEAR",
               "TRC ASIS CCTL CMPCT",
               "COMP COMPAC FCBLOAD LRECL",
               "SUSPEND SELECT SFORM2 PTRANS",
               "TRKCELL NEWPAGE HONORTRC SVOL",
               "SVOL2 SVOL3 SVOL4 CHAR1",
               "CHAR2 CHAR3 CHAR4 FSASYSNM",
               "HFCB HCHARS HUCS HCPYMOD",
               "HFLASH HBURST HFORMS JNUM",
               "SPRMODE3 SPRMODE4 SFORM3 SFORM4",
               "SFORM5 SFORM6 SFORM7 SFORM8",
               "SNODE1 SNODE2 SNODE3 SNODE4",
               "SDEST1 SDEST2 SDEST3 SDEST4",
               "DEST NODE"
  end

  /* PUN PANEL (PUNCHES) */
  if panel = 'PUN' | panel = 'pun' then
  do
    ISFCOLS = "DEVNAME STATUS GROUP SFORMS",
              "JNAME JOBID OWNERID RECCNT",
              "RECPRT PAGECNT PAGEPRT SCLASS",
              "SEP SEPDS CCTL CMPCT",
              "COMP COMPAC FLUSH SWTRID",
              "PRTWS SPRMODE1 SDESTN1 SJOBNAME",
              "SOWNER SVOL SELECT CKPTLINE",
              "CKPTPAGE CKPTREC UNIT LINELIM",
              "SRANGE LRECL PSETUP PAUSE",
              "SUSPEND PTRACE SYSNAME DSYSID",
              "JESNAME JESLEVEL SECLABEL DEVSECLB",
              "LINELIML LINELIMH SVOL2 SVOL3",
              "SVOL4 OGNAME OGID1 OGID2",
              "FORMS PRMODE WTRID DESTN",
              "DPRIO JPRIO OCLASS DEVTYPE",
              "DSPNAME HFORMS COPIES DYNAMIC",
              "DGRPY BURSTPAGE JTYPE JNUM",
              "SPRMODE2 SPRMODE3 SPRMODE4 SDESTN2",
              "SDESTN3 SDESTN4 SFORM2 SFORM3",
              "SFORM4 SFORM5 SFORM6 SFORM7",
              "SFORM8"
  end

  /* RDR PANEL (READERS) */
  if panel = 'RDR' | panel = 'rdr' then
  do
    ISFCOLS = "DEVNAME STATUS GROUP JNAME",
              "JOBID OWNERID RECCNT RECPRT",
              "RCLASS RHOLD RMCLASS RPRTDST",
              "RPUNDST RSYSAFF RAUTH PRIOINC",
              "PRIOLIM RUNIT XEQDEST RTRACE",
              "SYSNAME DSYSID JESNAME JESLEVEL",
              "SECLABEL DEVSECLB DEVTYPE DSPNAME",
              "ACCTREQ PNAMEREQ SWA BLP",
              "RPRIO RMLEVEL RALEVEL RTIME",
              "RREGION JTYPE JNUM"
  end

  /* PROD PANEL (PRODUCT ENABLEMENT) */
  if panel = 'PROD' | panel = 'prod' then
  do
    ISFCOLS = "PRODUCT STATUS OWNER FEATURE",
              "VVRRMM PRODID TYPE INSTANCES",
              "REPORT LICENSED SYSNAME SYSLEVEL"
  end

  /* LPAR PANEL (LOGICAL PARTITIONS) */
  if panel = 'LPAR' | panel = 'lpar' then
  do
    ISFCOLS = "NAME LOGCPU DEDCPU LOGZIIP",
              "SHARED SHAREICF SHAREIFL SHAREIIP",
              "REAL CPUPCT ZIIP CLUSTER",
              "CAP WLM WAIT SYSTEM",
              "GROUP MSU MLU LPARNUM",
              "LPARID"
  end

  /* PLEX PANEL (SYSPLEX INFORMATION) */
  if panel = 'PLEX' | panel = 'plex' then
  do
    ISFCOLS = "SYSTEM STATUS STATUSTIME MONINT",
              "OPERINT LPAR CLONE VERSION",
              "TYPE SERIAL MONITOR SYSID",
              "TIMEMODE"
  end

  /* CF PANEL (COUPLING FACILITIES) */
  if panel = 'CF' | panel = 'cf' then
  do
    ISFCOLS = "CFNAME STATUS CFLEVEL PARTITION",
              "PROC SYSCOUNT STRCOUNT SIZE",
              "FREE STORINC VOLATILE DUMPSIZE",
              "DUMPFREE DUMPMAX STRCLSMEM STRCLSFREE",
              "STRCLSINC NODE CPCID CTRLUNIT",
              "POLNAME POLSTATUS POLACTDATE POLUPDDATE",
              "SITE AUTHSYS AUTHTIME MONITOR"
  end

  /* SO PANEL (SPOOL OFFLOAD) */
  if panel = 'SO' | panel = 'so' then
  do
    ISFCOLS = "DEVNAME STATUS TYPE JNAME",
              "JOBID OWNERID RECPRT RECCNT",
              "LINELIM PAGELIM SCLASS SHOLD",
              "SOWNER SJOBNAME SRANGE SDESTN1",
              "SSAFF SDISP SVOL SBURST",
              "SFCBID SFLASHID SODISP SFORMS",
              "SPRMODE1 SWTRID SUCSID PRTWS",
              "NOTIFY ODSNAME MBURST MDEST",
              "MFCB MFLASH MFORMS MODISP",
              "MPRMODE MSCLASS MSAFF MUCS",
              "MWRITER MHOLD SSRVCLS SSCHENV",
              "LABEL PROTECT RETENT ARCHIVE",
              "VALIDAT UNIT VOLS SYSNAME",
              "DSYSID JESNAME JESLEVEL DEVSECLB",
              "CRTIME LINELIML LINELIMH PAGELIML",
              "PAGELIMH SCLASS1 SCLASS2 SCLASS3",
              "SCLASS4 SCLASS5 SCLASS6 SCLASS7",
              "SCLASS8 JTYPE JNUM SPRMODE2",
              "SPRMODE3 SPRMODE4 SDESTN2 SDESTN3",
              "SDESTN4 SODISP2 SODISP3 SODISP4",
              "SFORM2 SFORM3 SFORM4 SFORM5",
              "SFORM6 SFORM7 SFORM8"
  end

  /* SP PANEL (SPOOL VOLUMES) */
  if panel = 'SP' | panel = 'sp' then
  do
    ISFCOLS = "DEVNAME STATUS TGPCT TGNUM",
              "TGUSE COMMAND SPSYSAF EXTENT",
              "CYLLO TRKLO HEADLO CYLHI",
              "TRKHI HEADHI TCYL TREC",
              "TGTRK TYPE PARTNAME OVFNAME",
              "OVALLOW OVOCCUR OVINTO PTRACKS",
              "PTRACKU DTRACKS DTRACKU DEFAULT",
              "STUNTED STT MARGPCT MARGEXC",
              "MINPCT MINEXC DATASET VOLSER",
              "SELECT RESERVED LGFREE HIGHTRK",
              "COMPPCT PHASE MIGSYS TARGET",
              "MIGVOL MIGDSN"
  end

  /* LINE PANEL (LINES) */
  if panel = 'LINE' | panel = 'line' | ,
     panel = 'LINES' | panel = 'lines' then
  do
    ISFCOLS = "DEVNAME STATUS UNIT NNODE",
              "JNAME JOBID OWNERID RECPRT",
              "RECCNT TYPE LINELIM PAGELIM",
              "PRTWS SESSION TOTERRS AUTODISC",
              "CODE COMPRESS APPLID DUPLEX",
              "INTERFAC LINECCHR LOG REST",
              "SPEED PTRACE TRANSPAR PSWD",
              "DISC RMTSHR JRNUM JTNUM",
              "SRNUM STNUM SYSNAME DSYSID",
              "JESNAME JESLEVEL DEVSECLB SOCKETN",
              "IPADDR IPNAME PORT PORTNAME",
              "SECURE NSNAME JTYPE ANODE",
              "CTRACE VTRACE JTRACE CONNECT",
              "CTIME RESTART RTIME LINELIML",
              "LINELIMH PAGELIML PAGELIMH SODISP",
              "JNUM SODISP2 SODISP3 SODISP4"
  end

  /* NODE PANEL (NODES) */
  if panel = 'NODE' | panel = 'node' | ,
     panel = 'NODES' | panel = 'nodes' then
  do
    ISFCOLS = "NUMBER NODENAME STATUS PATH",
              "PTYPE AUTH TRANS RECV",
              "HOLD PENCRYPT ENDNODE RESIST",
              "SENTREST COMPACT LINE LNAME",
              "LOGMODE PATHMGR PRIVATE SUBNET",
              "NTRACE VERIFYP SENDP LOGON",
              "SYSNAME DSYSID JESNAME JESLEVEL",
              "NETSRV DEVSECLB DIRECT PARTNAM",
              "SSIGNON JTNUM JRNUM STNUM",
              "SRNUM SECURE PWCNTL XNAMEREQ",
              "CONNECT CTIME MAXRETR MAXLINES",
              "BUFSIZE STREAM BDTNAME NETHOLD",
              "PRTDEF PRTTSO PRTXWTR PUNDEF",
              "NETPR NETPU CTCNODE VFYPATH"
  end

  /* NS PANEL (NETWORK SERVERS) */
  if panel = 'NS' | panel = 'ns' then
  do
    ISFCOLS = "DEVNAME STATUS DSPNAME APPL",
              "SOCKET STACK RESTART RTIME",
              "PTRACE CTRACE VTRACE JTRACE",
              "LOG ASID SRVJOBNM PASSWORD",
              "IPNAME PORT PORTNAME SECURE",
              "SYSNAME DSYSID JESNAME JESLEVEL",
              "DEVSECLB NSECURE"
  end

  /* NC PANEL (NETWORK CONNECTIONS) */
  if panel = 'NC' | panel = 'nc' then
  do
    ISFCOLS = "DEVNAME STATUS TYPE ANODE",
              "JNAME JOBID JTYPE OWNERID",
              "RECPRT RECCNT LINE UNIT",
              "JRNUM JTNUM SRNUM STNUM",
              "CONNECT CTIME PTRACE CTRACE",
              "JTRACE VTRACE LOGMODE REST",
              "COMPACT IPADDR IPNAME PORT",
              "PORTNAME SECURE LOGON NETSRV",
              "RELCONN SRVNAME DEVSECLB SYSNAME",
              "DSYSID JESNAME JESLEVEL PRTWS",
              "LINELIM PAGELIM LINELIML LINELIMH",
              "PAGELIML PAGELIMH SODISP JNUM",
              "SODISP2 SODISP3 SODISP4"
  end

  /* RM PANEL (RESOURCE MONITOR) */
  if panel = 'RM' | panel = 'rm' then
  do
    ISFCOLS = "RESNAME DSYSID STATUS LIMIT",
              "USENUM USEPCT WARNPCT INTAVG",
              "INTHIGH INTLOW OVERWARN TIMEE",
              "DATEE SYSNAME JESNAME JESLEVEL",
              "DATETIMEE DESCRIPT STMT KEYWORD",
              "SCOPE"
  end

  /* RACP PANEL (RACF PROFILES) */
  /* RACU PANEL (RACF USERS) */
  /* RACG PANEL (RACF GROUPS) */
  if panel = 'RACP' | panel = 'racp' | ,
     panel = 'RACU' | panel = 'racu' | ,
     panel = 'RACG' | panel = 'racg' then
  do
    ISFCOLS = "PROFILE"
  end

  /* CFSA PANEL (CF STRUCTURE ACTIVITY) */
  if panel = 'CFSA' | panel = 'cfsa' then
  do
    ISFCOLS = "STRNAME STRTYPE SYSNAME SYNCRATE",
              "SYNCAVG ASYNCRATE ASYNCAVG CHANGEPCT",
              "DELAYPCT SYNCCOUNT ASYNCCOUNT SYNCTOASYNC",
              "DUMPDELAY"
  end

  /* XCFA PANEL (XCF APPLICATION SERVERS) */
  if panel = 'XCFA' | panel = 'xcfa' then
  do
    ISFCOLS = "SERVER INSTANCE SYSTEM STATUS",
              "REQNUM DESCRIPT FDI JNAME",
              "ASID ASIDX STOKEN TCB",
              "TTOKEN EXITADDR RESPBIND MINSERVERLEV",
              "MAXSERVERLEV MINCLIENTLEV MAXCLIENTLEV COLLECTTIME",
              "STARTTIME IDLETIME NOTIFYTIME WORKTIME",
              "LASTREQTIME STOPTIME SERVERID FEATURES",
              "SYSID WORKDESC CLIENTLEV WORKTYPE"
  end

  /* XCFP PANEL (XCF SIGNALING PATHS) */
  if panel = 'XCFP' | panel = 'xcfp' then
  do
  ISFCOLS = "STRNAME REMOTESYS STATUS TYPE",
            "SIGNALCOUNT UNUSED REFUSECOUNT RETRYLIMIT",
            "RETRYCOUNT RESTARTCOUNT MAXMSGLIMIT TRANSPORTCLASS",
            "TRANSPORTMECH XFERPENDING NONBUSYREQ BUSYREQ",
            "AVGIOXFERTIME INUSEBLOCK BUFFERLEN XFERRATE",
            "BUFFERINUSE SIGNALNUM DEVNUM"
  end

  /* UCB PANEL (UNIT CONTROL BLOCKS) */
  if panel = 'UCB' | panel = 'ucb' then
  do
    ISFCOLS = "UNIT DEVTYPE VOLSER DEVCLASS",
              "STATUS SMS EAV LOCATION",
              "UCBADDR COMMONADDR PREFIXADDR UCBTYPE",
              "PATHS OFFLINEPATHS SHARE ALLOCATE",
              "UNLOADPND PERMRES READY BOXED",
              "USAGE PAGE CATALOG USECOUNT",
              "ALLOCSYS SYSNAME SYSLEVEL SS",
              "SSUNIT"
  end

  /* EDT PANEL (ELIGIBLE DEVICE TABLE) */
  if panel = 'EDT' | panel = 'edt' then
  do
    ISFCOLS = "UNITNAME TYPE DEVCLASS DEVCOUNT",
              "VIO TOKEN SYSNAME SYSLEVEL"
  end

  /* PPT PANEL (PROGRAM PROPERTIES) */
  if panel = 'PPT' | panel = 'ppt' then
  do
    ISFCOLS = "MODULE NOCANCEL NONSWAP PRIVILEGED",
              "SYSTASK NODSI NOPASS KEY",
              "SPREF LPREF NOPREF NOIEFUSI",
              "CRITPAGING NODSIBATCH NOPASSBATCH ORIGIN",
              "SYSNAME SYSLEVEL"
  end

  /* JRG PANEL (JES RESOURCE GROUPS) */
  if panel = 'JRG' | panel = 'jrg' then
  do
    ISFCOLS = "GROUP TYPE STATUS ACTION",
              "USEPCT USAGE LIMIT DESCRIPT"
  end

  /* JRJC PANEL (JES CLASS RESOURCE LIMIT) */
  if panel = 'JRJC' | panel = 'jrjc' then
  do
    ISFCOLS = "TYPE JOBCL ACTION LIMITPCT",
              "DESCRIPT ACTIONVAL LIMITPCTVAL"
  end

  /* SMFO PANEL (SMF OPTIONS) */
  if panel = 'SMFO' | panel = 'smfo' then
  do
    ISFCOLS = "ID OPTION MEMBER INTVAL",
              "SYNCVAL FLOODSUPPORT NOBUFFS BUFUSEWARN",
              "SMCA SMCX LOGSTREAM SYSNAME",
              "SYSLEVEL"
  end

  /* SMFD PANEL (SMF DATA SETS) */
  if panel = 'SMFD' | panel = 'smfd' then
  do
    ISFCOLS = "DSNAME STATUS BLOCKS USED",
              "USEPCT VOLSER CRDATE CISIZE",
              "SYSNAME SYSLEVEL"
  end

  /* SMFS PANEL (SMF SUBSYSTEMS) */
  if panel = 'SMFS' | panel = 'smfs' then
  do
    ISFCOLS = "SUBSYS DETAIL INTVAL IEFACTRT",
              "IEFU29 IEFU29L IEFU83 IEFU84",
              "IEFU85 IEFU86 IEFUAV IEFUJI",
              "IEFUJP IEFUJV IEFUSI IEFUSO",
              "IEFUTL TYPE SYSNAME SYSLEVEL",
              "NOTYPE"
  end

  /* Verify that the columns variable was populated */
  if ISFCOLS = '' | ,
     ISFCOLS = ' ' | ,
     ISFCOLS = 'ISFCOLS' | ,
     length(ISFCOLS) < 1 then
  do
    call log_error '(SDSF) An error occurred initializing columns:',
                   'No valid column was matched for panel' panel
    return GLOBAL.RC_ERROR
  end
  else
do
    call log_debug '(SDSF) Verified column population.', use_debug
  end

  RC = ISFCALLS("ON")
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  execute = 'ISFEXEC ' || panel
  address SDSF execute
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  if ISFROWS <= 0 then
  do
    call log_error '(SDSF) No data returned from interface (panel)'
    return GLOBAL.RC_ERROR
  end

  call log_debug '(SDSF) ISFEXEC RC='RC, use_debug
  call log_debug '(SDSF) rows:' ISFROWS, use_debug
  call log_debug '(SDSF) columns:' ISFCOLS, use_debug

  RC = ISFCALLS('OFF')
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to close interface handle (RC):' RC
    return GLOBAL.RC_ERROR
  end

  if mode = 'help' then ISFROWS = 1 /* Print first cycle of output only */

  /* Process all data (lines) returned from the SDSF panel */
  drop row
  do row = 1 to ISFROWS
    /* Build and mirror line structure from SDSF */
    /* START PANEL DATA CONSTRUCTION */

    /************/
    /* DA PANEL */
    /************/
    if panel = 'DA' | panel = 'da' then
    do
      LINE.0 = 68
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "STEPN,Job step name (TSO logon proc for TSO users),",
               STEPN.row
      LINE.3 = "PROCS,Procedure step name (terminal ID for TSO users),",
               PROCS.row
      LINE.4 = "JOBID,JES job ID,",
               JOBID.row
      LINE.5 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.6 = "JCLASS,JES input class,",
               JCLASS.row
      LINE.7 = "POS,Address space position,",
               POS.row
      LINE.8 = "DP,Dispatching priority in hexadecimal,",
               DP.row
      LINE.9 = "REAL,Current real storage usage in frames,",
               REAL.row
      LINE.10 = "PAGING,Demand paging rate for address space,",
               PAGING.row
      LINE.11 = "EXCPRT,EXCP rate in EXCPs per second,",
               EXCPRT.row
      LINE.12 = "CPUPR,Percent of CPU time used,",
               CPUPR.row
      LINE.13 = "ASID,Address space identifier,",
               ASID.row
      LINE.14 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.15 = "EXCP,EXCP count for the current job step,",
               EXCP.row
      LINE.16 = "CPU,CPU time used. for the current job step,",
               CPU.row
      LINE.17 = "SWAPR,Swap out reason code,",
               SWAPR.row
      LINE.18 = "DOMAIN,Domain name,",
               DOMAIN.row
      LINE.19 = "STATUS,JES job status,",
               STATUS.row
      LINE.20 = "SYSNAME,System name where job is executing,",
               SYSNAME.row
      LINE.21 = "SPAGING,Demand paging rate for the system,",
               SPAGING.row
      LINE.22 = "SCPU,CPU percentage for the system,",
               SCPU.row
      LINE.23 = "WORKLOAD,Workload name,",
               WORKLOAD.row
      LINE.24 = "SRVCLASS,Service class,",
               SRVCLASS.row
      LINE.25 = "PERIOD,Service class period,",
               PERIOD.row
      LINE.26 = "RESGROUP,Resource group name,",
               RESGROUP.row
      LINE.27 = "SERVER,Server (resource goals are not honored),",
               SERVER.row
      LINE.28 = "QUIESCE,Quiesce indicator,",
               QUIESCE.row
      LINE.29 = "ECPU,CPU time used for the current job step,",
               ECPU.row
      LINE.30 = "ECPUPR,CPU usage,",
               ECPUPR.row
      LINE.31 = "CPUCRIT,Current address space CPU-protection,",
               CPUCRIT.row
      LINE.32 = "STORCRIT,Address space storage protection,",
               STORCRIT.row
      LINE.33 = "RPTCLASS,Report class,",
               RPTCLASS.row
      LINE.34 = "MEMLIMIT,Memory limit,",
               MEMLIMIT.row
      LINE.35 = "TRANACT,Elapsed time the transaction has been active,",
               TRANACT.row
      LINE.36 = "TRANRES,Elapsed time the transaction was swapped in,",
               TRANRES.row
      LINE.37 = "SPIN,Is the job eligible to be spun,",
               SPIN.row
      LINE.38 = "SECLABEL,Security label of the address space,",
               SECLABEL.row
      LINE.39 = "GCPTIME,General processor service time,",
               GCPTIME.row
      LINE.40 = "ZAAPTIME,zAAP service time,",
               ZAAPTIME.row
      LINE.41 = "ZAAPCPTM,GP service time eligible for a zAAP,",
               ZAAPCPTM.row
      LINE.42 = "GCPUSE,Percent of the general processor time used,",
               GCPUSE.row
      LINE.43 = "ZAAPUSE,Percent of the total zAAP time used,",
               ZAAPUSE.row
      LINE.44 = "SZAAP,zAAP view of CPU use for the system,",
               SZAAP.row
      LINE.45 = "SZIIP,zIIP view of CPU use for the system,",
               SZIIP.row
      LINE.46 = "PROMOTED,Promoted due to chronic resource contention,",
               PROMOTED.row
      LINE.47 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.48 = "ZAAPNTIM,Normalized zAAP service time. in seconds,",
               ZAAPNTIM.row
      LINE.49 = "ZIIPTIME,zIIP service time,",
               ZIIPTIME.row
      LINE.50 = "ZIIPCPTM,GP service time eligible for a zIIP,",
               ZIIPCPTM.row
      LINE.51 = "ZIIPNTIM,Normalized zIIP service time,",
               ZIIPNTIM.row
      LINE.52 = "ZIIPUSE,Percent of the total zIIP time used,",
               ZIIPUSE.row
      LINE.53 = "SLCPU,LPAR CPU percentage for the system,",
               SLCPU.row
      LINE.54 = "IOPRIOGRP,WLM I/O priority group,",
               IOPRIOGRP.row
      LINE.55 = "JOBCORR,User portion of the job correlator (JES2 only),",
               JOBCORR.row
      LINE.56 = "TRESGROUP,Tenant resource group indicator (yes or no),",
               TRESGROUP.row
      LINE.57 = "ESRB,Enclave SRB time,",
               ESRB.row
      LINE.58 = "CPULIMIT,CPU time limit,",
               CPULIMIT.row
      LINE.59 = "REUS,Reusable address space (yes or no),",
               REUS.row
      LINE.60 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.61 = "XCFGROUP,XCF group name,",
               XCFGROUP.row
      LINE.62 = "SSNAME,Creating subsystem name,",
               SSNAME.row
      LINE.63 = "PAGAUX,Paging Rate (Aux Storage Only),",
               PAGAUX.row
      LINE.64 = "STDATE,Address space start date,",
               STDATE.row
      LINE.65 = "ELAPSED,Address space elapsed time in ddd:hh:mm:ss format,",
               ELAPSED.row
      LINE.66 = "OUTTIME,Address space swapped out time in ddd:hh:mm:ss format,",
               OUTTIME.row
      LINE.67 = "BOOSTENABLED,Address space is enabled for RP boost (yes or no),",
               BOOSTENABLED.row
      LINE.68 = "JNUM,JES job number,",
               JNUM.row
    end

    /*************************/
    /* I PANEL (INPUT QUEUE) */
    /*************************/
    if panel = 'I' | panel = 'i' then
    do
      LINE.0 = 84
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,JES job ID,",
               JOBID.row
      LINE.3 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.4 = "JPRIO,JES input queue priority,",
               JPRIO.row
      LINE.5 = "JCLASS,JES input class,",
               JCLASS.row
      LINE.6 = "POS,Position within JES input queue class,",
               POS.row
      LINE.7 = "PRTDEST,JES print destination name,",
               PRTDEST.row
      LINE.8 = "ROUTE,JES2 print routing or remote number (JES2 only),",
               ROUTE.row
      LINE.9 = "NODE,JES2 print node (JES2 only),",
               NODE.row
      LINE.10 = "SYSAFF,JES execution system affinity (if any),",
               SYSAFF.row
      LINE.11 = "ACTSYS,JES execution system ID (logged-on users only),",
               ACTSYS.row
      LINE.12 = "STATUS,Status,",
               STATUS.row
      LINE.13 = "SECLABEL,Security label,",
               SECLABEL.row
      LINE.14 = "TGNUM,Track groups used by job,",
               TGNUM.row
      LINE.15 = "TGPCT,Percentage of total track group usage,",
               TGPCT.row
      LINE.16 = "ORIGNODE,Origin node name,",
               ORIGNODE.row
      LINE.17 = "EXECNODE,Execution node name,",
               EXECNODE.row
      LINE.18 = "DEVID,JES device name,",
               DEVID.row
      LINE.19 = "SRVCLS,Service class,",
               SRVCLS.row
      LINE.20 = "WLMPOS,Position on the WLM queue,",
               WLMPOS.row
      LINE.21 = "SCHENV,Scheduling environment,",
               SCHENV.row
      LINE.22 = "DELAY,Indicator that job processing is delayed,",
               DELAY.row
      LINE.23 = "SSMODE,Subsystem managing the job (JES or WLM),",
               SSMODE.row
      LINE.24 = "SPIN,Is the job eligible to be spun,",
               SPIN.row
      LINE.25 = "PHASENAME,Name of the phase the job is in,",
               PHASENAME.row
      LINE.26 = "PHASE,Number of the phase the job is in,",
               PHASE.row
      LINE.27 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.28 = "DELAYRSN,Reason for the job delay (JES2 only),",
               DELAYRSN.row
      LINE.29 = "JOBCORR,User portion of the job correlator (JES2 only),",
               JOBCORR.row
      LINE.30 = "ASID,ASID of the active job,",
               ASID.row
      LINE.31 = "ASIDX,ASID of the active job in hexadecimal,",
               ASIDX.row
      LINE.32 = "SYSNAME,MVS system name of the system on which the job is active (JES2 only),",
               SYSNAME.row
      LINE.33 = "JOBGROUP,Job group name associated with job (JES2 only),",
               JOBGROUP.row
      LINE.34 = "JOBGRPID,JES2 job group job ID (JES2 only),",
               JOBGRPID.row
      LINE.35 = "JOBSET,Job set in the job group this job belongs to (JES2 only),",
               JOBSET.row
      LINE.36 = "JGSTATUS,Status of the job within the dependency network (JES2 only),",
               JGSTATUS.row
      LINE.37 = "FLUSHACT,Flush action indicator (JES2 only),",
               FLUSHACT.row
      LINE.38 = "HOLDUNTIL,HOLDUNTIL date and time (JES2 only),",
               HOLDUNTIL.row
      LINE.39 = "STARTBY,STARTBY date and time (JES2 only),",
               STARTBY.row
      LINE.40 = "WITH,Job this job must run with (on the same system) (JES2 only),",
               WITH.row
      LINE.41 = "BEFOREJOB,Job name of job that must run before this one (JES2 only),",
               BEFOREJOB.row
      LINE.42 = "BEFOREJID,Job ID of job that must run before this one (JES2 only),",
               BEFOREJID.row
      LINE.43 = "AFTERJOB,Job name of job that must run after this one (JES2 only),",
               AFTERJOB.row
      LINE.44 = "AFTERJID,Job ID of job that must run after this one (JES2 only),",
               AFTERJID.row
      LINE.45 = "SCHDELAY,Job delayed due to schedule hold or schedule after (JES2 only),",
               SCHDELAY.row
      LINE.46 = "NETONHOLD,Original number of job completions before this job can be released (JES2 only),",
               NETONHOLD.row
      LINE.47 = "NETCNHOLD,Current number of job completions before this job can be released (JES2 only),",
               NETCNHOLD.row
      LINE.48 = "NETNORM,Action to be taken when any predecessor job completes normally (D.F. or R) (JES2 only),",
               NETNORM.row
      LINE.49 = "NETABNORM,Action to be taken when any predecessor job completes abnormally (D. F. or R) (JES2 only),",
               NETABNORM.row
      LINE.50 = "NETNRCMP,Network job normal completion (HOLD. NOHO. or FLSH) (JES2 only),",
               NETNRCMP.row
      LINE.51 = "NETABCMP,Network job abnormal completion (NOKP or KEEP) (JES2 only),",
               NETABCMP.row
      LINE.52 = "NETOPHOLD,Operator hold (YES or NO) (JES2 only),",
               NETOPHOLD.row
      LINE.53 = "BERTNUM,Number of BERTs used by this job (JES2 only),",
               BERTNUM.row
      LINE.54 = "JOENUM,Number of JOEs used by this job (JES2 only),",
               JOENUM.row
      LINE.55 = "JOEBERTNUM,Number of BERTs used for this job's JOEs (JES2 only),",
               JOEBERTNUM.row
      LINE.56 = "DUBIOUS,NJE job flagged as dubious,",
               DUBIOUS.row
      LINE.57 = "JOBCRDATE,Job creation date,",
               JOBCRDATE.row
      LINE.58 = "RESGROUP,Resource group name,",
               RESGROUP.row
      LINE.59 = "JESCANCEL,JES cancel option (allowed or restricted),",
               JESCANCEL.row
      LINE.60 = "ROOMN,JES job room number,",
               ROOMN.row
      LINE.61 = "PNAME,JES programmer name,",
               PNAME.row
      LINE.62 = "ACCTN,JES account number,",
               ACCTN.row
      LINE.63 = "NOTIFY,TSO user ID from NOTIFY parameter on job card,",
               NOTIFY.row
      LINE.64 = "ISYSID,JES input system ID,",
               ISYSID.row
      LINE.65 = "TIMER,Time that the job was read in,",
               TIMER.row
      LINE.66 = "DATER,Date that the job was read in,",
               DATER.row
      LINE.67 = "ESYSID,JES execution system ID,",
               ESYSID.row
      LINE.68 = "TIMEE,Time that execution began,",
               TIMEE.row
      LINE.69 = "DATEE,Date that execution began,",
               DATEE.row
      LINE.70 = "ICARDS,Number of cards read,",
               ICARDS.row
      LINE.71 = "MCLASS,Message class of job,",
               MCLASS.row
      LINE.72 = "TSREC,Total number of spool records,",
               TSREC.row
      LINE.73 = "SUBGROUP,Submitter group,",
               SUBGROUP.row
      LINE.74 = "SUBUSER,Submitting user ID,",
               SUBUSER.row
      LINE.75 = "DATETIMER,Read date-time (z/OSMF SDSF task only),",
               DATETIMER.row
      LINE.76 = "DATETIMEE,Start execution date-time (z/OSMF SDSF task only),",
               DATETIMEE.row
      LINE.77 = "EMAIL,Email address (JES2 only),",
               EMAIL.row
      LINE.78 = "JNUM,JES job number,",
               JNUM.row
      LINE.79 = "JOBACCT1,Account field 1 from the job card,",
               JOBACCT1.row
      LINE.80 = "JOBACCT2,Account field 2 from the job card,",
               JOBACCT2.row
      LINE.81 = "JOBACCT3,Account field 3 from the job card,",
               JOBACCT3.row
      LINE.82 = "JOBACCT4,Account field 4 from the job card,",
               JOBACCT4.row
      LINE.83 = "JOBACCT5,Account field 5 from the job card,",
               JOBACCT5.row
      LINE.84 = "GRPNUM,Job Group job number,",
               GRPNUM.row
    end

    /**************************/
    /* O PANEL (OUTPUT QUEUE) */
    /**************************/
    if panel = 'O' | panel = 'o' then
    do
      LINE.0 = 64
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,JES job ID or work ID,",
               JOBID.row
      LINE.3 = "OWNERID,User ID of SYSIN/SYSOUT owner,",
               OWNERID.row
      LINE.4 = "DPRIO,JES output group priority,",
               DPRIO.row
      LINE.5 = "OCLASS,JES output class,",
               OCLASS.row
      LINE.6 = "FORMS,Output form number,",
               FORMS.row
      LINE.7 = "DESTN,JES print destination name,",
               DESTN.row
      LINE.8 = "RECCNT,Output total record count (lines),",
               RECCNT.row
      LINE.9 = "RECPRT,The number of lines printed (JES2 only),",
               RECPRT.row
      LINE.10 = "PAGECNT,Output page count,",
               PAGECNT.row
      LINE.11 = "PAGEPRT,Output pages printed (JES2 only),",
               PAGEPRT.row
      LINE.12 = "DEVID,Output device name,",
               DEVID.row
      LINE.13 = "STATUS,JES job status,",
               STATUS.row
      LINE.14 = "SECLABEL,Security label of output group,",
               SECLABEL.row
      LINE.15 = "DSYSID,System on which the output is printing (JES2 only),",
               DSYSID.row
      LINE.16 = "DEST,JES2 print routing or remote number (JES2 only),",
               DEST.row
      LINE.17 = "NODE,JES2 print node (JES2 only),",
               NODE.row
      LINE.18 = "OGNAME,Output group name (JES2 only),",
               OGNAME.row
      LINE.19 = "OGID,Output group ID 1 (JES2 only),",
               OGID.row
      LINE.20 = "OGID2,Output group ID 2 (JES2 only),",
               OGID2.row
      LINE.21 = "JPRIO,JES job priority,",
               JPRIO.row
      LINE.22 = "FCBID,Output FCB ID,",
               FCBID.row
      LINE.23 = "UCSID,Output UCS ID (print train required),",
               UCSID.row
      LINE.24 = "WTRID,Output external writer name,",
               WTRID.row
      LINE.25 = "FLASHID,Output flash ID,",
               FLASHID.row
      LINE.26 = "BURST,3800 burst indicator,",
               BURST.row
      LINE.27 = "PRMODE,Printer process mode,",
               PRMODE.row
      LINE.28 = "OUTDISP,JES output disposition,",
               OUTDISP.row
      LINE.29 = "DSDATE,Output creation date (JES2 only),",
               DSDATE.row
      LINE.30 = "OHREASON,Output hold reason code,",
               OHREASON.row
      LINE.31 = "OHRSNTXT,Output hold reason text,",
               OHRSNTXT.row
      LINE.32 = "OFFDEVS,List of offload devices (JES2 only),",
               OFFDEVS.row
      LINE.33 = "RETCODE,Return code information,",
               RETCODE.row
      LINE.34 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.35 = "JOBCORR,User portion of the job correlator (JES2 only),",
               JOBCORR.row
      LINE.36 = "BERTNUM,Number of BERTs used by this JOE (JES2 only),",
               BERTNUM.row
      LINE.37 = "JOBCRDATE,Job creation date,",
               JOBCRDATE.row
      LINE.38 = "RESGROUP,Resource group name,",
               RESGROUP.row
      LINE.39 = "MAXCC,Max condition code,",
               MAXCC.row
      LINE.40 = "ROOMN,JES job room number,",
               ROOMN.row
      LINE.41 = "PNAME,JES programmer name,",
               PNAME.row
      LINE.42 = "ACCTN,JES account number,",
               ACCTN.row
      LINE.43 = "NOTIFY,TSO user ID from NOTIFY parameter on job card,",
               NOTIFY.row
      LINE.44 = "ISYSID,JES input system ID,",
               ISYSID.row
      LINE.45 = "TIMER,Time that the job was read in,",
               TIMER.row
      LINE.46 = "DATER,Date that the job was read in,",
               DATER.row
      LINE.47 = "ESYSID,JES execution system ID,",
               ESYSID.row
      LINE.48 = "TIMEE,Time that execution began,",
               TIMEE.row
      LINE.49 = "DATEE,Date that execution began,",
               DATEE.row
      LINE.50 = "TIMEN,Time that execution ended,",
               TIMEN.row
      LINE.51 = "DATEN,Date that execution ended,",
               DATEN.row
      LINE.52 = "ICARDS,Number of cards read,",
               ICARDS.row
      LINE.53 = "JCLASS,JES input job class,",
               JCLASS.row
      LINE.54 = "MCLASS,Message class of job,",
               MCLASS.row
      LINE.55 = "SUBGROUP,Submitter group,",
               SUBGROUP.row
      LINE.56 = "DATETIMER,Read date-time (z/OSMF SDSF task only),",
               DATETIMER.row
      LINE.57 = "DATETIMEE,Start execution date-time (z/OSMF SDSF task only),",
               DATETIMEE.row
      LINE.58 = "DATETIMEN,End date-time (z/OSMF SDSF task only),",
               DATETIMEN.row
      LINE.59 = "JNUM,JES job number,",
               JNUM.row
      LINE.60 = "JOBACCT1,Account field 1 from the job card,",
               JOBACCT1.row
      LINE.61 = "JOBACCT2,Account field 2 from the job card,",
               JOBACCT2.row
      LINE.62 = "JOBACCT3,Account field 3 from the job card,",
               JOBACCT3.row
      LINE.63 = "JOBACCT4,Account field 4 from the job card,",
               JOBACCT4.row
      LINE.64 = "JOBACCT5,Account field 5 from the job card,",
               JOBACCT5.row
    end

    /************************/
    /* H PANEL (HELD QUEUE) */
    /************************/
    if panel = 'H' | panel = 'h' then
    do
      LINE.0 = 62
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,JES job ID,",
               JOBID.row
      LINE.3 = "OWNERID,User ID of SYSIN/SYSOUT owner,",
               OWNERID.row
      LINE.4 = "DPRIO,JES output group priority,",
               DPRIO.row
      LINE.5 = "OCLASS,JES output class,",
               OCLASS.row
      LINE.6 = "OUTDISP,JES output disposition,",
               OUTDISP.row
      LINE.7 = "DESTN,JES print destination name,",
               DESTN.row
      LINE.8 = "RECCNT,Output total record count (lines),",
               RECCNT.row
      LINE.9 = "PAGECNT,Output page count (lines),",
               PAGECNT.row
      LINE.10 = "FORMS,Output form number,",
               FORMS.row
      LINE.11 = "FCBID,Output FCB ID,",
               FCBID.row
      LINE.12 = "STATUS,JES job status,",
               STATUS.row
      LINE.13 = "UCSID,Output UCS ID (print train required),",
               UCSID.row
      LINE.14 = "WTRID,Output external writer name,",
               WTRID.row
      LINE.15 = "FLASHID,Output flash ID,",
               FLASHID.row
      LINE.16 = "BURST,3800 burst indicator,",
               BURST.row
      LINE.17 = "PRMODE,Printer process mode,",
               PRMODE.row
      LINE.18 = "DEST,JES2 print routing or remote number (JES2 only),",
               DEST.row
      LINE.19 = "NODE,JES2 print node (JES2 only),",
               NODE.row
      LINE.20 = "SECLABEL,Security label of data sets,",
               SECLABEL.row
      LINE.21 = "OGNAME,Output group name (JES2 only),",
               OGNAME.row
      LINE.22 = "OGID,Output group ID 1 (JES2 only),",
               OGID.row
      LINE.23 = "OGID2,Output group ID 2 (JES2 only),",
               OGID2.row
      LINE.24 = "JPRIO,Job priority,",
               JPRIO.row
      LINE.25 = "DSDATE,Data set creation date (JES2 only),",
               DSDATE.row
      LINE.26 = "OHREASON,Output hold reason code,",
               OHREASON.row
      LINE.27 = "OHRSNTXT,Output hold reason text,",
               OHRSNTXT.row
      LINE.28 = "DEVID,Output device name,",
               DEVID.row
      LINE.29 = "DSYSID,System on which the output prints (JES2 only),",
               DSYSID.row
      LINE.30 = "OFFDEVS,List of offload devices (JES2 only),",
               OFFDEVS.row
      LINE.31 = "RETCODE,Return code information,",
               RETCODE.row
      LINE.32 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.33 = "JOBCORR,User portion of the job correlator (JES2 only),",
               JOBCORR.row
      LINE.34 = "BERTNUM,Number of BERTs used by this JOE (JES2 only),",
               BERTNUM.row
      LINE.35 = "JOBCRDATE,Job creation date,",
               JOBCRDATE.row
      LINE.36 = "RESGROUP,Resource group name,",
               RESGROUP.row
      LINE.37 = "MAXCC,Max condition code,",
               MAXCC.row
      LINE.38 = "ROOMN,JES job room number,",
               ROOMN.row
      LINE.39 = "PNAME,JES programmer name,",
               PNAME.row
      LINE.40 = "ACCTN,JES account number,",
               ACCTN.row
      LINE.41 = "NOTIFY,TSO user ID from NOTIFY parameter on job card,",
               NOTIFY.row
      LINE.42 = "ISYSID,JES input system ID,",
               ISYSID.row
      LINE.43 = "TIMER,Time that the job was read in,",
               TIMER.row
      LINE.44 = "DATER,Date that the job was read in,",
               DATER.row
      LINE.45 = "ESYSID,JES execution system ID,",
               ESYSID.row
      LINE.46 = "TIMEE,Time that execution began,",
               TIMEE.row
      LINE.47 = "DATEE,Date that execution began,",
               DATEE.row
      LINE.48 = "TIMEN,Time that execution ended,",
               TIMEN.row
      LINE.49 = "DATEN,Date that execution ended,",
               DATEN.row
      LINE.50 = "ICARDS,Number of cards read,",
               ICARDS.row
      LINE.51 = "JCLASS,JES input job class,",
               JCLASS.row
      LINE.52 = "MCLASS,Message class of job,",
               MCLASS.row
      LINE.53 = "SUBGROUP,Submitter group,",
               SUBGROUP.row
      LINE.54 = "DATETIMER,Read date-time (z/OSMF SDSF task only),",
               DATETIMER.row
      LINE.55 = "DATETIMEE,Start execution date-time (z/OSMF SDSF task only),",
               DATETIMEE.row
      LINE.56 = "DATETIMEN,End date-time (z/OSMF SDSF task only),",
               DATETIMEN.row
      LINE.57 = "JNUM,JES job number,",
               JNUM.row
      LINE.58 = "JOBACCT1,Account field 1 from the job card,",
               JOBACCT1.row
      LINE.59 = "JOBACCT2,Account field 2 from the job card,",
               JOBACCT2.row
      LINE.60 = "JOBACCT3,Account field 3 from the job card,",
               JOBACCT3.row
      LINE.61 = "JOBACCT4,Account field 4 from the job card,",
               JOBACCT4.row
      LINE.62 = "JOBACCT5,Account field 5 from the job card,",
               JOBACCT5.row
    end

    /**************************************/
    /* ST PANEL (Job Output Status Queue) */
    /**************************************/
    if panel = 'ST' | panel = 'st' then
    do
      LINE.0 = 92
      LINE.1 = "JNAME,Job name fixed field,",
               JNAME.row
      LINE.2 = "JOBID,JES job ID,",
               JOBID.row
      LINE.3 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.4 = "JPRIO,JES job queue priority,",
               JPRIO.row
      LINE.5 = "QUEUE,JES queue name,",
               QUEUE.row
      LINE.6 = "JCLASS,JES input class,",
               JCLASS.row
      LINE.7 = "POS,Position in JES queue,",
               POS.row
      LINE.8 = "SYSAFF,JES execution system affinity (if any),",
               SYSAFF.row
      LINE.9 = "ACTSYS,JES active system ID (if job active),",
               ACTSYS.row
      LINE.10 = "STATUS,Status,",
               STATUS.row
      LINE.11 = "PRTDEST,JES print destination name,",
               PRTDEST.row
      LINE.12 = "SECLABEL,Security label,",
               SECLABEL.row
      LINE.13 = "TGNUM,Track groups used by job,",
               TGNUM.row
      LINE.14 = "TGPCT,Percentage of total track group usage,",
               TGPCT.row
      LINE.15 = "ORIGNODE,Origin node name,",
               ORIGNODE.row
      LINE.16 = "EXECNODE,Execution node name,",
               EXECNODE.row
      LINE.17 = "DEVID,JES device name,",
               DEVID.row
      LINE.18 = "OFFDEVS,List of offload devices (JES2 only),",
               OFFDEVS.row
      LINE.19 = "RETCODE,Return code information,",
               RETCODE.row
      LINE.20 = "SRVCLS,Service class,",
               SRVCLS.row
      LINE.21 = "WLMPOS,Position on the WLM queue,",
               WLMPOS.row
      LINE.22 = "SCHENV,Scheduling environment,",
               SCHENV.row
      LINE.23 = "DELAY,Indicator that job processing is delayed,",
               DELAY.row
      LINE.24 = "SSMODE,Subsystem managing the job (JES or WLM),",
               SSMODE.row
      LINE.25 = "SPIN,Is the job eligible to be spun,",
               SPIN.row
      LINE.26 = "PHASENAME,Name of the phase the job is in,",
               PHASENAME.row
      LINE.27 = "PHASE,Number of the phase the job is in,",
               PHASE.row
      LINE.28 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.29 = "DELAYRSN,Reason for the job delay (JES2 only),",
               DELAYRSN.row
      LINE.30 = "JOBCORR,User portion of the job correlator (JES2 only),",
               JOBCORR.row
      LINE.31 = "ASID,ASID of the active job,",
               ASID.row
      LINE.32 = "ASIDX,ASID of the active job in hexadecimal,",
               ASIDX.row
      LINE.33 = "SYSNAME,MVS system name of the system on which the job is active,",
               SYSNAME.row
      LINE.34 = "JOBGROUP,Job group name associated with job (JES2 only),",
               JOBGROUP.row
      LINE.35 = "JOBGRPID,JES2 job group job ID (JES2 only),",
               JOBGRPID.row
      LINE.36 = "JOBSET,Job set in the job group this job belongs to (JES2 only),",
               JOBSET.row
      LINE.37 = "JGSTATUS,Status of the job within the dependency network (JES2 only),",
               JGSTATUS.row
      LINE.38 = "FLUSHACT,Flush action indicator (JES2 only),",
               FLUSHACT.row
      LINE.39 = "HOLDUNTIL,HOLDUNTIL date and time (JES2 only),",
               HOLDUNTIL.row
      LINE.40 = "STARTBY,STARTBY date and time (JES2 only),",
               STARTBY.row
      LINE.41 = "WITH,Job this job must run with (on the same system) (JES2 only),",
               WITH.row
      LINE.42 = "BEFOREJOB,Job name of job that must run before this one (JES2 only),",
               BEFOREJOB.row
      LINE.43 = "BEFOREJID,Job ID of job that must run before this one (JES2 only),",
               BEFOREJID.row
      LINE.44 = "AFTERJOB,Job name of job that must run after this one (JES2 only),",
               AFTERJOB.row
      LINE.45 = "AFTERJID,Job ID of job that must run after this one (JES2 only),",
               AFTERJID.row
      LINE.46 = "SCHDELAY,Job delayed due to schedule hold or schedule after (JES2 only),",
               SCHDELAY.row
      LINE.47 = "NETONHOLD,Original number of job completions before this job can be released (JES2 only),",
               NETONHOLD.row
      LINE.48 = "NETCNHOLD,Current number of job completions before this job can be released (JES2 only),",
               NETCNHOLD.row
      LINE.49 = "NETNORM,Action to be taken when any predecessor job completes normally (D F or R) (JES2 only),",
               NETNORM.row
      LINE.50 = "NETABNORM,Action to be taken when any predecessor job completes abnormally (D F or R) (JES2 only),",
               NETABNORM.row
      LINE.51 = "NETNRCMP,Network job normal completion (HOLD NOHO or FLSH) (JES2 only),",
               NETNRCMP.row
      LINE.52 = "NETABCMP,Network job abnormal completion (NOKP or KEEP) (JES2 only),",
               NETABCMP.row
      LINE.53 = "NETOPHOLD,Operator hold (YES or NO) (JES2 only),",
               NETOPHOLD.row
      LINE.54 = "BERTNUM,Number of BERTs used by this job (JES2 only),",
               BERTNUM.row
      LINE.55 = "JOENUM,Number of JOEs used by this job (JES2 only),",
               JOENUM.row
      LINE.56 = "JOEBERTNUM,Number of BERTs used for this job's JOEs (JES2 only),",
               JOEBERTNUM.row
      LINE.57 = "DUBIOUS,NJE job flagged as dubious,",
               DUBIOUS.row
      LINE.58 = "JOBCRDATE,Job creation date,",
               JOBCRDATE.row
      LINE.59 = "RESGROUP,Resource group name,",
               RESGROUP.row
      LINE.60 = "MAXCC,Maximum condition code,",
               MAXCC.row
      LINE.61 = "JESCANCEL,JES cancel option (allowed or restricted),",
               JESCANCEL.row
      LINE.62 = "ROOMN,JES job room number,",
               ROOMN.row
      LINE.63 = "PNAME,JES programmer name,",
               PNAME.row
      LINE.64 = "ACCTN,JES account number,",
               ACCTN.row
      LINE.65 = "NOTIFY,TSO user ID from NOTIFY parameter on job card,",
               NOTIFY.row
      LINE.66 = "ISYSID,JES input system ID,",
               ISYSID.row
      LINE.67 = "TIMER,Time that the job was read in,",
               TIMER.row
      LINE.68 = "DATER,Date that the job was read in,",
               DATER.row
      LINE.69 = "ESYSID,JES execution system ID,",
               ESYSID.row
      LINE.70 = "TIMEE,Time that execution began,",
               TIMEE.row
      LINE.71 = "DATEE,Date that execution began,",
               DATEE.row
      LINE.72 = "TIMEN,Time that execution ended,",
               TIMEN.row
      LINE.73 = "DATEN,Date that execution ended,",
               DATEN.row
      LINE.74 = "ICARDS,Number of cards read,",
               ICARDS.row
      LINE.75 = "MCLASS,Message class of job,",
               MCLASS.row
      LINE.76 = "TSREC,Total number of spool records,",
               TSREC.row
      LINE.77 = "SUBGROUP,Submitter group,",
               SUBGROUP.row
      LINE.78 = "SUBUSER,Submitting user ID,",
               SUBUSER.row
      LINE.79 = "DATETIMER,Read date-time (z/OSMF SDSF task only),",
               DATETIMER.row
      LINE.80 = "DATETIMEE,Start execution date-time (z/OSMF SDSF task only),",
               DATETIMEE.row
      LINE.81 = "DATETIMEN,End date-time (z/OSMF SDSF task only),",
               DATETIMEN.row
      LINE.82 = "EMAIL,Email address (JES2 only),",
               EMAIL.row
      LINE.83 = "JNUM,JES job number,",
               JNUM.row
      LINE.84 = "DEST,,",
               DEST.row
      LINE.85 = "NODE,,",
               NODE.row
      LINE.86 = "JOBACCT1,Account field 1 from the job card,",
               JOBACCT1.row
      LINE.87 = "JOBACCT2,Account field 2 from the job card,",
               JOBACCT2.row
      LINE.88 = "JOBACCT3,Account field 3 from the job card,",
               JOBACCT3.row
      LINE.89 = "JOBACCT4,Account field 4 from the job card,",
               JOBACCT4.row
      LINE.90 = "JOBACCT5,Account field 5 from the job card,",
               JOBACCT5.row
      LINE.91 = "GRPNUM,,",
               GRPNUM.row
    end

    /*************************/
    /* JG PANEL (JOB GROUPS) */
    /*************************/
    if panel = 'JG' | panel = 'jg' then
    do
      LINE.0 = 12
      LINE.1 = "JOBGROUP,Job group name. fixed field,",
               JOBGROUP.row
      LINE.2 = "JOBGRPID,Group ID - Job ID (job number) of the associated logging job,",
               JOBGRPID.row
      LINE.3 = "OWNER,User ID of the owner of the job group,",
               OWNER.row
      LINE.4 = "STATUS,Current status of the job group,",
               STATUS.row
      LINE.5 = "CRETCODE,Current completion code of the job group,",
               CRETCODE.row
      LINE.6 = "SYSAFF,List of JES members where jobs in the group can run,",
               SYSAFF.row
      LINE.7 = "SCHENV,Scheduling environment in which jobs in the group can run,",
               SCHENV.row
      LINE.8 = "ERRSTAT,Current error status,",
               ERRSTAT.row
      LINE.9 = "ERRCOND,Condition that can cause the group to be in an error state,",
               ERRCOND.row
      LINE.10 = "ONERR,Action to take when a job group is in error,",
               ONERR.row
      LINE.11 = "SECLABEL,Security label associated with the job group,",
               SECLABEL.row
      LINE.12 = "MAXCC,Max condition code,",
               MAXCC.row
    end

    /******************************/
    /* SYM PANEL (SYSTEM SYMBOLS) */
    /******************************/
    if panel = 'SYM' | panel = 'sym' then
    do
      LINE.0 = 6
      LINE.1 = "SYMBOL,Symbol name. fixed field,",
               SYMBOL.row
      LINE.2 = "VALUE,Symbol value,",
               VALUE.row
      LINE.3 = "TYPE,Symbol type (static or dynamic),",
               TYPE.row
      LINE.4 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.5 = "SYSLEVEL,System level,",
               SYSLEVEL.row
      LINE.6 = "IEASYM,IEASYMxx value,",
               IEASYM.row
    end

    /******************************/
    /* SR PANEL (SYSTEM REQUESTS) */
    /******************************/
    if panel = 'SR' | panel = 'sr' then
    do
      LINE.0 = 17
      LINE.1 = "REPLYID,Reply ID. fixed field,",
               REPLYID.row
      LINE.2 = "SYSNAME,Originating system name,",
               SYSNAME.row
      LINE.3 = "JNAME,Name of the issuing job,",
               JNAME.row
      LINE.4 = "MSGTEXT,Message text,",
               MSGTEXT.row
      LINE.5 = "JOBID,ID of the issuing job,",
               JOBID.row
      LINE.6 = "DATEE,Date the message was issued,",
               DATEE.row
      LINE.7 = "TIMEE,Time the message was issued,",
               TIMEE.row
      LINE.8 = "CONSOLE,Target console,",
               CONSOLE.row
      LINE.9 = "ROUTECD,First 28 routing codes,",
               ROUTECD.row
      LINE.10 = "DESC,Descriptor codes,",
               DESC.row
      LINE.11 = "MSGTYPE,Message type,",
               MSGTYPE.row
      LINE.12 = "QUEUE,Queue the message is on,",
               QUEUE.row
      LINE.13 = "AUTOREPLY,Automatic reply indicator,",
               AUTOREPLY.row
      LINE.14 = "AUTODELAY,Message delay until auto reply is done (seconds),",
               AUTODELAY.row
      LINE.15 = "AUTOTIME,Date and time when auto reply will be done,",
               AUTOTIME.row
      LINE.16 = "AUTOTEXT,Automatic reply text,",
               AUTOTEXT.row
      LINE.17 = "ELAPSED,Message issued elapsed time in ddd:hh:mm:ss format,",
               ELAPSED.row
    end

    /****************/
    /* MAS PANEL () */
    /****************/
    if panel = 'MAS' | panel = 'mas' then
    do
      LINE.0 = 39
      LINE.1 = "NAME,Member name. fixed field,",
               NAME.row
      LINE.2 = "STATUS,Member status,",
               STATUS.row
      LINE.3 = "SYSID,The system ID number,",
               SYSID.row
      LINE.4 = "PREVCKPT,Seconds elapsed since the previous checkpoint,",
               PREVCKPT.row
      LINE.5 = "CKPTHOLD,Checkpoint hold in hundredths of seconds,",
               CKPTHOLD.row
      LINE.6 = "ACTHOLD,Actual checkpoint hold in hundredths of seconds,",
               ACTHOLD.row
      LINE.7 = "DORMANCY,Checkpoint dormancy (minimum. maximum),",
               DORMANCY.row
      LINE.8 = "ACTDORM,Actual checkpoint dormancy,",
               ACTDORM.row
      LINE.9 = "SYNCTOL,Checkpoint synchronization tolerance in seconds,",
               SYNCTOL.row
      LINE.10 = "SYSMODE,Independent mode,",
               SYSMODE.row
      LINE.11 = "RSYSID,Name of member performing a $ESYS,",
               RSYSID.row
      LINE.12 = "SYSNAME,System name of the MVS image the JES2 system is active on,",
               SYSNAME.row
      LINE.13 = "VERSION,JES2 version the system is running,",
               VERSION.row
      LINE.14 = "LASTCKPT,Last date and time checkpoint was taken,",
               LASTCKPT.row
      LINE.15 = "COMCHAR,Command character,",
               COMCHAR.row
      LINE.16 = "JESNAME,JES2 subsystem name,",
               JESNAME.row
      LINE.17 = "SLEVEL,JES2 service level,",
               SLEVEL.row
      LINE.18 = "BOSS,JES2 member boss,",
               BOSS.row
      LINE.19 = "GLOBAL,JES3 global,",
               GLOBAL.row
      LINE.20 = "COMMAND,Command in progress,",
               COMMAND.row
      LINE.21 = "TYPE,Last start type for the member,",
               TYPE.row
      LINE.22 = "DATEE,Date and time the member was started,",
               DATEE.row
      LINE.23 = "LASTGCON,Last time global was contacted (JES3 only),",
               LASTGCON.row
      LINE.24 = "PTRACK,Primary track group allocation (JES3 only),",
               PTRACK.row
      LINE.25 = "STRACK,Secondary track group allocation (JES3 only),",
               STRACK.row
      LINE.26 = "WTOLIM,WTO message limit (JES3 only),",
               WTOLIM.row
      LINE.27 = "WTOINT,WTO message interval (JES3 only),",
               WTOINT.row
      LINE.28 = "PCSALIM,Protected buffer CSA limit (JES3 only),",
               PCSALIM.row
      LINE.29 = "PAUXLIM,Protected buffer JES3 auxiliary limit (JES3 only),",
               PAUXLIM.row
      LINE.30 = "PFIXED,Fixed protected buffers (JES3 only),",
               PFIXED.row
      LINE.31 = "USRPAGE,User pages per open SYSOUT data set (JES3 only),",
               USRPAGE.row
      LINE.32 = "SELMNAME,Selection mode name (JES3 only),",
               SELMNAME.row
      LINE.33 = "SPARTN,JES3 spool partition name,",
               SPARTN.row
      LINE.34 = "MSGPRF,Message prefix (JES3 only),",
               MSGPRF.row
      LINE.35 = "MSGDEST,Message destination (JES3 only),",
               MSGDEST.row
      LINE.36 = "CONSTAT,Connect status (JES3 only),",
               CONSTAT.row
      LINE.37 = "ATTSTAT,Attach status (JES3 only),",
               ATTSTAT.row
      LINE.38 = "CKPTLEV,JES2 checkpoint level ($ACTIVATE level),",
               CKPTLEV.row
      LINE.39 = "ALERT,Types of alert messages outstanding (JES2 only),",
               ALERT.row
    end

    /**************************/
    /* JC PANEL (JOB CLASSES) */
    /**************************/
    if panel = 'JC' | panel = 'jc' then
    do
      LINE.0 = 57
      LINE.1 = "JOBCL,Job class. fixed field,",
               JOBCL.row
      LINE.2 = "JSTATUS,Class status,",
               JSTATUS.row
      LINE.3 = "MEMBER,Member name (JES3 only),",
               MEMBER.row
      LINE.4 = "GROUP,Group name,",
               GROUP.row
      LINE.5 = "JMODE,Subsystem managing the class,",
               JMODE.row
      LINE.6 = "WAITCNT,Jobs waiting for execution (non-WLM) (JES2 only),",
               WAITCNT.row
      LINE.7 = "XEQCNT,Number of active jobs,",
               XEQCNT.row
      LINE.8 = "HOLDCNT,Number of held jobs (JES2 only),",
               HOLDCNT.row
      LINE.9 = "JCODISP,Output disposition (JES2 only),",
               JCODISP.row
      LINE.10 = "QHELD,Job class hold indicator (JES2 only),",
               QHELD.row
      LINE.11 = "JHOLD,Job hold indicator (JES2 only),",
               JHOLD.row
      LINE.12 = "XBM,Name of the XBM procedure (JES2 only),",
               XBM.row
      LINE.13 = "JCLIM,Job class limit for the system (JES2 only),",
               JCLIM.row
      LINE.14 = "TDEPTH,Job class limit for the system (JES3 only),",
               TDEPTH.row
      LINE.15 = "JPGN,Default performance-group number (JES2 only),",
               JPGN.row
      LINE.16 = "JAUTH,MVS operator command groups to be executed (JES2 only),",
               JAUTH.row
      LINE.17 = "BLP,Perform bypass label processing (JES2 only),",
               BLP.row
      LINE.18 = "COMMAND,Disposition. if read from the input stream (JES2 only),",
               COMMAND.row
      LINE.19 = "JLOG,Job log indicator,",
               JLOG.row
      LINE.20 = "MSGLEVEL,Message level value (JES2 only),",
               MSGLEVEL.row
      LINE.21 = "OUTPUT,SYSOUT write indicator (JES2 only),",
               OUTPUT.row
      LINE.22 = "PROCLIB,Default procedure library number (JES2 only),",
               PROCLIB.row
      LINE.23 = "REGION,Default region size for each job step (JES2 only),",
               REGION.row
      LINE.24 = "SWA,Location of SWA control blocks (JES2 only),",
               SWA.row
      LINE.25 = "TIME,Default maximum time each job step may run (JES2 only),",
               TIME.row
      LINE.26 = "ACCT,Account required on JCL JOB statement (JES2 only),",
               ACCT.row
      LINE.27 = "COPY,Queue jobs as if TYPRUN=COPY (JES2 only),",
               COPY.row
      LINE.28 = "JOURNAL,Save job-related information in a job journal,",
               JOURNAL.row
      LINE.29 = "PGMRNAME,Require programmer name on a JCL JOB statement (JES2 only),",
               PGMRNAME.row
      LINE.30 = "RESTART,Restart jobs after a JES warm start,",
               RESTART.row
      LINE.31 = "SCAN,Queue jobs for output after JCL conversion (JES2 only),",
               SCAN.row
      LINE.32 = "IEFUJP,Take the IEFUJP exit when a job is purged (JES2 only),",
               IEFUJP.row
      LINE.33 = "IEFUSO,Take the IEFUSO exit when SYSOUT limit is reached (JES2 only),",
               IEFUSO.row
      LINE.34 = "TYPE6,Produce type 6 SMF records (JES2 only),",
               TYPE6.row
      LINE.35 = "TYPE26,Produce type 26 SMF records (JES2 only),",
               TYPE26.row
      LINE.36 = "CONDPURG,Conditionally purge system data sets (JES2 only),",
               CONDPURG.row
      LINE.37 = "JMCLASS,Message class for all time-sharing sessions (JES2 only),",
               JMCLASS.row
      LINE.38 = "SCHENJC,Scheduling environment (JES2 only),",
               SCHENJC.row
      LINE.39 = "JESLOG,Spin options for the job-log and message-log,",
               JESLOG.row
      LINE.40 = "XBMPROC,Procedure name for XBM/2 job (JES2 only),",
               XBMPROC.row
      LINE.41 = "DUPJOB,Duplicate job names allowed (JES2 only),",
               DUPJOB.row
      LINE.42 = "SDEPTH,Setup depth (JES3 only),",
               SDEPTH.row
      LINE.43 = "PARTNAM,Spool partition name (JES3 only),",
               PARTNAM.row
      LINE.44 = "PRITRK,Primary track group allocation (JES3 only),",
               PRITRK.row
      LINE.45 = "SECTRK,Secondary track group allocation (JES3 only),",
               SECTRK.row
      LINE.46 = "PRIO,Priority (JES3 only),",
               PRIO.row
      LINE.47 = "JOBRC,Step completion code reported as job completion code (JES2 only),",
               JOBRC.row
      LINE.48 = "CLACTIVE,Indicates if the class is active (JES2 only),",
               CLACTIVE.row
      LINE.49 = "SYSSYM,Are system symbols allowed in batch jobs (JES2 only),",
               SYSSYM.row
      LINE.50 = "DSENQSHR,Is data set enqueue sharing allowed (JES2 only),",
               DSENQSHR.row
      LINE.51 = "PROMORT,STARTBY promotion rate (JES2 only),",
               PROMORT.row
      LINE.52 = "GDGBIAS,GDG bias option,",
               GDGBIAS.row
      LINE.53 = "SYSNAME,System name for member (JES3 only),",
               SYSNAME.row
      LINE.54 = "SELMODE,Selection mode name (JES3 only),",
               SELMODE.row
      LINE.55 = "DESC,Job class description,",
               DESC.row
      LINE.56 = "JESCANCEL,JES cancel option (allowed or restricted),",
               JESCANCEL.row
      LINE.57 = "PROCNAME,Default procedure library name (JES2 only),",
               PROCNAME.row
    end

    /*************************************/
    /* SE PANEL (SCHEDULING ENVIRONMENT) */
    /*************************************/
    if panel = 'SE' | panel = 'se' then
    do
      LINE.0 = 3
      LINE.1 = "SCHENV,Scheduling environment name. fixed field,",
               SCHENV.row
      LINE.2 = "DESCRIPT,Description of scheduling environment,",
               DESCRIPT.row
      LINE.3 = "SYSTEMS,Systems with the scheduling environment available,",
               SYSTEMS.row
    end

    /*****************************/
    /* RES PANEL (WLM RESOURCES) */
    /*****************************/
    if panel = 'RES' | panel = 'res' then
    do
      LINE.0 = 21
      LINE.1 = "RESOURCE,Resource name. fixed field,",
               RESOURCE.row
      LINE.2 = "REQSTATE,Required state (not supported in REXX),",
               REQSTATE.row
      LINE.3 = "SYS1,Status of resource on the system,",
               SYS1.row
      LINE.4 = "SYS2,Status of resource on the system,",
               SYS2.row
      LINE.5 = "SYS3,Status of resource on the system,",
               SYS3.row
      LINE.6 = "SYS4,Status of resource on the system,",
               SYS4.row
      LINE.7 = "SYS5,Status of resource on the system,",
               SYS5.row
      LINE.8 = "SYS6,Status of resource on the system,",
               SYS6.row
      LINE.9 = "SYS7,Status of resource on the system,",
               SYS7.row
      LINE.10 = "SYS8,Status of resource on the system,",
               SYS8.row
      LINE.11 = "SYS9,Status of resource on the system,",
               SYS9.row
      LINE.12 = "SYS10,Status of resource on the system,",
               SYS10.row
      LINE.13 = "SYS11,Status of resource on the system,",
               SYS11.row
      LINE.14 = "SYS12,Status of resource on the system,",
               SYS12.row
      LINE.15 = "SYS13,Status of resource on the system,",
               SYS13.row
      LINE.16 = "SYS14,Status of resource on the system,",
               SYS14.row
      LINE.17 = "SYS15,Status of resource on the system,",
               SYS15.row
      LINE.18 = "SYS16,Status of resource on the system,",
               SYS16.row
      LINE.19 = "SYS17,Status of resource on the system,",
               SYS17.row
      LINE.20 = "SYS18,Status of resource on the system,",
               SYS18.row
      LINE.21 = "SYS19,Status of resource on the system,",
               SYS19.row
    end

    /************************/
    /* ENC PANEL (ENCLAVES) */
    /************************/
    if panel = 'ENC' | panel = 'enc' then
    do
      LINE.0 = 35
      LINE.1 = "NAME,Enclave token. fixed field,",
               NAME.row
      LINE.2 = "SSTYPE,Subsystem type (for example. DB2. MQ),",
               SSTYPE.row
      LINE.3 = "STATUS,Active or inactive,",
               STATUS.row
      LINE.4 = "ESRVCLS,Service class,",
               ESRVCLS.row
      LINE.5 = "PERIOD,Period number,",
               PERIOD.row
      LINE.6 = "PGN,Performance group,",
               PGN.row
      LINE.7 = "RPTCLS,Report class,",
               RPTCLS.row
      LINE.8 = "RESGROUP,Resource group,",
               RESGROUP.row
      LINE.9 = "CPU,CPU time used,",
               CPU.row
      LINE.10 = "OWNSYS,Enclave owner system,",
               OWNSYS.row
      LINE.11 = "JNAME,Enclave owner jobname,",
               JNAME.row
      LINE.12 = "ASID,Enclave owner ASID (original only),",
               ASID.row
      LINE.13 = "ASIDX,Enclave owner ASID in hex (original only),",
               ASIDX.row
      LINE.14 = "ORIGINAL,Is an exported enclave the original,",
               ORIGINAL.row
      LINE.15 = "ESCOPE,Scope of the enclave,",
               ESCOPE.row
      LINE.16 = "TYPE,IND (Independent) or DEP (dependent),",
               TYPE.row
      LINE.17 = "WORKLOAD,Workload name,",
               WORKLOAD.row
      LINE.18 = "QUIESCE,Is the enclave in a quiesce delay,",
               QUIESCE.row
      LINE.19 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.20 = "SYSNAME,System that provided the data,",
               SYSNAME.row
      LINE.21 = "SUBSYS,Subsystem name,",
               SUBSYS.row
      LINE.22 = "ZAAPTIME,zAAP service time,",
               ZAAPTIME.row
      LINE.23 = "ZAAPCPTM,GP service time eligible for a zAAP,",
               ZAAPCPTM.row
      LINE.24 = "ZIIPTIME,zIIP service time,",
               ZIIPTIME.row
      LINE.25 = "ZIIPCPTM,Accumulated zIIP on CP time. in seconds,",
               ZIIPCPTM.row
      LINE.26 = "PROMOTED,Promoted due to chronic resource contention,",
               PROMOTED.row
      LINE.27 = "ZAAPNTIM,Normalized zAAP service time. in seconds,",
               ZAAPNTIM.row
      LINE.28 = "ZIIPNTIM,Normalized zIIP service time. in seconds,",
               ZIIPNTIM.row
      LINE.29 = "CPUCRIT,CPU protection,",
               CPUCRIT.row
      LINE.30 = "ARRTIME,Date and time the enclave was created,",
               ARRTIME.row
      LINE.31 = "ARRINTV,Interval since the enclave was created,",
               ARRINTV.row
      LINE.32 = "IOPRIOGRP,WLM I/O priority group,",
               IOPRIOGRP.row
      LINE.33 = "USERID,User ID associated with the request,",
               USERID.row
      LINE.34 = "TRESGROUP,Tenant resource group indicator (yes or no),",
               TRESGROUP.row
      LINE.35 = "SCOPE,Scope of the enclave,",
               SCOPE.row
    end

    /*****************************/
    /* PS PANEL (UNIX PROCESSES) */
    /*****************************/
    if panel = 'PS' | panel = 'ps' then
    do
      LINE.0 = 25
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,Job ID of the process,",
               JOBID.row
      LINE.3 = "STATUS,Status of the process,",
               STATUS.row
      LINE.4 = "OWNERID,User ID of owner,",
               OWNERID.row
      LINE.5 = "STATE,State of the process or most recently created thread,",
               STATE.row
      LINE.6 = "CPU,CPU time used,",
               CPU.row
      LINE.7 = "PID,Process ID,",
               PID.row
      LINE.8 = "PPID,Parent process ID,",
               PPID.row
      LINE.9 = "ASID,Address space identifier,",
               ASID.row
      LINE.10 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.11 = "LATCHPID,PID on which this process is waiting,",
               LATCHPID.row
      LINE.12 = "COMMAND,Command that created process,",
               COMMAND.row
      LINE.13 = "SERVER,Server name,",
               SERVER.row
      LINE.14 = "TYPE,Server type,",
               TYPE.row
      LINE.15 = "ACTFILES,Number of active files,",
               ACTFILES.row
      LINE.16 = "MAXFILES,Maximum number of files,",
               MAXFILES.row
      LINE.17 = "TIMEE,Time process was started,",
               TIMEE.row
      LINE.18 = "DATEE,Date process was started,",
               DATEE.row
      LINE.19 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.20 = "SYSNAME,System name where process is executing,",
               SYSNAME.row
      LINE.21 = "SECLABEL,Security label of the process,",
               SECLABEL.row
      LINE.22 = "DATETIMEE,Date and time execution began (SDSF task of z/OSMF only),",
               DATETIMEE.row
      LINE.23 = "ZIIPTIME,System and user time on zIIP,",
               ZIIPTIME.row
      LINE.24 = "RUID,Process real user ID,",
               RUID.row
      LINE.25 = "EUID,Process effective user ID,",
               EUID.row
    end

    /**********************************/
    /* SYS PANEL (System Information) */
    /**********************************/
    if panel = 'SYS' | panel = 'sys' then
    do
      LINE.0 = 85
      LINE.1 = "SYSNAME,System name. fixed field,",
               SYSNAME.row
      LINE.2 = "SYSLEVEL,System level,",
               SYSLEVEL.row
      LINE.3 = "CPUPR,CPU percent busy for the system,",
               CPUPR.row
      LINE.4 = "SIO,Start I/O rate EXCPs per second,",
               SIO.row
      LINE.5 = "AUXPCT,Auxiliary storage percentage used,",
               AUXPCT.row
      LINE.6 = "CSAPCT,Common storage area percentage used,",
               CSAPCT.row
      LINE.7 = "SQAPCT,System queue area percentage used,",
               SQAPCT.row
      LINE.8 = "ECSAPCT,Extended common storage area percentage used,",
               ECSAPCT.row
      LINE.9 = "ESQAPCT,Extended system queue area percentage  used,",
               ESQAPCT.row
      LINE.10 = "UIC,High unreferenced interval count,",
               UIC.row
      LINE.11 = "SPOOLPCT,Spool utilization for primary JES,",
               SPOOLPCT.row
      LINE.12 = "CADSPCT,Common access dataspace percentage used of maximum defined,",
               CADSPCT.row
      LINE.13 = "PAGERATE,Paging rate,",
               PAGERATE.row
      LINE.14 = "REAL,Number of real storage frames online,",
               REAL.row
      LINE.15 = "REALAFC,Real storage available frame count,",
               REALAFC.row
      LINE.16 = "REALAFCB,Real storage available frame count below 16MB line,",
               REALAFCB.row
      LINE.17 = "FIXPCT,Percentage of real storage frames that fixed,",
               FIXPCT.row
      LINE.18 = "FIXBPCT,Percentage of real storage frames that are fixed below the 16MB line,",
               FIXBPCT.row
      LINE.19 = "MAXASID,Maximum number of address spaces,",
               MAXASID.row
      LINE.20 = "FREEASID,Number of free address spaces,",
               FREEASID.row
      LINE.21 = "BADASID,Number of non-reusable address spaces,",
               BADASID.row
      LINE.22 = "STCNUM,Number of active started tasks,",
               STCNUM.row
      LINE.23 = "TSUNUM,Number of active TSO users,",
               TSUNUM.row
      LINE.24 = "JOBNUM,Number of active batch jobs,",
               JOBNUM.row
      LINE.25 = "WTORNUM,Number of outstanding WTORs,",
               WTORNUM.row
      LINE.26 = "SYSPLEX,Sysplex name,",
               SYSPLEX.row
      LINE.27 = "LPAR,LPAR name,",
               LPAR.row
      LINE.28 = "VMUSER,VM user ID,",
               VMUSER.row
      LINE.29 = "JESNAME,Job entry subsystem name,",
               JESNAME.row
      LINE.30 = "JESNODE,JES node name,",
               JESNODE.row
      LINE.31 = "SMF,SMF system ID,",
               SMF.row
      LINE.32 = "IPLVOL,IPL volume serial,",
               IPLVOL.row
      LINE.33 = "IPLUNIT,IPL unit address,",
               IPLUNIT.row
      LINE.34 = "IPLDATE,IPL date,",
               IPLDATE.row
      LINE.35 = "IPLTYPE,IPL type,",
               IPLTYPE.row
      LINE.36 = "IPLDAYS,Number of days since last IPL,",
               IPLDAYS.row
      LINE.37 = "LOADPARM,Load parameter,",
               LOADPARM.row
      LINE.38 = "CVTVERID,CVT version ID associated with system,",
               CVTVERID.row
      LINE.39 = "LOADDSN,LOADxx data set name,",
               LOADDSN.row
      LINE.40 = "LOADUNIT,LOADxx unit address,",
               LOADUNIT.row
      LINE.41 = "IEASYS,IEASYSxx parameters for the system,",
               IEASYS.row
      LINE.42 = "IEASYM,IEASYMxx parameters for the system,",
               IEASYM.row
      LINE.43 = "GRS,GRS mode,",
               GRS.row
      LINE.44 = "HWNAME,Hardware name,",
               HWNAME.row
      LINE.45 = "CPC,Central processor complex node descriptor,",
               CPC.row
      LINE.46 = "MSU,MSU rating for processor,",
               MSU.row
      LINE.47 = "SYSMSU,MSU rating for image,",
               SYSMSU.row
      LINE.48 = "AVGMSU,Four hour rolling MSU for system,",
               AVGMSU.row
      LINE.49 = "CPUNUM,Number of online CPUs,",
               CPUNUM.row
      LINE.50 = "ZAAPNUM,Number of online zAAP processors,",
               ZAAPNUM.row
      LINE.51 = "ZIIPNUM,Number of online zIIP processors,",
               ZIIPNUM.row
      LINE.52 = "OSCONFIG,Operating system configuration,",
               OSCONFIG.row
      LINE.53 = "EDT,Eligible device table ID,",
               EDT.row
      LINE.54 = "NUCLST,NUCLSTxx member,",
               NUCLST.row
      LINE.55 = "IEANUC,IEANUCxx member,",
               IEANUC.row
      LINE.56 = "IODFDSN,IODF data set name,",
               IODFDSN.row
      LINE.57 = "IODFDATE,Date and time IODF last changed,",
               IODFDATE.row
      LINE.58 = "CATDSN,Master catalog data set name,",
               CATDSN.row
      LINE.59 = "CATVOL,Master catalog volume serial,",
               CATVOL.row
      LINE.60 = "MLA,Multi-level alias setting for system,",
               MLA.row
      LINE.61 = "CATTYPE,Master catalog type,",
               CATTYPE.row
      LINE.62 = "NETID,VTAM network ID,",
               NETID.row
      LINE.63 = "SSCP,VTAM SSCP name,",
               SSCP.row
      LINE.64 = "STATDATE,Date and time statistics collected,",
               STATDATE.row
      LINE.65 = "IPLCUNIT,IPL unit address (current),",
               IPLCUNIT.row
      LINE.66 = "IODFUNIT,IODF unit address (original),",
               IODFUNIT.row
      LINE.67 = "IODFCUNIT,IODF unit address (current),",
               IODFCUNIT.row
      LINE.68 = "JESTYPE,JES type for primary JES (JES2 or JES3),",
               JESTYPE.row
      LINE.69 = "TZOFFSET,Time zone offset from UTC,",
               TZOFFSET.row
      LINE.70 = "HCSUCCESS,HealthCheck success count,",
               HCSUCCESS.row
      LINE.71 = "HCSEVLOW,HealthCheck severity LOW,",
               HCSEVLOW.row
      LINE.72 = "HCSEVMEDIUM,HealthCheck severity MEDIUM,",
               HCSEVMEDIUM.row
      LINE.73 = "HCSEVHIGH,HealthCheck severity HIGH,",
               HCSEVHIGH.row
      LINE.74 = "BOOST,Boost status,",
               BOOST.row
      LINE.75 = "BOOSTTYPE,Boost type,",
               BOOSTTYPE.row
      LINE.76 = "BOOSTCLASS,Boost class,",
               BOOSTCLASS.row
      LINE.77 = "BOOSTREQ,Boost requestor,",
               BOOSTREQ.row
      LINE.78 = "BOOSTDATE,Boost expected end date-time,",
               BOOSTDATE.row
      LINE.79 = "BOOSTINT,Boost interval until end,",
               BOOSTINT.row
      LINE.80 = "DMEMSYS,Dedicated memory in use by system (Gb),",
               DMEMSYS.row
      LINE.81 = "DMEM,Dedicated memory available (Gb),",
               DMEM.row
      LINE.82 = "DMEMPCT,Percentage of available dedicated memory in use,",
               DMEMPCT.row
      LINE.83 = "REALPCT,Percentage of real memory in use,",
               REALPCT.row
      LINE.84 = "UUID,Software instance UUID,",
               UUID.row
      LINE.85 = "VALIDBOOT,Validated boot status,",
               VALIDBOOT.row
    end

    /***********************/
    /* ENQ PANEL (ENQUEUE) */
    /***********************/
    if panel = 'ENQ' | panel = 'enq' then
    do
      LINE.0 = 20
      LINE.1 = "MINOR,Enqueue minor name (RNAME). fixed field,",
               MINOR.row
      LINE.2 = "MAJOR,Enqueue major name (QNAME),",
               MAJOR.row
      LINE.3 = "REQTYPE,Request type (SHR or EXC),",
               REQTYPE.row
      LINE.4 = "JOBNAME,Jobname holding or requesting enqueue,",
               JOBNAME.row
      LINE.5 = "ASID,Jobname ASID (decimal),",
               ASID.row
      LINE.6 = "ASIDX,Jobname ASID (hexadecimal),",
               ASIDX.row
      LINE.7 = "LEVEL,Request level (ENQ. Reserve. Global enq),",
               LEVEL.row
      LINE.8 = "SMC,Step must complete indicator,",
               SMC.row
      LINE.9 = "SCOPE,Enqueue scope (step. system. systems. global),",
               SCOPE.row
      LINE.10 = "STATUS,Resource status (own. wait),",
               STATUS.row
      LINE.11 = "OWNERS,Number of resource owners for enqueue,",
               OWNERS.row
      LINE.12 = "WAITERS,Number of tasks waiting for enqueue,",
               WAITERS.row
      LINE.13 = "WAITEXC,Number of tasks waiting for exclusive use,",
               WAITEXC.row
      LINE.14 = "WAITSHR,Number of tasks waiting for shared use,",
               WAITSHR.row
      LINE.15 = "UNIT,Device address for reserves,",
               UNIT.row
      LINE.16 = "USERDATA,User data passed on ISGENQ,",
               USERDATA.row
      LINE.17 = "REQTIME,Date and time of request,",
               REQTIME.row
      LINE.18 = "ENQTOKEN,Enqueue token,",
               ENQTOKEN.row
      LINE.19 = "RNAMEL,Longer version of minor name. up to 127 characters,",
               RNAMEL.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
    end

    /*******************************/
    /* ENQC PANEL (ENQ CONTENTION) */
    /*******************************/
    if panel = 'ENQC' | panel = 'enqc' then
    do
      LINE.0 = 20
      LINE.1 = "MINOR,Enqueue minor name (RNAME). fixed field,",
               MINOR.row
      LINE.2 = "MAJOR,Enqueue major name (QNAME),",
               MAJOR.row
      LINE.3 = "REQTYPE,Request type (SHR or EXC),",
               REQTYPE.row
      LINE.4 = "JOBNAME,Jobname holding or requesting enqueue,",
               JOBNAME.row
      LINE.5 = "ASID,Jobname ASID (decimal),",
               ASID.row
      LINE.6 = "ASIDX,Jobname ASID (hexadecimal),",
               ASIDX.row
      LINE.7 = "LEVEL,Request level (ENQ. Reserve. Global enq),",
               LEVEL.row
      LINE.8 = "SMC,Step must complete indicator,",
               SMC.row
      LINE.9 = "SCOPE,Enqueue scope (step. system. systems. global),",
               SCOPE.row
      LINE.10 = "STATUS,Resource status (own. wait),",
               STATUS.row
      LINE.11 = "OWNERS,Number of resource owners for enqueue,",
               OWNERS.row
      LINE.12 = "WAITERS,Number of tasks waiting for enqueue,",
               WAITERS.row
      LINE.13 = "WAITEXC,Number of tasks waiting for exclusive use,",
               WAITEXC.row
      LINE.14 = "WAITSHR,Number of tasks waiting for shared use,",
               WAITSHR.row
      LINE.15 = "UNIT,Device address for reserves,",
               UNIT.row
      LINE.16 = "USERDATA,User data passed on ISGENQ,",
               USERDATA.row
      LINE.17 = "REQTIME,Date and time of request,",
               REQTIME.row
      LINE.18 = "ENQTOKEN,Enqueue token,",
               ENQTOKEN.row
      LINE.19 = "RNAMEL,Longer version of minor name. up to 127 characters,",
               RNAMEL.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
    end

    /***********************************/
    /* ENQD PANEL (ENQUEUED DATA SETS) */
    /***********************************/
    if panel = 'ENQD' | panel = 'enqd' then
    do
      LINE.0 = 20
      LINE.1 = "MINOR,Enqueue minor name (RNAME). fixed field,",
               MINOR.row
      LINE.2 = "MAJOR,Enqueue major name (QNAME),",
               MAJOR.row
      LINE.3 = "REQTYPE,Request type (SHR or EXC),",
               REQTYPE.row
      LINE.4 = "JOBNAME,Jobname holding or requesting enqueue,",
               JOBNAME.row
      LINE.5 = "ASID,Jobname ASID (decimal),",
               ASID.row
      LINE.6 = "ASIDX,Jobname ASID (hexadecimal),",
               ASIDX.row
      LINE.7 = "LEVEL,Request level (ENQ. Reserve. Global enq),",
               LEVEL.row
      LINE.8 = "SMC,Step must complete indicator,",
               SMC.row
      LINE.9 = "SCOPE,Enqueue scope (step. system. systems. global),",
               SCOPE.row
      LINE.10 = "STATUS,Resource status (own. wait),",
               STATUS.row
      LINE.11 = "OWNERS,Number of resource owners for enqueue,",
               OWNERS.row
      LINE.12 = "WAITERS,Number of tasks waiting for enqueue,",
               WAITERS.row
      LINE.13 = "WAITEXC,Number of tasks waiting for exclusive use,",
               WAITEXC.row
      LINE.14 = "WAITSHR,Number of tasks waiting for shared use,",
               WAITSHR.row
      LINE.15 = "UNIT,Device address for reserves,",
               UNIT.row
      LINE.16 = "USERDATA,User data passed on ISGENQ,",
               USERDATA.row
      LINE.17 = "REQTIME,Date and time of request,",
               REQTIME.row
      LINE.18 = "ENQTOKEN,Enqueue token,",
               ENQTOKEN.row
      LINE.19 = "RNAMEL,Longer version of minor name. up to 127 characters,",
               RNAMEL.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
    end

    /******************************/
    /* DYNX PANEL (DYNAMIC EXITS) */
    /******************************/
    if panel = 'DYNX' | panel = 'dynx' then
    do
      LINE.0 = 17
      LINE.1 = "EXITNAME,Dynamic exit name. fixed field,",
               EXITNAME.row
      LINE.2 = "SEQ,Sequence number for module in list,",
               SEQ.row
      LINE.3 = "MODNAME,Module name implementing exit,",
               MODNAME.row
      LINE.4 = "ACTIVE,Exit active (YES or NO),",
               ACTIVE.row
      LINE.5 = "FASTPATH,Exit fast-path option (YES or NO),",
               FASTPATH.row
      LINE.6 = "MODEPA,Module entry point address,",
               MODEPA.row
      LINE.7 = "MODLOADPT,Module load point address if available,",
               MODLOADPT.row
      LINE.8 = "MODSIZE,Module length if available,",
               MODSIZE.row
      LINE.9 = "JNAME,Jobname for which exit is to get control,",
               JNAME.row
      LINE.10 = "STOKEN,STOKEN for which exit is to get control,",
               STOKEN.row
      LINE.11 = "ABENDNUM,Number of abends before exit inactivates,",
               ABENDNUM.row
      LINE.12 = "ABENDCON,Consecutive abend option (YES or NO),",
               ABENDCON.row
      LINE.13 = "SEQMAX,Maximum module sequence number,",
               SEQMAX.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,Level of operating system,",
               SYSLEVEL.row
      LINE.16 = "TYPE,Exit type,",
               TYPE.row
      LINE.17 = "ABENDSLEFT,Number of abends remaining before inactivation,",
               ABENDSLEFT.row
    end

    /****************************/
    /* AS PANEL (ADDRESS SPACE) */
    /****************************/
    if panel = 'AS' | panel = 'as' then
    do
      LINE.0 = 56
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.3 = "REAL,Current utilization of real storage in frames,",
               REAL.row
      LINE.4 = "FIXED,Number of fixed real storage frames,",
               FIXED.row
      LINE.5 = "CSA,CSA storage below the 16MB line in bytes,",
               CSA.row
      LINE.6 = "CSAPCT,Percentage of CSA below the 16MB line being used,",
               CSAPCT.row
      LINE.7 = "ECSA,CSA storage above the 16MB line in bytes,",
               ECSA.row
      LINE.8 = "ECSAPCT,Percentage of CSA above the 16MB line being used,",
               ECSAPCT.row
      LINE.9 = "SQA,SQA storage below the 16MB line in bytes,",
               SQA.row
      LINE.10 = "SQAPCT,Percentage of SQA below the 16MB line being used,",
               SQAPCT.row
      LINE.11 = "ESQA,SQA storage above the 16MB line in bytes,",
               ESQA.row
      LINE.12 = "ESQAPCT,Percentage of SQA above the 16MB line being used,",
               ESQAPCT.row
      LINE.13 = "AUX,Non-VIO slots being used,",
               AUX.row
      LINE.14 = "MEMLIMIT,Memory limit for 64-bit storage objects,",
               MEMLIMIT.row
      LINE.15 = "MOBJNUM,Number of memory objects for address space,",
               MOBJNUM.row
      LINE.16 = "MOBJ,Total allocated memory object size in MB,",
               MOBJ.row
      LINE.17 = "MOBJHWM,High-water mark allocated to memory objects in MB,",
               MOBJHWM.row
      LINE.18 = "HVCOMNUM,Number of high virtual common memory objects,",
               HVCOMNUM.row
      LINE.19 = "HVCOM,High virtual common memory size in MB,",
               HVCOM.row
      LINE.20 = "HVCOMHWM,High virtual common memory high-water mark in MB,",
               HVCOMHWM.row
      LINE.21 = "SHRMONUM,Number of shared memory objects for address space,",
               SHRMONUM.row
      LINE.22 = "SHRMO,Total size of shared memory objects in MB,",
               SHRMO.row
      LINE.23 = "SHRMOHWM,Shared memory objects high-water mark in MB,",
               SHRMOHWM.row
      LINE.24 = "FIXEDB,Number of fixed frames below the 16MB line,",
               FIXEDB.row
      LINE.25 = "STEPN,Step name,",
               STEPN.row
      LINE.26 = "PROCS,Procedure step name,",
               PROCS.row
      LINE.27 = "JOBID,JES job ID. or work ID,",
               JOBID.row
      LINE.28 = "OWNERID,User ID of job creator,",
               OWNERID.row
      LINE.29 = "POS,Address space position,",
               POS.row
      LINE.30 = "SWAPR,Swap out reason code,",
               SWAPR.row
      LINE.31 = "JTYPE,Job type (STC. TSU. JOB),",
               JTYPE.row
      LINE.32 = "ASID,Address space identifier,",
               ASID.row
      LINE.33 = "SUBSYS,Subsystem name,",
               SUBSYS.row
      LINE.34 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.35 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.36 = "SCSAPCT,System CSA usage percentage,",
               SCSAPCT.row
      LINE.37 = "SECSAPCT,System ECSA usage percentage,",
               SECSAPCT.row
      LINE.38 = "SSQAPCT,System SQA usage percentage,",
               SSQAPCT.row
      LINE.39 = "SESQAPCT,System ESQA usage percentage,",
               SESQAPCT.row
      LINE.40 = "AUXPCT,Auxiliary storage utilization,",
               AUXPCT.row
      LINE.41 = "REALAFC,Current real storage available frame count,",
               REALAFC.row
      LINE.42 = "PRIV,Private storage below 16MB line (bytes),",
               PRIV.row
      LINE.43 = "PRIVUSE,Private storage below 16MB line used (bytes),",
               PRIVUSE.row
      LINE.44 = "PRIVPCT,Percentage of private storage below 16MB line used,",
               PRIVPCT.row
      LINE.45 = "EPRIV,Private storage above 16MB line (bytes),",
               EPRIV.row
      LINE.46 = "EPRIVUSE,Private storage above 16MB line used (bytes),",
               EPRIVUSE.row
      LINE.47 = "EPRIVPCT,Percentage of private storage above 16MB line used,",
               EPRIVPCT.row
      LINE.48 = "AUXSCM,SCM block count,",
               AUXSCM.row
      LINE.49 = "MOBJREAL,Real frames backing memory objects,",
               MOBJREAL.row
      LINE.50 = "MOBJAUX,Auxiliary storage slots backing,",
               MOBJAUX.row
      LINE.51 = "STDATE,Start date,",
               STDATE.row
      LINE.52 = "DMEM,Amount of dedicated memory assigned (Gb),",
               DMEM.row
      LINE.53 = "DMEMPCT,Percentage of dedicated memory in use,",
               DMEMPCT.row
      LINE.54 = "MEMLIMSRC,Source of MEMLIMIT,",
               MEMLIMSRC.row
      LINE.55 = "REAL2GB,2GB Pages backed in real storage,",
               REAL2GB.row
      LINE.56 = "ELAPSED,Address space elapsed time in ddd:hh:mm:ss format,",
               ELAPSED.row
    end

    /***************************/
    /* INIT PANEL (INITIATORS) */
    /***************************/
    if panel = 'INIT' | panel = 'init' then
    do
      LINE.0 = 31
      LINE.1 = "INTNAME,Initiator ID. fixed field,",
               INTNAME.row
      LINE.2 = "STATUS,Initiator status,",
               STATUS.row
      LINE.3 = "ICLASS,JES initiator classes (JES2 only),",
               ICLASS.row
      LINE.4 = "JNAME,Job name,",
               JNAME.row
      LINE.5 = "STEPN,Job step name,",
               STEPN.row
      LINE.6 = "PROCS,Procedure step name (JES2 only),",
               PROCS.row
      LINE.7 = "JOBID,Job ID or work ID,",
               JOBID.row
      LINE.8 = "JCLASS,JES input class,",
               JCLASS.row
      LINE.9 = "ASID,Address space identifier,",
               ASID.row
      LINE.10 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.11 = "OWNERID,User ID of the owner of the active job,",
               OWNERID.row
      LINE.12 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.13 = "DSYSID,JES member name,",
               DSYSID.row
      LINE.14 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.15 = "JESLEVEL,JES version and release,",
               JESLEVEL.row
      LINE.16 = "SECLABEL,Security label of the job,",
               SECLABEL.row
      LINE.17 = "SRVCLASS,Service class of active job. or WLM initiator,",
               SRVCLASS.row
      LINE.18 = "IMODE,Initiator mode,",
               IMODE.row
      LINE.19 = "GROUP,Group name,",
               GROUP.row
      LINE.20 = "RESTYPE,Resource type,",
               RESTYPE.row
      LINE.21 = "ICLASS1,Class 1 including multi-character (JES2 only),",
               ICLASS1.row
      LINE.22 = "ICLASS2,Class 2 including multi-character (JES2 only),",
               ICLASS2.row
      LINE.23 = "ICLASS3,Class 3 including multi-character (JES2 only),",
               ICLASS3.row
      LINE.24 = "ICLASS4,Class 4 including multi-character (JES2 only),",
               ICLASS4.row
      LINE.25 = "ICLASS5,Class 5 including multi-character (JES2 only),",
               ICLASS5.row
      LINE.26 = "ICLASS6,Class 6 including multi-character (JES2 only),",
               ICLASS6.row
      LINE.27 = "ICLASS7,Class 7 including multi-character (JES2 only),",
               ICLASS7.row
      LINE.28 = "ICLASS8,Class 8 including multi-character (JES2 only),",
               ICLASS8.row
      LINE.29 = "INTNUM,Initiator number (JES2 only),",
               INTNUM.row
      LINE.30 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.31 = "JNUM,Job number,",
               JNUM.row
    end

    /************************/
    /* LNK PANEL (LINKLIST) */
    /************************/
    if panel = 'LNK' | panel = 'lnk' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "APF,APF indicator,",
               APF.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.12 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.13 = "SETNAME,Link list set name,",
               SETNAME.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /******************************/
    /* LPA PANEL (LINK PACK AREA) */
    /******************************/
    if panel = 'LPA' | panel = 'lpa' then
    do
      LINE.0 = 14
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "APF,APF indicator,",
               APF.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.12 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.13 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.14 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /*******************************************/
    /* APF PANEL (AUTHORIZED PROGRAM FACILITY) */
    /*******************************************/
    if panel = 'APF' | panel = 'apf' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "STATUS,Data set status,",
               STATUS.row
      LINE.5 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.6 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.7 = "SMS,SMS indicator,",
               SMS.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "DEFVOL,Defined volume serial,",
               DEFVOL.row
      LINE.12 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.13 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /****************************/
    /* RAC PANEL (RACF CLASSES) */
    /****************************/
    if panel = 'RAC' | panel = 'rac' then
    do
      LINE.0 = 24
      LINE.1 = "NAME,Class name. fixed field,",
               NAME.row
      LINE.2 = "XREF,Member/group cross reference,",
               XREF.row
      LINE.3 = "ACTIVE,Active indicator (yes or no),",
               ACTIVE.row
      LINE.4 = "DYNAMIC,Dynamic indicator (yes or no),",
               DYNAMIC.row
      LINE.5 = "MAXLEN,Maximum profile length (ENTITYX),",
               MAXLEN.row
      LINE.6 = "DEFAULTRC,Default return code,",
               DEFAULTRC.row
      LINE.7 = "RACLIST,Raclist setting,",
               RACLIST.row
      LINE.8 = "GROUP,Resource group indicator (yes or no),",
               GROUP.row
      LINE.9 = "UACC,Universal access level,",
               UACC.row
      LINE.10 = "OPERATIONS,Operations indicator (yes or no),",
               OPERATIONS.row
      LINE.11 = "GENLIST,Genlist indicator (yes or no),",
               GENLIST.row
      LINE.12 = "SIGNAL,ENF signal indicator (yes or no),",
               SIGNAL.row
      LINE.13 = "SECLABEL,Seclabel indicator (yes or no),",
               SECLABEL.row
      LINE.14 = "IBM,IBM supplied (yes or no),",
               IBM.row
      LINE.15 = "POSIT,Posit value,",
               POSIT.row
      LINE.16 = "KEYQUAL,Key qualifiers,",
               KEYQUAL.row
      LINE.17 = "MAC,Mandatory access check,",
               MAC.row
      LINE.18 = "MIXED,Mixed case indicator (yes or no),",
               MIXED.row
      LINE.19 = "FIRST,Profile first character syntax rules,",
               FIRST.row
      LINE.20 = "OTHER,Profile other characters syntax rules,",
               OTHER.row
      LINE.21 = "ORIGLEN,Original maximum length (ENTITY),",
               ORIGLEN.row
      LINE.22 = "PROFILE,Profiles allowed (yes or no),",
               PROFILE.row
      LINE.23 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.24 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /******************************/
    /* PAG PANEL (PAGE DATA SETS) */
    /******************************/
    if panel = 'PAG' | panel = 'pag' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "TYPE,Data set type,",
               TYPE.row
      LINE.3 = "SLOTS,Data set slots defined,",
               SLOTS.row
      LINE.4 = "USENUM,Number of data set slots in use,",
               USENUM.row
      LINE.5 = "USEPCT,Percentage of total slots in use,",
               USEPCT.row
      LINE.6 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.7 = "STATUS,Data set status,",
               STATUS.row
      LINE.8 = "VIO,VIO indicator,",
               VIO.row
      LINE.9 = "TOTERRS,Number of I/O errors,",
               TOTERRS.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.12 = "UNIT,Data set unit address,",
               UNIT.row
      LINE.13 = "DEVNAME,Data set device name,",
               DEVNAME.row
      LINE.14 = "CUNAME,Data set control unit name,",
               CUNAME.row
      LINE.15 = "SUBCHAN,Data set subchannel set,",
               SUBCHAN.row
    end

    /********************************************/
    /* PARM PANEL (PARMLIB DATASET INFORMATION) */
    /********************************************/
    if panel = 'PARM' | panel = 'parm' then
    do
      LINE.0 = 13
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "LRECL,Logical record length,",
               LRECL.row
      LINE.8 = "DSORG,Data set organization,",
               DSORG.row
      LINE.9 = "RECFM,Record format,",
               RECFM.row
      LINE.10 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.11 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.12 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.13 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /*****************************/
    /* CK PANEL (HEALTH CHECKER) */
    /*****************************/
    if panel = 'CK' | panel = 'ck' then
    do
      LINE.0 = 65
      LINE.1 = "NAME,Check name. fixed field,",
               NAME.row
      LINE.2 = "OWNER,Check owner,",
               OWNER.row
      LINE.3 = "STATE,Check state,",
               STATE.row
      LINE.4 = "STATUS,Check status,",
               STATUS.row
      LINE.5 = "RESULT,Result code,",
               RESULT.row
      LINE.6 = "DIAG1,Diagnostic data. word 1,",
               DIAG1.row
      LINE.7 = "DIAG2,Diagnostic data. word 2,",
               DIAG2.row
      LINE.8 = "DIAGFROM,Source of the diagnostic data,",
               DIAGFROM.row
      LINE.9 = "GLOBAL,Is the check global,",
               GLOBAL.row
      LINE.10 = "GLOBALSYS,System the global check is running on,",
               GLOBALSYS.row
      LINE.11 = "EXCOUNT,Number of exceptions detected,",
               EXCOUNT.row
      LINE.12 = "COUNT,Number of times the check has been invoked,",
               COUNT.row
      LINE.13 = "FAIL,Number of times the check failed,",
               FAIL.row
      LINE.14 = "SEVERITY,Severity level (HIGH.MEDIUM.LOW.NONE),",
               SEVERITY.row
      LINE.15 = "SEVCODE,Numeric severity level,",
               SEVCODE.row
      LINE.16 = "WTOTYPE,WTO type issued for an exception,",
               WTOTYPE.row
      LINE.17 = "MODIFIED,How the check was modified,",
               MODIFIED.row
      LINE.18 = "POLSTAT,Policy error status,",
               POLSTAT.row
      LINE.19 = "WTONUM,Number of WTOs issued,",
               WTONUM.row
      LINE.20 = "NUMCAT,Number of categories the check is in,",
               NUMCAT.row
      LINE.21 = "CATEGORY,Category name,",
               CATEGORY.row
      LINE.22 = "CATEGORY2,Category name 2,",
               CATEGORY2.row
      LINE.23 = "CATEGORY3,Category name 3,",
               CATEGORY3.row
      LINE.24 = "CATEGORY4,Category name 4,",
               CATEGORY4.row
      LINE.25 = "EXITNAME,Exit module name that added the check,",
               EXITNAME.row
      LINE.26 = "MODNAME,Check module name,",
               MODNAME.row
      LINE.27 = "MSGNAME,Message load module name,",
               MSGNAME.row
      LINE.28 = "USERDATE,Current date of the check,",
               USERDATE.row
      LINE.29 = "DEFDATE,Default date of the check,",
               DEFDATE.row
      LINE.30 = "DEBUG,Debug mode indicator,",
               DEBUG.row
      LINE.31 = "DATEE,Date and time the check last started,",
               DATEE.row
      LINE.32 = "INTERVAL,Interval at which the check runs (HHH:MM),",
               INTERVAL.row
      LINE.33 = "SCHDATE,When the check is next scheduled to run,",
               SCHDATE.row
      LINE.34 = "SCHINT,Time until the check's next scheduled run,",
               SCHINT.row
      LINE.35 = "LOGDATE,When system logger was last written to,",
               LOGDATE.row
      LINE.36 = "DELDATE,When the check was deleted,",
               DELDATE.row
      LINE.37 = "PROCNAME,Health checker procedure name,",
               PROCNAME.row
      LINE.38 = "STCID,Health checker started task ID,",
               STCID.row
      LINE.39 = "REASON,Description of the reason for check,",
               REASON.row
      LINE.40 = "UPDREAS,Description of updates to the check,",
               UPDREAS.row
      LINE.41 = "PARMLEN,Length of the check parameters,",
               PARMLEN.row
      LINE.42 = "PARM,Check parameters,",
               PARM.row
      LINE.43 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.44 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.45 = "EINTERVAL,Interval when exception is found,",
               EINTERVAL.row
      LINE.46 = "EXECNAME,Name of the exec to run,",
               EXECNAME.row
      LINE.47 = "LOCALE,Where the check is running,",
               LOCALE.row
      LINE.48 = "ORIGIN,Origin of the check,",
               ORIGIN.row
      LINE.49 = "VERBOSE,Verbose mode,",
               VERBOSE.row
      LINE.50 = "REXXIN,REXX input data set name,",
               REXXIN.row
      LINE.51 = "REXXOUT,REXX output data set name,",
               REXXOUT.row
      LINE.52 = "LOGSTREAM,Name of the log stream used to record the check,",
               LOGSTREAM.row
      LINE.53 = "REXXHLQ,High level qualifier for REXX data sets,",
               REXXHLQ.row
      LINE.54 = "CATEGORY5,Category name 5,",
               CATEGORY5.row
      LINE.55 = "CATEGORY6,Category name 6,",
               CATEGORY6.row
      LINE.56 = "CATEGORY7,Category name 7,",
               CATEGORY7.row
      LINE.57 = "CATEGORY8,Category name 8,",
               CATEGORY8.row
      LINE.58 = "CATEGORY9,Category name 9,",
               CATEGORY9.row
      LINE.59 = "CATEGORY10,Category name 10,",
               CATEGORY10.row
      LINE.60 = "CATEGORY11,Category name 11,",
               CATEGORY11.row
      LINE.61 = "CATEGORY12,Category name 12,",
               CATEGORY12.row
      LINE.62 = "CATEGORY13,Category name 13,",
               CATEGORY13.row
      LINE.63 = "CATEGORY14,Category name 14,",
               CATEGORY14.row
      LINE.64 = "CATEGORY15,Category name 15,",
               CATEGORY15.row
      LINE.65 = "CATEGORY16,Category name 16,",
               CATEGORY16.row
    end

    /************************/
    /* LNK PANEL (LINKLIST) */
    /************************/
    if panel = 'LNK' | panel = 'lnk' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "APF,APF indicator,",
               APF.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.12 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.13 = "SETNAME,Link list set name,",
               SETNAME.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /******************************/
    /* LPA PANEL (LINK PACK AREA) */
    /******************************/
    if panel = 'LPA' | panel = 'lpa' then
    do
      LINE.0 = 14
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "APF,APF indicator,",
               APF.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.12 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.13 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.14 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /*******************************************/
    /* APF PANEL (AUTHORIZED PROGRAM FACILITY) */
    /*******************************************/
    if panel = 'APF' | panel = 'apf' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "STATUS,Data set status,",
               STATUS.row
      LINE.5 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.6 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.7 = "SMS,SMS indicator,",
               SMS.row
      LINE.8 = "LRECL,Logical record length,",
               LRECL.row
      LINE.9 = "DSORG,Data set organization,",
               DSORG.row
      LINE.10 = "RECFM,Record format,",
               RECFM.row
      LINE.11 = "DEFVOL,Defined volume serial,",
               DEFVOL.row
      LINE.12 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.13 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /******************************/
    /* PAG PANEL (PAGE DATA SETS) */
    /******************************/
    if panel = 'PAG' | panel = 'pag' then
    do
      LINE.0 = 15
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "TYPE,Data set type,",
               TYPE.row
      LINE.3 = "SLOTS,Data set slots defined,",
               SLOTS.row
      LINE.4 = "USENUM,Number of data set slots in use,",
               USENUM.row
      LINE.5 = "USEPCT,Percentage of total slots in use,",
               USEPCT.row
      LINE.6 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.7 = "STATUS,Data set status,",
               STATUS.row
      LINE.8 = "VIO,VIO indicator,",
               VIO.row
      LINE.9 = "TOTERRS,Number of I/O errors,",
               TOTERRS.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.12 = "UNIT,Data set unit address,",
               UNIT.row
      LINE.13 = "DEVNAME,Data set device name,",
               DEVNAME.row
      LINE.14 = "CUNAME,Data set control unit name,",
               CUNAME.row
      LINE.15 = "SUBCHAN,Data set subchannel set,",
               SUBCHAN.row
    end

    /********************************************/
    /* PARM PANEL (PARMLIB DATASET INFORMATION) */
    /********************************************/
    if panel = 'PARM' | panel = 'parm' then
    do
      LINE.0 = 13
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "SEQ,Sequence number,",
               SEQ.row
      LINE.3 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.4 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.5 = "EXTENT,Number of extents,",
               EXTENT.row
      LINE.6 = "SMS,SMS indicator,",
               SMS.row
      LINE.7 = "LRECL,Logical record length,",
               LRECL.row
      LINE.8 = "DSORG,Data set organization,",
               DSORG.row
      LINE.9 = "RECFM,Record format,",
               RECFM.row
      LINE.10 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.11 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.12 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.13 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /********************************************/
    /* PROC PANEL (PROCLIB DATASET INFORMATION) */
    /********************************************/
    if panel = 'PROC' | panel = 'proc' then
    do
      LINE.0 = 20
      LINE.1 = "DDNAME,DDNAME of the data set. fixed field,",
               DDNAME.row
      LINE.2 = "SEQ,Sequence number for data set in list,",
               SEQ.row
      LINE.3 = "DSNAME,Data set name,",
               DSNAME.row
      LINE.4 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.5 = "DEFVOL,Defined volume serial,",
               DEFVOL.row
      LINE.6 = "STATUS,Data set status,",
               STATUS.row
      LINE.7 = "TSO,Proclib used for TSO (YES or NO),",
               TSO.row
      LINE.8 = "STC,Proclib used for started tasks (YES or NO),",
               STC.row
      LINE.9 = "STATIC,Static allocation (YES or NO),",
               STATIC.row
      LINE.10 = "BLKSIZE,Block size,",
               BLKSIZE.row
      LINE.11 = "EXTENT,Number of data set extents,",
               EXTENT.row
      LINE.12 = "SMS,SMS indicator: YES if SMS managed,",
               SMS.row
      LINE.13 = "LRECL,Logical record length for data set,",
               LRECL.row
      LINE.14 = "DSORG,Data set organization,",
               DSORG.row
      LINE.15 = "RECFM,Record format,",
               RECFM.row
      LINE.16 = "CRDATE,Data set creation date,",
               CRDATE.row
      LINE.17 = "REFDATE,Data set last reference date,",
               REFDATE.row
      LINE.18 = "SEQMAX,Maximum sequence number for data set in list,",
               SEQMAX.row
      LINE.19 = "USECOUNT,Concatenation use count,",
               USECOUNT.row
      LINE.20 = "PATH,Path name,",
               PATH.row
    end

    /*************************************/
    /* SSI PANEL (SUBSYSTEM INFORMATION) */
    /*************************************/
    if panel = 'SSI' | panel = 'ssi' then
    do
      LINE.0 = 24
      LINE.1 = "NAME,Subsystem name. fixed field,",
               NAME.row
      LINE.2 = "NAMEX,Subsystem name in hexadecimal,",
               NAMEX.row
      LINE.3 = "TYPE,Subsystem type (JES2 or JES3),",
               TYPE.row
      LINE.4 = "STATUS,Subsystem status (active or inactive),",
               STATUS.row
      LINE.5 = "PRIMARY,Primary subsystem (yes or no),",
               PRIMARY.row
      LINE.6 = "DYNAMIC,Dynamic subsystem (yes or no),",
               DYNAMIC.row
      LINE.7 = "SETSSI,Subsystem responds to SETSSI (yes or no),",
               SETSSI.row
      LINE.8 = "EVENTRTN,Event routine indicator (yes or no),",
               EVENTRTN.row
      LINE.9 = "SSCT,Address of subsystem control table (SSCT),",
               SSCT.row
      LINE.10 = "SSCTSUSE,Contents of SSCTSUSE field,",
               SSCTSUSE.row
      LINE.11 = "SSCTSUS2,Contents of SSCTSUS2 field,",
               SSCTSUS2.row
      LINE.12 = "SSVT,Address of subsystem vector table (SSVT),",
               SSVT.row
      LINE.13 = "FC04,Function code 04 active (yes or no),",
               FC04.row
      LINE.14 = "FC08,Function code 08 active (yes or no),",
               FC08.row
      LINE.15 = "FC09,Function code 09 active (yes or no),",
               FC09.row
      LINE.16 = "FC10,Function code 10 active (yes or no),",
               FC10.row
      LINE.17 = "FC14,Function code 14 active (yes or no),",
               FC14.row
      LINE.18 = "FC50,Function code 50 active (yes or no),",
               FC50.row
      LINE.19 = "FC54,Function code 54 active (yes or no),",
               FC54.row
      LINE.20 = "FC58,Function code 58 active (yes or no),",
               FC58.row
      LINE.21 = "FC78,Function code 78 active (yes or no),",
               FC78.row
      LINE.22 = "SEQ,Sequence number,",
               SEQ.row
      LINE.23 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.24 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /******************************/
    /* CFC PANEL (CF CONNECTIONS) */
    /******************************/
    if panel = 'CFC' | panel = 'cfc' then
    do
      LINE.0 = 24
      LINE.1 = "CONNAME,Connection name. fixed field,",
               CONNAME.row
      LINE.2 = "CONSTATE,Connection state,",
               CONSTATE.row
      LINE.3 = "STRNAME,Structure name,",
               STRNAME.row
      LINE.4 = "STRTYPE,Structure type,",
               STRTYPE.row
      LINE.5 = "STATUS,Structure status,",
               STATUS.row
      LINE.6 = "JNAME,Job name,",
               JNAME.row
      LINE.7 = "ASIDX,Address space identifier (hexadecimal),",
               ASIDX.row
      LINE.8 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.9 = "CONDISP,Connection disposition (keep or delete),",
               CONDISP.row
      LINE.10 = "CONID,Structure connection ID,",
               CONID.row
      LINE.11 = "VERSION,Structure connection version,",
               VERSION.row
      LINE.12 = "CFLEVEL,Coupling facility code level,",
               CFLEVEL.row
      LINE.13 = "CONNDATA,Connection data,",
               CONNDATA.row
      LINE.14 = "DISCDATA,Disconnect data,",
               DISCDATA.row
      LINE.15 = "POLICY,Policy name,",
               POLICY.row
      LINE.16 = "CFNAME,Coupling facility name,",
               CFNAME.row
      LINE.17 = "CFNUM,Number of coupling facilities,",
               CFNUM.row
      LINE.18 = "CTOKEN,Connection token (hexadecimal),",
               CTOKEN.row
      LINE.19 = "LEVEL,Connection level,",
               LEVEL.row
      LINE.20 = "STOKEN,Address space SToken for connection requestor,",
               STOKEN.row
      LINE.21 = "CONFLAGS,Connection flags,",
               CONFLAGS.row
      LINE.22 = "SYSNUM,Connection system number,",
               SYSNUM.row
      LINE.23 = "SYSSEQ,Connection system sequence number,",
               SYSSEQ.row
      LINE.24 = "ASID,Address space identifier,",
               ASID.row
    end

    /*****************************/
    /* CFS PANEL (CF STRUCTURES) */
    /*****************************/
    if panel = 'CFS' | panel = 'cfs' then
    do
      LINE.0 = 34
      LINE.1 = "STRNAME,Structure name. fixed field,",
               STRNAME.row
      LINE.2 = "STRTYPE,Structure type,",
               STRTYPE.row
      LINE.3 = "STATUS,Structure status,",
               STATUS.row
      LINE.4 = "DISP,Structure disposition,",
               DISP.row
      LINE.5 = "SIZE,Structure size in storage (kilobytes),",
               SIZE.row
      LINE.6 = "SIZEPCT,Size percentage,",
               SIZEPCT.row
      LINE.7 = "USERNUM,Number of connections for the structure,",
               USERNUM.row
      LINE.8 = "LISTNUM,List count for structure,",
               LISTNUM.row
      LINE.9 = "ENTPCT,Entry percentage,",
               ENTPCT.row
      LINE.10 = "ELEMPCT,Element percentage,",
               ELEMPCT.row
      LINE.11 = "ENTUSED,Number of entries in use,",
               ENTUSED.row
      LINE.12 = "ENTTOT,Total entries,",
               ENTTOT.row
      LINE.13 = "ENTCHG,Entries changed,",
               ENTCHG.row
      LINE.14 = "ENTCPCT,Entries changed percentage,",
               ENTCPCT.row
      LINE.15 = "ELEMUSED,Elements in use,",
               ELEMUSED.row
      LINE.16 = "ELEMTOT,Total elements,",
               ELEMTOT.row
      LINE.17 = "ELEMCHG,Elements changed,",
               ELEMCHG.row
      LINE.18 = "ELEMCPCT,Elements changed percentage,",
               ELEMCPCT.row
      LINE.19 = "LOCKNUM,Number of locks,",
               LOCKNUM.row
      LINE.20 = "VERSION,Date and time of allocation,",
               VERSION.row
      LINE.21 = "DUPLEX,Duplex option (allowed. disabled. or enabled),",
               DUPLEX.row
      LINE.22 = "ALLOWAA,Allow auto alt (yes or no),",
               ALLOWAA.row
      LINE.23 = "ALLOWRA,Allow realloc (yes or no),",
               ALLOWRA.row
      LINE.24 = "FULLTHRESH,Full threshold percentage,",
               FULLTHRESH.row
      LINE.25 = "REBLDPCT,Rebuild percentage,",
               REBLDPCT.row
      LINE.26 = "POLSIZE,Policy size (kilobytes),",
               POLSIZE.row
      LINE.27 = "INITSIZE,Initial size (kilobytes),",
               INITSIZE.row
      LINE.28 = "MINSIZE,Minimum size (kilobytes),",
               MINSIZE.row
      LINE.29 = "MAXSIZE,Maximum size (kilobytes),",
               MAXSIZE.row
      LINE.30 = "POLNAME,Policy name,",
               POLNAME.row
      LINE.31 = "CFNAME,Coupling facility name,",
               CFNAME.row
      LINE.32 = "ENCRYPT,Structure encryption,",
               ENCRYPT.row
      LINE.33 = "ENCRTYPE,Encryption key method,",
               ENCRTYPE.row
      LINE.34 = "MAXCONN,Maximum connection,",
               MAXCONN.row
    end

    /**************/
    /* VMAP PANEL */
    /**************/
    if panel = 'VMAP' | panel = 'vmap' then
    do
      LINE.0 = 11
      LINE.1 = "NAME,Storage area name. fixed field,",
               NAME.row
      LINE.2 = "START,Starting address of area,",
               START.row
      LINE.3 = "END,Ending address of area,",
               END.row
      LINE.4 = "SIZE,Size of area (bytes),",
               SIZE.row
      LINE.5 = "ALLOC,Size of allocated area (bytes),",
               ALLOC.row
      LINE.6 = "ALLOCPCT,Percentage of area that is allocated,",
               ALLOCPCT.row
      LINE.7 = "ALLOCHWM,Allocated storage high water mark,",
               ALLOCHWM.row
      LINE.8 = "ALLOCHWMPCT,High water mark percentage,",
               ALLOCHWMPCT.row
      LINE.9 = "SEQ,Sequence number of area,",
               SEQ.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /***********************************/
    /* SMSG PANEL (SMS STORAGE GROUPS) */
    /***********************************/
    if panel = 'SMSG' | panel = 'smsg' then
    do
      LINE.0 = 19
      LINE.1 = "STORGRP,Storage group name. fixed field,",
               STORGRP.row
      LINE.2 = "TYPE,Storage group type,",
               TYPE.row
      LINE.3 = "STATUS,Storage group status,",
               STATUS.row
      LINE.4 = "TOTAL,Total space in megabytes,",
               TOTAL.row
      LINE.5 = "USEDPCT,Space used percentage,",
               USEDPCT.row
      LINE.6 = "FREE,Free space in megabytes,",
               FREE.row
      LINE.7 = "LFREE,Largest free extent in megabytes,",
               LFREE.row
      LINE.8 = "NUMVOL,Number of volumes in storage group,",
               NUMVOL.row
      LINE.9 = "NUMONLINE,Number of volumes online,",
               NUMONLINE.row
      LINE.10 = "NUMOFFLINE,Number of volumes offline,",
               NUMOFFLINE.row
      LINE.11 = "NUMENABLE,Number of online volumes enabled,",
               NUMENABLE.row
      LINE.12 = "NUMDISABLE,Disabled volume count,",
               NUMDISABLE.row
      LINE.13 = "NUMQUIESCE,Number of online volumes quiesced,",
               NUMQUIESCE.row
      LINE.14 = "USERID,Last user to modify storage group definition,",
               USERID.row
      LINE.15 = "CHGDATE,Timestamp of last change to definition,",
               CHGDATE.row
      LINE.16 = "DESC,Storage group description,",
               DESC.row
      LINE.17 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.18 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.19 = "USED,Used space in megabytes,",
               USED.row
    end

    /****************************/
    /* SMSV PANEL (SMS VOLUMES) */
    /****************************/
    if panel = 'SMSV' | panel = 'smsv' then
    do
      LINE.0 = 13
      LINE.1 = "VOLSER,Volume serial. fixed field,",
               VOLSER.row
      LINE.2 = "STATUS,Volume status,",
               STATUS.row
      LINE.3 = "TOTAL,Total space in megabytes,",
               TOTAL.row
      LINE.4 = "USEDPCT,Space used percentage,",
               USEDPCT.row
      LINE.5 = "FREE,Free space in megabytes,",
               FREE.row
      LINE.6 = "LFREE,Largest free extent in megabytes,",
               LFREE.row
      LINE.7 = "DEVSTAT,MVS status,",
               DEVSTAT.row
      LINE.8 = "UNIT,Unit address if known,",
               UNIT.row
      LINE.9 = "STORGRP,Storage group,",
               STORGRP.row
      LINE.10 = "USERID,Last user to update storage group volume definition,",
               USERID.row
      LINE.11 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.12 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.13 = "USED,Used space in megabytes,",
               USED.row
    end

    /*******************************/
    /* FS PANEL (UNIX FILESYSTEMS) */
    /*******************************/
    if panel = 'FS' | panel = 'fs' then
    do
      LINE.0 = 23
      LINE.1 = "DEVICE,Unique device value. fixed field,",
               DEVICE.row
      LINE.2 = "PATH,Directory name where file system is mounted,",
               PATH.row
      LINE.3 = "TYPE,File system type,",
               TYPE.row
      LINE.4 = "MODE,File system mode (READ or RDWR),",
               MODE.row
      LINE.5 = "OWNER,System that owns this file system,",
               OWNER.row
      LINE.6 = "DSNAME,Name of file system,",
               DSNAME.row
      LINE.7 = "STATUS,File system status,",
               STATUS.row
      LINE.8 = "STATUSNUM,Status code corresponding to status value,",
               STATUSNUM.row
      LINE.9 = "AUTOMOVE,Auto move indicator,",
               AUTOMOVE.row
      LINE.10 = "CLIENT,Client indicator (YES or NO),",
               CLIENT.row
      LINE.11 = "LATCHNUM,Latch number of file system,",
               LATCHNUM.row
      LINE.12 = "MOUNTTIME,Timestamp file system was mounted,",
               MOUNTTIME.row
      LINE.13 = "MOUNTPARM,Parameter specified on mount,",
               MOUNTPARM.row
      LINE.14 = "QSYSNAME,System that quiesced this file system,",
               QSYSNAME.row
      LINE.15 = "QJOBNAME,Jobname that quiesced this file system,",
               QJOBNAME.row
      LINE.16 = "QPID,PID that quiesced this file system,",
               QPID.row
      LINE.17 = "DEVICENUM,Unique device value (binary),",
               DEVICENUM.row
      LINE.18 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.19 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.20 = "TSPACE,Total space,",
               TSPACE.row
      LINE.21 = "USPACE,Used space,",
               USPACE.row
      LINE.22 = "USEDPCT,Used percent,",
               USEDPCT.row
      LINE.23 = "SETUID,SetUID can be issued for the file system (YES or NO),",
               SETUID.row
    end

    /****************************************/
    /* CSR PANEL (COMMON STORAGE REMAINING) */
    /****************************************/
    if panel = 'CSR' | panel = 'csr' then
    do
      LINE.0 = 22
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,Job identifier,",
               JOBID.row
      LINE.3 = "ASID,Address space ID,",
               ASID.row
      LINE.4 = "ASIDX,Address space ID (hexadecimal),",
               ASIDX.row
      LINE.5 = "CSA,CSA not released (bytes),",
               CSA.row
      LINE.6 = "CSAPCT,CSA percentage not released,",
               CSAPCT.row
      LINE.7 = "SQA,SQA not released (bytes),",
               SQA.row
      LINE.8 = "SQAPCT,SQA percentage not released,",
               SQAPCT.row
      LINE.9 = "ECSA,ECSA not released (bytes),",
               ECSA.row
      LINE.10 = "ECSAPCT,ECSA percentage not released,",
               ECSAPCT.row
      LINE.11 = "ESQA,ESQA not released (bytes),",
               ESQA.row
      LINE.12 = "ESQAPCT,ESQA percentage not released,",
               ESQAPCT.row
      LINE.13 = "DATE,Timestamp storage not released,",
               DATE.row
      LINE.14 = "SCSAPCT,Current system CSA utilization,",
               SCSAPCT.row
      LINE.15 = "SECSAPCT,Current system ECSA utilization,",
               SECSAPCT.row
      LINE.16 = "SSQAPCT,Current system SQA utilization,",
               SSQAPCT.row
      LINE.17 = "SESQAPCT,Current system ESQA utilization,",
               SESQAPCT.row
      LINE.18 = "AUXPCT,Current auxiliary storage utilization,",
               AUXPCT.row
      LINE.19 = "REALAFC,Current real storage available frame count,",
               REALAFC.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.21 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.22 = "HVCOM,64-bit common not released (bytes),",
               HVCOM.row
    end

    /******************************/
    /* GT PANEL (GENERAL TRACKER) */
    /******************************/
    if panel = 'GT' | panel = 'gt' then
    do
      LINE.0 = 19
      LINE.1 = "OWNER,Owner of tracked instance. fixed field,",
               OWNER.row
      LINE.2 = "SOURCE,Source of tracked instance,",
               SOURCE.row
      LINE.3 = "PROGRAM,Program name,",
               PROGRAM.row
      LINE.4 = "PROGOFS,Offset into program issuing track request,",
               PROGOFS.row
      LINE.5 = "EVENTDESC,Event description,",
               EVENTDESC.row
      LINE.6 = "EVENTDATA,Data associated with the request,",
               EVENTDATA.row
      LINE.7 = "EVENTJOB,Event job name,",
               EVENTJOB.row
      LINE.8 = "HOMEJOB,Home job name,",
               HOMEJOB.row
      LINE.9 = "EVENTASID,Event address space ID (hexadecimal),",
               EVENTASID.row
      LINE.10 = "HOMEASID,Home address space ID (hexadecimal),",
               HOMEASID.row
      LINE.11 = "AUTH,Authorized indicator (yes or no),",
               AUTH.row
      LINE.12 = "COUNT,Number of events,",
               COUNT.row
      LINE.13 = "FIRST,Timestamp of first event,",
               FIRST.row
      LINE.14 = "SPATHLEN,Actual length of source path,",
               SPATHLEN.row
      LINE.15 = "SOURCEPATH,Source path for event (may be truncated),",
               SOURCEPATH.row
      LINE.16 = "PPATHLEN,Actual length of program path,",
               PPATHLEN.row
      LINE.17 = "PROGRAMPATH,Program path for event (may be truncated),",
               PROGRAMPATH.row
      LINE.18 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.19 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /*******************************/
    /* NA PANEL (NETWORK ACTIVITY) */
    /*******************************/
    if panel = 'NA' | panel = 'na' then
    do
      LINE.0 = 23
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "STATUS,Status,",
               STATUS.row
      LINE.3 = "IPADDR,IP address,",
               IPADDR.row
      LINE.4 = "PORT,Port number,",
               PORT.row
      LINE.5 = "INBUFSZ,Receive buffer size,",
               INBUFSZ.row
      LINE.6 = "OUTBUFSZ,Send buffer size,",
               OUTBUFSZ.row
      LINE.7 = "EXCPCT,Number of requests,",
               EXCPCT.row
      LINE.8 = "BYTESIN,Number of bytes received,",
               BYTESIN.row
      LINE.9 = "BYTESOUT,Number of bytes sent,",
               BYTESOUT.row
      LINE.10 = "APPL,Application name,",
               APPL.row
      LINE.11 = "LUNAME,Logical unit name,",
               LUNAME.row
      LINE.12 = "CLIENT,Client user ID,",
               CLIENT.row
      LINE.13 = "APPLDATA,Application data,",
               APPLDATA.row
      LINE.14 = "STACK,Stack name,",
               STACK.row
      LINE.15 = "ASID,Address space ID,",
               ASID.row
      LINE.16 = "ASIDX,Address space ID (hexadecimal),",
               ASIDX.row
      LINE.17 = "RESID,Resource ID,",
               RESID.row
      LINE.18 = "STIME,Connection start time,",
               STIME.row
      LINE.19 = "LASTTIME,Connection last activity time,",
               LASTTIME.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.21 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.22 = "IPADDRLOCAL,Local IP address,",
               IPADDRLOCAL.row
      LINE.23 = "PORTLOCAL,Local port number,",
               PORTLOCAL.row
    end

    /***********************/
    /* DEV PANEL (DEVICES) */
    /***********************/
    if panel = 'DEV' | panel = 'dev' then
    do
      LINE.0 = 18
      LINE.1 = "VOLSER,Volume serial. fixed field,",
               VOLSER.row
      LINE.2 = "UNIT,Unit address,",
               UNIT.row
      LINE.3 = "STORGRP,Storage group,",
               STORGRP.row
      LINE.4 = "IOINTENS,I/O intensity,",
               IOINTENS.row
      LINE.5 = "QINTENS,Queuing intensity,",
               QINTENS.row
      LINE.6 = "SSCHRATE,SSCH rate (SSCH per second),",
               SSCHRATE.row
      LINE.7 = "RESPONSE,Average response time (milliseconds),",
               RESPONSE.row
      LINE.8 = "IOSQ,Average IOSQ (milliseconds),",
               IOSQ.row
      LINE.9 = "CONNECT,Average connect time (milliseconds),",
               CONNECT.row
      LINE.10 = "DISCONN,Average disconnect time (milliseconds),",
               DISCONN.row
      LINE.11 = "PENDING,Average disconnect time (milliseconds),",
               PENDING.row
      LINE.12 = "UTILPCT,Device utilization percentage,",
               UTILPCT.row
      LINE.13 = "RESVPCT,Device reserve percentage,",
               RESVPCT.row
      LINE.14 = "PAVNUM,Number of parallel access volume (PAV) exposures,",
               PAVNUM.row
      LINE.15 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.16 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.17 = "SS,Subchannel set number,",
               SS.row
      LINE.18 = "SSUNIT,Unit address including subchannel set number,",
               SSUNIT.row
    end

    /**********************************/
    /* EMCS PANEL (EXTENDED CONSOLES) */
    /**********************************/
    if panel = 'EMCS' | panel = 'emcs' then
    do
      LINE.0 = 31
      LINE.1 = "NAME,Console name. fixed field,",
               NAME.row
      LINE.2 = "STATUS,Console status,",
               STATUS.row
      LINE.3 = "KEY,Console key,",
               KEY.row
      LINE.4 = "JNAME,Jobname of address space creating console,",
               JNAME.row
      LINE.5 = "JOBID,Job ID of address space creating console,",
               JOBID.row
      LINE.6 = "QDEPTH,Dataspace queue depth,",
               QDEPTH.row
      LINE.7 = "QLIMIT,Dataspace queue limit,",
               QLIMIT.row
      LINE.8 = "QALERTPCT,Dataspace queue alert percentage,",
               QALERTPCT.row
      LINE.9 = "DSPSIZE,Current dataspace size (kilobytes),",
               DSPSIZE.row
      LINE.10 = "DSPMAX,Maximum dataspace size (kilobytes),",
               DSPMAX.row
      LINE.11 = "ASID,Address space identifier,",
               ASID.row
      LINE.12 = "ASIDX,Address space identifier (hexadecimal),",
               ASIDX.row
      LINE.13 = "TERMID,Terminal identifier,",
               TERMID.row
      LINE.14 = "AUTH,Console authority,",
               AUTH.row
      LINE.15 = "LEVEL,Message levels received by console,",
               LEVEL.row
      LINE.16 = "CONSID,Console identifier,",
               CONSID.row
      LINE.17 = "CMDSYS,System where commands will be processed,",
               CMDSYS.row
      LINE.18 = "AUTOACT,AutoAct group for system console,",
               AUTOACT.row
      LINE.19 = "MONITOR,Monitor status for console,",
               MONITOR.row
      LINE.20 = "DOM,Delete operator message attribute,",
               DOM.row
      LINE.21 = "HC,Hardcopy message set receiver (yes or no),",
               HC.row
      LINE.22 = "AUTO,Message automation receiver (yes or no),",
               AUTO.row
      LINE.23 = "INTIDS,Console ID zero receiver (yes or no),",
               INTIDS.row
      LINE.24 = "UNKNIDS,Unknown console ID receiver (yes or no),",
               UNKNIDS.row
      LINE.25 = "PD,Problem determination mode (yes or no),",
               PD.row
      LINE.26 = "SYSCONS,System console (yes or no),",
               SYSCONS.row
      LINE.27 = "MSCOPE,Systems from which unsolicited messages being received,",
               MSCOPE.row
      LINE.28 = "ROUTCDE,Routing codes,",
               ROUTCDE.row
      LINE.29 = "ROUTCDEX,Routing codes (hexadecimal),",
               ROUTCDEX.row
      LINE.30 = "SYSNAME,System name where console is active,",
               SYSNAME.row
      LINE.31 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /*****************************/
    /* BPXO PANEL (OMVS OPTIONS) */
    /*****************************/
    if panel = 'BPXO' | panel = 'bpxo' then
    do
      LINE.0 = 6
      LINE.1 = "NAME,Option name. fixed field,",
               NAME.row
      LINE.2 = "NUMVALUE,Option value when format is numeric,",
               NUMVALUE.row
      LINE.3 = "VALUE,Option value when format is character,",
               VALUE.row
      LINE.4 = "STATUS,Additional status for option,",
               STATUS.row
      LINE.5 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.6 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***********************************/
    /* LPD PANEL (LINK PACK DIRECTORY) */
    /***********************************/
    if panel = 'LPD' | panel = 'lpd' then
    do
      LINE.0 = 13
      LINE.1 = "MODNAME,Module name. fixed field,",
               MODNAME.row
      LINE.2 = "MAJOR,Major name when name is an alias,",
               MAJOR.row
      LINE.3 = "MODEPA,Entry point address,",
               MODEPA.row
      LINE.4 = "MODLOADPT,Load point address,",
               MODLOADPT.row
      LINE.5 = "LOCATION,Module location,",
               LOCATION.row
      LINE.6 = "MODSIZE,Module length if available,",
               MODSIZE.row
      LINE.7 = "TYPE,Link pack directory type,",
               TYPE.row
      LINE.8 = "AUTHCOD,Authorization code,",
               AUTHCOD.row
      LINE.9 = "AMODE,Addressing mode (amode),",
               AMODE.row
      LINE.10 = "APF,APF authorization (yes or no),",
               APF.row
      LINE.11 = "SEQ,Search sequence number,",
               SEQ.row
      LINE.12 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.13 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***************************************/
    /* XCFM PANEL (XCF GROUPS AND MEMBERS) */
    /***************************************/
    if panel = 'XCFM' | panel = 'xcfm' then
    do
      LINE.0 = 21
      LINE.1 = "NAME,XCF group name. fixed field,",
               NAME.row
      LINE.2 = "MEMBER,XCF member name,",
               MEMBER.row
      LINE.3 = "STATUS,Member status,",
               STATUS.row
      LINE.4 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.5 = "JNAME,Owning jobname,",
               JNAME.row
      LINE.6 = "STALLED,Member stalled (yes or no),",
               STALLED.row
      LINE.7 = "SENDCNT,Send count,",
               SENDCNT.row
      LINE.8 = "RECVCNT,Receive count,",
               RECVCNT.row
      LINE.9 = "FUNCTION,Member function,",
               FUNCTION.row
      LINE.10 = "CANRECV,IXCJOIN can receive setting,",
               CANRECV.row
      LINE.11 = "CANREPLY,IXCJOIN can reply setting (yes or no),",
               CANREPLY.row
      LINE.12 = "GT61KMSG,IXCJOIN GT61KMSG setting (yes or no),",
               GT61KMSG.row
      LINE.13 = "CRITICAL,Member designated as critical (yes or no),",
               CRITICAL.row
      LINE.14 = "MEMASSOC,Member association (task. jobstep. or addrspace),",
               MEMASSOC.row
      LINE.15 = "TERMLEVEL,Termination level (memassoc. addrspace. or system),",
               TERMLEVEL.row
      LINE.16 = "INTERVAL,IXCJOIN interval (0.01 seconds),",
               INTERVAL.row
      LINE.17 = "STATDATE,Last change to status timestamp,",
               STATDATE.row
      LINE.18 = "DEFDATE,Member joined timestamp,",
               DEFDATE.row
      LINE.19 = "DEACTDATE,Timestamp when member became failed or quiesced,",
               DEACTDATE.row
      LINE.20 = "USERDATA,User data,",
               USERDATA.row
      LINE.21 = "USERSTATE,User state,",
               USERSTATE.row
    end

    /*******************************/
    /* WLM PANEL (WLM POLICY DATA) */
    /*******************************/
    if panel = 'WLM' | panel = 'wlm' then
    do
      LINE.0 = 3
      LINE.1 = "NAME,WLM policy attribute name. fixed field,",
               NAME.row
      LINE.2 = "VALUE,Policy attribute value,",
               VALUE.row
      LINE.3 = "DATEVALUE,Policy attribute date value,",
               DATEVALUE.row
    end

    /********************************/
    /* SRVC PANEL (SERVICE CLASSES) */
    /********************************/
    if panel = 'SRVC' | panel = 'srvc' then
    do
      LINE.0 = 23
      LINE.1 = "NAME,Service class name. fixed field,",
               NAME.row
      LINE.2 = "RESGROUP,Resource group,",
               RESGROUP.row
      LINE.3 = "PERIOD,Period number,",
               PERIOD.row
      LINE.4 = "DESC,Service class description,",
               DESC.row
      LINE.5 = "DURATION,Period duration in service units or zero for last period,",
               DURATION.row
      LINE.6 = "IMPORTANCE,Importance level in range 1 (most important) to 5,",
               IMPORTANCE.row
      LINE.7 = "CPUCRIT,CPU critical indicator (yes or no),",
               CPUCRIT.row
      LINE.8 = "STORPROT,Storage protection indicator (yes or no),",
               STORPROT.row
      LINE.9 = "IOPRIO,I/O priority group (normal or high),",
               IOPRIO.row
      LINE.10 = "HONORPRIO,Honor priority (default or no),",
               HONORPRIO.row
      LINE.11 = "MAXPERIOD,Maximum number of periods,",
               MAXPERIOD.row
      LINE.12 = "WORKLOAD,Workload name,",
               WORKLOAD.row
      LINE.13 = "GOAL,Service class goal,",
               GOAL.row
      LINE.14 = "TRANSS,Used by any transaction subsystem type (yes or no),",
               TRANSS.row
      LINE.15 = "ASIDSS,Used by any address space subsystem type (yes or no),",
               ASIDSS.row
      LINE.16 = "ENCSS,Used by any enclave subsystem type (yes or no),",
               ENCSS.row
      LINE.17 = "SYSH,Used in any non-MVS logical partitions (yes or no),",
               SYSH.row
      LINE.18 = "CRUSER,User ID creating service class definition,",
               CRUSER.row
      LINE.19 = "CRDATE,Timestamp when service class definition created,",
               CRDATE.row
      LINE.20 = "UPDUSER,User ID last updating service class definition,",
               UPDUSER.row
      LINE.21 = "UPDDATE,Timestamp when service class definition last updated,",
               UPDDATE.row
      LINE.22 = "POLNAME,Policy name in effect,",
               POLNAME.row
      LINE.23 = "POLDESC,Policy description,",
               POLDESC.row
    end

    /***********************************/
    /* REPC PANEL (WLM REPORT CLASSES) */
    /***********************************/
    if panel = 'REPC' | panel = 'repc' then
    do
      LINE.0 = 13
      LINE.1 = "NAME,Report class name. fixed field,",
               NAME.row
      LINE.2 = "DESC,Report class description,",
               DESC.row
      LINE.3 = "POLNAME,Policy name in effect,",
               POLNAME.row
      LINE.4 = "POLDESC,Policy description,",
               POLDESC.row
      LINE.5 = "POLACTDATE,Policy activation timestamp,",
               POLACTDATE.row
      LINE.6 = "CRUSER,User ID creating policy definition,",
               CRUSER.row
      LINE.7 = "CRDATE,Timestamp when policy definition was created,",
               CRDATE.row
      LINE.8 = "UPDUSER,User ID last updating policy definition,",
               UPDUSER.row
      LINE.9 = "UPDDATE,Timestamp when policy definition was last updated,",
               UPDDATE.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.12 = "TENANT,Tenant report class (yes or no),",
               TENANT.row
      LINE.13 = "TENANTNAME,Associated tenant resource group,",
               TENANTNAME.row
    end

    /************************************/
    /* RGRP PANEL (WLM RESOURCE GROUPS) */
    /************************************/
    if panel = 'RGRP' | panel = 'rgrp' then
    do
      LINE.0 = 21
      LINE.1 = "NAME,Resource group name. fixed field,",
               NAME.row
      LINE.2 = "DESC,Resource group description,",
               DESC.row
      LINE.3 = "POLNAME,Policy name,",
               POLNAME.row
      LINE.4 = "MINSU,Minimum unweighted CPU service units per second,",
               MINSU.row
      LINE.5 = "MAXSU,Maximum unweighted CPU service units per second,",
               MAXSU.row
      LINE.6 = "MINLPARPCT,Minimum percentage of LPAR share,",
               MINLPARPCT.row
      LINE.7 = "MAXLPARPCT,Maximum percentage of LPAR share,",
               MAXLPARPCT.row
      LINE.8 = "MINCPUPCT,Minimum percentage of single CPU capacity,",
               MINCPUPCT.row
      LINE.9 = "MAXCPUPCT,Maximum percentage of single CPU capacity,",
               MAXCPUPCT.row
      LINE.10 = "MINMSUHR,Minimum accounted workload MSU,",
               MINMSUHR.row
      LINE.11 = "MAXMSUHR,Maximum accounted workload MSU,",
               MAXMSUHR.row
      LINE.12 = "MEMLIMIT,Memory limit (bytes),",
               MEMLIMIT.row
      LINE.13 = "POLDESC,Policy description,",
               POLDESC.row
      LINE.14 = "POLACTDATE,Policy activation timestamp,",
               POLACTDATE.row
      LINE.15 = "CRUSER,User ID creating policy definition,",
               CRUSER.row
      LINE.16 = "CRDATE,Timestamp when policy definition was created,",
               CRDATE.row
      LINE.17 = "UPDUSER,User ID last updating policy definition,",
               UPDUSER.row
      LINE.18 = "UPDDATE,Timestamp when policy definition was last updated,",
               UPDDATE.row
      LINE.19 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.20 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.21 = "TENANT,Tenant resource group (yes or no),",
               TENANT.row
    end

    /******************************/
    /* WKLD PANEL (WLM WORKLOADS) */
    /******************************/
    if panel = 'WKLD' | panel = 'wkld' then
    do
      LINE.0 = 11
      LINE.1 = "NAME,Workload name. fixed field,",
               NAME.row
      LINE.2 = "DESC,Workload description,",
               DESC.row
      LINE.3 = "POLNAME,Policy name in effect,",
               POLNAME.row
      LINE.4 = "POLDESC,Policy description,",
               POLDESC.row
      LINE.5 = "POLACTDATE,Policy activation timestamp,",
               POLACTDATE.row
      LINE.6 = "CRUSER,User ID creating policy definition,",
               CRUSER.row
      LINE.7 = "CRDATE,Timestamp when policy definition was created,",
               CRDATE.row
      LINE.8 = "UPDUSER,User ID last updating policy definition,",
               UPDUSER.row
      LINE.9 = "UPDDATE,Timestamp when policy definition was last updated,",
               UPDDATE.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***************************************/
    /* RMA PANEL (RESOURCE MONITOR ALERTS) */
    /***************************************/
    if panel = 'RMA' | panel = 'rma' then
    do
      LINE.0 = 11
      LINE.1 = "TYPE,Message type (alert. notice. track). fixed field,",
               TYPE.row
      LINE.2 = "MEMBER,JES member name,",
               MEMBER.row
      LINE.3 = "MSGLINE1,Message line 1,",
               MSGLINE1.row
      LINE.4 = "MSGLINE2,Message line 2,",
               MSGLINE2.row
      LINE.5 = "MSGLINE3,Message line 3,",
               MSGLINE3.row
      LINE.6 = "MSGLINE4,Message line 4,",
               MSGLINE4.row
      LINE.7 = "MSGTIME,Timestamp when alert recognized,",
               MSGTIME.row
      LINE.8 = "CRITICAL,Notice is critical (yes. no. or blank),",
               CRITICAL.row
      LINE.9 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.10 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.11 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /************************************/
    /* JES PANEL (JOB ENTRY SUBSYSTEMS) */
    /************************************/
    if panel = 'JES' | panel = 'jes' then
    do
      LINE.0 = 16
      LINE.1 = "JESNAME,Subsystem name. fixed field,",
               JESNAME.row
      LINE.2 = "JESTYPE,JES subsystem type (JES2/3),",
               JESTYPE.row
      LINE.3 = "PRIMARY,Primary subsystem (yes or no),",
               PRIMARY.row
      LINE.4 = "MEMBER,JES MAS member node,",
               MEMBER.row
      LINE.5 = "EMERGENCY,Emergency subsystem name,",
               EMERGENCY.row
      LINE.6 = "COMCHAR,Subsystem command prefix,",
               COMCHAR.row
      LINE.7 = "GLOBAL,JES3 global (yes or no),",
               GLOBAL.row
      LINE.8 = "NODE,JES node name,",
               NODE.row
      LINE.9 = "XCFGROUP,JES MAS XCFGROUP name,",
               XCFGROUP.row
      LINE.10 = "STATUS,Subsystem status,",
               STATUS.row
      LINE.11 = "SERVICE,JES service level,",
               SERVICE.row
      LINE.12 = "VERSION,JES version,",
               VERSION.row
      LINE.13 = "SSCT,Subsystem SSCT address,",
               SSCT.row
      LINE.14 = "SYSNAME,z/OS system name,",
               SYSNAME.row
      LINE.15 = "SYSLEVEL,z/OS system level,",
               SYSLEVEL.row
      LINE.16 = "CKPTLEV,JES2 checkpoint level,",
               CKPTLEV.row
    end

    /*****************/
    /* DASH PANEL () */
    /*****************/
    if panel = 'DASH' | panel = 'dash' then
    do
      LINE.0 = 4
      LINE.1 = "ATTRIBUTE,Name of attribute. fixed field,",
               ATTRIBUTE.row
      LINE.2 = "VALUE,Value of attribute,",
               VALUE.row
      LINE.3 = "METRIC,Name of metric,",
               METRIC.row
      LINE.4 = "MEASURE,Numerical value of metric,",
               MEASURE.row
    end

    /****************************************/
    /* JRI PANEL (JES RESOURCE INFORMATION) */
    /****************************************/
    if panel = 'JRI' | panel = 'jri' then
    do
      LINE.0 = 20
      LINE.1 = "NAME,Resource name. fixed field,",
               NAME.row
      LINE.2 = "RESSHORT,Resource shortage (yes or no),",
               RESSHORT.row
      LINE.3 = "NPRIVSHORT,Non-privileged shortage (yes or no),",
               NPRIVSHORT.row
      LINE.4 = "NPRIVMAX,Non-privileged maximum,",
               NPRIVMAX.row
      LINE.5 = "NPRIVUSE,Non-privileged in use,",
               NPRIVUSE.row
      LINE.6 = "NPRIVPCT,Non-privileged percentage used,",
               NPRIVPCT.row
      LINE.7 = "NPRIVEXH,Non-privileged exhausted (yes or no),",
               NPRIVEXH.row
      LINE.8 = "WARNPCT,Non-privileged warning percentage,",
               WARNPCT.row
      LINE.9 = "PRIVSUP,Privileged supported (on or off),",
               PRIVSUP.row
      LINE.10 = "RPRIVSUP,Resource privileged supported (on or off),",
               RPRIVSUP.row
      LINE.11 = "PRIVMAX,Privileged maximum,",
               PRIVMAX.row
      LINE.12 = "PRIVUSE,Privileged usage,",
               PRIVUSE.row
      LINE.13 = "PRIVPCT,Privileged usage percentage,",
               PRIVPCT.row
      LINE.14 = "EXHAUST,Timestamp of predicted privilege exhaustion,",
               EXHAUST.row
      LINE.15 = "SMALLENV,Small environment (yes or no),",
               SMALLENV.row
      LINE.16 = "RESDESC,Resource description,",
               RESDESC.row
      LINE.17 = "SAMPTIME,Timestamp when sample obtained,",
               SAMPTIME.row
      LINE.18 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.19 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.20 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***********************************/
    /* JRJ PANEL (JES RESOURCE BY JOB) */
    /***********************************/
    if panel = 'JRJ' | panel = 'jrj' then
    do
      LINE.0 = 12
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "JOBID,Job ID,",
               JOBID.row
      LINE.3 = "NAME,Resource name,",
               NAME.row
      LINE.4 = "USE,Resource usage,",
               USE.row
      LINE.5 = "USEPCT,Resource usage percentage,",
               USEPCT.row
      LINE.6 = "USERATE,Resource usage per minute,",
               USERATE.row
      LINE.7 = "NPRIVMAX,Non-privileged maximum,",
               NPRIVMAX.row
      LINE.8 = "SAMPTIME,Timestamp when sample obtained,",
               SAMPTIME.row
      LINE.9 = "MEMBER,Member name for active job,",
               MEMBER.row
      LINE.10 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.11 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.12 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /******************************/
    /* LLS PANEL (LINK LIST SETS) */
    /******************************/
    if panel = 'LLS' | panel = 'lls' then
    do
      LINE.0 = 8
      LINE.1 = "SETNAME,Link list set name. fixed field,",
               SETNAME.row
      LINE.2 = "STATUS,Link list status,",
               STATUS.row
      LINE.3 = "NUMASID,Number of address spaces using link list set,",
               NUMASID.row
      LINE.4 = "NUMDATASETS,Number of data sets in link list set,",
               NUMDATASETS.row
      LINE.5 = "LLA,Link list look-aside managed link list set (YES or NO),",
               LLA.row
      LINE.6 = "SEQ,Sequence number,",
               SEQ.row
      LINE.7 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.8 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /*******************************/
    /* MEM PANEL (MEMORY CONTENTS) */
    /*******************************/
    if panel = 'MEM' | panel = 'mem' then
    do
      LINE.0 = 12
      LINE.1 = "ADDRESS,Storage address. fixed field,",
               ADDRESS.row
      LINE.2 = "OFFSET,Offset from origin address,",
               OFFSET.row
      LINE.3 = "CONTENTS,Memory contents in hexadecimal,",
               CONTENTS.row
      LINE.4 = "EBCDIC,EBCDIC character translation of storage for the row,",
               EBCDIC.row
      LINE.5 = "KEY,Storage protection key,",
               KEY.row
      LINE.6 = "FPROT,Fetch protection,",
               FPROT.row
      LINE.7 = "ASCII,ASCII character translation of storage for the row,",
               ASCII.row
      LINE.8 = "JNAME,Job name,",
               JNAME.row
      LINE.9 = "ASID,Address space identifier,",
               ASID.row
      LINE.10 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.11 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.12 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /********************************/
    /* CFD PANEL (COUPLE DATA SETS) */
    /********************************/
    if panel = 'CFD' | panel = 'cfd' then
    do
      LINE.0 = 11
      LINE.1 = "DSNAME,Couple data set name. fixed field,",
               DSNAME.row
      LINE.2 = "FUNCTION,Function name,",
               FUNCTION.row
      LINE.3 = "TYPE,Connection data set status,",
               TYPE.row
      LINE.4 = "VOLSER,Volume serial,",
               VOLSER.row
      LINE.5 = "DEVICENUM,Device number,",
               DEVICENUM.row
      LINE.6 = "ALLOCTIME,Timestamp when data set allocated,",
               ALLOCTIME.row
      LINE.7 = "MAXSYS,Maximum number of systems supported,",
               MAXSYS.row
      LINE.8 = "MAXGRP,Maximum number of groups supported,",
               MAXGRP.row
      LINE.9 = "MAXMEM,Maximum members per group,",
               MAXMEM.row
      LINE.10 = "PEAKGRP,Maximum number of groups ever used,",
               PEAKGRP.row
      LINE.11 = "PEAKMEM,Maximum number of members ever used,",
               PEAKMEM.row
    end

    /****************************/
    /* SVC PANEL (SVC ROUTINES) */
    /****************************/
    if panel = 'SVC' | panel = 'svc' then
    do
      LINE.0 = 31
      LINE.1 = "NUM,SVC number. fixed field,",
               NUM.row
      LINE.2 = "NUMX,SVC number (hexadecimal),",
               NUMX.row
      LINE.3 = "ESRCODE,ESR code (hexadecimal),",
               ESRCODE.row
      LINE.4 = "MODULE,Module name,",
               MODULE.row
      LINE.5 = "MACRO,Associated macro,",
               MACRO.row
      LINE.6 = "EPA,Entry point address,",
               EPA.row
      LINE.7 = "LOCATION,Storage location,",
               LOCATION.row
      LINE.8 = "AMODE,Addressing mode,",
               AMODE.row
      LINE.9 = "TYPE,SVC type,",
               TYPE.row
      LINE.10 = "APF,APF authorized,",
               APF.row
      LINE.11 = "ESR,Extended SVC route,",
               ESR.row
      LINE.12 = "MAXESR,Maximum number of ESRs,",
               MAXESR.row
      LINE.13 = "ASF,SVC assist,",
               ASF.row
      LINE.14 = "AR,AR mode,",
               AR.row
      LINE.15 = "UP,SVC updated,",
               UP.row
      LINE.16 = "NP,Non-preemptive,",
               NP.row
      LINE.17 = "LOCKS,Locks required,",
               LOCKS.row
      LINE.18 = "UPDCNT,Update count,",
               UPDCNT.row
      LINE.19 = "UPDMETH,Update method,",
               UPDMETH.row
      LINE.20 = "UPDDATE,Date SVC updated,",
               UPDDATE.row
      LINE.21 = "OLDMOD,Old module name,",
               OLDMOD.row
      LINE.22 = "OLDEPA,Old module EPA,",
               OLDEPA.row
      LINE.23 = "OLDTYPE,Old SVC type,",
               OLDTYPE.row
      LINE.24 = "OLDAPF,Old APF setting,",
               OLDAPF.row
      LINE.25 = "OLDASF,Old ASF setting,",
               OLDASF.row
      LINE.26 = "OLDAR,Old AR setting,",
               OLDAR.row
      LINE.27 = "OLDNP,Old NP setting,",
               OLDNP.row
      LINE.28 = "OLDLOCKS,Old locks,",
               OLDLOCKS.row
      LINE.29 = "RETADDR,SVCUPDATE return address,",
               RETADDR.row
      LINE.30 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.31 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /**********************************/
    /* SYSP PANEL (SYSTEM PARAMETERS) */
    /**********************************/
    if panel = 'SYSP' | panel = 'sysp' then
    do
      LINE.0 = 7
      LINE.1 = "PARM,Parameter name. fixed field,",
               PARM.row
      LINE.2 = "VALUE,Parameter value,",
               VALUE.row
      LINE.3 = "MEMBER,Parameter member,",
               MEMBER.row
      LINE.4 = "REFNAME,Parameter reference name,",
               REFNAME.row
      LINE.5 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.6 = "DESCRIPT,Parameter description,",
               DESCRIPT.row
      LINE.7 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /**************************************/
    /* CS PANEL (COMMON STORAGE SUBPOOLS) */
    /**************************************/
    if panel = 'CS' | panel = 'cs' then
    do
      LINE.0 = 18
      LINE.1 = "SUBPOOL,Subpool number. fixed field,",
               SUBPOOL.row
      LINE.2 = "KEY,Subpool key,",
               KEY.row
      LINE.3 = "BBLKS,Blocks below 16MB,",
               BBLKS.row
      LINE.4 = "BALLOC,Allocated bytes below 16MB,",
               BALLOC.row
      LINE.5 = "BUSED,Used bytes below 16MB,",
               BUSED.row
      LINE.6 = "BFREE,Free bytes below 16MB,",
               BFREE.row
      LINE.7 = "BORPHAN,Orphaned below 16MB,",
               BORPHAN.row
      LINE.8 = "ABLKS,Blocks above 16MB,",
               ABLKS.row
      LINE.9 = "AALLOC,Allocated bytes above 16MB,",
               AALLOC.row
      LINE.10 = "AUSED,Used bytes above 16MB,",
               AUSED.row
      LINE.11 = "AFREE,Free bytes above 16MB,",
               AFREE.row
      LINE.12 = "AORPHAN,Orphaned above 16MB,",
               AORPHAN.row
      LINE.13 = "TYPE,Type SQA/CSA,",
               TYPE.row
      LINE.14 = "FPROT,Fetch protected (Yes/No),",
               FPROT.row
      LINE.15 = "FIXED,Fixed Yes/No/DREF,",
               FIXED.row
      LINE.16 = "SELECTKEY,Select key,",
               SELECTKEY.row
      LINE.17 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.18 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /**************************/
    /* PC PANEL (PC ROUTINES) */
    /**************************/
    if panel = 'PC' | panel = 'pc' then
    do
      LINE.0 = 22
      LINE.1 = "PCNUM,PC number. fixed field,",
               PCNUM.row
      LINE.2 = "MODULE,Module name,",
               MODULE.row
      LINE.3 = "EPA,Entry point address,",
               EPA.row
      LINE.4 = "DESC,Description,",
               DESC.row
      LINE.5 = "EXECKEY,Execution key,",
               EXECKEY.row
      LINE.6 = "SSWITCH,Address space switch,",
               SSWITCH.row
      LINE.7 = "AMODE,Addressing mode,",
               AMODE.row
      LINE.8 = "ASC,ASC mode,",
               ASC.row
      LINE.9 = "TYPE,PC type,",
               TYPE.row
      LINE.10 = "MODE,Execution mode,",
               MODE.row
      LINE.11 = "SEQNUM,PC sequence number,",
               SEQNUM.row
      LINE.12 = "LATENTPARM,Latent parameter address,",
               LATENTPARM.row
      LINE.13 = "AKM,Access key mask,",
               AKM.row
      LINE.14 = "EKM,Execution key mask,",
               EKM.row
      LINE.15 = "PKM,PSW key mask method,",
               PKM.row
      LINE.16 = "EAX,Extended authorization index,",
               EAX.row
      LINE.17 = "SASN,Secondary ASID setting,",
               SASN.row
      LINE.18 = "JNAME,Target job name for PC-ss,",
               JNAME.row
      LINE.19 = "ASID,Target ASID for PC-ss,",
               ASID.row
      LINE.20 = "LOCATION,Module location,",
               LOCATION.row
      LINE.21 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.22 = "SYSLEVEL,System level,",
               SYSLEVEL.row
    end

    /***************************************/
    /* AD PANEL (ADDRESS SPACE DIAGNOSTIC) */
    /***************************************/
    if panel = 'AD' | panel = 'ad' then
    do
      LINE.0 = 26
      LINE.1 = "JNAME,Job name. fixed field,",
               JNAME.row
      LINE.2 = "ASIDX,Address space identifier in hexadecimal,",
               ASIDX.row
      LINE.3 = "STEPN,Step name,",
               STEPN.row
      LINE.4 = "PROCS,Procedure step name,",
               PROCS.row
      LINE.5 = "JOBID,JES job ID. or work ID,",
               JOBID.row
      LINE.6 = "OWNERID,User ID of job creator,",
               OWNERID.row
      LINE.7 = "ASCB,ASCB address,",
               ASCB.row
      LINE.8 = "ASSB,ASSB address,",
               ASSB.row
      LINE.9 = "ASXB,ASXB address,",
               ASXB.row
      LINE.10 = "TCB,TCB address (ASCBXTCB),",
               TCB.row
      LINE.11 = "OUCB,OUCB address,",
               OUCB.row
      LINE.12 = "JSAB,JSAB address,",
               JSAB.row
      LINE.13 = "POS,Address space position,",
               POS.row
      LINE.14 = "SWAPR,Swap out reason code,",
               SWAPR.row
      LINE.15 = "JTYPE,Job type (STC. TSU. JOB),",
               JTYPE.row
      LINE.16 = "ASID,Address space identifier,",
               ASID.row
      LINE.17 = "SUBSYS,Subsystem name,",
               SUBSYS.row
      LINE.18 = "CVT,CVT address,",
               CVT.row
      LINE.19 = "ECVT,ECVT address,",
               ECVT.row
      LINE.20 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.21 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.22 = "RAX,RAX address,",
               RAX.row
      LINE.23 = "RAX64,RAX64 address,",
               RAX64.row
      LINE.24 = "STDATE,Address space start date,",
               STDATE.row
      LINE.25 = "ELAPSED,Address space elapsed time in ddd:hh:mm:ss format,",
               ELAPSED.row
      LINE.26 = "STOKEN,Address space token,",
               STOKEN.row
    end

    /***************************************/
    /* MFM PANEL (MODULE FETCH STATISTICS) */
    /***************************************/
    if panel = 'MFM' | panel = 'mfm' then
    do
      LINE.0 = 26
      LINE.1 = "MODULE,Module name. fixed field,",
               MODULE.row
      LINE.2 = "FETCH,Total fetch count,",
               FETCH.row
      LINE.3 = "TYPE,Last fetch type (PGM/VLF),",
               TYPE.row
      LINE.4 = "SIZE,Module size (hex),",
               SIZE.row
      LINE.5 = "AVGDASD,Average fetch duration from DASD (millisecs),",
               AVGDASD.row
      LINE.6 = "MAXDASD,Maximum fetch duration from DASD (millisecs),",
               MAXDASD.row
      LINE.7 = "AVGVLF,Average fetch duration from VLF (millisecs),",
               AVGVLF.row
      LINE.8 = "MAXVLF,Maximum fetch duration from VLF (millisecs),",
               MAXVLF.row
      LINE.9 = "DSNAME,Data set name,",
               DSNAME.row
      LINE.10 = "APF,APF indicator (yes or no),",
               APF.row
      LINE.11 = "AUTHCOD,Authorization code for module,",
               AUTHCOD.row
      LINE.12 = "AMODE,Addressing mode,",
               AMODE.row
      LINE.13 = "RMODE,Residency mode,",
               RMODE.row
      LINE.14 = "RENT,Reenterable indicator (yes or no),",
               RENT.row
      LINE.15 = "REUS,Reusable indicator (yes or no),",
               REUS.row
      LINE.16 = "FETCHDASD,Total fetches from DASD,",
               FETCHDASD.row
      LINE.17 = "LASTDASD,Date stamp of last fetch from DASD,",
               LASTDASD.row
      LINE.18 = "FIRSTDASD,Date stamp of first fetch from DASD,",
               FIRSTDASD.row
      LINE.19 = "FETCHVLF,Total fetches from VLF,",
               FETCHVLF.row
      LINE.20 = "LASTVLF,Date stamp of last fetch from VLF,",
               LASTVLF.row
      LINE.21 = "FIRSTVLF,Date stamp of first fetch from VLF,",
               FIRSTVLF.row
      LINE.22 = "BYDCB,Total LOAD with DCB,",
               BYDCB.row
      LINE.23 = "GLOBAL,Total LOAD with GLOBAL=YES,",
               GLOBAL.row
      LINE.24 = "DIRLOAD,Total directed LOAD with ADDR/ADDR64,",
               DIRLOAD.row
      LINE.25 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.26 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /**************************************/
    /* MFD PANEL (MODULE FETCH DATA SETS) */
    /**************************************/
    if panel = 'MFD' | panel = 'mfd' then
    do
      LINE.0 = 14
      LINE.1 = "DSNAME,Data set name. fixed field,",
               DSNAME.row
      LINE.2 = "FETCH,Total fetch count,",
               FETCH.row
      LINE.3 = "AVGDASD,Averge fetch duration from DASD (millisecs),",
               AVGDASD.row
      LINE.4 = "MAXDASD,Maximum fetch duration from DASD (millisecs),",
               MAXDASD.row
      LINE.5 = "AVGVLF,Average fetch duration from VLF (millisecs),",
               AVGVLF.row
      LINE.6 = "MAXVLF,Maximum fetch duration from VLF (millisecs),",
               MAXVLF.row
      LINE.7 = "FETCHDASD,Total fetches from DASD,",
               FETCHDASD.row
      LINE.8 = "LASTDASD,Date stamp of last fetch from DASD,",
               LASTDASD.row
      LINE.9 = "FIRSTDASD,Date stamp of first fetch from DASD,",
               FIRSTDASD.row
      LINE.10 = "FETCHVLF,Total fetches from VLF,",
               FETCHVLF.row
      LINE.11 = "LASTVLF,Date stamp of last fetch from VLF,",
               LASTVLF.row
      LINE.12 = "FIRSTVLF,Date stamp of first fetch from VLF,",
               FIRSTVLF.row
      LINE.13 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.14 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /*************************************/
    /* MFJ PANEL (MODULE FETCH JOBNAMES) */
    /*************************************/
    if panel = 'MFJ' | panel = 'mfj' then
    do
      LINE.0 = 21
      LINE.1 = "JNAME,Jobname. fixed field,",
               JNAME.row
      LINE.2 = "MODULE,Module name,",
               MODULE.row
      LINE.3 = "FETCH,Total fetch count,",
               FETCH.row
      LINE.4 = "AVGDASD,Averge fetch duration from DASD (millisecs),",
               AVGDASD.row
      LINE.5 = "MAXDASD,Maximum fetch duration from DASD (millisecs),",
               MAXDASD.row
      LINE.6 = "AVGVLF,Average fetch duration from VLF (millisecs),",
               AVGVLF.row
      LINE.7 = "MAXVLF,Maximum fetch duration from VLF (millisecs),",
               MAXVLF.row
      LINE.8 = "ASIDX,Address space ID (hex),",
               ASIDX.row
      LINE.9 = "DSNAME,Data set name,",
               DSNAME.row
      LINE.10 = "FETCHDASD,Total fetches from DASD,",
               FETCHDASD.row
      LINE.11 = "LASTDASD,Date stamp of last fetch from DASD,",
               LASTDASD.row
      LINE.12 = "FIRSTDASD,Date stamp of first fetch from DASD,",
               FIRSTDASD.row
      LINE.13 = "FETCHVLF,Total fetches from VLF,",
               FETCHVLF.row
      LINE.14 = "LASTVLF,Date stamp of last fetch from VLF,",
               LASTVLF.row
      LINE.15 = "FIRSTVLF,Date stamp of first fetch from VLF,",
               FIRSTVLF.row
      LINE.16 = "BYDCB,Total LOAD with DCB,",
               BYDCB.row
      LINE.17 = "GLOBAL,Total LOAD with GLOBAL=YES,",
               GLOBAL.row
      LINE.18 = "DIRLOAD,Total directed LOAD with ADDR/ADDR64,",
               DIRLOAD.row
      LINE.19 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.20 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.21 = "STOKEN,Address space token,",
               STOKEN.row
    end

    /**************************/
    /* ELOG PANEL (EVENT LOG) */
    /**************************/
    if panel = 'ELOG' | panel = 'elog' then
    do
      LINE.0 = 17
      LINE.1 = "NAME,Event name. fixed field,",
               NAME.row
      LINE.2 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.3 = "DATEE,Date stamp of event,",
               DATEE.row
      LINE.4 = "DESC,Event description,",
               DESC.row
      LINE.5 = "CATEGORY,Event category,",
               CATEGORY.row
      LINE.6 = "SEVERITY,Severity (INFO. NOTE. WARN. HIGH. or CRITICAL),",
               SEVERITY.row
      LINE.7 = "SEVLEVEL,Severity Level,",
               SEVLEVEL.row
      LINE.8 = "TYPE,Event source type,",
               TYPE.row
      LINE.9 = "RECNUM,Original record number,",
               RECNUM.row
      LINE.10 = "SUBTYPE,Original record subtype,",
               SUBTYPE.row
      LINE.11 = "SYSPLEX,Sysplex-wide event (YES or NO),",
               SYSPLEX.row
      LINE.12 = "JNAME,Job name for event,",
               JNAME.row
      LINE.13 = "JOBID,JES job ID for event,",
               JOBID.row
      LINE.14 = "OWNER,Job owner for event,",
               OWNER.row
      LINE.15 = "EVENTDATA,Associated event data,",
               EVENTDATA.row
      LINE.16 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
      LINE.17 = "SINCE,Release when event added,",
               SINCE.row
    end

    /***********************/
    /* PR PANEL (PRINTERS) */
    /***********************/
    if panel = 'PR' | panel = 'pr' then
    do
      LINE.0 = 138
      LINE.1 = "DEVNAME,Printer name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Printer status,",
               STATUS.row
      LINE.3 = "GROUP,Device group (JES3 only),",
               GROUP.row
      LINE.4 = "SFORMS,Printer selection form number,",
               SFORMS.row
      LINE.5 = "SCLASS,Printer output selection classes,",
               SCLASS.row
      LINE.6 = "JNAME,Job name,",
               JNAME.row
      LINE.7 = "JOBID,JES job ID or work ID,",
               JOBID.row
      LINE.8 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.9 = "RECCNT,Number of line-mode records,",
               RECCNT.row
      LINE.10 = "RECPRT,Number of line-mode records printed,",
               RECPRT.row
      LINE.11 = "PAGECNT,Output page count,",
               PAGECNT.row
      LINE.12 = "PAGEPRT,Output pages printed,",
               PAGEPRT.row
      LINE.13 = "JPRIO,JES job priority,",
               JPRIO.row
      LINE.14 = "DPRIO,Output data set priority,",
               DPRIO.row
      LINE.15 = "OCLASS,JES output class,",
               OCLASS.row
      LINE.16 = "SECLABEL,Security label of output group,",
               SECLABEL.row
      LINE.17 = "FORMS,Output form number,",
               FORMS.row
      LINE.18 = "FCBID,Output FCB ID,",
               FCBID.row
      LINE.19 = "UCSID,Output UCS ID (print train required),",
               UCSID.row
      LINE.20 = "WTRID,Output special writer ID or data set ID (JES2 only),",
               WTRID.row
      LINE.21 = "FLASHID,Output flash ID,",
               FLASHID.row
      LINE.22 = "DESTN,JES2 print destination name (JES2 only),",
               DESTN.row
      LINE.23 = "BURST,3800 burst indicator,",
               BURST.row
      LINE.24 = "SEP,Separator page between output groups (JES2 only),",
               SEP.row
      LINE.25 = "SEPDS,Separator page between data sets,",
               SEPDS.row
      LINE.26 = "PRMODE,Printer process mode,",
               PRMODE.row
      LINE.27 = "SFCBID,Printer selection FCB ID,",
               SFCBID.row
      LINE.28 = "SUCSID,Printer selection UCS ID,",
               SUCSID.row
      LINE.29 = "SWTRID,Printer selection writer ID (JES2 only),",
               SWTRID.row
      LINE.30 = "SFLASHID,3800 Printer selection flash ID,",
               SFLASHID.row
      LINE.31 = "PRTWS,Printer work selection criteria,",
               PRTWS.row
      LINE.32 = "SBURST,3800 output selection burst mode,",
               SBURST.row
      LINE.33 = "SPRMODE1,Output selection process mode 1,",
               SPRMODE1.row
      LINE.34 = "SPRMODE2,Output selection process mode,",
               SPRMODE2.row
      LINE.35 = "SDESTN1,Printer selection destination name 1 (JES2 only),",
               SDESTN1.row
      LINE.36 = "SDESTN2,Printer selection destination name (JES2 only),",
               SDESTN2.row
      LINE.37 = "SDESTN3,Printer selection destination name (JES2 only),",
               SDESTN3.row
      LINE.38 = "SDESTN4,Printer selection destination name (JES2 only),",
               SDESTN4.row
      LINE.39 = "SJOBNAME,Printer selection job name (JES2 only),",
               SJOBNAME.row
      LINE.40 = "SOWNER,Printer selection creator ID (JES2 only),",
               SOWNER.row
      LINE.41 = "SRANGE,Printer selection job number range (JES2 only),",
               SRANGE.row
      LINE.42 = "SEPMK,3800 mark forms control,",
               SEPMK.row
      LINE.43 = "NPRO,Non-process runout time in seconds (FSS only),",
               NPRO.row
      LINE.44 = "MODE,Control mode of printer (FSS only),",
               MODE.row
      LINE.45 = "CKPTLINE,Number of lines per logical page (JES2 only),",
               CKPTLINE.row
      LINE.46 = "CKPTREC,Logical records per checkpoint (JES3 only),",
               CKPTREC.row
      LINE.47 = "CKPTPAGE,Number of logical pages per checkpoint,",
               CKPTPAGE.row
      LINE.48 = "CKPTSEC,Default checkpoint interval (3800-FSS),",
               CKPTSEC.row
      LINE.49 = "CKPTMODE,Checkpoint interval used by FSS,",
               CKPTMODE.row
      LINE.50 = "CPYMOD,Copy modification module ID (3800 printer),",
               CPYMOD.row
      LINE.51 = "UNIT,Printer unit name,",
               UNIT.row
      LINE.52 = "PSEL,Preselection option (JES2 only),",
               PSEL.row
      LINE.53 = "OGNAME,Output group name for the active job (JES2 only),",
               OGNAME.row
      LINE.54 = "LINELIM,Selection line limit (JES2 only),",
               LINELIM.row
      LINE.55 = "PAGELIM,Selection page limit (local printers) (JES2 only),",
               PAGELIM.row
      LINE.56 = "DEVFCB,Device default FCB name or RESET,",
               DEVFCB.row
      LINE.57 = "PSETUP,Setup option,",
               PSETUP.row
      LINE.58 = "COPYMARK,Copy mark indicator (non-impact or FSS-controlled),",
               COPYMARK.row
      LINE.59 = "PAUSE,Pause mode (local printers),",
               PAUSE.row
      LINE.60 = "PSPACE,Printer spacing (local printers),",
               PSPACE.row
      LINE.61 = "PTRACE,Trace option,",
               PTRACE.row
      LINE.62 = "SEPCHARS,Separator character value (local printers. JES2 only),",
               SEPCHARS.row
      LINE.63 = "UCSVERFY,UCS verification option (local printers) (JES2 only),",
               UCSVERFY.row
      LINE.64 = "FSSNAME,FSS defined for the printer,",
               FSSNAME.row
      LINE.65 = "FSSPROC,Name of the proc used to start the FSS,",
               FSSPROC.row
      LINE.66 = "FSATRACE,Internal rolling trace for an FSS printer (JES2 only),",
               FSATRACE.row
      LINE.67 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.68 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.69 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.70 = "JESLEVEL,JES version and release,",
               JESLEVEL.row
      LINE.71 = "DEVSECLB,Security label of the device,",
               DEVSECLB.row
      LINE.72 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.73 = "OGID1,Output group ID for job (JES2 only),",
               OGID1.row
      LINE.74 = "OGID2,Output group ID for job (JES2 only),",
               OGID2.row
      LINE.75 = "DSPNAME,Dynamic support program name (JES3 only),",
               DSPNAME.row
      LINE.76 = "DEVTYPE,Device type name (JES3 only),",
               DEVTYPE.row
      LINE.77 = "LINELIML,Printer line limit. minimum,",
               LINELIML.row
      LINE.78 = "LINELIMH,Printer line limit. maximum,",
               LINELIMH.row
      LINE.79 = "PAGELIML,Printer page limit. minimum,",
               PAGELIML.row
      LINE.80 = "PAGELIMH,Printer page limit. maximum,",
               PAGELIMH.row
      LINE.81 = "DGRPY,Cannot process data sets destined for local devices (JES3 only),",
               DGRPY.row
      LINE.82 = "DYNAMIC,Device can be started dynamically (JES3 only),",
               DYNAMIC.row
      LINE.83 = "OPACTLOG,Log operator command actions (FSS devices) (JES3 only),",
               OPACTLOG.row
      LINE.84 = "CGS,Character generation storage (JES3 only),",
               CGS.row
      LINE.85 = "BURSTPAGE,Burst (JES3 only),",
               BURSTPAGE.row
      LINE.86 = "PDEFAULT,P default (JES3 only),",
               PDEFAULT.row
      LINE.87 = "COPIES,Copy count (JES3 only),",
               COPIES.row
      LINE.88 = "CLEAR,Clear printer processing indicator (JES3 only),",
               CLEAR.row
      LINE.89 = "TRC,Table reference character (JES3 only),",
               TRC.row
      LINE.90 = "ASIS,Send print data as is (JES2 only),",
               ASIS.row
      LINE.91 = "CCTL,Data carriage control stream,",
               CCTL.row
      LINE.92 = "CMPCT,Compaction for SNA remote printers,",
               CMPCT.row
      LINE.93 = "COMP,Compression,",
               COMP.row
      LINE.94 = "COMPAC,Compaction table name for SNA remote printers,",
               COMPAC.row
      LINE.95 = "FCBLOAD,JES will load FCB,",
               FCBLOAD.row
      LINE.96 = "LRECL,Logical record length of transmitted data,",
               LRECL.row
      LINE.97 = "SUSPEND,Printer-interrupt capability (JES2 only),",
               SUSPEND.row
      LINE.98 = "SELECT,Device type and sub-address for output,",
               SELECT.row
      LINE.99 = "SFORM2,Printer selection form number (JES2 only),",
               SFORM2.row
      LINE.100 = "PTRANS,Data translation,",
               PTRANS.row
      LINE.101 = "TRKCELL,Despoil entire track cell (JES2 only),",
               TRKCELL.row
      LINE.102 = "NEWPAGE,How to count skip-to-channel (JES2 only),",
               NEWPAGE.row
      LINE.103 = "HONORTRC,Honor TRC keyword from JCL (JES2 only),",
               HONORTRC.row
      LINE.104 = "SVOL,Spool volume for selection (JES2 only),",
               SVOL.row
      LINE.105 = "SVOL2,Spool volume for selection (JES2 only),",
               SVOL2.row
      LINE.106 = "SVOL3,Spool volume for selection (JES2 only),",
               SVOL3.row
      LINE.107 = "SVOL4,Spool volume for selection (JES2 only),",
               SVOL4.row
      LINE.108 = "CHAR1,Character arrangement table 1,",
               CHAR1.row
      LINE.109 = "CHAR2,Character arrangement table 2,",
               CHAR2.row
      LINE.110 = "CHAR3,Character arrangement table 3,",
               CHAR3.row
      LINE.111 = "CHAR4,Character arrangement table 4,",
               CHAR4.row
      LINE.112 = "FSASYSNM,FSA system name,",
               FSASYSNM.row
      LINE.113 = "HFCB,Use designated FCB until status is changed (JES3 only),",
               HFCB.row
      LINE.114 = "HCHARS,Use designated CHARS until status is changed (JES3 only),",
               HCHARS.row
      LINE.115 = "HUCS,Use designated UCS until status is changed (JES3 only),",
               HUCS.row
      LINE.116 = "HCPYMOD,Use designated Copy Mod until status is changed (JES3 only),",
               HCPYMOD.row
      LINE.117 = "HFLASH,Use designated Flash until status is changed (JES3 only),",
               HFLASH.row
      LINE.118 = "HBURST,Use designated Burst until status is changed (JES3 only),",
               HBURST.row
      LINE.119 = "HFORMS,Use designated Forms until status is changed (JES3 only),",
               HFORMS.row
      LINE.120 = "JNUM,JES job number,",
               JNUM.row
      LINE.121 = "SPRMODE3,Output selection process mode,",
               SPRMODE3.row
      LINE.122 = "SPRMODE4,Output selection process mode,",
               SPRMODE4.row
      LINE.123 = "SFORM3,Printer selection form number (JES2 only),",
               SFORM3.row
      LINE.124 = "SFORM4,Printer selection form number (JES2 only),",
               SFORM4.row
      LINE.125 = "SFORM5,Printer selection form number (JES2 only),",
               SFORM5.row
      LINE.126 = "SFORM6,Printer selection form number (JES2 only),",
               SFORM6.row
      LINE.127 = "SFORM7,Printer selection form number (JES2 only),",
               SFORM7.row
      LINE.128 = "SFORM8,Printer selection form number (JES2 only),",
               SFORM8.row
      LINE.129 = "SNODE1,Selection node 1 (JES2 only),",
               SNODE1.row
      LINE.130 = "SNODE2,Selection node 2 (JES2 only),",
               SNODE2.row
      LINE.131 = "SNODE3,Selection node 3 (JES2 only),",
               SNODE3.row
      LINE.132 = "SNODE4,Selection node 4 (JES2 only),",
               SNODE4.row
      LINE.133 = "SDEST1,Selection destination 1 (JES2 only),",
               SDEST1.row
      LINE.134 = "SDEST2,Selection destination 2 (JES2 only),",
               SDEST2.row
      LINE.135 = "SDEST3,Selection destination 3 (JES2 only),",
               SDEST3.row
      LINE.136 = "SDEST4,Selection destination 4 (JES2 only),",
               SDEST4.row
      LINE.137 = "DEST,JES2 print routing (JES2 only),",
               DEST.row
      LINE.138 = "NODE,JES2 print node (JES2 only),",
               NODE.row
    end

    /************************/
    /* PUN PANEL (PUNCHERS) */
    /************************/
    if panel = 'PUN' | panel = 'pun' then
    do
      LINE.0 = 81
      LINE.1 = "DEVNAME,Punch name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Punch status,",
               STATUS.row
      LINE.3 = "GROUP,Device group name (JES3 only),",
               GROUP.row
      LINE.4 = "SFORMS,Selection form number,",
               SFORMS.row
      LINE.5 = "JNAME,Job name,",
               JNAME.row
      LINE.6 = "JOBID,Job ID,",
               JOBID.row
      LINE.7 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.8 = "RECCNT,Number of line-mode records in the job,",
               RECCNT.row
      LINE.9 = "RECPRT,Number of line-mode records printed,",
               RECPRT.row
      LINE.10 = "PAGECNT,Output page count,",
               PAGECNT.row
      LINE.11 = "PAGEPRT,Output pages printed,",
               PAGEPRT.row
      LINE.12 = "SCLASS,Output selection classes,",
               SCLASS.row
      LINE.13 = "SEP,Separator page between output groups (JES2 only),",
               SEP.row
      LINE.14 = "SEPDS,Separator page between data sets,",
               SEPDS.row
      LINE.15 = "CCTL,Data carriage control stream,",
               CCTL.row
      LINE.16 = "CMPCT,Compaction for SNA remote punches,",
               CMPCT.row
      LINE.17 = "COMP,Compression,",
               COMP.row
      LINE.18 = "COMPAC,Compaction table name for SNA remote punches,",
               COMPAC.row
      LINE.19 = "FLUSH,Blank card after each data set,",
               FLUSH.row
      LINE.20 = "SWTRID,Punch selection writer ID (JES2 only),",
               SWTRID.row
      LINE.21 = "PRTWS,Punch work selection criteria,",
               PRTWS.row
      LINE.22 = "SPRMODE1,Output selection process mode 1,",
               SPRMODE1.row
      LINE.23 = "SDESTN1,Punch selection destination name 1 (JES2 only),",
               SDESTN1.row
      LINE.24 = "SJOBNAME,Selection job name (JES2 only),",
               SJOBNAME.row
      LINE.25 = "SOWNER,Selection creator ID (JES2 only),",
               SOWNER.row
      LINE.26 = "SVOL,Selection volume (JES2 only),",
               SVOL.row
      LINE.27 = "SELECT,Device type and sub-address for output,",
               SELECT.row
      LINE.28 = "CKPTLINE,Number of lines per logical page (JES2 only),",
               CKPTLINE.row
      LINE.29 = "CKPTPAGE,Number of logical pages per checkpoint (JES2 only),",
               CKPTPAGE.row
      LINE.30 = "CKPTREC,Number of records per checkpoint (JES3 only),",
               CKPTREC.row
      LINE.31 = "UNIT,Punch unit name,",
               UNIT.row
      LINE.32 = "LINELIM,Selection line limit (JES2 only),",
               LINELIM.row
      LINE.33 = "SRANGE,Selection job number range (JES2 only),",
               SRANGE.row
      LINE.34 = "LRECL,Logical record length of transmitted data,",
               LRECL.row
      LINE.35 = "PSETUP,Setup option (JES2 only),",
               PSETUP.row
      LINE.36 = "PAUSE,Pause mode,",
               PAUSE.row
      LINE.37 = "SUSPEND,Punch-interrupt capability (JES2 only),",
               SUSPEND.row
      LINE.38 = "PTRACE,Trace option,",
               PTRACE.row
      LINE.39 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.40 = "DSYSID,JES2 member name,",
               DSYSID.row
      LINE.41 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.42 = "JESLEVEL,JES version and release,",
               JESLEVEL.row
      LINE.43 = "SECLABEL,Security label of the job,",
               SECLABEL.row
      LINE.44 = "DEVSECLB,Security label of the device (JES2 only),",
               DEVSECLB.row
      LINE.45 = "LINELIML,Punch line limit. minimum,",
               LINELIML.row
      LINE.46 = "LINELIMH,Punch line limit. maximum,",
               LINELIMH.row
      LINE.47 = "SVOL2,Selection volume 2 (JES2 only),",
               SVOL2.row
      LINE.48 = "SVOL3,Selection volume 3 (JES2 only),",
               SVOL3.row
      LINE.49 = "SVOL4,Selection volume 4 (JES2 only),",
               SVOL4.row
      LINE.50 = "OGNAME,Output group name (JES2 only),",
               OGNAME.row
      LINE.51 = "OGID1,Output group ID 1 (JES2 only),",
               OGID1.row
      LINE.52 = "OGID2,Output group ID 2 (JES2 only),",
               OGID2.row
      LINE.53 = "FORMS,Output forms,",
               FORMS.row
      LINE.54 = "PRMODE,Output process mode,",
               PRMODE.row
      LINE.55 = "WTRID,Output writer name (JES2 only),",
               WTRID.row
      LINE.56 = "DESTN,Output destination (JES2 only),",
               DESTN.row
      LINE.57 = "DPRIO,Output priority,",
               DPRIO.row
      LINE.58 = "JPRIO,Job priority,",
               JPRIO.row
      LINE.59 = "OCLASS,Output class,",
               OCLASS.row
      LINE.60 = "DEVTYPE,Device type (JES3 only),",
               DEVTYPE.row
      LINE.61 = "DSPNAME,Dynamic support program name (JES3 only),",
               DSPNAME.row
      LINE.62 = "HFORMS,Hold forms (JES3 only),",
               HFORMS.row
      LINE.63 = "COPIES,Copy count (JES3 only),",
               COPIES.row
      LINE.64 = "DYNAMIC,Start device dynamically (JES3 only),",
               DYNAMIC.row
      LINE.65 = "DGRPY,Process local data sets (JES3 only),",
               DGRPY.row
      LINE.66 = "BURSTPAGE,Burst page at end of job (JES3 only),",
               BURSTPAGE.row
      LINE.67 = "JTYPE,Type of active address space,",
               JTYPE.row
      LINE.68 = "JNUM,Job number,",
               JNUM.row
      LINE.69 = "SPRMODE2,Output selection process mode 2,",
               SPRMODE2.row
      LINE.70 = "SPRMODE3,Output selection process mode 3,",
               SPRMODE3.row
      LINE.71 = "SPRMODE4,Output selection process modes 4,",
               SPRMODE4.row
      LINE.72 = "SDESTN2,Punch selection destination name 2 (JES2 only),",
               SDESTN2.row
      LINE.73 = "SDESTN3,Punch selection destination name 3 (JES2 only),",
               SDESTN3.row
      LINE.74 = "SDESTN4,Punch selection destination name 4 (JES2 only),",
               SDESTN4.row
      LINE.75 = "SFORM2,Selection form number 2 (JES2 only),",
               SFORM2.row
      LINE.76 = "SFORM3,Selection form number 3 (JES2 only),",
               SFORM3.row
      LINE.77 = "SFORM4,Selection form number 4 (JES2 only),",
               SFORM4.row
      LINE.78 = "SFORM5,Selection form number 5 (JES2 only),",
               SFORM5.row
      LINE.79 = "SFORM6,Selection form number 6 (JES2 only),",
               SFORM6.row
      LINE.80 = "SFORM7,Selection form number 7 (JES2 only),",
               SFORM7.row
      LINE.81 = "SFORM8,Selection form number 8 (JES2 only),",
               SFORM8.row
    end

    /*****************************/
    /* RDR PANEL (READERS - JES) */
    /*****************************/
    if panel = 'RDR' | panel = 'rdr' then
    do
      LINE.0 = 39
      LINE.1 = "DEVNAME,Reader name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Reader status,",
               STATUS.row
      LINE.3 = "GROUP,Group name (JES3 only),",
               GROUP.row
      LINE.4 = "JNAME,Job name,",
               JNAME.row
      LINE.5 = "JOBID,Job ID (JES2 only),",
               JOBID.row
      LINE.6 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.7 = "RECCNT,Number of records in the job (JES2 only),",
               RECCNT.row
      LINE.8 = "RECPRT,Number of records processed,",
               RECPRT.row
      LINE.9 = "RCLASS,Default execution class,",
               RCLASS.row
      LINE.10 = "RHOLD,Job held after JCL conversion (JES2 only),",
               RHOLD.row
      LINE.11 = "RMCLASS,Message class (JES2 only),",
               RMCLASS.row
      LINE.12 = "RPRTDST,Default destination for print output (JES2 only),",
               RPRTDST.row
      LINE.13 = "RPUNDST,Default destination for punch output (JES2 only),",
               RPUNDST.row
      LINE.14 = "RSYSAFF,System affinity (JES2 only),",
               RSYSAFF.row
      LINE.15 = "RAUTH,Authority of the reader (JES2 only),",
               RAUTH.row
      LINE.16 = "PRIOINC,Increment to selection priority (JES2 only),",
               PRIOINC.row
      LINE.17 = "PRIOLIM,Maximum priority level (0-15) (JES2 only),",
               PRIOLIM.row
      LINE.18 = "RUNIT,Reader unit name,",
               RUNIT.row
      LINE.19 = "XEQDEST,Default execution node (JES2 only),",
               XEQDEST.row
      LINE.20 = "RTRACE,Trace option (JES2 only),",
               RTRACE.row
      LINE.21 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.22 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.23 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.24 = "JESLEVEL,JES version and release,",
               JESLEVEL.row
      LINE.25 = "SECLABEL,Security label of the job on the reader (JES2 only),",
               SECLABEL.row
      LINE.26 = "DEVSECLB,Security label of the device (JES2 only),",
               DEVSECLB.row
      LINE.27 = "DEVTYPE,Device type name (JES3 only),",
               DEVTYPE.row
      LINE.28 = "DSPNAME,DSP name (JES3 only),",
               DSPNAME.row
      LINE.29 = "ACCTREQ,Account number required on job card (JES3 only),",
               ACCTREQ.row
      LINE.30 = "PNAMEREQ,Programmer required on job card (JES3 only),",
               PNAMEREQ.row
      LINE.31 = "SWA,SWA above or below (JES3 only),",
               SWA.row
      LINE.32 = "BLP,Respect BLP label (JES3 only),",
               BLP.row
      LINE.33 = "RPRIO,Default job priority (JES3 only),",
               RPRIO.row
      LINE.34 = "RMLEVEL,Default job message level (JES3 only),",
               RMLEVEL.row
      LINE.35 = "RALEVEL,Default allocation message level (JES3 only),",
               RALEVEL.row
      LINE.36 = "RTIME,Default time limit (JES3 only),",
               RTIME.row
      LINE.37 = "RREGION,Default region size (JES3 only),",
               RREGION.row
      LINE.38 = "JTYPE,Type of active address space,",
               JTYPE.row
      LINE.39 = "JNUM,Job number,",
               JNUM.row
    end

    /***********************************/
    /* PROD PANEL (PRODUCT ENABLEMENT) */
    /***********************************/
    if panel = 'PROD' | panel = 'prod' then
    do
      LINE.0 = 12
      LINE.1 = "PRODUCT,Name of the product. fixed field,",
               PRODUCT.row
      LINE.2 = "STATUS,The status of the product,",
               STATUS.row
      LINE.3 = "OWNER,The owner of the software,",
               OWNER.row
      LINE.4 = "FEATURE,The product feature name,",
               FEATURE.row
      LINE.5 = "VVRRMM,Version. release and modification level of the product,",
               VVRRMM.row
      LINE.6 = "PRODID,The product ID,",
               PRODID.row
      LINE.7 = "TYPE,Entry type,",
               TYPE.row
      LINE.8 = "INSTANCES,The number of instances of the feature,",
               INSTANCES.row
      LINE.9 = "REPORT,Display register request in command and SMF report as specified in registration request,",
               REPORT.row
      LINE.10 = "LICENSED,License is associated with the product,"
                "as specified in registration request (yes or no),",
                LICENSED.row
      LINE.11 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.12 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***********************************/
    /* LPAR PANEL (LOGICAL PARTITIONS) */
    /***********************************/
    if panel = 'LPAR' | panel = 'lpar' then
    do
      LINE.0 = 21
      LINE.1 = "NAME,Name of the LPAR. fixed field,",
               NAME.row
      LINE.2 = "LOGCPU,Number of logical CPUs for LPAR,",
               LOGCPU.row
      LINE.3 = "DEDCPU,Number of dedicated CPUs for LPAR,",
               DEDCPU.row
      LINE.4 = "LOGZIIP,Number of logical zIIP CPUs for the LPAR,",
               LOGZIIP.row
      LINE.5 = "SHARED,Relative share for the LPAR for general CP processors,",
               SHARED.row
      LINE.6 = "SHAREICF,Relative share for the LPAR for ICF processors,",
               SHAREICF.row
      LINE.7 = "SHAREIFL,Relative share for the LPAR for IFL processors,",
               SHAREIFL.row
      LINE.8 = "SHAREIIP,Relative share for the LPAR for IIP processors,",
               SHAREIIP.row
      LINE.9 = "REAL,Real storage online in megabytes for LPAR,",
               REAL.row
      LINE.10 = "CPUPCT,The CPU usage percentage for the LPAR,",
               CPUPCT.row
      LINE.11 = "ZIIP,The zIIP CPU usage percentage for the LPAR,",
               ZIIP.row
      LINE.12 = "CLUSTER,Name of the cluster to which the LPAR belongs,",
               CLUSTER.row
      LINE.13 = "CAP,LPAR is capped (YES or NO),",
               CAP.row
      LINE.14 = "WLM,LPAR is a WLM managed LPAR (YES or NO),",
               WLM.row
      LINE.15 = "WAIT,LPAR is set to wait to complete (YES or NO),",
               WAIT.row
      LINE.16 = "SYSTEM,OS configuration of LPAR,",
               SYSTEM.row
      LINE.17 = "GROUP,Name of the capacity group to which the LPAR belongs,",
               GROUP.row
      LINE.18 = "MSU,Defined MSU limit,",
               MSU.row
      LINE.19 = "MLU,Group maximum license units,",
               MLU.row
      LINE.20 = "LPARNUM,LPAR number,",
               LPARNUM.row
      LINE.21 = "LPARID,LPAR identifier,",
               LPARID.row
    end

    /************************************/
    /* PLEX PANEL (SYSPLEX INFORMATION) */
    /************************************/
    if panel = 'PLEX' | panel = 'plex' then
    do
      LINE.0 = 13
      LINE.1 = "SYSTEM,System name. fixed field,",
               SYSTEM.row
      LINE.2 = "STATUS,System status,",
               STATUS.row
      LINE.3 = "STATUSTIME,Timestamp of status update,",
               STATUSTIME.row
      LINE.4 = "MONINT,Monitoring interval in hundredths of seconds,",
               MONINT.row
      LINE.5 = "OPERINT,Operator interval in hundredths of seconds,",
               OPERINT.row
      LINE.6 = "LPAR,LPAR number of the system within the CPC,",
               LPAR.row
      LINE.7 = "CLONE,System clone ID,",
               CLONE.row
      LINE.8 = "VERSION,System version number,",
               VERSION.row
      LINE.9 = "TYPE,Model number of the CPC,",
               TYPE.row
      LINE.10 = "SERIAL,Serial number of the CPC,",
               SERIAL.row
      LINE.11 = "MONITOR,System name of the system that is monitoring the partitioning of this system,",
               MONITOR.row
      LINE.12 = "SYSID,System token,",
               SYSID.row
      LINE.13 = "TIMEMODE,Timing mode,",
               TIMEMODE.row
    end

    /**********************************/
    /* CF PANEL (COUPLING FACILITIES) */
    /**********************************/
    if panel = 'CF' | panel = 'cf' then
    do
      LINE.0 = 28
      LINE.1 = "CFNAME,Coupling facility name. fixed field,",
               CFNAME.row
      LINE.2 = "STATUS,Coupling facility status,",
               STATUS.row
      LINE.3 = "CFLEVEL,Coupling facility code level,",
               CFLEVEL.row
      LINE.4 = "PARTITION,Partition number,",
               PARTITION.row
      LINE.5 = "PROC,Number of processors for the coupling facility,",
               PROC.row
      LINE.6 = "SYSCOUNT,Number of systems connected to the coupling facility,",
               SYSCOUNT.row
      LINE.7 = "STRCOUNT,Number of structures in the coupling facility,",
               STRCOUNT.row
      LINE.8 = "SIZE,Size in K for coupling facility,",
               SIZE.row
      LINE.9 = "FREE,Free space in K for coupling facility,",
               FREE.row
      LINE.10 = "STORINC,Storage increment in K for the coupling facility,",
               STORINC.row
      LINE.11 = "VOLATILE,Coupling facility is using volatile storage,",
               VOLATILE.row
      LINE.12 = "DUMPSIZE,Dump space in K for the coupling facility,",
               DUMPSIZE.row
      LINE.13 = "DUMPFREE,Free dump space in K for the coupling facility,",
               DUMPFREE.row
      LINE.14 = "DUMPMAX,Maximum amount of dump space in K that can be requested for the coupling facility,",
               DUMPMAX.row
      LINE.15 = "STRCLSMEM,Total CF storage-class memory in K,",
               STRCLSMEM.row
      LINE.16 = "STRCLSFREE,Free CF storage-class memory in K,",
               STRCLSFREE.row
      LINE.17 = "STRCLSINC,Storage-class memory increment,",
               STRCLSINC.row
      LINE.18 = "NODE,Coupling facility node identifier,",
               NODE.row
      LINE.19 = "CPCID,Central processor complex (CPC) identifier,",
               CPCID.row
      LINE.20 = "CTRLUNIT,Control unit ID for the coupling facility,",
               CTRLUNIT.row
      LINE.21 = "POLNAME,Policy name for the coupling facility,",
               POLNAME.row
      LINE.22 = "POLSTATUS,Policy status for the coupling facility,",
               POLSTATUS.row
      LINE.23 = "POLACTDATE,Policy activate time for the coupling facility,",
               POLACTDATE.row
      LINE.24 = "POLUPDDATE,Policy update time for the coupling facility,",
               POLUPDDATE.row
      LINE.25 = "SITE,Name of the site specified in the CFRM policy,",
               SITE.row
      LINE.26 = "AUTHSYS,Authority data for the coupling facility,",
               AUTHSYS.row
      LINE.27 = "AUTHTIME,Authority data timestamp,",
               AUTHTIME.row
      LINE.28 = "MONITOR,System that is responsible for monitoring this coupling facility,",
               MONITOR.row
    end

    /****************************/
    /* SO PANEL (SPOOL OFFLOAD) */
    /****************************/
    if panel = 'SO' | panel = 'so' then
    do
      LINE.0 = 87
      LINE.1 = "DEVNAME,Device name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Device status,",
               STATUS.row
      LINE.3 = "TYPE,Device type,",
               TYPE.row
      LINE.4 = "JNAME,Job name,",
               JNAME.row
      LINE.5 = "JOBID,Active JES2 job ID,",
               JOBID.row
      LINE.6 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.7 = "RECPRT,Number of lines processed,",
               RECPRT.row
      LINE.8 = "RECCNT,Number of lines in the job,",
               RECCNT.row
      LINE.9 = "LINELIM,Selection line limit,",
               LINELIM.row
      LINE.10 = "PAGELIM,Selection page limit,",
               PAGELIM.row
      LINE.11 = "SCLASS,Selection classes,",
               SCLASS.row
      LINE.12 = "SHOLD,Selection hold value,",
               SHOLD.row
      LINE.13 = "SOWNER,Selection creator ID,",
               SOWNER.row
      LINE.14 = "SJOBNAME,Selection jobname,",
               SJOBNAME.row
      LINE.15 = "SRANGE,Selection job number range,",
               SRANGE.row
      LINE.16 = "SDESTN1,Selection destination name,",
               SDESTN1.row
      LINE.17 = "SSAFF,Selection system affinity,",
               SSAFF.row
      LINE.18 = "SDISP,Selection disposition,",
               SDISP.row
      LINE.19 = "SVOL,Selection volume,",
               SVOL.row
      LINE.20 = "SBURST,Selection burst value,",
               SBURST.row
      LINE.21 = "SFCBID,Selection FCB,",
               SFCBID.row
      LINE.22 = "SFLASHID,Selection flash,",
               SFLASHID.row
      LINE.23 = "SODISP,Selection output disposition,",
               SODISP.row
      LINE.24 = "SFORMS,Selection forms name 1,",
               SFORMS.row
      LINE.25 = "SPRMODE1,Selection process mode,",
               SPRMODE1.row
      LINE.26 = "SWTRID,Selection writer name,",
               SWTRID.row
      LINE.27 = "SUCSID,Selection UCS,",
               SUCSID.row
      LINE.28 = "PRTWS,Work selection criteria,",
               PRTWS.row
      LINE.29 = "NOTIFY,Notification option,",
               NOTIFY.row
      LINE.30 = "ODSNAME,Data set name,",
               ODSNAME.row
      LINE.31 = "MBURST,Modification burst,",
               MBURST.row
      LINE.32 = "MDEST,Modification destination,",
               MDEST.row
      LINE.33 = "MFCB,Modification FCB,",
               MFCB.row
      LINE.34 = "MFLASH,Modification flash name,",
               MFLASH.row
      LINE.35 = "MFORMS,Modification forms name,",
               MFORMS.row
      LINE.36 = "MODISP,Modification output disposition,",
               MODISP.row
      LINE.37 = "MPRMODE,Modification process mode,",
               MPRMODE.row
      LINE.38 = "MSCLASS,Modification class,",
               MSCLASS.row
      LINE.39 = "MSAFF,Modification system affinity,",
               MSAFF.row
      LINE.40 = "MUCS,Modification universal character set (UCS) name,",
               MUCS.row
      LINE.41 = "MWRITER,Modification writer name,",
               MWRITER.row
      LINE.42 = "MHOLD,Modification hold value,",
               MHOLD.row
      LINE.43 = "SSRVCLS,Selection service class,",
               SSRVCLS.row
      LINE.44 = "SSCHENV,Selection scheduling environment,",
               SSCHENV.row
      LINE.45 = "LABEL,Label,",
               LABEL.row
      LINE.46 = "PROTECT,Protect option,",
               PROTECT.row
      LINE.47 = "RETENT,Retention,",
               RETENT.row
      LINE.48 = "ARCHIVE,Archive option,",
               ARCHIVE.row
      LINE.49 = "VALIDAT,Validation option,",
               VALIDAT.row
      LINE.50 = "UNIT,Unit,",
               UNIT.row
      LINE.51 = "VOLS,Volume count to be used for the offload data set,",
               VOLS.row
      LINE.52 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.53 = "DSYSID,JES2 member name,",
               DSYSID.row
      LINE.54 = "JESNAME,JES2 subsystem name,",
               JESNAME.row
      LINE.55 = "JESLEVEL,JES2 level,",
               JESLEVEL.row
      LINE.56 = "DEVSECLB,Security label of the device,",
               DEVSECLB.row
      LINE.57 = "CRTIME,Restore or reset original creation time,",
               CRTIME.row
      LINE.58 = "LINELIML,Line limit. minimum,",
               LINELIML.row
      LINE.59 = "LINELIMH,Line limit. maximum,",
               LINELIMH.row
      LINE.60 = "PAGELIML,Page limit. minimum,",
               PAGELIML.row
      LINE.61 = "PAGELIMH,Page limit. maximum,",
               PAGELIMH.row
      LINE.62 = "SCLASS1,Selection class 1. including multi-character,",
               SCLASS1.row
      LINE.63 = "SCLASS2,Selection class 2. including multi-character,",
               SCLASS2.row
      LINE.64 = "SCLASS3,Selection class 3. including multi-character,",
               SCLASS3.row
      LINE.65 = "SCLASS4,Selection class 4. including multi-character,",
               SCLASS4.row
      LINE.66 = "SCLASS5,Selection class 5. including multi-character,",
               SCLASS5.row
      LINE.67 = "SCLASS6,Selection class 6. including multi-character,",
               SCLASS6.row
      LINE.68 = "SCLASS7,Selection class 7. including multi-character,",
               SCLASS7.row
      LINE.69 = "SCLASS8,Selection class 8. including multi-character,",
               SCLASS8.row
      LINE.70 = "JTYPE,Device or job type,",
               JTYPE.row
      LINE.71 = "JNUM,Active JES2 job number,",
               JNUM.row
      LINE.72 = "SPRMODE2,Selection process mode,",
               SPRMODE2.row
      LINE.73 = "SPRMODE3,Selection process mode,",
               SPRMODE3.row
      LINE.74 = "SPRMODE4,Selection process mode,",
               SPRMODE4.row
      LINE.75 = "SDESTN2,Selection destination name,",
               SDESTN2.row
      LINE.76 = "SDESTN3,Selection destination name,",
               SDESTN3.row
      LINE.77 = "SDESTN4,Selection destination name,",
               SDESTN4.row
      LINE.78 = "SODISP2,Selection output disposition 2,",
               SODISP2.row
      LINE.79 = "SODISP3,Selection output disposition 3,",
               SODISP3.row
      LINE.80 = "SODISP4,Selection output disposition 4,",
               SODISP4.row
      LINE.81 = "SFORM2,Selection forms name 2,",
               SFORM2.row
      LINE.82 = "SFORM3,Selection forms name 3,",
               SFORM3.row
      LINE.83 = "SFORM4,Selection forms name 4,",
               SFORM4.row
      LINE.84 = "SFORM5,Selection forms name 5,",
               SFORM5.row
      LINE.85 = "SFORM6,Selection forms name 6,",
               SFORM6.row
      LINE.86 = "SFORM7,Selection forms name 7,",
               SFORM7.row
      LINE.87 = "SFORM8,Selection forms name 8,",
               SFORM8.row
    end

    /****************************/
    /* SP PANEL (SPOOL VOLUMES) */
    /****************************/
    if panel = 'SP' | panel = 'sp' then
    do
      LINE.0 = 46
      LINE.1 = "DEVNAME,Volume name (JES2) or DDNAME (JES3). fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Spool status,",
               STATUS.row
      LINE.3 = "TGPCT,Spool utilization,",
               TGPCT.row
      LINE.4 = "TGNUM,Total track groups,",
               TGNUM.row
      LINE.5 = "TGUSE,Track groups in use,",
               TGUSE.row
      LINE.6 = "COMMAND,Command being processed (JES2 only),",
               COMMAND.row
      LINE.7 = "SPSYSAF,System affinity (JES2 only),",
               SPSYSAF.row
      LINE.8 = "EXTENT,Extent number. in hexadecimal,",
               EXTENT.row
      LINE.9 = "CYLLO,Low cylinder,",
               CYLLO.row
      LINE.10 = "TRKLO,Absolute low track number. in hexadecimal,",
               TRKLO.row
      LINE.11 = "HEADLO,Low head,",
               HEADLO.row
      LINE.12 = "CYLHI,High cylinder,",
               CYLHI.row
      LINE.13 = "TRKHI,Absolute high track number. in hexadecimal,",
               TRKHI.row
      LINE.14 = "HEADHI,High head,",
               HEADHI.row
      LINE.15 = "TCYL,Tracks per cylinder,",
               TCYL.row
      LINE.16 = "TREC,Records per track,",
               TREC.row
      LINE.17 = "TGTRK,Tracks per track group,",
               TGTRK.row
      LINE.18 = "TYPE,Spool type (PARTITION or EXTENT),",
               TYPE.row
      LINE.19 = "PARTNAME,Partition name (JES3 only),",
               PARTNAME.row
      LINE.20 = "OVFNAME,Overflow partition name (JES3 only),",
               OVFNAME.row
      LINE.21 = "OVALLOW,Overflow allowed to another partition (JES3 only),",
               OVALLOW.row
      LINE.22 = "OVOCCUR,Overflow occurred to another partition (JES3 only),",
               OVOCCUR.row
      LINE.23 = "OVINTO,Overflow allowed into this partition (JES3 only),",
               OVINTO.row
      LINE.24 = "PTRACKS,Total tracks in the partition,",
               PTRACKS.row
      LINE.25 = "PTRACKU,Tracks in use in the partition,",
               PTRACKU.row
      LINE.26 = "DTRACKS,Total tracks in the data set,",
               DTRACKS.row
      LINE.27 = "DTRACKU,Tracks in use in the data set,",
               DTRACKU.row
      LINE.28 = "DEFAULT,Default partition (JES3 only),",
               DEFAULT.row
      LINE.29 = "STUNTED,Extent is stunted (JES2 only),",
               STUNTED.row
      LINE.30 = "STT,Single track table (JES3 only),",
               STT.row
      LINE.31 = "MARGPCT,Marginal SLIM threshold (JES3 only),",
               MARGPCT.row
      LINE.32 = "MARGEXC,Marginal threshold exceeded (JES3 only),",
               MARGEXC.row
      LINE.33 = "MINPCT,Minimal SLIM threshold (JES3 only),",
               MINPCT.row
      LINE.34 = "MINEXC,Minimal threshold exceeded (JES3 only),",
               MINEXC.row
      LINE.35 = "DATASET,Data set name,",
               DATASET.row
      LINE.36 = "VOLSER,Actual volume serial this spool extent resides on (JES2 only),",
               VOLSER.row
      LINE.37 = "SELECT,Is work selectable on this volume? (JES2 only),",
               SELECT.row
      LINE.38 = "RESERVED,Is this volume reserved (JES2 only),",
               RESERVED.row
      LINE.39 = "LGFREE,Largest number of contiguous free tracks (JES2 only),",
               LGFREE.row
      LINE.40 = "HIGHTRK,Highest used track on the volume (JES2 only),",
               HIGHTRK.row
      LINE.41 = "COMPPCT,Completion percentage for the current action (JES2 only),",
               COMPPCT.row
      LINE.42 = "PHASE,Migration phase (JES2 only),",
               PHASE.row
      LINE.43 = "MIGSYS,Member performing the spool migration (JES2 only),",
               MIGSYS.row
      LINE.44 = "TARGET,Target volume for migration (JES2 only),",
               TARGET.row
      LINE.45 = "MIGVOL,Volume this extent is migrating to (JES2 only),",
               MIGVOL.row
      LINE.46 = "MIGDSN,Data set this extent is migrating to (JES2 only),",
               MIGDSN.row
    end

    /***************************/
    /* LINE PANEL (VTAM LINES) */
    /***************************/
    if panel = 'LINE' | panel = 'line' | ,
       panel = 'LINES' | panel = 'lines' then
    do
      LINE.0 = 64
      LINE.1 = "DEVNAME,Device name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Line status,",
               STATUS.row
      LINE.3 = "UNIT,Line address or type,",
               UNIT.row
      LINE.4 = "NNODE,Node that the line is connected to,",
               NNODE.row
      LINE.5 = "JNAME,Job name,",
               JNAME.row
      LINE.6 = "JOBID,JES job ID,",
               JOBID.row
      LINE.7 = "OWNERID,User ID of job owner,",
               OWNERID.row
      LINE.8 = "RECPRT,Number of lines processed,",
               RECPRT.row
      LINE.9 = "RECCNT,Number of lines in the job,",
               RECCNT.row
      LINE.10 = "TYPE,Type of line,",
               TYPE.row
      LINE.11 = "LINELIM,Selection line limit (JES2 only),",
               LINELIM.row
      LINE.12 = "PAGELIM,Selection page limit (JES2 only),",
               PAGELIM.row
      LINE.13 = "PRTWS,Line work selection criteria (JES2 only),",
               PRTWS.row
      LINE.14 = "SESSION,Session name (JES2 only),",
               SESSION.row
      LINE.15 = "TOTERRS,Error count (JES2 only),",
               TOTERRS.row
      LINE.16 = "AUTODISC,Line disconnect option,",
               AUTODISC.row
      LINE.17 = "CODE,BSC adaptor code,",
               CODE.row
      LINE.18 = "COMPRESS,BSC data compression option,",
               COMPRESS.row
      LINE.19 = "APPLID,Application name for NJE line (JES2 only),",
               APPLID.row
      LINE.20 = "DUPLEX,BSC line mode,",
               DUPLEX.row
      LINE.21 = "INTERFAC,BSC adapter interface,",
               INTERFAC.row
      LINE.22 = "LINECCHR,BSC line control characters (JES2 only),",
               LINECCHR.row
      LINE.23 = "LOG,Message logging option (JES2 only),",
               LOG.row
      LINE.24 = "REST,Resistance rating of line (JES2 only),",
               REST.row
      LINE.25 = "SPEED,Speed of the line,",
               SPEED.row
      LINE.26 = "PTRACE,Trace I/O option,",
               PTRACE.row
      LINE.27 = "TRANSPAR,BSC transparency feature,",
               TRANSPAR.row
      LINE.28 = "PSWD,Password,",
               PSWD.row
      LINE.29 = "DISC,Disconnect status (only for active lines),",
               DISC.row
      LINE.30 = "RMTSHR,Can the line be dedicated (JES2 only),",
               RMTSHR.row
      LINE.31 = "JRNUM,Job receivers for the line (JES2 only),",
               JRNUM.row
      LINE.32 = "JTNUM,Job transmitters for the line (JES2 only),",
               JTNUM.row
      LINE.33 = "SRNUM,Sysout receivers for the line (JES2 only),",
               SRNUM.row
      LINE.34 = "STNUM,Sysout transmitters for the line (JES2 only),",
               STNUM.row
      LINE.35 = "SYSNAME,System Name,",
               SYSNAME.row
      LINE.36 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.37 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.38 = "JESLEVEL,JES2 level,",
               JESLEVEL.row
      LINE.39 = "DEVSECLB,Security label of the device (JES2 only),",
               DEVSECLB.row
      LINE.40 = "SOCKETN,Socket name (JES2 only),",
               SOCKETN.row
      LINE.41 = "IPADDR,IP address (JES2 only),",
               IPADDR.row
      LINE.42 = "IPNAME,IP name (JES2 only),",
               IPNAME.row
      LINE.43 = "PORT,TCP/IP port number (JES2 only),",
               PORT.row
      LINE.44 = "PORTNAME,TCP/IP port name (JES2 only),",
               PORTNAME.row
      LINE.45 = "SECURE,Secure socket (JES2 only),",
               SECURE.row
      LINE.46 = "NSNAME,Network server name (JES2 only),",
               NSNAME.row
      LINE.47 = "JTYPE,Device or job type,",
               JTYPE.row
      LINE.48 = "ANODE,Adjacent node (JES2 only),",
               ANODE.row
      LINE.49 = "CTRACE,Common tracing (JES2 only),",
               CTRACE.row
      LINE.50 = "VTRACE,Verbose tracing (JES2 only),",
               VTRACE.row
      LINE.51 = "JTRACE,JES tracing (JES2 only),",
               JTRACE.row
      LINE.52 = "CONNECT,Connect line automatically (JES2 only),",
               CONNECT.row
      LINE.53 = "CTIME,Connection interval (JES2 only),",
               CTIME.row
      LINE.54 = "RESTART,Restart line automatically (JES2 only),",
               RESTART.row
      LINE.55 = "RTIME,Restart interval (minutes) (JES2 only),",
               RTIME.row
      LINE.56 = "LINELIML,Line limit (low) (JES2 only),",
               LINELIML.row
      LINE.57 = "LINELIMH,Line limit (high) (JES2 only),",
               LINELIMH.row
      LINE.58 = "PAGELIML,Page limit (low) (JES2 only),",
               PAGELIML.row
      LINE.59 = "PAGELIMH,Page limit (high) (JES2 only),",
               PAGELIMH.row
      LINE.60 = "SODISP,Selection output disposition 1 (JES2 only),",
               SODISP.row
      LINE.61 = "JNUM,JES2 job number,",
               JNUM.row
      LINE.62 = "SODISP2,Selection output disposition 2 (JES2 only),",
               SODISP2.row
      LINE.63 = "SODISP3,Selection output disposition 3 (JES2 only),",
               SODISP3.row
      LINE.64 = "SODISP4,Selection output disposition 4 (JES2 only),",
               SODISP4.row
    end

    /*****************************/
    /* NODE PANEL (SYSTEM NODES) */
    /*****************************/
    if panel = 'NODE' | panel = 'node' | ,
       panel = 'NODES' | panel = 'nodes' then
    do
      LINE.0 = 56
      LINE.1 = "NUMBER,Node number. fixed field (JES2 only),",
               NUMBER.row
      LINE.2 = "NODENAME,Node name. fixed field (JES3 only),",
               NODENAME.row
      LINE.3 = "STATUS,Node status,",
               STATUS.row
      LINE.4 = "PATH,Name of the adjacent node (JES3 only),",
               PATH.row
      LINE.5 = "PTYPE,Protocol type (JES3 only),",
               PTYPE.row
      LINE.6 = "AUTH,Authority of the node (JES2 only),",
               AUTH.row
      LINE.7 = "TRANS,What is transmitted to the specified node (JES2 only),",
               TRANS.row
      LINE.8 = "RECV,What is received from the specified node (JES2 only),",
               RECV.row
      LINE.9 = "HOLD,Job hold indicator for the local node,",
               HOLD.row
      LINE.10 = "PENCRYPT,Password encryption indicator (JES2 only),",
               PENCRYPT.row
      LINE.11 = "ENDNODE,Eligibility for store-and-forward operations (JES2 only),",
               ENDNODE.row
      LINE.12 = "RESIST,Resistance rating of the connection (JES2 only),",
               RESIST.row
      LINE.13 = "SENTREST,Include resistance sent to the node in the total (JES2 only),",
               SENTREST.row
      LINE.14 = "COMPACT,Compaction table number for outbound compaction (JES2 only),",
               COMPACT.row
      LINE.15 = "LINE,Line dedicated to the NJE session for this application (JES2 only),",
               LINE.row
      LINE.16 = "LNAME,Line dedicated to the NJE session for this node (JES3 only),",
               LNAME.row
      LINE.17 = "LOGMODE,Logon mode table entry for this application (JES2 only),",
               LOGMODE.row
      LINE.18 = "PATHMGR,Send NCC records to this node (JES2 only),",
               PATHMGR.row
      LINE.19 = "PRIVATE,Is the connection to an adjacent node private (JES2 only),",
               PRIVATE.row
      LINE.20 = "SUBNET,Subnet that should include this node (JES2 only),",
               SUBNET.row
      LINE.21 = "NTRACE,Trace option (JES2 only),",
               NTRACE.row
      LINE.22 = "VERIFYP,Password received from the node,",
               VERIFYP.row
      LINE.23 = "SENDP,Password sent to the node,",
               SENDP.row
      LINE.24 = "LOGON,Logon DCT for connections to the application (JES2 only),",
               LOGON.row
      LINE.25 = "SYSNAME,System Name,",
               SYSNAME.row
      LINE.26 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.27 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.28 = "JESLEVEL,JES version and release,",
               JESLEVEL.row
      LINE.29 = "NETSRV,Network server number (JES2 only),",
               NETSRV.row
      LINE.30 = "DEVSECLB,Security label of the device (JES2 only),",
               DEVSECLB.row
      LINE.31 = "DIRECT,Directly attached only,",
               DIRECT.row
      LINE.32 = "PARTNAM,Spool partition name (JES3 only),",
               PARTNAM.row
      LINE.33 = "SSIGNON,Use secure sign-on protocol,",
               SSIGNON.row
      LINE.34 = "JTNUM,Job transmitters for the node (JES3 only),",
               JTNUM.row
      LINE.35 = "JRNUM,Job receivers for the node (JES3 only),",
               JRNUM.row
      LINE.36 = "STNUM,SYSOUT transmitters for the node (JES3 only),",
               STNUM.row
      LINE.37 = "SRNUM,SYSOUT receivers for the node (JES3 only),",
               SRNUM.row
      LINE.38 = "SECURE,Use secure (TLS) socket (JES3 only),",
               SECURE.row
      LINE.39 = "PWCNTL,Password encryption control (JES3 only),",
               PWCNTL.row
      LINE.40 = "XNAMEREQ,Inbound SYSOUT can be held (JES3 only),",
               XNAMEREQ.row
      LINE.41 = "CONNECT,Automatically connect (JES2) or reconnect (JES3),",
               CONNECT.row
      LINE.42 = "CTIME,Connection interval (minutes),",
               CTIME.row
      LINE.43 = "MAXRETR,Maximum number of retries (JES3 only),",
               MAXRETR.row
      LINE.44 = "MAXLINES,Maximum number of lines (JES3 only),",
               MAXLINES.row
      LINE.45 = "BUFSIZE,Buffer size (JES3 only),",
               BUFSIZE.row
      LINE.46 = "STREAM,Number of concurrent streams (JES3 only),",
               STREAM.row
      LINE.47 = "BDTNAME,Bulk data transfer ID (JES3 only),",
               BDTNAME.row
      LINE.48 = "NETHOLD,Process inbound SYSOUT in NETDATA format (JES3 only),",
               NETHOLD.row
      LINE.49 = "PRTDEF,Print class default for networking output (JES3 only),",
               PRTDEF.row
      LINE.50 = "PRTTSO,Data set default class for networking output (JES3 only),",
               PRTTSO.row
      LINE.51 = "PRTXWTR,External writer default class for networking output (JES3 only),",
               PRTXWTR.row
      LINE.52 = "PUNDEF,Punch default class for networking output (JES3 only),",
               PUNDEF.row
      LINE.53 = "NETPR,Logical network printers on the home node (JES3 only),",
               NETPR.row
      LINE.54 = "NETPU,Logical network punches on the home node (JES3 only),",
               NETPU.row
      LINE.55 = "CTCNODE,Channel to channel node (JES3 only),",
               CTCNODE.row
      LINE.56 = "VFYPATH,Verify path option (JES2 only),",
               VFYPATH.row
    end

    /******************************/
    /* NS PANEL (NETWORK SERVERS) */
    /******************************/
    if panel = 'NS' | panel = 'ns' then
    do
      LINE.0 = 26
      LINE.1 = "DEVNAME,Name of the network server. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Device status,",
               STATUS.row
      LINE.3 = "DSPNAME,Dynamic support program name (JES3 only),",
               DSPNAME.row
      LINE.4 = "APPL,Application name (JES2 only),",
               APPL.row
      LINE.5 = "SOCKET,Socket name (JES2 only),",
               SOCKET.row
      LINE.6 = "STACK,Name of the TCP/IP stack,",
               STACK.row
      LINE.7 = "RESTART,Restart the device automatically (JES2 only),",
               RESTART.row
      LINE.8 = "RTIME,Restart interval (minutes) (JES2 only),",
               RTIME.row
      LINE.9 = "PTRACE,Tracing (JES2 only),",
               PTRACE.row
      LINE.10 = "CTRACE,Common tracing,",
               CTRACE.row
      LINE.11 = "VTRACE,Verbose tracing,",
               VTRACE.row
      LINE.12 = "JTRACE,JES tracing,",
               JTRACE.row
      LINE.13 = "LOG,Log activity (JES2 only),",
               LOG.row
      LINE.14 = "ASID,ASID of the network server,",
               ASID.row
      LINE.15 = "SRVJOBNM,Job name of the network server address space,",
               SRVJOBNM.row
      LINE.16 = "PASSWORD,Password (SET or NOTSET) (JES2 only),",
               PASSWORD.row
      LINE.17 = "IPNAME,Local TCP/IP host name,",
               IPNAME.row
      LINE.18 = "PORT,Local TCP/IP port number,",
               PORT.row
      LINE.19 = "PORTNAME,Local TCP/IP port name (JES2 only),",
               PORTNAME.row
      LINE.20 = "SECURE,Secure (TLS) socket,",
               SECURE.row
      LINE.21 = "SYSNAME,System Name,",
               SYSNAME.row
      LINE.22 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.23 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.24 = "JESLEVEL,z/OS JES version and release,",
               JESLEVEL.row
      LINE.25 = "DEVSECLB,Security label of the device (JES2 only),",
               DEVSECLB.row
      LINE.26 = "NSECURE,Netserv security option,",
               NSECURE.row
    end

    /**********************************/
    /* NC PANEL (NETWORK CONNECTIONS) */
    /**********************************/
    if panel = 'NC' | panel = 'nc' then
    do
      LINE.0 = 51
      LINE.1 = "DEVNAME,Connection name. fixed field,",
               DEVNAME.row
      LINE.2 = "STATUS,Device status,",
               STATUS.row
      LINE.3 = "TYPE,Connection type (SNA. BSC. TCP),",
               TYPE.row
      LINE.4 = "ANODE,Adjacent node,",
               ANODE.row
      LINE.5 = "JNAME,Job name,",
               JNAME.row
      LINE.6 = "JOBID,JES job ID,",
               JOBID.row
      LINE.7 = "JTYPE,Type of address space,",
               JTYPE.row
      LINE.8 = "OWNERID,User ID of job creator,",
               OWNERID.row
      LINE.9 = "RECPRT,Number of lines processed for the job,",
               RECPRT.row
      LINE.10 = "RECCNT,Number of lines in the job,",
               RECCNT.row
      LINE.11 = "LINE,Number of line to use (JES2 only),",
               LINE.row
      LINE.12 = "UNIT,Unit associated with line,",
               UNIT.row
      LINE.13 = "JRNUM,Job receiver count,",
               JRNUM.row
      LINE.14 = "JTNUM,Job transmitter count,",
               JTNUM.row
      LINE.15 = "SRNUM,SYSOUT receiver count,",
               SRNUM.row
      LINE.16 = "STNUM,SYSOUT transmitter count,",
               STNUM.row
      LINE.17 = "CONNECT,Connect automatically (JES2 only),",
               CONNECT.row
      LINE.18 = "CTIME,Connection interval (JES2 only),",
               CTIME.row
      LINE.19 = "PTRACE,Tracing (JES2 only),",
               PTRACE.row
      LINE.20 = "CTRACE,Common tracing,",
               CTRACE.row
      LINE.21 = "JTRACE,JES tracing,",
               JTRACE.row
      LINE.22 = "VTRACE,Verbose tracing,",
               VTRACE.row
      LINE.23 = "LOGMODE,Logon mode table entry (JES2 only),",
               LOGMODE.row
      LINE.24 = "REST,Resistance of the connection (JES2 only),",
               REST.row
      LINE.25 = "COMPACT,Compaction table name (JES2 only),",
               COMPACT.row
      LINE.26 = "IPADDR,IP address (JES2 only),",
               IPADDR.row
      LINE.27 = "IPNAME,IP host name,",
               IPNAME.row
      LINE.28 = "PORT,TCP/IP port number,",
               PORT.row
      LINE.29 = "PORTNAME,TCP/IP port name (JES2 only),",
               PORTNAME.row
      LINE.30 = "SECURE,Secure (TLS) connection,",
               SECURE.row
      LINE.31 = "LOGON,Associated LOGON device (JES2 only),",
               LOGON.row
      LINE.32 = "NETSRV,Associated network server (JES2 only),",
               NETSRV.row
      LINE.33 = "RELCONN,Related connection name,",
               RELCONN.row
      LINE.34 = "SRVNAME,Name of the associated server device,",
               SRVNAME.row
      LINE.35 = "DEVSECLB,Security label of the adjacent node (JES2 only),",
               DEVSECLB.row
      LINE.36 = "SYSNAME,System Name,",
               SYSNAME.row
      LINE.37 = "DSYSID,JES2 member name (JES2 only),",
               DSYSID.row
      LINE.38 = "JESNAME,JES subsystem name,",
               JESNAME.row
      LINE.39 = "JESLEVEL,z/OS JES version and release,",
               JESLEVEL.row
      LINE.40 = "PRTWS,Work selection criteria (JES2 transmitters and receivers),",
               PRTWS.row
      LINE.41 = "LINELIM,Line limit for selection (JES2 transmitters and receivers),",
               LINELIM.row
      LINE.42 = "PAGELIM,Page limit for selection (JES2 transmitters and receivers),",
               PAGELIM.row
      LINE.43 = "LINELIML,Line limit. minimum (JES2 only),",
               LINELIML.row
      LINE.44 = "LINELIMH,Line limit. maximum (JES2 only),",
               LINELIMH.row
      LINE.45 = "PAGELIML,Page limit. minimum (JES2 only),",
               PAGELIML.row
      LINE.46 = "PAGELIMH,Page limit. maximum (JES2 only),",
               PAGELIMH.row
      LINE.47 = "SODISP,Selection output disposition (JES2 only),",
               SODISP.row
      LINE.48 = "JNUM,Job number,",
               JNUM.row
      LINE.49 = "SODISP2,Selection output disposition 2,",
               SODISP2.row
      LINE.50 = "SODISP3,Selection output disposition 3,",
               SODISP3.row
      LINE.51 = "SODISP4,Selection output disposition 4,",
               SODISP4.row
    end

    /*******************************/
    /* RM PANEL (RESOURCE MONITOR) */
    /*******************************/
    if panel = 'RM' | panel = 'rm' then
    do
      LINE.0 = 21
      LINE.1 = "RESNAME,Resource name. fixed field,",
               RESNAME.row
      LINE.2 = "DSYSID,JES2 member name,",
               DSYSID.row
      LINE.3 = "STATUS,Resource status,",
               STATUS.row
      LINE.4 = "LIMIT,Limit for the resource,",
               LIMIT.row
      LINE.5 = "USENUM,Number in use,",
               USENUM.row
      LINE.6 = "USEPCT,Percentage in use,",
               USEPCT.row
      LINE.7 = "WARNPCT,Warning threshold (percentage),",
               WARNPCT.row
      LINE.8 = "INTAVG,Average amount in use for the interval,",
               INTAVG.row
      LINE.9 = "INTHIGH,Highest amount in use for the interval,",
               INTHIGH.row
      LINE.10 = "INTLOW,Lowest amount in use for the interval,",
               INTLOW.row
      LINE.11 = "OVERWARN,Amount in use above the warning threshold,",
               OVERWARN.row
      LINE.12 = "TIMEE,Time that the interval began,",
               TIMEE.row
      LINE.13 = "DATEE,Date that the interval began,",
               DATEE.row
      LINE.14 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.15 = "JESNAME,JES2 subsystem name,",
               JESNAME.row
      LINE.16 = "JESLEVEL,JES2 level,",
               JESLEVEL.row
      LINE.17 = "DATETIMEE,Date Time that the interval began,",
               DATETIMEE.row
      LINE.18 = "DESCRIPT,Descriptive resource name,",
               DESCRIPT.row
      LINE.19 = "STMT,Resource limit statement,",
               STMT.row
      LINE.20 = "KEYWORD,Resource limit keyword,",
               KEYWORD.row
      LINE.21 = "SCOPE,Resource scope (local or JESPLEX),",
               SCOPE.row
    end

    /******************************/
    /* RACP PANEL (RACF PROFILES) */
    /* RACU PANEL (RACF USERS)    */
    /* RACG PANEL (RACF GROUPS)   */
    /******************************/
    if panel = 'RACP' | panel = 'racp' | ,
       panel = 'RACU' | panel = 'racu' | ,
       panel = 'RACG' | panel = 'racg' then
    do
      LINE.0 = 1
      LINE.1 = "PROFILE,Profile name. fixed field,",
               PROFILE.row
    end

    /**************************************/
    /* CFSA PANEL (CF STRUCTURE ACTIVITY) */
    /**************************************/
    if panel = 'CFSA' | panel = 'cfsa' then
    do
      LINE.0 = 13
      LINE.1 = "STRNAME,Structure name. fixed field,",
               STRNAME.row
      LINE.2 = "STRTYPE,Structure type,",
               STRTYPE.row
      LINE.3 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.4 = "SYNCRATE,Number of hardware operations per second. started and completed synchronously to coupling facility,",
               SYNCRATE.row
      LINE.5 = "SYNCAVG,Average time in microseconds required to satisfy a synchronous coupling facility request,",
               SYNCAVG.row
      LINE.6 = "ASYNCRATE,Number of hardware operations per second. started and completed asynchronously to coupling facility,",
               ASYNCRATE.row
      LINE.7 = "ASYNCAVG,Average time in microseconds required to satisfy asynchronous coupling facility request,",
               ASYNCAVG.row
      LINE.8 = "CHANGEPCT,Percentage of asynchronous requests changed from synchronous to asynchronous,",
               CHANGEPCT.row
      LINE.9 = "DELAYPCT,Percentage of asynchronous hardware operations being delayed for this structure,",
               DELAYPCT.row
      LINE.10 = "SYNCCOUNT,Count of number of times for synchronous requests executed by CF,",
               SYNCCOUNT.row
      LINE.11 = "ASYNCCOUNT,Count of number of times for asynchronous requests executed by CF,",
               ASYNCCOUNT.row
      LINE.12 = "SYNCTOASYNC,Number of requests changed from synchronous to asynchronous,",
               SYNCTOASYNC.row
      LINE.13 = "DUMPDELAY,Number of times a request was delayed due to dump serialization,",
               DUMPDELAY.row
    end

    /****************************************/
    /* XCFA PANEL (XCF APPLICATION SERVERS) */
    /****************************************/
    if panel = 'XCFA' | panel = 'xcfa' then
    do
      LINE.0 = 32
      LINE.1 = "SERVER,Server name. fixed field,",
               SERVER.row
      LINE.2 = "INSTANCE,Server instance number,",
               INSTANCE.row
      LINE.3 = "SYSTEM,System name where instance defined,",
               SYSTEM.row
      LINE.4 = "STATUS,Server instance status,",
               STATUS.row
      LINE.5 = "REQNUM,Number of requests presented to this server instance,",
               REQNUM.row
      LINE.6 = "DESCRIPT,Server instance description,",
               DESCRIPT.row
      LINE.7 = "FDI,Failure detection interval in seconds,",
               FDI.row
      LINE.8 = "JNAME,Job name,",
               JNAME.row
      LINE.9 = "ASID,ASID of job,",
               ASID.row
      LINE.10 = "ASIDX,ASID of job in hexadecimal,",
               ASIDX.row
      LINE.11 = "STOKEN,Address space token,",
               STOKEN.row
      LINE.12 = "TCB,Task control block address,",
               TCB.row
      LINE.13 = "TTOKEN,Task token,",
               TTOKEN.row
      LINE.14 = "EXITADDR,Exit address,",
               EXITADDR.row
      LINE.15 = "RESPBIND,Type of response recovery bind in effect,",
               RESPBIND.row
      LINE.16 = "MINSERVERLEV,Server minimum level,",
               MINSERVERLEV.row
      LINE.17 = "MAXSERVERLEV,Server maximum level,",
               MAXSERVERLEV.row
      LINE.18 = "MINCLIENTLEV,Client minimum level,",
               MINCLIENTLEV.row
      LINE.19 = "MAXCLIENTLEV,Client maximum level,",
               MAXCLIENTLEV.row
      LINE.20 = "COLLECTTIME,Time when data was collected on target system,",
               COLLECTTIME.row
      LINE.21 = "STARTTIME,Time when this server was instantiated,",
               STARTTIME.row
      LINE.22 = "IDLETIME,Time when this server entered an idle state waiting for more work,",
               IDLETIME.row
      LINE.23 = "NOTIFYTIME,Time when this server instance was last notified that work items were available,",
               NOTIFYTIME.row
      LINE.24 = "WORKTIME,Time when this server instance last began searching for new work to process,",
               WORKTIME.row
      LINE.25 = "LASTREQTIME,Time when a request was last bound to this server instance for processing,",
               LASTREQTIME.row
      LINE.26 = "STOPTIME,Time when a stop request was first accepted for this server,",
               STOPTIME.row
      LINE.27 = "SERVERID,Server ID,",
               SERVERID.row
      LINE.28 = "FEATURES,Server features,",
               FEATURES.row
      LINE.29 = "SYSID,XCF System ID of system on which sender resides,",
               SYSID.row
      LINE.30 = "WORKDESC,Description provided by the sender when IXCSEND was invoked to send the request,",
               WORKDESC.row
      LINE.31 = "CLIENTLEV,Level of the client that sent the request as specified on the IXCSEND request,",
               CLIENTLEV.row
      LINE.32 = "WORKTYPE,Type of work item being processed,",
               WORKTYPE.row
    end

    /************************************/
    /* XCFP PANEL (XCF SIGNALING PATHS) */
    /************************************/
    if panel = 'XCFP' | panel = 'xcfp' then
    do
      LINE.0 = 23
      LINE.1 = "STRNAME,Path name. fixed field,",
               STRNAME.row
      LINE.2 = "REMOTESYS,Remote system name,",
               REMOTESYS.row
      LINE.3 = "STATUS,Path status,",
               STATUS.row
      LINE.4 = "TYPE,Input or output path,",
               TYPE.row
      LINE.5 = "SIGNALCOUNT,For outbound (inbound) path. total number of signals sent (received) over path,",
               SIGNALCOUNT.row
      LINE.6 = "UNUSED,Number of lists that remain available for use (either as PATHIN or PATHOUT),",
               UNUSED.row
      LINE.7 = "REFUSECOUNT,For inbound path. refused count of new message buffer requests due to maximum message,",
               REFUSECOUNT.row
      LINE.8 = "RETRYLIMIT,Path retry limit,",
               RETRYLIMIT.row
      LINE.9 = "RETRYCOUNT,Retry count,",
               RETRYCOUNT.row
      LINE.10 = "RESTARTCOUNT,Cumulative number of restarts,",
               RESTARTCOUNT.row
      LINE.11 = "MAXMSGLIMIT,Path maximum message limit,",
               MAXMSGLIMIT.row
      LINE.12 = "TRANSPORTCLASS,Transport class name,",
               TRANSPORTCLASS.row
      LINE.13 = "TRANSPORTMECH,Type of hardware being used as transport mechanism for signaling path,",
               TRANSPORTMECH.row
      LINE.14 = "XFERPENDING,For outbound path. current number of signals pending transfer on path,",
               XFERPENDING.row
      LINE.15 = "NONBUSYREQ,For outbound path. total number of signal requests satisfied by this path while not busy,",
               NONBUSYREQ.row
      LINE.16 = "BUSYREQ,For outbound path. total number of signal requests satisfied by this path while busy,",
               BUSYREQ.row
      LINE.17 = "AVGIOXFERTIME,For inbound path. average I/O transfer time (microseconds) for most recently received,",
               AVGIOXFERTIME.row
      LINE.18 = "INUSEBLOCK,Count of current number of 1K byte blocks of message buffer space in use by this signaling path in signal buffers currently used by signaling path,",
               INUSEBLOCK.row
      LINE.19 = "BUFFERLEN,Maximum bytes of message data that fits,",
               BUFFERLEN.row
      LINE.20 = "XFERRATE,For outbound path. transfer rate (microseconds) last reported by the inbound side of path,",
               XFERRATE.row
      LINE.21 = "BUFFERINUSE,For inbound path. number of signal buffers currently in use,",
               BUFFERINUSE.row
      LINE.22 = "SIGNALNUM,Signal number assigned to most recent signal queued for transfer over path,",
               SIGNALNUM.row
      LINE.23 = "DEVNUM,Device number,",
               DEVNUM.row
    end

    /***********************************/
    /* UCB PANEL (UNIT CONTROL BLOCKS) */
    /***********************************/
    if panel = 'UCB' | panel = 'ucb' then
    do
      LINE.0 = 29
      LINE.1 = "UNIT,Hexadecimal unit address. fixed field,",
               UNIT.row
      LINE.2 = "DEVTYPE,Device type of the UCB,",
               DEVTYPE.row
      LINE.3 = "VOLSER,Volume serial for the UCB,",
               VOLSER.row
      LINE.4 = "DEVCLASS,Device class of the UCB,",
               DEVCLASS.row
      LINE.5 = "STATUS,UCB status,",
               STATUS.row
      LINE.6 = "SMS,SMS indicator (YES or NO),",
               SMS.row
      LINE.7 = "EAV,Extended address volume (YES or NO),",
               EAV.row
      LINE.8 = "LOCATION,Location of UCB,",
               LOCATION.row
      LINE.9 = "UCBADDR,UCB address,",
               UCBADDR.row
      LINE.10 = "COMMONADDR,UCB common extension address,",
               COMMONADDR.row
      LINE.11 = "PREFIXADDR,UCB prefix address,",
               PREFIXADDR.row
      LINE.12 = "UCBTYPE,Value in UCBTYP field of UCB,",
               UCBTYPE.row
      LINE.13 = "PATHS,Paths for UCB,",
               PATHS.row
      LINE.14 = "OFFLINEPATHS,Offline or pending paths for UCB,",
               OFFLINEPATHS.row
      LINE.15 = "SHARE,UCB device is shared (YES or NO),",
               SHARE.row
      LINE.16 = "ALLOCATE,UCB device is allocated (YES or NO),",
               ALLOCATE.row
      LINE.17 = "UNLOADPND,Unload operator command has been addressed to this device. The device is not yet unloaded,",
               UNLOADPND.row
      LINE.18 = "PERMRES,The mount status of the volume on this device is permanently resident,",
               PERMRES.row
      LINE.19 = "READY,Device ready,",
               READY.row
      LINE.20 = "BOXED,This device has been forced offline due to an error,",
               BOXED.row
      LINE.21 = "USAGE,Volume status,",
               USAGE.row
      LINE.22 = "PAGE,UCB is open and is being used as a page file,",
               PAGE.row
      LINE.23 = "CATALOG,Control volume - A catalog data set is on this volume (direct access),",
               CATALOG.row
      LINE.24 = "USECOUNT,Number of users of device,",
               USECOUNT.row
      LINE.25 = "ALLOCSYS,In use by system (YES or NO),",
               ALLOCSYS.row
      LINE.26 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.27 = "SYSLEVEL,System level,",
               SYSLEVEL.row
      LINE.28 = "SS,Subchannel set number,",
               SS.row
      LINE.29 = "SSUNIT,Hexadecimal unit address including subchannel set number,",
               SSUNIT.row
    end

    /*************************************/
    /* EDT PANEL (ELIGIBLE DEVICE TABLE) */
    /*************************************/
    if panel = 'EDT' | panel = 'edt' then
    do
      LINE.0 = 8
      LINE.1 = "UNITNAME,Unit name for the device. fixed field,",
               UNITNAME.row
      LINE.2 = "TYPE,Device type,",
               TYPE.row
      LINE.3 = "DEVCLASS,Device class,",
               DEVCLASS.row
      LINE.4 = "DEVCOUNT,Number of devices,",
               DEVCOUNT.row
      LINE.5 = "VIO,Unit name eligible for VIO (YES or NO),",
               VIO.row
      LINE.6 = "TOKEN,Unit name look-up value,",
               TOKEN.row
      LINE.7 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.8 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /**********************************/
    /* PPT PANEL (PROGRAM PROPERTIES) */
    /**********************************/
    if panel = 'PPT' | panel = 'ppt' then
    do
      LINE.0 = 18
      LINE.1 = "MODULE,Name of the program. fixed field,",
               MODULE.row
      LINE.2 = "NOCANCEL,Program cannot be canceled (YES or NO),",
               NOCANCEL.row
      LINE.3 = "NONSWAP,Program is non-swappable (YES or NO),",
               NONSWAP.row
      LINE.4 = "PRIVILEGED,Program is privileged (YES or NO),",
               PRIVILEGED.row
      LINE.5 = "SYSTASK,Program is a system task and is not timed (YES or NO),",
               SYSTASK.row
      LINE.6 = "NODSI,Program does not require data set integrity (YES or NO),",
               NODSI.row
      LINE.7 = "NOPASS,Program can bypass security protection (YES or NO),",
               NOPASS.row
      LINE.8 = "KEY,Storage protection key assigned to the program,",
               KEY.row
      LINE.9 = "SPREF,Short-term fixed pages must be in preferred storage (YES or NO),",
               SPREF.row
      LINE.10 = "LPREF,Long-term fixed pages must be in preferred storage (YES or NO),",
               LPREF.row
      LINE.11 = "NOPREF,The module uses non-preferred storage (YES or NO),",
               NOPREF.row
      LINE.12 = "NOIEFUSI,Do not honor IEFUSI region (YES or NO),",
               NOIEFUSI.row
      LINE.13 = "CRITPAGING,Critical paging is in effect (YES or NO),",
               CRITPAGING.row
      LINE.14 = "NODSIBATCH,Program does not require data set integrity when running as a batch job step (YES or NO),",
               NODSIBATCH.row
      LINE.15 = "NOPASSBATCH,Program can bypass security protection when running as a batch job step (YES or NO),",
               NOPASSBATCH.row
      LINE.16 = "ORIGIN,Definition origin of the PPT module,",
               ORIGIN.row
      LINE.17 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.18 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /***********************************/
    /* JRG PANEL (JES RESOURCE GROUPS) */
    /***********************************/
    if panel = 'JRG' | panel = 'jrg' then
    do
      LINE.0 = 8
      LINE.1 = "GROUP,Resource group name. fixed field,",
               GROUP.row
      LINE.2 = "TYPE,Resource type,",
               TYPE.row
      LINE.3 = "STATUS,Resource status,",
               STATUS.row
      LINE.4 = "ACTION,Resource action,",
               ACTION.row
      LINE.5 = "USEPCT,Use percentage,",
               USEPCT.row
      LINE.6 = "USAGE,Current usage of the resource,",
               USAGE.row
      LINE.7 = "LIMIT,Maximum usage of the resource,",
               LIMIT.row
      LINE.8 = "DESCRIPT,Resource description,",
               DESCRIPT.row
    end

    /*****************************************/
    /* JRJC PANEL (JES CLASS RESOURCE LIMIT) */
    /*****************************************/
    if panel = 'JRJC' | panel = 'jrjc' then
    do
      LINE.0 = 7
      LINE.1 = "TYPE,Resource type. fixed field,",
               TYPE.row
      LINE.2 = "JOBCL,Job class,",
               JOBCL.row
      LINE.3 = "ACTION,Action taken when limit occurs,",
               ACTION.row
      LINE.4 = "LIMITPCT,Percent of total resource pool that can be used by jobs in this class,",
               LIMITPCT.row
      LINE.5 = "DESCRIPT,Resource description,",
               DESCRIPT.row
      LINE.6 = "ACTIONVAL,Show action value,",
               ACTIONVAL.row
      LINE.7 = "LIMITPCTVAL,Show limit percent value,",
               LIMITPCTVAL.row
    end

    /****************************/
    /* SMFO PANEL (SMF OPTIONS) */
    /****************************/
    if panel = 'SMFO' | panel = 'smfo' then
    do
      LINE.0 = 13
      LINE.1 = "ID,SMF system identifier. fixed field,",
               ID.row
      LINE.2 = "OPTION,SMF recording option,",
               OPTION.row
      LINE.3 = "MEMBER,SMFPRMxx currently used,",
               MEMBER.row
      LINE.4 = "INTVAL,The default SMF recording interval in minutes,",
               INTVAL.row
      LINE.5 = "SYNCVAL,The default sync value,",
               SYNCVAL.row
      LINE.6 = "FLOODSUPPORT,SMF record flood support is active (YES/NO),",
               FLOODSUPPORT.row
      LINE.7 = "NOBUFFS,NOBUFFS settings,",
               NOBUFFS.row
      LINE.8 = "BUFUSEWARN,Global buffer use warning,",
               BUFUSEWARN.row
      LINE.9 = "SMCA,SMCA address,",
               SMCA.row
      LINE.10 = "SMCX,SMCX address,",
               SMCX.row
      LINE.11 = "LOGSTREAM,The name of the default logstream used by SMF when the LOGSTREAM recording option is enabled,",
               LOGSTREAM.row
      LINE.12 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.13 = "SYSLEVEL,Level of the operating system,",
               SYSLEVEL.row
    end

    /******************************/
    /* SMFD PANEL (SMF DATA SETS) */
    /******************************/
    if panel = 'SMFD' | panel = 'smfd' then
    do
      LINE.0 = 10
      LINE.1 = "DSNAME,Data set name of the SMF data set. fixed field,",
               DSNAME.row
      LINE.2 = "STATUS,Status of the SMF data set,",
               STATUS.row
      LINE.3 = "BLOCKS,Number of blocks allocated for the SMF data set,",
               BLOCKS.row
      LINE.4 = "USED,Number of blocks used by the SMF data set,",
               USED.row
      LINE.5 = "USEPCT,Percentage of usage of the SMF data set,",
               USEPCT.row
      LINE.6 = "VOLSER,DASD volume that the SMF data set resides on,",
               VOLSER.row
      LINE.7 = "CRDATE,Date the data set was created,",
               CRDATE.row
      LINE.8 = "CISIZE,Control interval size of data set,",
               CISIZE.row
      LINE.9 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.10 = "SYSLEVEL,Level of operating system,",
               SYSLEVEL.row
    end

    /*******************************/
    /* SMFS PANEL (SMF SUBSYSTEMS) */
    /*******************************/
    if panel = 'SMFS' | panel = 'smfs' then
    do
      LINE.0 = 21
      LINE.1 = "SUBSYS,SMF subsystem name. fixed field,",
               SUBSYS.row
      LINE.2 = "DETAIL,Indicates whether or not detailed data collection is set for the SMF subsystem,",
               DETAIL.row
      LINE.3 = "INTVAL,Recording interval value for the SMF subsystem,",
               INTVAL.row
      LINE.4 = "IEFACTRT,IEFACTRT exit is active (Yes/No),",
               IEFACTRT.row
      LINE.5 = "IEFU29,IEFU29 exit is active (Yes/No),",
               IEFU29.row
      LINE.6 = "IEFU29L,IEFU29L exit is active (Yes/No),",
               IEFU29L.row
      LINE.7 = "IEFU83,IEFU83 exit is active (Yes/No),",
               IEFU83.row
      LINE.8 = "IEFU84,IEFU84 exit is active (Yes/No),",
               IEFU84.row
      LINE.9 = "IEFU85,IEFU85 exit is active (Yes/No),",
               IEFU85.row
      LINE.10 = "IEFU86,IEFU85 exit is active (Yes/No),",
               IEFU86.row
      LINE.11 = "IEFUAV,IEFUAV exit is active (Yes/No),",
               IEFUAV.row
      LINE.12 = "IEFUJI,IEFUJI exit is active (Yes/No),",
               IEFUJI.row
      LINE.13 = "IEFUJP,IEFUJP exit is active (Yes/No),",
               IEFUJP.row
      LINE.14 = "IEFUJV,IEFUJV exit is active (Yes/No),",
               IEFUJV.row
      LINE.15 = "IEFUSI,IEFUSI exit is active (Yes/No),",
               IEFUSI.row
      LINE.16 = "IEFUSO,IEFUSO exit is active (Yes/No),",
               IEFUSO.row
      LINE.17 = "IEFUTL,IEFUTL exit is active (Yes/No),",
               IEFUTL.row
      LINE.18 = "TYPE,Record types being recorded for the SMF subsystem,",
               TYPE.row
      LINE.19 = "SYSNAME,System name,",
               SYSNAME.row
      LINE.20 = "SYSLEVEL,Level of opersting system,",
               SYSLEVEL.row
      LINE.21 = "NOTYPE,Record types not being recorded for the SMF subsystem,",
               NOTYPE.row
    end
    /* ---- END PANEL DATA CONSTRUCTION ---- */

    if LINE.0 <= 0 | ,
       LINE.0 = '' | ,
       LINE.0 = ' ' | ,
       LINE.0 = 'LINE.0' then
    do
      call log_error '(SDSF) Panel lines undefined'
      return GLOBAL.RC_ERROR
    end

    call log_debug 'Header constructor:' construct_headers, use_debug
    drop construct_headers
    construct_headers = ''

    call log_debug 'Row constructor:' construct_row, use_debug
    drop construct_row
    construct_row = ''

    drop i
    do i = 1 to LINE.0
      call log_debug 'Line (unclean):' LINE.i, use_debug

      if LINE.i = '' | ,
         LINE.i = ' ' | ,
         LINE.i = "LINE." | ,
         pos("LINE.", LINE.I) > 0 then
      do
        call log_debug 'Replacing invalid line to "NULL":' LINE.i, use_debug
        LINE.i = "NULL,NULL,"
      end

      LINE.i = strip(LINE.i)
      parse var LINE.i field ',' desc ',' val

      field = strip(field)
      desc = strip(desc)
      val = strip(val)

      /* When the value itself contains commas, replace them with X */
      if pos(',', val) > 0 then val = translate(val, ' ', ',')

      if output_csv = 1 then
      do
        if i = LINE.0 then
        do
          /* Do not add comma to the end of the line for last item */
          call log_debug 'LAST CSV ITEM: skipping comma...', use_debug
          construct_headers = construct_headers || field
        end
        else
        do
          construct_headers = construct_headers || field || ','
        end
      end
      else
      do
        /* Plaintext output (verbose and non-verbose are identical now that
           there is no alias to show alongside the field name) */
        construct_headers = construct_headers || field':' || ' '
      end

      /* Display unknown fields as '?' */
      if val = '' | ,
         val = ' ' | ,
         val = '?' | ,
         val = 'val' | ,
         val = field'.'i | ,
         val = field'.'row | ,
         pos('.'row, val) > 0 | ,
         pos('.'i, val) > 0 then
         /* pos(field, val) > 0 | , */
      do
        call log_debug 'NOTICE: Invalid value located/matched:' val, use_debug

        if use_verbose = 1 | output_csv = 1 | mode = 'help' then val = '?'
        else iterate /* For regular or brief printing, skip missing data */
      end
      else
    do
        call log_debug 'Return value is valid:' val, use_debug
      end

      /* Mimic the 'COLSHELP' command */
      if mode = 'help' then
      do
        say left(field, 18) desc
        iterate
      end

      /* Display data in specified viewing mode */
      if view = 'wide' | view = 'WIDE' then
      do
        /* When no keyword selector parameter is specified, display all */
        if keyword = 'NULL' then
        do
          if use_verbose = 1 then
          do
            if csv_flag = 1 then
            do
              if i = LINE.0 then construct_row = construct_row || val
              else construct_row = construct_row || val || ','
            end
            else
            do
              construct_row = construct_row || val || ' '
            end
          end
          else
          do
            if csv_flag = 1 then
            do
              if i = LINE.0 then construct_row = construct_row || val
              else construct_row = construct_row || val || ','
            end
            else
            do
              construct_row = construct_row || val || ' '
            end
          end
        end
        else do /* Using a keyword selector (as a filter) */
          /* Prefer to search actual fields and values first */
          if pos(keyword, field) > 0 | pos(keyword, val) > 0 then
          do
            /* pos(field, keyword) > 0 | pos(val, keyword) > 0 then do */
            if use_verbose = 1 then
            do
              if csv_flag = 1 then
              do
                if i = LINE.0 then construct_row = construct_row || val
                else construct_row = construct_row || val || ','
              end
              else
              do
                construct_row = construct_row || val || ' '
              end
            end
            else
          do
              if csv_flag = 1 then
              do
                if i = LINE.0 then construct_row = construct_row || val
                else construct_row = construct_row || val || ','
              end
              else
              do
                construct_row = construct_row || val || ' '
              end
            end

            /* iterate */
          end

          /* When keyword is not found in field or value, search description */
          if pos(keyword, desc) > 0 | pos(desc, keyword) > 0 then
          do
            if use_verbose = 1 then
            do
              if csv_flag = 1 then
              do
                if i = LINE.0 then construct_row = construct_row || val
                else construct_row = construct_row || val || ','
              end
              else
              do
                construct_row = construct_row || val || ' '
              end
            end
            else
          do
              if csv_flag = 1 then
              do
                if i = LINE.0 then construct_row = construct_row || val
                else construct_row = construct_row || val || ','
              end
              else
              do
                construct_row = construct_row || val || ' '
              end
            end

            /* iterate */
          end
          else
        do
            call log_debug 'Keyword/pattern NOT FOUND:' keyword, use_debug
            iterate
          end
        end
      end
      else /* View is 'long' (tall) for clear information separation */
      do
        /* Here, output is simply printed and loop restarts (no queuing) */
        /* When no keyword selector parameter is specified, display all */
        if keyword = 'NULL' then
        do
          if csv_flag = 1 then say field','val
          else say left(field':', 18) val
        end
        else do /* Using a keyword selector (as a filter) */
          /* Prefer to search actual fields and values first */
          if pos(keyword, field) > 0 | pos(keyword, val) > 0 then
          do
            /* pos(field, keyword) > 0 | pos(val, keyword) > 0 then do */
            if csv_flag = 1 then say field','val
            else say left(field':', 18) val

            iterate
          end

          /* When keyword is not found in field or value, search description */
          if pos(keyword, desc) > 0 | pos(desc, keyword) > 0 then
          do
            if use_verbose = 1 then
            do
              if csv_flag = 1 then say field','desc','val
              else say left(desc' ('field'):', 28) val
            end
            else do /* Display normal data, optionally represented as CSV */
              if csv_flag = 1 then say desc','val
              else say desc':' val
            end

            iterate
          end
          else
        do
            call log_debug 'Keyword/pattern NOT FOUND:' keyword, use_debug
            iterate
          end
        end
      end
    end /* Stop lines parsing for SDSF row X (go on to next SDSF row) */

    if keyword = 'NULL' & view \= 'wide' then say ''

    /* Build a queue of lines/rows for the 'wide' view mode, mirroring SDSF */
    if view = 'wide' & ,
       construct_row \= '' & ,
       construct_row \= 'construct_row' then
    do
      queue construct_row
    end
  end /* Go back up to start parsing next entire row */

  /* For 'wide' view mode, display all the queued data out */
  if view = 'wide' then
  do
    /* Do not print header fields for simple keyword searches */
    if keyword = 'NULL' then say construct_headers

    drop j
    do j = 1 to queued()
      pull rebuilt_row

      /* if use_verbose = 1 then say rebuilt_row */
      if use_verbose = 1 then say rebuilt_row
      else say rebuilt_row
    end
  end

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/

/*___________________________________________________________________________*/
/*                                                                           */
/* @Class: JOB MANAGEMENT                                                    */
/*___________________________________________________________________________*/

/*---------------------------------------------------------------------------*/
/* Function: SDSF_readjob                                                    */
/* Purpose: Read the JES job output log from a JES dataset via SDSF.         */
/*                                                                           */
/* Required Arguments: uid - filter jobs by user id, passed to SDSF          */
/* Optional Arguments: output - print job log output to dataset name         */
/*                     keyword - filter data using keyword                   */
/*                     verbose_flag - Print verbose output                   */
/*                     debug_flag - Print debug information to output stream */
/*                                                                           */
/* Return: standard exit code                                                */
/* Example: call SDSF_readjob 'full', userid(), 'NULL', 0, 1, 0              */
/*---------------------------------------------------------------------------*/
SDSF_readjob:
  parse arg uid, keyword, output, verbose_flag, debug_flag

  use_verbose = validate_flag(verbose_flag)
  if use_verbose = -1 then
  do
    use_verbose = 1
    call log_error 'verbose flag: mode enabled as the result of an error'
  end

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'debug flag: mode enabled as the result of an error'
  end

  /* Whether to print the job log output to a dataset, */
  /* the dataset validation is performed in main */
  /* 'NULL' should be used to specifically bypass parameter */
  if output = '' | ,
     output = ' ' | ,
     output = 'null' | ,
     output = 'NULL' | ,
     output = 'OUTPUT' | ,
     output = 'OUTPUT' then
  do
    output = 'NULL'
  end
  else
do
    /* Dataset name should already have quotes (normalized) in main */
    output = strip(output)
  end

  call log_debug 'Output dataset' output, use_debug

  /* Keyword here is supplied in the form of a job name or ID */
  /* 'NULL' should be used to specifically bypass parameter */
  if keyword = '' | ,
     keyword = ' ' | ,
     keyword = 'null' | ,
     keyword = 'NULL' | ,
     keyword = 'keyword' | ,
     keyword = 'KEYWORD' | ,
     length(keyword) > 12 then
  do
    call log_error 'Keyword is invalid or was not provided (REQUIRED)'
    say 'Please provide a job name or job ID to read output of.'
    return GLOBAL.RC_INVALIDINPUT
  end
  else
do
    call log_debug 'Job name filter (keyword):' keyword, use_debug
  end

  if uid = '' | ,
     uid = ' ' | ,
     uid = 'uid' | ,
     uid = 'NULL' then
  do
    uid = userid()
  end
  else
do
    if length(uid) > 8 | verify(uid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
    do
      call log_error 'Invalid user ID:' uid
      return GLOBAL.RC_ERROR
    end
  end

  call log_debug 'User ID:' uid, use_debug
  call log_debug 'Initializing SDSF column selector variables', use_debug

  ISFOWNER = uid
  ISFPREFIX = "*"
  ISFCOLS = "JNAME JOBID OWNERID JPRIO",
            "QUEUE JCLASS POS SYSAFF",
            "ACTSYS STATUS PRTDEST SECLABEL",
            "TGNUM TGPCT ORIGNODE EXECNODE",
            "DEVID OFFDEVS RETCODE SRVCLS",
            "WLMPOS SCHENV DELAY SSMODE",
            "SPIN PHASENAME PHASE JTYPE",
            "DELAYRSN JOBCORR ASID ASIDX",
            "SYSNAME JOBGROUP JOBGRPID JOBSET",
            "JGSTATUS FLUSHACT HOLDUNTIL STARTBY",
            "WITH BEFOREJOB BEFOREJID AFTERJOB",
            "AFTERJID SCHDELAY NETONHOLD NETCNHOLD",
            "NETNORM NETABNORM NETNRCMP NETABCMP",
            "NETOPHOLD BERTNUM JOENUM JOEBERTNUM",
            "DUBIOUS JOBCRDATE RESGROUP MAXCC",
            "JESCANCEL ACCTN NOTIFY ISYSID",
            "TIMER DATER ESYSID TIMEE",
            "DATEE TIMEN DATEN ICARDS",
            "MCLASS TSREC SUBGROUP SUBUSER",
            "DATETIMER DATETIMEE DATETIMEN EMAIL",
            "JNUM  DEST NODE JOBACCT1",
            "JOBACCT2 JOBACCT3 JOBACCT4 JOBACCT5",
            "GRPNUM"

  RC = ISFCALLS("ON")
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  address SDSF "ISFEXEC ST"
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  if ISFROWS <= 0 then
  do
    call log_error '(SDSF) No data returned from interface (panel)'
    return GLOBAL.RC_ERROR
  end

  call log_debug '(SDSF) ISFEXEC RC='RC, use_debug
  call log_debug '(SDSF) rows:' ISFROWS, use_debug
  call log_debug '(SDSF) columns:' ISFCOLS, use_debug

  /* Search SDSF row data to find the target JES job */
  do row = 1 to ISFROWS
    if JNAME.row = 'JNAME.row' | JOBID.row = 'JOBID.row' then
    do
      call log_debug '(SKIPPING RECORD): Invalid variable detected:',
                     'JNAME. | JOBID.', use_debug
      iterate
    end

    /* Depending on provided keyword, match keyword to jobid or jobname */
    if pos(keyword, JNAME.row) > 0 | pos(keyword, JOBID.row) > 0 then
    do
      /* pos(JNAME.row, keyword) > 0 | pos(JOBID.row, keyword) > 0 then do */
      call log_verbose 'Reading job log entry:',
                       left(JNAME.row, 12) JOBID.0 OWNERID.row, ,
                       use_verbose

      address SDSF "ISFACT ST TOKEN('"TOKEN.row"') PARM(NP SA)"
      if RC \= 0 then
      do
        call log_warning 'Failed to retreive SDSF data for job token:',
                         TOKEN.row JNAME.row '('JOBID.row')'
        iterate
      end

      call log_debug '(SDSF) Processing job:' JNAME.row JOBID.row, use_debug
      call log_debug '(SDSF) Job Token:' TOKEN.row, use_debug
      call log_debug '(SDSF) Num. DDNAMES allocated:' ISFDDNAME.0, use_debug
      call log_debug 'Num. JES datasets allocated:' ISFDSNAME.0, use_debug

      if use_debug = 1 then
      do
        say ''
        say '============================================================'
        say '  Processing job output:'
        say '    Job Name:     'JNAME.row '(ID:' JOBID.row ')'
        say '    Queue/Status: 'QUEUE.row
        say '    Owner:        'OWNERID.row
        say '    Max-RC:       'RETCODE.row
        say '    Current JES/SDSF job log output dataset:' ISFDSNAME.row
        say '    Num. of JES/SDSF job log output datasets:' ISFDSNAME.0
        say '    Num. of DDNAMEs allocated:' ISFDDNAME.0
        say '    TOKEN:        'TOKEN.row
        say ''
      end

      drop LINE.0
      do dsn = 1 to ISFDSNAME.0
        call log_debug 'Current job log dataset:' ISFDSNAME.dsn, use_debug
        call log_debug 'Current job log DDNAME:' ISFDDNAME.dsn, use_debug

        /* Read/allocate the SDSF JES dataset record to memory */
        /* DEVELOPER NOTE: UNIX cannot commonly read JES spool datasets
        if environment_getaddress(use_debug) = 'SH' then
        do
          command = "cat " || '"//' || "'" || ISFDSNAME.dsn || "'" || '"'

          call log_debug 'UNIX command execution:' command, use_debug
          call bpxwunix command, , LINE., stderr.
          if result \= 0 then
          do
            call log_warning 'Failed to read JES job log dataset:',
                             ISFDSNAME.dsn '('JNAME.row JOBID.row')'
            iterate
          end
        end
        else do /* TSO, MVS, ISPF */
        */

        address tso "EXECIO * DISKR "ISFDDNAME.dsn" (STEM LINE. FINIS"
        if RC \= 0 then
        do
          call log_warning 'Failed to read JES job log dataset:',
                            ISFDSNAME.dsn '('JNAME.row JOBID.row')'

          iterate
        end
        else
      do
          call log_debug 'Successfully read job log:' ISFDDNAME.dsn, use_debug
        end

        /* Print out the lines of the JES job output dataset */
        do joblog_dataset_line = 1 to LINE.0
          if use_verbose = 1 | use_debug = 1 then
          do
            /* Display line numbers */
            log_line = joblog_dataset_line':' LINE.joblog_dataset_line
          end
          else
        do
            log_line = LINE.joblog_dataset_line
          end

          if output \= 'NULL' & output \= 'null' then queue log_line
          say log_line
        end
      end
    end
    else
  do
      call log_debug '(SKIP RECORD) Jobname/JobID does not match:',
                     JNAME.row '('JOBID.row')', use_debug
    end
  end

  /* When specified, write output to a designated dataset */
  if output \= 'NULL' & output \= 'null' then
  do
    call log_debug 'Writing job log to dataset:' output, use_debug
    call log_debug 'Lines in stack:' queued(), use_debug

    address tso "DELSTACK"
    address tso "ALLOC DA("output") F(JOBLOG) SHR REUSE"
    if RC \= 0 then
    do
      call log_error 'Failed to allocate output dataset:' output
      return GLOBAL.RC_ERROR
    end

    call log_debug 'Allocated output dataset.', use_debug

    address tso "EXECIO" queued() "DISKW JOBLOG (FINIS"
    if RC \= 0 then
    do
      call log_error 'Failed to write data to output dataset:' output '('RC')'

      address tso "FREE F(JOBLOG)"
      return GLOBAL.RC_ERROR
    end

    address tso "FREE F(JOBLOG)"
  end

  RC = ISFCALLS('OFF')
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to close interface handle (RC):' RC
    return GLOBAL.RC_ERROR
  end

  return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: SDSF_purgejob                                    DEPRECATED     */
/*                                                                           */
/* DEPRECATED (2026-09-14): no longer called from this program's main() -   */
/* the -d/--purge, -f/--force, and -n/--dry-run CLI flags were removed from */
/* the public tool (destructive + cross-user-capable, and undertested       */
/* relative to the rest of this codebase). The function itself is kept      */
/* here, unmodified, for reference and for anyone who wants to call it      */
/* directly from their own program - it is not being deleted, just no      */
/* longer reachable from the sdsfcli CLI. See TODO.md.                      */
/*                                                                           */
/* Purpose:  Purge job output from the JES queue. Optionally, purge          */
/*           all jobs which are not executing or priority status,            */
/*           unless specified using the FORCE flag/parameter.                */
/*                                                                           */
/* Required Arguments: uid - filter jobs by user id, passed to SDSF          */
/* Optional Arguments: keyword - filter data using keyword                   */
/*                     force_flag - force dangerous operations and bypass... */
/*                     dryrun_flag - perform a dry-run, dont execute actions */
/*                     verbose_flag - Print verbose output                   */
/*                     debug_flag - Print debug information to output stream */
/*                                                                           */
/* Return: standard exit code                                                */
/* Example: call SDSF_purgejob userid(), 'test', 1, 0, 1, 0                  */
/*---------------------------------------------------------------------------*/
SDSF_purgejob:
  parse arg uid, keyword, force_flag, dryrun_flag, verbose_flag, debug_flag

  use_dryrun = validate_flag(dryrun_flag)
  if use_dryrun = -1 then
  do
    use_dryrun = 1
    call log_error 'dry-run flag: mode enabled as the result of an error'
  end

  use_force = validate_flag(force_flag)
  if use_force = -1 then
  do
    use_force = 0
    call log_error 'force flag: mode disabled as the result of an error'
  end

  use_verbose = validate_flag(verbose_flag)
  if use_verbose = -1 then
  do
    use_verbose = 1
    call log_error 'verbose flag: mode enabled as the result of an error'
  end

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'debug flag: mode enabled as the result of an error'
  end

  /* Here, the keyword is supplied as a job name or ID to purge */
  /* 'NULL' --should-- be used to specifically bypass parameter */
  if keyword = '' | ,
     keyword = ' ' | ,
     keyword = 'NULL' | ,
     keyword = 'null' | ,
     keyword = 'keyword' | ,
     keyword = 'KEYWORD' then
  do
    keyword = 'NULL'
    call log_debug 'Keyword was not provided, initialized to "NULL"', ,
                   use_debug
  end
  else
do
    call log_debug 'Job name filter (keyword):' keyword, use_debug
  end

  if uid = '' | ,
     uid = ' ' | ,
     uid = 'uid' | ,
     uid = 'null' | ,
     uid = 'NULL' then
  do
    uid = userid()
  end
  else
do
    if length(uid) > 8 | verify(uid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
    do
      call log_error 'Invalid user ID:' uid
      return GLOBAL.RC_ERROR
    end
  end

  call log_debug 'User ID:' uid, use_debug
  call log_debug 'Initializing SDSF column selector variables', use_debug

  ISFOWNER = uid
  ISFPREFIX = "*"
  ISFCOLS = "JNAME JOBID OWNERID JPRIO",
            "QUEUE JCLASS POS SYSAFF",
            "ACTSYS STATUS PRTDEST SECLABEL",
            "TGNUM TGPCT ORIGNODE EXECNODE",
            "DEVID OFFDEVS RETCODE SRVCLS",
            "WLMPOS SCHENV DELAY SSMODE",
            "SPIN PHASENAME PHASE JTYPE",
            "DELAYRSN JOBCORR ASID ASIDX",
            "SYSNAME JOBGROUP JOBGRPID JOBSET",
            "JGSTATUS FLUSHACT HOLDUNTIL STARTBY",
            "WITH BEFOREJOB BEFOREJID AFTERJOB",
            "AFTERJID SCHDELAY NETONHOLD NETCNHOLD",
            "NETNORM NETABNORM NETNRCMP NETABCMP",
            "NETOPHOLD BERTNUM JOENUM JOEBERTNUM",
            "DUBIOUS JOBCRDATE RESGROUP MAXCC",
            "JESCANCEL ACCTN NOTIFY ISYSID",
            "TIMER DATER ESYSID TIMEE",
            "DATEE TIMEN DATEN ICARDS",
            "MCLASS TSREC SUBGROUP SUBUSER",
            "DATETIMER DATETIMEE DATETIMEN EMAIL",
            "JNUM  DEST NODE JOBACCT1",
            "JOBACCT2 JOBACCT3 JOBACCT4 JOBACCT5",
            "GRPNUM"

  RC = ISFCALLS("ON")
  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  address SDSF "ISFEXEC ST"
  if RC \= 0 then
  do
    call log_error 'Failed to initialize SDSF "ST" panel ('RC')'
    RC = ISFCALLS('OFF')
    return GLOBAL.RC_ERROR
  end

  if ISFROWS <= 0 then
  do
    call log_error '(SDSF) No data returned from interface (panel)'
    return GLOBAL.RC_ERROR
  end

  call log_debug '(SDSF) ISFEXEC RC='RC, use_debug
  call log_debug '(SDSF) rows:' ISFROWS, use_debug
  call log_debug '(SDSF) columns:' ISFCOLS, use_debug

  drop row
  do row = 1 to ISFROWS
    if JNAME.row = 'JNAME.row' | JOBID.row = 'JOBID.row' then
    do
      call log_debug '(SKIPPING RECORD): Invalid variable detected:',
                     'JNAME. | JOBID.', use_debug
      iterate
    end

    if use_debug = 1 then
    do
      say ''
      call log_debug 'Processing job entry:', use_debug
      say '================================================================'
      say '  Processing (testing) job output:'
      say '    Job Name:     'JNAME.row '(ID:' JOBID.row ')'
      say '    Queue/Status: 'QUEUE.row
      say '    Owner:        'OWNERID.row
      say '    Max-RC:       'RETCODE.row
      say '    Token:        'TOKEN.row
      say ''
    end

    /* Avoid cancelling the users active TSO profile job (purging user) */
    if JNAME.row = uid & QUEUE.row = "EXECUTION" then
    do
      call log_verbose '(CRITICAL): Skipping active user job:',
                       left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row, ,
                       use_verbose
      iterate
    end

    /* When keyword is specified, find matching job names or ids and purge */
    if keyword \= 'NULL' then
    do
      if keyword = JNAME.row | ,
         keyword = JOBID.row | ,
         pos(keyword, JNAME.row) > 0 | ,
         pos(keyword, JOBID.row) > 0 then
      do
        call log_debug 'Found job match:' JNAME.row '('JOBID.row')', use_debug

        if use_dryrun = 1 | use_debug = 1 then
        do
          say 'DRY-RUN: Would purge/cancel job:',
              left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row

          iterate
        end
        else
      do
          call log_verbose 'Purging job entry:',
                           left(JNAME.row, 12) JOBID.row,
                           OWNERID.row QUEUE.row, ,
                           use_verbose

          address SDSF "ISFACT ST TOKEN('"TOKEN.row"') PARM(NP P)"
          if RC \= 0 then
          do
            call log_warning '(SDSF) Failed to purge job:' JNAME.row '('RC')'
            say 'Continuing...'
          end

          iterate /* When keyword is supplied, go to start of loop */
        end
      end
      else
    do
        call log_debug 'Job does not match:' JNAME.row '('JOBID.row')', ,
                       use_debug

        iterate /* When keyword is not found, go to start of loop */
      end
    end
    else
  do
      call log_debug 'Keyword not specified, continuing...', use_debug
    end

    /* When a job is not the user's ID and in 'EXECUTION' state */
    /* and using force is disabled, prompt user to confirm cancellation */
    if QUEUE.row = "EXECUTION" & use_force = 0 then
    do
      if use_dryrun = 1 | use_debug = 1 then
      do
        say 'DRY-RUN: Would prompt to purge/cancel job:',
            left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row

        iterate
      end

      /* Ensure to ask user for jobs that are running (executing) */
      ask_cancel = "Job " || JNAME.row || " status is '" || QUEUE.row || "':",
                   "Cancel job? (y/n)> "

      if prompt_confirm(ask_cancel, use_force, use_debug) = 0 then
      do
        return GLOBAL.RC_ERROR
      end
      else
    do
        call log_verbose 'Confirmed: Purging job entry:',
                         left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row, ,
                         use_verbose
      end
    end
    else
  do
      /* Here, a job is NOT in EXECUTION state or force is enabled */
      call log_debug 'Job is not in execution state or force is enabled:',
                     JNAME.row JOBID.row, use_debug

      call log_debug 'Continuing with standard purge...', use_debug
    end

    /* Check and catch if dry-run or debug mode is enabled (no action) */
    if use_dryrun = 1 | use_debug = 1 then
    do
      say 'DRY-RUN: Would purge/cancel job:',
          left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row

      iterate
    end

    call log_verbose 'Purging job entry:',
                     left(JNAME.row, 12) JOBID.row OWNERID.row QUEUE.row, ,
                     use_verbose

    address SDSF "ISFACT ST TOKEN('"TOKEN.row"') PARM(NP P)"
    if RC \= 0 then
    do
      call log_warning '(SDSF) Failed to purge job:' JNAME.row '('RC')'
      say 'Continuing...'
      iterate
    end
  end

  call log_debug 'End job purge cycle.', use_debug

  RC = ISFCALLS('OFF')
  if RC \= GLOBAL.RC_SUCCESS then return GLOBAL.RC_ERROR
  else return GLOBAL.RC_SUCCESS

/*---------------------------------------------------------------------------*/
/* Function: SDSF_getjobcc                                                   */
/* Purpose: Interface and retrieve the CC from jobs on the JES output queue  */
/*          via the SDSF 'ST' panel. (retrieve job return code)              */
/*                                                                           */
/* Required Arguments: uid - filter jobs by user id, passed to SDSF          */
/* Optional Arguments: keyword - filter data using keyword                   */
/*                     csv_flag - enable CSV formatted output                */
/*                     verbose_flag - Print verbose output                   */
/*                     debug_flag - Print debug information to output stream */
/*                                                                           */
/* Return: standard exit code                                                */
/* Example: call SDSF_ST_interface 'full', userid(), 'NULL', 0, 1, 0         */
/*---------------------------------------------------------------------------*/
SDSF_getjobcc:
  parse arg uid, keyword, csv_flag, verbose_flag, debug_flag

  output_csv = validate_flag(csv_flag)
  if output_csv = -1 then
  do
    output_csv = 1
    call log_error 'CSV flag: mode enabled as the result of an error'
  end

  use_verbose = validate_flag(verbose_flag)
  if use_verbose = -1 then
  do
    use_verbose = 1
    call log_error 'verbose flag: mode enabled as the result of an error'
  end

  /* Validate debug flag using shared validation */
  use_debug = validate_flag(debug_flag)
  if use_debug = -1 then
  do
    use_debug = 1
    call log_error 'debug flag: mode enabled as the result of an error'
  end

  /* Here, the keyword represents the job name or id to filter by */
  /* 'NULL' should be used to specifically bypass parameter */
  if keyword = '' | ,
     keyword = ' ' | ,
     keyword = 'NULL' | ,
     keyword = 'null' | ,
     keyword = 'keyword' | ,
     keyword = 'KEYWORD' then
  do
    keyword = 'NULL'
    call log_debug 'Keyword was not provided, initialized to "NULL"', ,
                   use_debug
  end
  else
do
    call log_debug 'Keyword parameter set:' keyword, use_debug
  end

  if uid = '' | ,
     uid = ' ' | ,
     uid = 'uid' | ,
     uid = 'NULL' then
  do
    uid = userid()
  end
  else
do
    if length(uid) > 8 | verify(uid, GLOBAL.CHARS_SAFE_USERID) \= 0 then
    do
      call log_error 'Invalid user ID:' uid
      return GLOBAL.RC_ERROR
    end
  end

  call log_debug 'User ID:', use_debug
  call log_debug 'Initializing SDSF column selector variables', use_debug

  ISFOWNER = uid
  ISFPREFIX = "*"
  ISFCOLS = "JNAME JOBID OWNERID JPRIO",
            "QUEUE JCLASS POS SYSAFF",
            "ACTSYS STATUS PRTDEST SECLABEL",
            "TGNUM TGPCT ORIGNODE EXECNODE",
            "DEVID OFFDEVS RETCODE SRVCLS",
            "WLMPOS SCHENV DELAY SSMODE",
            "SPIN PHASENAME PHASE JTYPE",
            "DELAYRSN JOBCORR ASID ASIDX",
            "SYSNAME JOBGROUP JOBGRPID JOBSET",
            "JGSTATUS FLUSHACT HOLDUNTIL STARTBY",
            "WITH BEFOREJOB BEFOREJID AFTERJOB",
            "AFTERJID SCHDELAY NETONHOLD NETCNHOLD",
            "NETNORM NETABNORM NETNRCMP NETABCMP",
            "NETOPHOLD BERTNUM JOENUM JOEBERTNUM",
            "DUBIOUS JOBCRDATE RESGROUP MAXCC",
            "JESCANCEL ACCTN NOTIFY ISYSID",
            "TIMER DATER ESYSID TIMEE",
            "DATEE TIMEN DATEN ICARDS",
            "MCLASS TSREC SUBGROUP SUBUSER",
            "DATETIMER DATETIMEE DATETIMEN EMAIL",
            "JNUM  DEST NODE JOBACCT1",
            "JOBACCT2 JOBACCT3 JOBACCT4 JOBACCT5",
            "GRPNUM"

  RC = ISFCALLS("ON")

  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  address SDSF "ISFEXEC ST"

  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to initialize interface (RC):' RC
    return GLOBAL.RC_ERROR
  end

  if ISFROWS <= 0 then
  do
    call log_error '(SDSF) No data returned from interface (panel)'
    return GLOBAL.RC_ERROR
  end

  call log_debug 'SDSF ISFEXEC RC='RC, use_debug
  call log_debug 'SDSF rows:' ISFROWS, use_debug
  call log_debug 'SDSF columns:' ISFCOLS, use_debug

  RC = ISFCALLS('OFF')

  if RC \= 0 then
  do
    call log_error '(SDSF) Failed to close handle to interface:' RC
    return GLOBAL.RC_ERROR
  end

  /* Process all data (lines) returned from the SDSF panel */
  do row = 1 TO ISFROWS
    if JNAME.row = 'JNAME.row' | JOBID.row = 'JOBID.row' then
    do
      call log_debug '(SKIPPING RECORD): Invalid variable detected:',
                     'JNAME. or JOBID', use_debug
      iterate
    end

    /* Depending on provided keyword, match keyword to jobid or jobname */
    if keyword = JNAME.row | ,
       keyword = JOBID.row | ,
       pos(keyword, JNAME.row) > 0 | ,
       pos(keyword, JOBID.row) > 0 then
    do
      /* pos(keyword, RETCODE.row) > 0 | pos(RETCODE.row, keyword) then do */
      call log_debug 'MATCH (filter):' keyword, use_debug

      if use_verbose = 1 then
      do
        if csv_flag = 1 then say JNAME.row','JOBID.row','RETCODE.row
        else say JNAME.row '('JOBID.row'):' RETCODE.row
      end
      else
    do
        if csv_flag = 1 then say JNAME.row','RETCODE.row
        else say RETCODE.row
      end
    end
    else
  do
      call log_debug 'No match found:',
                     keyword '->' JNAME.row JOBID.row RETCODE.row,
                     '. Continuing...', use_debug
      iterate
    end
  end

  return GLOBAL.RC_SUCCESS

/*   END OF LIBRARY: LIBSDSF                                                 */
/*===========================================================================*/

/* End Libraries (statically-linked) */
