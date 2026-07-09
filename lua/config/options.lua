-- Editor options. See `:help option-list`.

local o = vim.o

o.number = true
o.relativenumber = true -- Relative numbers make vertical motions (e.g. 5j) easy to count.

o.mouse = 'a' -- Mouse support, handy for resizing splits.
o.showmode = false -- The mode is already shown in the statusline.

-- Sync with the system clipboard. Scheduled so it doesn't slow startup.
vim.schedule(function() o.clipboard = 'unnamedplus' end)

o.breakindent = true -- Wrapped lines keep their indentation.
o.undofile = true -- Persist undo history across sessions.

o.ignorecase = true -- Case-insensitive search...
o.smartcase = true -- ...unless the query contains capital letters.

o.signcolumn = 'yes' -- Always show the sign column so text doesn't jump.
o.updatetime = 250 -- Faster CursorHold events and swap writes.
o.timeoutlen = 300 -- Shorter wait for mapped key sequences.

o.splitright = true -- Vertical splits open to the right.
o.splitbelow = true -- Horizontal splits open below.

-- Show invisible characters. `listchars` uses vim.opt for the table interface.
o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

o.inccommand = 'split' -- Live preview of :substitute as you type.
o.cursorline = true -- Highlight the line the cursor is on.
o.scrolloff = 10 -- Keep 10 lines of context above and below the cursor.
o.confirm = true -- Prompt to save instead of failing on :q with unsaved changes.
