# How to use Vim

This is a Vim motions and plugins cheatsheet.

## How to move around?

to navigate:

- `h` - left arrow
- `j` - bottom arrow
- `k` - top arrow
- `l` - right arrow

to search:

- `/world` + `ENTER` - search `world` forward
  - press `n` for next
  - press `Shift + n` for previous
- `?world` + `ENTER` - search `world` backwards
  - press `n` to go even further backwards
  - press `Shift + n` to go step back

to move around the file **horizontally**:

- `12k` - move 12 lines up
- `12j` - move 12 lines down
- `:80` - go to line number 80
- `Shift + [` - jump paragraph upwards
- `Shift + ]` - jump paragraph downwards
- `gg` - go to the top of a file
- `G` - go to the bottom of a file
- `%` - move to matching bracket -> `(`, `[`, `{` or `)`, `}`, `]`

to move around the line **vertically**:

- `^` - move to the start of the line
- `$` - move to the end of the line
- _word_ navigation:
  - `w` - move forward to a first character of next word
  - `b` - move backward to a first character of word
  - `e` - move forward to a last character of a word
- _WORD_ (includes special characters) navigation:
  - `W` - move forward to a first character of next WORD
  - `B` - move backward to a first character of WORD
  - `E` - move forward to a last character of a WORD
- `f + character` - search inline a character forward:
  - press `;` to go to next occurrence
  - press `,` to go the previous occurrence
- `F + character` - search inline a character backward:
  - press `;` to go even further backwards
  - press `,` to go step back

## How to navigate semantically?

to jump and semantic navigation:

- `Ctrl + O` - jump backward
- `Ctrl + I ` - jump forward
- `grd` - go to definition
- `grt` - go to type definition
- `grr` - go to references (see where variable/function/else is used)
- `grn` - rename object

## How to manipulate text?

click `i` to insert text - cursor will be set **before** the character you are focused on.
click `a` to append text - cursor will be set **after** the character you are focused on.

cut, copy, paste:

- `x` - cut single character
- `r` - replace single character
- `d` - delete (cut) **OR** `c` - change (cut and insert)
  - `w` - a word
  - `d` - a whole line
  - `$` - everything to the end of the line
  - `^` - everything to the start of the line (whitespaces excluded)
  - `0` - everything to the start of the line (whitespaces included)
  - `Shift + ]` - whole paragraph
- `ddkkp` - move line up
- `ddp` - move line down
- `yy` - copy whole line
- `p` - paste **after** the cursor
- `P` - paste **before** the cursor

add new line:

- `o` - add new line below
- `O` - add new line above

undo, redo:

- `u` - undo
- `Control + r` - redo

replace:

- `:%s/FIRST/SECOND/g` + `ENTER` - replace text globally
- `:%s/FIRST/SECOND/gc` + `ENTER` - replace text one by one
  - `y` to substitute this match
  - `l` to substitute this match and then quit ("last")
  - `n` to skip this match
  - `ESC` to quit substituting

## How to comment whole block?

You can use Visual Block mode:

1. `Ctrl + V` - start V-Block mode
2. Using arrows select area you want to change
3. `Shift + I` - open Insert mode
4. Insert text you want to multiply, eg. `--` for comment
5. Press `ESC`
6. Previously selected block should change to the text that was applied in the first line

To delete the comment or any Visual Block:

1. `Ctrl + V` - start V-Block mode
2. Using arrows select characters you want to delete
3. Press `x`
4. Characters should be deleted

## How to navigate windows?

- `Ctrl + w + w` - switch window
- `Ctrl + h` - move to left window
- `Ctrl + l` - move to right window
- `Ctrl + j` - move to bottom window
- `Ctrl + k` - move to top window
- `Ctrl + w + q` - close window
- `Ctrl + w + o` - close other windows

## How to see git blame?

- `Space + t + b` - toggle inline blame at the end of the current line
- `Space + h + b` - show blame of the current line in a popup
- `Space + h + B` - show blame for the whole file in a side window

## Tricks

Type `:!` and add external command to execute
Example `:! tree .`

Type `:r` to open **retrieve** command and add **file name** or **external command** to put the output below the cursor
Example `:r !ls`
