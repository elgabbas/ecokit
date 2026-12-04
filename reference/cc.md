# Concatenate without quotes

Concatenates one or more inputs into a single string without quotes.
Inputs can be unquoted symbols (e.g., variable names), quoted strings,
numbers, or simple expressions. Useful for creating strings from
variable names or data without including quotes.

## Usage

``` r
cc(..., collapse = NULL, unique = FALSE, sort = FALSE)
```

## Arguments

- ...:

  One or more inputs: unquoted symbols (e.g., `A`, `B`), quoted strings
  (e.g., `"text"`), numbers (e.g., `10`), or simple expressions (e.g.,
  `1:3`). Invalid R symbols (e.g., `12a`) will cause an error unless
  quoted.

- collapse:

  An optional single character string to separate concatenated elements
  (e.g., `""`, `" "` or `","`). If `NULL` (default), returns a character
  vector of individual elements.

- unique:

  Logical. If `TRUE`, returns only unique values. Default is `FALSE`.

- sort:

  Logical. If `TRUE`, sorts the result alphanumerically using
  [gtools::mixedsort](https://rdrr.io/pkg/gtools/man/mixedsort.html).
  Default is `FALSE`.

## Value

A single character string with concatenated inputs (if `collapse` is a
string) or a character vector (if `collapse = NULL`).

## Author

Ahmed El-Gabbas

## Examples

``` r
# Concatenate symbols
cc(A, B, C)
#> [1] "A" "B" "C"

# Concatenate symbols into a single string
cc(A, B, C, collapse = "")
#> [1] "ABC"
cc(A, B, C, collapse = " ")
#> [1] "A B C"
cc(A, B, C, collapse = "|")
#> [1] "A|B|C"

# Mix symbols and strings
cc(A, B, "A and B")
#> [1] "A"       "B"       "A and B"

# Include numbers
cc(A, B, 10)
#> [1] "A"  "B"  "10"

# Handle vectors
cc(1:3, "test")
#> [1] "1"    "2"    "3"    "test"

cc(1:3, cc(test1, test2), names(iris))
#>  [1] "1"            "2"            "3"            "test1"        "test2"       
#>  [6] "Sepal.Length" "Sepal.Width"  "Petal.Length" "Petal.Width"  "Species"     

# remove duplicates
cc(10:3, 3:5, 5:8, unique = TRUE)
#> [1] "10" "9"  "8"  "7"  "6"  "5"  "4"  "3" 

# sort alphanumerically
cc(A1, A2, A10, A010, A25, sort = TRUE)
#> [1] "A1"   "A2"   "A10"  "A010" "A25" 
sort(c("A1", "A2", "A10", "A010", "A25")) # base sort
#> [1] "A010" "A1"   "A10"  "A2"   "A25" 

if (FALSE) { # \dontrun{
# Invalid symbol (will error)
# cc(12a)

# Valid when quoted or backticked
cc("12a")
cc(`12a`)
} # }
```
