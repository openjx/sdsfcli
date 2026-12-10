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
/* Program: libzostd                                        Date: 2026-07-12 */
/* Version: 2.0.0                                                            */
/* File: sdsfcli.rexx                                                        */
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

/* End of static library inclusions */
