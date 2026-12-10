# File: csv2json.jq
#
# A robust jq filter to convert a stream of CSV data to a JSON array.
# Handles "ragged" CSV where data rows may have a different number of
# columns than the header. Missing values will be set to `null`.

# Slurp the raw text input and split it into an array of lines.
split("\n") |

# Define the headers by splitting the first line.
(.[0] | split(",")) as $headers |

# Filter out any blank or null lines from the input stream.
[.[] | select(length > 0 and . != null)] |

# Take the remaining lines, excluding the header.
.[1:] |

# Map over each data row.
map(
  # Split the current row into an array of values.
  split(",") as $values |

  # Use `reduce` to safely build a JSON object.
  # This iterates from i = 0 to the number of headers.
  reduce (range(0; $headers | length)) as $i
    # Start with an empty object.
    ({};
     # In each iteration, add a new key-value pair to the object.
     . + {
       # The key is the header at the current index.
       ($headers[$i]): (
         # The value is the data at the current index.
         # The `// null` is crucial: if `$values[$i]` doesn't exist,
         # it uses `null` instead of crashing.
         $values[$i] // null
       )
     }
    )
)
