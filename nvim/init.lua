--[[ ==========================================================================
     Single-file Neovim config, by choice. Every section is tagged #name, so
     `/#autocmds` jumps straight to one, and <Leader>fs lists them all.

       #globals        leader, netrw (inert), dashboard text, active colorscheme
       #options        vim.opt settings, grouped by purpose
       #keymaps        vimscript block — the bulk of the mappings
       #keymaps-lua    mappings that need a Lua callback
       #icons          glyph tables consumed by cmp / alpha / lualine
       #helper functions  globals: sessions, highlight fixups
       #lazy plugin manager setup  bootstrap + all plugin specs, grouped
       #diagnostics    vim.diagnostic.config
       #legacy set     :set options kept in vimscript form
       #autocmds       augroup MeoVim
       #commands       MV* user commands
       #colorscheme    applied last, after plugin setup() calls have run
========================================================================== ]]

--[[ #globals ]] ----------------------------------------------------------------
vim.g.mapleader = " "
vim.g.netrw_banner = 1
vim.g.netrw_showhide = 1
vim.g.netrw_liststyle = 3
vim.g.netrw_altv = 1
vim.g.netrw_winsize = 25
vim.g.netrw_browse_split = 4

local nvim_header = {
    [[🖋 "The one who has information has the world."]],
    [[                             Winston Churchill (c) ]]
}

local colorscheme = "gruvbox-material" -- retrobox | gruvbox{,-hard} | github_dark{,_dimmed,_high_contrast} | gruvbox-material
local statusline_style = 3
local vscode_hc = true -- overlay VSCode "Default High Contrast" colours; see #vscode-hc

--[[ #options ]] ----------------------------------------------------------------
local options = {
    -- indent --
    shiftwidth = 4,
    tabstop = 4,
    softtabstop = 4,
    autoindent = true,
    smartindent = true,
    shiftround = true,
    expandtab = true,
    wrap = true,
    list = true,
    listchars = [[multispace:· ,tab:▎  ,]],
    -- fold --
    foldenable = true,
    foldlevel = 99,
    foldlevelstart = 99,
    foldcolumn = "0",
    foldmethod = "expr",
    foldexpr = "v:lua.vim.treesitter.foldexpr()",
    fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]],
    -- look --
    background = "dark",
    termguicolors = true,
    number = true,
    relativenumber = true,
    showmode = true,
    showcmd = true,
    cursorline = true,
    showtabline = 0,
    cmdheight = 1,
    laststatus = 2,
    signcolumn = "yes",
    pumheight = 8,
    scrolloff = 8,
    sidescrolloff = 8,
    -- search --
    ignorecase = true,
    smartcase = true,
    hlsearch = true, -- <C-l> clears the highlight (Nvim 0.12 default mapping)
    incsearch = true,
    -- spell --
    spell = true,
    spelllang = "en",
    -- camel splits getUserName into get/User/Name. noplainbuffer was already
    -- in effect here and is kept deliberately: it limits checking to regions
    -- syntax/treesitter marks as prose, so code identifiers stay unflagged.
    spelloptions = "camel,noplainbuffer",
    -- other --
    autowrite = true,
    autoread = true,
    backup = false,
    swapfile = false,
    splitright = true,
    splitbelow = true,
    mouse = "a",
    backspace = "indent,eol,start",
    completeopt = "menu,menuone,preview,noinsert",
}
for option, value in pairs(options) do vim.opt[option] = value end

-- apple is good

--[[ #keymaps (Legacy Vimscript Safe Block) ]] ---------------------------------
vim.cmd [[
    inoremap jk <Esc>
     noremap <C-j> 5j
     noremap <C-k> 5k
     noremap <C-d> <C-d>zz
     noremap <C-u> <C-u>zz
    " <C-u> clears the '<,'> range Vim auto-inserts, so silent! can lead (a
    " range cannot precede a command modifier). silent! makes the first/last
    " line a no-op instead of E16; K must offset from '< or multi-line
    " selections hit E134 by targeting a line inside themselves.
    vnoremap <silent> J :<C-u>silent! '<,'>m '>+1<CR>gv=gv
    vnoremap <silent> K :<C-u>silent! '<,'>m '<-2<CR>gv=gv
    nnoremap <silent> X f,a<CR><Esc>
    vnoremap <Leader>y "+y
    vnoremap <Leader>p "_dP
    nnoremap <Leader>r "hyiw:s/<C-r>h//g<Left><Left>
    vnoremap <Leader>r "hy:%s/<C-r>h//gc<left><left><left>
    nnoremap <silent> <Leader>w :update<CR>
    inoremap ;; <Esc>==A;<Esc>
    vnoremap ;; :s/\v
    nmap vv va%
    map <C-z> <Nop>
    map q: <Nop>
    " autopair
    inoremap ( ()<Left>
    inoremap [ []<Left>
    inoremap { {}<Left>
    inoremap <expr> ) getline('.')[col('.')-1]==#')' ? '<Right>' : ')'
    inoremap <expr> ] getline('.')[col('.')-1]==#']' ? '<Right>' : ']'
    inoremap <expr> } getline('.')[col('.')-1]==#'}' ? '<Right>' : '}'
    inoremap <expr> ' getline('.')[col('.')-1]==#"'" ? '<Right>' : "''<Left>"
    inoremap <expr> " getline('.')[col('.')-1]==#'"' ? '<Right>' : '""<Left>'
    inoremap <expr> <CR> (getline('.')[col('.')-2:col('.')-1]=~#'\v(\<\>\|[]\|\{\}\|\(\))') ? '<CR><Esc>O' : '<CR>'
    inoremap <expr> <BS> (getline('.')[col('.')-2:col('.')-1]=~#'\v(''''\|""\|[]\|\{\}\|\(\))') ? '<BS><Del>' : '<BS>'
    " surround
    vnoremap {} <Esc>`>a}<Esc>`<i{<Esc>gvolol
    vnoremap [] <Esc>`>a]<Esc>`<i[<Esc>gvolol
    vnoremap () <Esc>`>a)<Esc>`<i(<Esc>gvolol
    vnoremap "" <Esc>`>a"<Esc>`<i"<Esc>gvolol
    vnoremap '' <Esc>`>a'<Esc>`<i'<Esc>gvolol
    vnoremap `` <Esc>`>a`<Esc>`<i`<Esc>gvolol
    nnoremap <> "hyiw:s/<C-r>h/<<C-r>h><\/<C-r>h>/<CR>f>a
    " navigation
    nnoremap <silent> <C-w>n        :bn<CR>
    nnoremap <silent> <C-w>p        :bp<CR>
    nnoremap <silent> <C-w>d        :<C-U>bp <bar> bd #<CR>
    nnoremap <silent> <C-w><C-n>    :tabn<CR>
    nnoremap <silent> <C-w><C-p>    :tabp<CR>
    nnoremap <silent> <C-w><C-d>    :tabclose<CR>
    nnoremap <silent> <C-w><C-t>    :tab sb<CR>
    nnoremap <silent> <A-Left>      :vertical resize -4<CR>
    nnoremap <silent> <A-Down>      :horizontal resize -4<CR>
    nnoremap <silent> <A-Right>     :vertical resize +4<CR>
    nnoremap <silent> <A-Up>        :horizontal resize +4<CR>
    " terminal
    nnoremap <silent> <A-\> <cmd>term zsh<CR>:setlocal nonumber nornu<CR>:startinsert!<CR>
    tnoremap <silent> <A-\> <C-\><C-n>:bd!<CR>
    tnoremap <silent> <C-w> <C-\><C-n><C-w>
    " lsp
    nnoremap <silent> gr    <cmd>lua vim.lsp.buf.references()<CR>
    nnoremap <silent> gd    <cmd>lua vim.lsp.buf.definition()<CR>
    nnoremap <silent> gD    <cmd>lua vim.lsp.buf.declaration()<CR>
    nnoremap <silent> K     <cmd>lua vim.lsp.buf.hover()<CR>
    inoremap <silent> <C-k> <cmd>lua vim.lsp.buf.signature_help()<CR>
    nnoremap <Leader>cf     <cmd>lua vim.lsp.buf.format()<CR>
    nnoremap <Leader>cr     <cmd>lua vim.lsp.buf.rename()<CR>
    nnoremap <Leader>ca     <cmd>lua vim.lsp.buf.code_action()<CR>
    nnoremap <Leader>ce     <cmd>lua vim.diagnostic.open_float()<CR>
    " tools
    nnoremap <silent> <C-e>         <cmd>lua require'oil'.toggle_float()<CR>
    nnoremap <silent> <C-p>         <cmd>lua require'telescope.builtin'.find_files()<CR>
    nnoremap <silent> <a-p>         <cmd>lua require'telescope.builtin'.commands()<CR>
    nnoremap <silent> <C-g>h        <cmd>lua require'gitsigns'.preview_hunk_inline()<CR>
    nnoremap <silent> <Leader>er    <cmd>lua require'FTerm'.run'ranger'<CR>
    nnoremap <silent> <Leader>ee    <cmd>lua require'oil'.open()<CR>
    nnoremap <silent> <Leader>et    <cmd>NvimTreeToggle<CR>
    nnoremap <silent> <Leader>fz    <cmd>term fzf<CR>:startinsert!<CR>
    nnoremap <silent> <Leader>ff    <cmd>lua require'telescope.builtin'.find_files()<CR>
    nnoremap <silent> <Leader>fg    <cmd>lua require'telescope.builtin'.live_grep()<CR>
    nnoremap <silent> <Leader>fb    <cmd>lua require'telescope.builtin'.buffers()<CR>
    nnoremap <silent> <Leader>fe    <cmd>lua require'telescope.builtin'.diagnostics()<CR>
    nnoremap <silent> <Leader>fr    <cmd>lua require'telescope.builtin'.lsp_references()<CR>
    nnoremap <silent> <Leader>fd    <cmd>lua require'telescope.builtin'.lsp_definitions()<CR>
    nnoremap <silent> <Leader>fs    <cmd>lua require'telescope.builtin'.lsp_document_symbols()<CR>
    nnoremap <silent> <Leader>fp    <cmd>lua require'telescope.builtin'.registers()<CR>
    nnoremap <silent> <Leader>fm    <cmd>lua require'telescope.builtin'.marks()<CR>
    nnoremap <silent> <Leader>fR    <cmd>lua require'telescope.builtin'.resume()<CR>
    nnoremap <silent> <Leader>gg    <cmd>lua require'FTerm'.run'lazygit'<CR>
    nnoremap <silent> <Leader>gdt   <cmd>lua require'gitsigns'.diffthis()<CR>
    nnoremap <silent> <Leader>gbl   <cmd>lua require'gitsigns'.blame_line()<CR>
    nnoremap <silent> <Leader>gbt   <cmd>lua require'gitsigns'.toggle_current_line_blame()<CR>
    nnoremap <silent> <Leader>ghh   <cmd>lua require'gitsigns'.preview_hunk()<CR>
    nnoremap <silent> <Leader>ghr   <cmd>lua require'gitsigns'.reset_hunk()<CR>
    nnoremap <silent> <Leader>ghn   <cmd>lua require'gitsigns'.next_hunk()<CR>
    nnoremap <silent> <Leader>ghp   <cmd>lua require'gitsigns'.prev_hunk()<CR>
]]

--[[ #keymaps-lua ]] ------------------------------------------------------------
-- Mappings that need a Lua callback, so they cannot live in the block above.

-- Terminal Paste mapping for system clipboard integration
vim.keymap.set('t', '<A-v>', function()
    local clipboard = vim.fn.getreg('+')
    vim.api.nvim_chan_send(vim.b.terminal_job_id, clipboard)
end, { desc = "Terminal paste from system clipboard" })

-- Restart Nvim in place, keeping the window/buffer layout. Writes to a
-- dedicated ".restart" scratch session so your real session -- the one
-- :MVSessionSave writes and :MVSessionLoad reads -- is never overwritten.
-- Done in Lua so the session path never reaches the command line (an
-- unescaped '|' or space in the cwd would split the :mksession command).
vim.keymap.set('n', '<Leader>R', function()
    SessionSave(".restart")
    vim.g.mv_restarting = true -- suppresses the VimLeave "Save session?" prompt
    vim.cmd("restart MVSessionRestore")
end, { silent = true, desc = "Restart Nvim keeping layout (real session untouched)" })

-- Paste below on a new line
vim.keymap.set('n', '<leader>p', 'o<ESC>p', { desc = 'Paste on new line below' })

-- Paste above on a new line
vim.keymap.set('n', '<leader>P', 'O<ESC>p', { desc = 'Paste on new line above' })

--[[ #icons ]] -----------------------------------------------------------------
local icons = {
    autocomplete = {
        Text = "󰦨 ", Method = "󰅲 ", Function = "󰊕 ", Constructor = " ",
        Field = " ", Variable = "󰫧 ", Class = "󰠱 ", Interface = " ",
        Module = " ", Property = " ", Unit = " ", Value = "󰎠 ",
        Enum = " ", Keyword = "󰌋 ", Snippet = " ", Color = "󰏘 ",
        File = "󰈙 ", Reference = "", Folder = "󰉋", EnumMember = " ",
        Constant = "󰏿 ", Struct = " ", Event = " ", Operator = "󰆕 ",
        TypeParameter = " ",
    },
    diagnostics = { DiagnosticSignError = " ", DiagnosticSignWarn = " ", DiagnosticSignInfo = " ", DiagnosticSignHint = "󰌵 " },
    dashboard = { NewFile = "󰝒", FindFile = "󰱼", FindText = "󱎸", RestoreSession = "󰁯", Terminal = "󰚺", Colors = "", Settings = "", Cat = "󰄛", Calendar = "󰸗" },
    statusline = {
        { "", "", "", "" },
        { "", "", "╲", "╱" },
        { "", "", "", "" },
    },
}

--[[ #helper functions ]] --------------------------------------------------------
-- Single source of truth for session paths, so the callers cannot drift apart.
local function session_file(prefix)
    return vim.fn.stdpath("config") .. "/.sessions/"
        .. vim.fn.getcwd():gsub("/", "_") .. (prefix or "") .. ".vim"
end

function SessionLoad(prefix)
    local filename = session_file(prefix)
    if vim.fn.filereadable(filename) == 1 then
        vim.cmd("source " .. vim.fn.fnameescape(filename))
    else
        vim.notify("No sessions to load")
    end
end

function SessionSave(prefix)
    local dir = vim.fn.stdpath("config") .. "/.sessions"
    if vim.fn.isdirectory(dir) == 0 then
        vim.fn.mkdir(dir, "p"); vim.cmd("redraw!")
    end
    vim.cmd("mksession! " .. vim.fn.fnameescape(session_file(prefix)))
end

-- Restore the <Leader>R scratch session, then delete it: it exists only to
-- carry the layout across one restart. The path is resolved BEFORE sourcing,
-- because a session restores 'curdir' -- afterwards getcwd() may point
-- somewhere else and we would delete the wrong path, or nothing at all.
function SessionRestore()
    local filename = session_file(".restart")
    SessionLoad(".restart")
    vim.fn.delete(filename)
end

--[[ #vscode-hc ]] --------------------------------------------------------------
-- Values read off this machine's own VSCode install, not guessed:
--   resources/app/extensions/theme-defaults/themes/hc_black.json  (colors, tokenColors)
--   resources/app/out  (contrastBorder/activeContrastBorder hcDark defaults,
--                       which live in VSCode's source rather than the JSON)
local vsc = {
    bg = "#000000", -- editor.background
    fg = "#FFFFFF", -- editor.foreground
    comment = "#7ca668",
    string = "#ce9178",
    regex = "#d16969", -- string.regexp
    number = "#b5cea8", -- constant.numeric
    blue = "#569cd6", -- keyword, storage, constant.language, tags
    purple = "#C586C0", -- keyword.control: if / return / import
    yellow = "#DCDCAA", -- entity.name.function
    teal = "#4EC9B0", -- entity.name.type, support.class
    lightblue = "#9CDCFE", -- variable, object-literal key, attribute
    grey = "#d4d4d4", -- keyword.operator, support.type.property-name
    dim = "#808080", -- punctuation.definition.tag
    ws = "#7c7c7c", -- editorWhitespace.foreground
    err = "#f44747", -- invalid
    special = "#d7ba7d",
    heading = "#6796e6", -- markup.heading
    border = "#6FC3DF", -- contrastBorder, hcDark
    active = "#F38518", -- activeContrastBorder, hcDark
    -- hc_black highlights the current line with a *border*, which Nvim cannot
    -- draw -- a line can only be filled. This is the one invented value.
    line = "#1f1f1f",
}

function VSCodeHC()
    local p = vsc
    local groups = {
        -- core
        Normal = { fg = p.fg, bg = p.bg },
        NormalFloat = { fg = p.fg, bg = p.bg },
        FloatBorder = { fg = p.border, bg = p.bg },
        WinSeparator = { fg = p.border, bg = p.bg },
        Comment = { fg = p.comment },
        Constant = { fg = p.blue },
        String = { fg = p.string },
        Character = { fg = p.blue },
        Number = { fg = p.number },
        Float = { fg = p.number },
        Boolean = { fg = p.blue },
        Identifier = { fg = p.lightblue },
        Function = { fg = p.yellow },
        Statement = { fg = p.blue },
        Conditional = { fg = p.purple },
        Repeat = { fg = p.purple },
        Label = { fg = p.purple },
        Operator = { fg = p.grey },
        Keyword = { fg = p.blue },
        Exception = { fg = p.purple },
        PreProc = { fg = p.blue },
        Include = { fg = p.purple },
        Define = { fg = p.blue },
        Macro = { fg = p.blue },
        Type = { fg = p.teal },
        StorageClass = { fg = p.blue },
        Structure = { fg = p.teal },
        Typedef = { fg = p.teal },
        Special = { fg = p.special },
        Delimiter = { fg = p.grey },
        Error = { fg = p.err },
        Todo = { fg = p.bg, bg = p.special, bold = true },
        Title = { fg = p.heading, bold = true },
        -- ui
        CursorLine = { bg = p.line },
        CursorLineNr = { fg = p.fg },
        LineNr = { fg = p.ws },
        -- hc_black sets editor.selectionBackground #FFFFFF and inverts the text
        -- on top; reverse reproduces that exactly rather than approximating it.
        Visual = { reverse = true },
        Whitespace = { fg = p.ws },
        NonText = { fg = p.ws },
        SignColumn = { bg = p.bg },
        Pmenu = { fg = p.fg, bg = p.bg },
        PmenuSel = { fg = p.bg, bg = p.border },
        Search = { fg = p.bg, bg = p.special },
        CurSearch = { fg = p.bg, bg = p.active },
        IncSearch = { fg = p.bg, bg = p.active },
        MatchParen = { fg = p.active, bold = true },
        DiagnosticError = { fg = p.err },
        DiagnosticWarn = { fg = p.special },
        DiagnosticInfo = { fg = p.border },
        DiagnosticHint = { fg = p.teal },
        -- treesitter captures, mapped from the TextMate scopes above
        ["@comment"] = { fg = p.comment },
        ["@string"] = { fg = p.string },
        ["@string.regexp"] = { fg = p.regex },
        ["@string.escape"] = { fg = p.special },
        ["@character"] = { fg = p.blue },
        ["@number"] = { fg = p.number },
        ["@number.float"] = { fg = p.number },
        ["@boolean"] = { fg = p.blue },
        ["@constant"] = { fg = p.blue },
        ["@constant.builtin"] = { fg = p.blue },
        ["@keyword"] = { fg = p.blue },
        ["@keyword.function"] = { fg = p.blue },
        ["@keyword.operator"] = { fg = p.blue },
        ["@keyword.conditional"] = { fg = p.purple },
        ["@keyword.repeat"] = { fg = p.purple },
        ["@keyword.return"] = { fg = p.purple },
        ["@keyword.import"] = { fg = p.purple },
        ["@keyword.exception"] = { fg = p.purple },
        ["@function"] = { fg = p.yellow },
        ["@function.call"] = { fg = p.yellow },
        ["@function.method"] = { fg = p.yellow },
        ["@function.method.call"] = { fg = p.yellow },
        ["@function.builtin"] = { fg = p.yellow },
        ["@constructor"] = { fg = p.teal },
        ["@type"] = { fg = p.teal },
        ["@type.builtin"] = { fg = p.teal },
        ["@type.definition"] = { fg = p.teal },
        ["@module"] = { fg = p.teal },
        ["@variable"] = { fg = p.lightblue },
        ["@variable.builtin"] = { fg = p.blue }, -- variable.language.this
        ["@variable.member"] = { fg = p.lightblue },
        ["@variable.parameter"] = { fg = p.lightblue },
        ["@property"] = { fg = p.lightblue },
        ["@operator"] = { fg = p.grey },
        ["@punctuation.bracket"] = { fg = p.grey },
        ["@punctuation.delimiter"] = { fg = p.grey },
        ["@punctuation.special"] = { fg = p.blue },
        ["@tag"] = { fg = p.blue },
        ["@tag.attribute"] = { fg = p.lightblue },
        ["@tag.delimiter"] = { fg = p.dim },
        ["@markup.heading"] = { fg = p.heading, bold = true },
        -- telescope, carrying the cyan contrast border through
        TelescopeNormal = { fg = p.fg, bg = p.bg },
        TelescopeBorder = { fg = p.border, bg = p.bg },
        TelescopeSelection = { fg = p.bg, bg = p.lightblue },
        TelescopePreviewLine = { bg = p.line },
    }
    for g, spec in pairs(groups) do vim.api.nvim_set_hl(0, g, spec) end
end

function FixHighlights()
    local link_higroups = {
        NormalNC = "Normal",
        FloatBorder = "NormalFloat",
        TelescopeNormal = "NormalFloat",
        TelescopeBorder = "FloatBorder",
    }
    for hi, link in pairs(link_higroups) do
        vim.cmd("hi clear " .. hi)
        vim.cmd("hi link " .. hi .. " " .. link)
    end
    -- Matched line in Telescope's preview pane. Telescope links it to Visual,
    -- which under gruvbox-material is only ~31 units off Normal and reads as
    -- almost nothing. One palette step up (gruvbox bg2) is clearly visible
    -- without borrowing Search's olive, which would clash with the olive
    -- TelescopeSelection already uses for the highlighted result.
    vim.cmd("hi TelescopePreviewLine guibg=#504945")
    -- gruvbox-material paints CursorLine #282828 on a #1d2021 background --
    -- ~11 units per channel, which reads as nothing. This sits deliberately
    -- between Normal and Visual (#3c3836) so the three stay tellable apart:
    --   Normal #1d2021 < CursorLine #32302f < Visual #3c3836 < Preview #504945
    vim.cmd("hi CursorLine guibg=#32302f")
    -- Runs last so it wins over the base colorscheme and the links above.
    if vscode_hc then VSCodeHC() end
end

function NoneBg()
    local bg_higroups = {
        "Normal", "NormalFloat", "SignColumn", "SignColumnSB", "CursorLineNr", "LineNr", "LineNrAbove", "LineNrBelow",
        "DiagnosticSignHint", "DiagnosticSignInfo", "DiagnosticSignWarn", "DiagnosticSignError",
        "GitSignsAdd", "GitSignsAddPreview", "GitSignsStagedAdd",
        "GitSignsChange", "GitSignsChangePreview", "GitSignsStagedChange",
        "GitSignsDelete", "GitSignsDeletePreview", "GitSignsStagedDelete",
        "WinBarNC", "WinSeparator", "lualine_c_normal", "lualine_c_inactive",
    }
    for _, higroup in pairs(bg_higroups) do vim.cmd("hi " .. higroup .. " guibg=none") end
end

--[[ #lazy plugin manager setup ]] ----------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup {
    -- themes -----------------------------------------------------------------
    -- All three load eagerly at priority 1000; the `colorscheme` variable at
    -- the top of this file picks which one actually gets applied.
    -- Canonical source is GitLab; the GitHub repo is only a mirror. Ships four
    -- named schemes instead of a contrast option; its hard bg is #1b1b1b.
    { url = "https://gitlab.com/motaz-shokry/gruvbox.nvim", priority = 1000, config = function()
        require("gruvbox").setup {
            styles = { transparency = true }, -- this fork's name for transparent_mode
        }
    end },

    -- setup() must run before :colorscheme, which init.lua does at the bottom.
    { "projekt0n/github-nvim-theme", name = "github-theme", priority = 1000, config = function()
        require("github-theme").setup {
            options = { transparent = false }, -- true = let the terminal bg through
        }
    end },

    -- Vimscript theme: configured via g: globals that must be set before the
    -- colorscheme loads, so init() rather than config(). Same author maintains
    -- the VSCode "Gruvbox Material" theme, so the palettes actually match.
    { "sainnhe/gruvbox-material", priority = 1000, init = function()
        vim.g.gruvbox_material_background = "hard" -- hard | medium | soft
        vim.g.gruvbox_material_foreground = "mix" -- material | mix | original
        vim.g.gruvbox_material_better_performance = 1
        vim.g.gruvbox_material_enable_italic = 0
    end },

    -- ui: fuzzy finder + statusline -------------------------------------------
    { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" }, config = function()
        require("telescope").setup {
            defaults = {
                wrap_results = true,
                -- order: top, right, bottom, left, then the four corners
                -- clockwise from top-left. Was all blanks, which made the
                -- prompt/results/preview panes bleed into each other.
                borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
                path_display = { "smart" },
                sorting_strategy = 'ascending',
                selection_caret = "󰚺 ",
                layout_strategy = 'horizontal',
                layout_config = { horizontal = { prompt_position = 'top', mirror = true } },
            }
        }
    end },

    { "nvim-lualine/lualine.nvim", dependencies = { "nvim-tree/nvim-web-devicons" }, config = function()
        require("lualine").setup {
            options = {
                component_separators = { left = icons.statusline[statusline_style][3], right = icons.statusline[statusline_style][4] },
                section_separators   = { left = icons.statusline[statusline_style][1], right = icons.statusline[statusline_style][2] },
            },
            tabline = {
                lualine_a = { { "buffers", max_length = vim.o.columns * 0.9 } },
                lualine_x = { "branch" }, lualine_z = { "tabs" },
            }
        }
    end },

    -- files, terminal, git, keymap hints ---------------------------------------
    { "stevearc/oil.nvim", dependencies = { "nvim-tree/nvim-web-devicons" }, config = function()
        require("oil").setup {
            view_options = {
                show_hidden = false,
                -- Oil's default predicate hides anything starting with ".",
                -- and it runs ".." through the same check -- so hiding
                -- dotfiles also removes the ../ parent row. Exempt it.
                is_hidden_file = function(name) return name ~= ".." and vim.startswith(name, ".") end,
            },
            default_file_explorer = true,
        }
    end },

    -- Sidebar tree, for seeing project shape. oil keeps ownership of netrw
    -- (default_file_explorer above), so this never becomes the handler for
    -- `:e some/dir/` -- it only appears when <Leader>et asks for it.
    { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons" }, config = function()
        require("nvim-tree").setup {
            disable_netrw = false, -- both default to hijacking netrw; let oil win
            hijack_netrw = false,
            view = { width = 32 },
            renderer = { group_empty = true },
        }
    end },

    { "numToStr/FTerm.nvim", config = function()
        local fterm = require('FTerm')
        vim.keymap.set('n', '<C-\\>', function() fterm:toggle() end)
        vim.keymap.set('t', '<C-\\>', function() fterm:toggle() end)
    end },

    { "lewis6991/gitsigns.nvim", config = function() require "gitsigns".setup {} end },

    { "folke/which-key.nvim", event = "VeryLazy", config = function()
        require("which-key").setup { preset = "helix" }
    end },

    -- syntax ------------------------------------------------------------------
    -- Pinned to the `master` branch on purpose: the `main` branch dropped the
    -- nvim-treesitter.configs API used below.
    { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate", config = function()
        require('nvim-treesitter.configs').setup {
            ensure_installed = { "lua", "rust", "c", "typescript", "bash", "dockerfile", "yaml", "toml", "json" },
            highlight = { enable = true },
            indent = { enable = true },
        }
    end },

    -- lsp ---------------------------------------------------------------------
    -- Lazily feeds lua_ls the library paths for whatever you require() in a
    -- lua file, so plugin APIs complete without indexing all 20 plugins.
    { "folke/lazydev.nvim", ft = "lua", opts = {
        library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
    } },

    -- Clean Modernized 0.12 LSP configuration (Bypasses setup_handlers completely)
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            require("mason").setup()

            -- mason-lspconfig 2.x: installs the servers, then calls the native
            -- vim.lsp.enable() for each (automatic_enable). No lspconfig framework.
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",        -- Lua
                    "rust_analyzer", -- Rust
                    "clangd",        -- C/C++
                    "ts_ls",         -- TypeScript
                    "bashls",        -- Bash
                    "dockerls",      -- Docker
                    "docker_compose_language_service", -- Docker Compose
                    "yamlls",        -- YAML
                    "taplo",         -- TOML
                    "jsonls"         -- JSON
                },
                automatic_enable = true,
            })

            -- Native 0.12 LSP config (:help lsp-config). vim.lsp.config('*', ...)
            -- merges into every server that mason enables, so completion
            -- capabilities propagate without touching the deprecated framework.
            vim.lsp.config("*", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
            })

            -- lua_ls needs to be told it runs inside Neovim, otherwise it flags
            -- `vim` as an undefined global. lazydev.nvim adds the per-plugin
            -- library paths on demand; VIMRUNTIME is kept static so the `vim`
            -- global resolves even with lazydev disabled.
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = { version = "LuaJIT" },
                        workspace = {
                            library = { vim.env.VIMRUNTIME .. "/lua" },
                            checkThirdParty = false,
                        },
                        diagnostics = {
                            globals = { "vim" },
                            -- Plugin config classes annotate every field as
                            -- required, yet setup() fills the defaults. Without
                            -- this, every plugin lazydev indexes contributes a
                            -- bogus "Missing required fields" warning.
                            disable = { "missing-fields" },
                        },
                    }
                }
            })

            -- Per-server override for rust_analyzer (merged on top of '*').
            vim.lsp.config("rust_analyzer", {
                settings = {
                    ["rust-analyzer"] = {
                        diagnostics = { enable = true },
                        checkOnSave = true,
                        check = { command = "clippy" },
                    }
                }
            })
        end
    },

    -- completion & snippets ----------------------------------------------------
    { "hrsh7th/cmp-nvim-lsp" },
    { "L3MON4D3/LuaSnip", dependencies = { "rafamadriz/friendly-snippets", "saadparwaiz1/cmp_luasnip" } },
    { "hrsh7th/nvim-cmp", config = function()
        local cmp = require("cmp")
        local luasnip = require("luasnip")
        require("luasnip.loaders.from_vscode").lazy_load()
        cmp.setup({
            snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
            window = { completion = cmp.config.window.bordered(), documentation = cmp.config.window.bordered() },
            mapping = cmp.mapping.preset.insert({
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<C-e>"] = cmp.mapping.abort(),
                ["<CR>"] = cmp.mapping.confirm({ select = true }),
            }),
            sources = cmp.config.sources({
                { name = "lazydev", group_index = 0 }, -- completes require() module paths
                { name = "nvim_lsp" }, { name = "luasnip" }, { name = "buffer" },
            })
        })
    end },

    -- dashboard ---------------------------------------------------------------
    { "goolord/alpha-nvim", config = function()
        local theta = require("alpha.themes.theta")
        local dashboard = require("alpha.themes.dashboard")
        local section_mru = theta.config.layout[4]
        theta.header.val = nvim_header
        theta.buttons.val = {
            { type = "padding", val = 1 },
            dashboard.button("e", icons.dashboard.NewFile .. "  New file", ":ene <BAR> startinsert <CR>"),
            dashboard.button("f", icons.dashboard.FindFile .. "  Find file", ":Telescope find_files <CR>"),
            dashboard.button("g", icons.dashboard.FindText .. "  Find text", ":Telescope live_grep <CR>"),
            dashboard.button("s", icons.dashboard.Settings .. "  Settings", ":e ~/.config/nvim/init.lua<CR>"),
            dashboard.button("q", icons.dashboard.Cat .. "  Quit", ":qa<CR>"),
        }
        section_mru.val[1] = { type = "text", val = string.rep("▁", 50), opts = { position = "center", hl = "Constant" } }
        require("alpha").setup(theta.config)
    end },
}

--[[ #diagnostics ]] ------------------------------------------------------------
vim.diagnostic.config({
    virtual_text = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = icons.diagnostics.DiagnosticSignError,
            [vim.diagnostic.severity.WARN]  = icons.diagnostics.DiagnosticSignWarn,
            [vim.diagnostic.severity.INFO]  = icons.diagnostics.DiagnosticSignInfo,
            [vim.diagnostic.severity.HINT]  = icons.diagnostics.DiagnosticSignHint,
        }
    },
    update_in_insert = false,
    underline = true,
})

--[[ #legacy set ]] -------------------------------------------------------------
-- Kept in :set form: session/UI plumbing rather than editing preferences.
vim.cmd [[
    set path+=**
    set wildmenu
    set updatetime=2000
    set timeoutlen=2000
    set sessionoptions+=options
]]

--[[ #autocmds ]] ---------------------------------------------------------------
-- The `autocmd!` clear is what makes re-sourcing this file safe: without it
-- every :so would stack another copy of each autocmd.
vim.cmd [[
    augroup MeoVim
    autocmd!
    autocmd VimResized  * wincmd =
    autocmd VimLeave    * lua if not vim.g.mv_restarting and vim.fn.confirm("Save session?", "&Yes\n&No", 2) == 1 then SessionSave() end
    autocmd BufWinEnter,WinEnter term://* startinsert
    autocmd ColorScheme * lua FixHighlights()
    augroup END
]]

--[[ #commands ]] ---------------------------------------------------------------
vim.cmd [[
    command! -nargs=0 MVSourceConfig    :so ~/.config/nvim/init.lua
    command! -nargs=? MVSessionLoad     :lua SessionLoad('<args>')
    command! -nargs=? MVSessionSave     :lua SessionSave('<args>')
    command! -nargs=0 MVSessionRestore  :lua SessionRestore()
    command! -nargs=0 MVNoneBg          :lua NoneBg()
]]

--[[ #colorscheme ]] ------------------------------------------------------------
-- Applied last: every plugin setup() above must run before the theme loads.
vim.cmd("colorscheme " .. colorscheme)
-- NoneBg()
