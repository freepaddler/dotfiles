" deafaults (no colorsheme)
hi LineNr ctermfg=darkgray

if has('termguicolors')
  set termguicolors
endif

" colorscheme
colorscheme nord
hi ColorColumn ctermbg=black

" transparent background
function! s:ForceTransparentBG() abort
    highlight! Normal     guibg=NONE ctermbg=NONE
    highlight! SignColumn guibg=NONE ctermbg=NONE
    highlight! LineNr     guibg=NONE ctermbg=NONE
endfunction

augroup AlwaysTransparentBG
  autocmd!
  " Run once after startup (whatever colorscheme is active)
  autocmd VimEnter *       call s:ForceTransparentBG()
  " Run again after ANY :colorscheme
  "autocmd ColorScheme *    call s:ForceTransparentBG()
augroup END

set cursorline          " higlight current line
set number              " line numbering
set relativenumber      " relative numbers
set colorcolumn=81      " higlight column 81
set signcolumn=yes      " always who sign column

" Steady bar in Insert and block on return to Normal in xterm-compatible terminals.
if !has('gui_running') && &term =~# '^\%(xterm\|screen\|tmux\|alacritty\|foot\|ghostty\)'
    let &t_SI = "\e[6 q"
    let &t_EI = "\e[2 q"
endif

" statusline
if has('statusline')
    set laststatus=2        " statusline show always
    "let g:lightline = {
    "      \ 'colorscheme': 'nord',
    "      \ 'separator': { 'left': '', 'right': '' },
    "      \ 'subseparator': { 'left': '', 'right': '' },
    "      \ 'component_function': {
    "      \     'relmod': 'RelativeModifiedTime',
    "      \     'fullpathtrunc': 'TruncateFullPath',
    "      \     'remotehost': 'RemoteHost'
    "      \ },
    "      \ 'active': {
    "      \     'left': [ [ 'mode', 'paste' ], [ 'remotehost' ],
    "      \               [ 'readonly', 'fullpathtrunc', 'modified', 'relmod' ] ]
    "
    "      \ }
    "      \ }
    set noshowmode
    let g:lightline = {
          \ 'colorscheme': 'nord',
          \ 'component_function': {
          \     'relmod': 'RelativeModifiedTime',
          \     'fullpathtrunc': 'TruncateFullPath',
          \     'remotehost': 'RemoteHost'
          \ },
          \ 'active': {
          \     'left': [ [ 'mode', 'paste' ], [ 'remotehost' ],
          \               [ 'readonly', 'fullpathtrunc', 'modified', 'relmod' ] ]
          \ }
          \ }
endif

" mouse
if has('mouse')
    set ttymouse=sgr
    set mouse=
endif

" reload
set lz                  " lazy redraw
set autoread            " reload if changed out of vim, and no local changes
au CursorHold,CursorHoldI * checktime " reload on cursor hold/invoke default 4s

" command mode
set wildmenu            " visual autocomplete for command menu
set showcmd             " display incomplete commands

" split
set splitright          " vsplit always right
set splitbelow          " split always down

" search
set hlsearch            " last search
set incsearch           " incremental
set ignorecase          " case insensitive
set smartcase           " case sensitive if uppercase input
