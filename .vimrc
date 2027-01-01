""""""""""""""""""""""""""""""""""""""""""""""""""""
"
" Author     : Hoang Tran
" Version    : 1.5
" Last Change: Mon Oct 12 2026
"
""""""""""""""""""""""""""""""""""""""""""""""""""""

"Get out of VI's compatible mode..
set nocompatible
filetype off

"Sets how many lines of history VIM har to remember
set history=400

"Set to auto read when a file is changed from the outside
set autoread

"With a map leader it's possible to do extra key combinations
"like <leader>w saves the current file
let mapleader = ","
let g:mapleader = ","

nnoremap ; :

"Fast saving
nnoremap <leader>w :w!<cr>

"Fast editing of the .vimrc
nnoremap <leader>e :edit ~/.vimrc<cr>

"When vimrc is edited, reload it
augroup vimrc_reload
    autocmd!
    autocmd BufWritePost .vimrc source ~/.vimrc
augroup END

set showmode           "What is the mode?
set showcmd            "Show command
set ruler

set wildmenu           "Turn on wild menu
set wildcharm=<C-Z>    "Shortcut to open the wildmenu when you are in the command mode - it's similar to <C-D>

set linebreak          "If on Vim will wrap long lines at a character in 'breakat'
set showbreak=>>\      "identifier put in front of wrapped lines
set lazyredraw         "no readraw when running macros

"set mouse=n            "mouse only in normal mode support in vim

"Turn backup off
set nobackup
set nowritebackup
set noswapfile

set ffs=unix,dos,mac   "favorite filetypes

set hid                "Change buffer - without saving

"Showing matches
set showmatch
set matchtime=2

"highlight and increase search
set hlsearch
set incsearch
"Ignore case but smart
set ignorecase
set smartcase

"timeout
set timeoutlen=1000
set ttimeoutlen=0

syntax enable

" Bootstrap vim-plug on a new machine, then install any missing plugins
let s:plug_file = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug_file))
    silent execute '!curl -fLo ' . shellescape(s:plug_file) . ' --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
endif
autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
    \| PlugInstall --sync | source $MYVIMRC
    \| endif

call plug#begin('~/.vim/plugged')

"Plug 'OmniCppComplete'
"Plug 'The-NERD-tree'
Plug 'jlanzarotta/bufexplorer'
Plug 'ctrlpvim/ctrlp.vim'
Plug 'tpope/vim-fugitive'
Plug 'airblade/vim-gitgutter'
Plug 'morhetz/gruvbox'
Plug 'jremmen/vim-ripgrep'
Plug 'will133/vim-dirdiff'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'tmux-plugins/vim-tmux'
Plug 'rhysd/vim-clang-format'
Plug 'lervag/vimtex'
Plug 'ludovicchabant/vim-gutentags'
Plug 'prabirshrestha/vim-lsp'

call plug#end()

"Enable filetype plugin
filetype plugin indent on

set ai         "Auto indent
set si         "Smart indent
set cindent    "C-style indent

"Linux kernel coding style
set noexpandtab
set tabstop=8
set shiftwidth=8
set smarttab
"set textwidth=78     "screen in 80 columns wide, wrap at 78
set backspace=eol,start,indent
set formatoptions=tcqlron
set cinoptions=:0,l1,t0,g0

"set selectmode=mouse,key,cmd

set listchars=tab:\|\ ,trail:~,extends:>,precedes:<
"Remap VIM 0
nnoremap 0 ^

"make Y effect to end of line instead of whole line
nnoremap Y y$

"Moving by visible lines
nnoremap <Up> gk
nnoremap <Down> gj

nnoremap Q gq       "Never Ex mode
nnoremap gQ Q   "If you want Ex mode again

"Map space to / (search)
nnoremap <space> /
nnoremap <silent> <leader><cr> :noh<cr>

" highlight last inserted text
"nnoremap gV `[v`]

"Smart way to move btw. windows
"map <C-j> <C-W>j
"map <C-k> <C-W>k
"map <C-h> <C-W>h
"map <C-l> <C-W>l

" jk is escape
inoremap jk <ESC>

nnoremap <NL> i<cr><ESC>

"Close the current buffer
nnoremap <leader>bd :Bclose<cr>

"Close all the buffers
nnoremap <leader>ba :1,300 bd<cr>

nnoremap <leader>bn :bn<cr>
nnoremap <leader>bp :bp<cr>

"Use the arrows to something usefull
nnoremap <right> :bn<cr>
nnoremap <left> :bp<cr>

"Tab configuration
nnoremap <leader>tn :tabnew %<cr>
nnoremap <leader>te :tabedit
nnoremap <leader>tc :tabclose<cr>
nnoremap <leader>tm :tabmove

"When pressing <leader>cd switch to the directory of the open buffer
nnoremap <leader>cd :cd %:p:h<cr>
nnoremap <leader>lcd :lcd %:p:h<cr>

"Close and open quickfix quick
nnoremap <leader>cc :cclose<cr>
nnoremap <leader>co :copen<cr>

cnoremap sudow w !sudo tee % >/dev/null

" Use r for [right-angle braces] and a for <angle braces> like vim-surround
vnoremap ir i]
vnoremap ar a]
vnoremap ia i>
vnoremap aa a>
onoremap ir i]
onoremap ar a]
onoremap ia i>
onoremap aa a>

"autocmd BufEnter * if expand("%:p:h") !~ '^/tmp' | lcd %:p:h | endif

"Remember the cursor's last position after exit
augroup vimrc_cursor_restore
    autocmd!
    autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g`\"" | endif
augroup END

"always add the current file's directory to the path if not already there
augroup vimrc_buffer_path
    autocmd!
    autocmd BufRead *
            \ let s:tempPath=escape(escape(expand("%:p:h"), ' '), '\ ') |
            \ exec "set path-=".s:tempPath |
            \ exec "set path+=".s:tempPath
augroup END

command! Bclose call <SID>BufcloseCloseIt()
function! <SID>BufcloseCloseIt()
    let l:currentBufNum = bufnr("%")
    let l:alternateBufNum = bufnr("#")

    if buflisted(l:alternateBufNum)
        buffer #
    else
        bnext
    endif

    if bufnr("%") == l:currentBufNum
        new
    endif

    if buflisted(l:currentBufNum)
        execute("bdelete ".l:currentBufNum)
    endif
endfunction

"automatically leave insert mode after 'updatetime' milliseconds of inaction
augroup vimrc_insert_idle
    autocmd!
    autocmd CursorHoldI * stopinsert

"set 'updatetime' to 15 seconds when in insert mode
    autocmd InsertEnter * let updaterestore=&updatetime | set updatetime=15000
    autocmd InsertLeave * let &updatetime=updaterestore
augroup END

"delete trailing white space on save
func! DeleteTrailingWS()
    exe "normal mz"
    %s/\s\+$//ge
    exe "normal `z"
endfunc
augroup vimrc_file_cleanup
    autocmd!
    autocmd BufWrite *.py call DeleteTrailingWS()
    autocmd BufRead,BufNewFile *.txt setlocal ft=txt
augroup END

"replace multiple empty lines by single empty line.
func! ReplaceMultiEmptyLines()
    exe "normal mz"
    %s/\s\+$//ge
    %s/\n\{3,}/\r\r/ge
    exe "normal `z"
endfunc

"Specify the behavior when switching between buffers
"try
"    set switchbuf=usetab
"    set stal=2
"catch
"endtry

"Really useful!
"In visual mode when you press * or # to search for the current selection
vnoremap <silent> * :call VisualSearch('f')<CR>
vnoremap <silent> # :call VisualSearch('b')<CR>

vnoremap ,u :s/\<\@!\([A-Z]\)/\_\l\1/g<CR>gul

"When you press gv you vimgrep after the selected text
vnoremap <silent> gv :call VisualSearch('gv')<CR>
nnoremap <leader>g :vimgrep // **/*.<left><left><left><left><left><left><left>

function! CmdLine(str)
    exe "menu Foo.Bar :" . a:str
    emenu Foo.Bar
    unmenu Foo
endfunction

"From an idea by Michael Naumann
function! VisualSearch(direction) range
    let l:saved_reg = @"
    execute "normal! vgvy"

    let l:pattern = escape(@", '\\/.*$^~[]')
    let l:pattern = substitute(l:pattern, "\n$", "", "")

    if a:direction == 'b'
        execute "normal ?" . l:pattern . "^M"
    elseif a:direction == 'gv'
        call CmdLine("vimgrep " . '/'. l:pattern . '/' . ' **/*.')
    elseif a:direction == 'f'
        execute "normal /" . l:pattern . "^M"
    endif

    let @/ = l:pattern
    let @" = l:saved_reg
endfunction

"Quickly open a buffer for scripbble
nnoremap <leader>q :edit ~/buffer<cr>

set pastetoggle=<F10>

set background=dark
let g:airline_powerline_fonts=1
let g:gruvbox_contrast_dark='dark'
let g:gruvbox_transparent_bg=1
let g:gruvbox_termcolors=256
silent! colorscheme gruvbox

highlight clear SignColumn

"bufexplorer.vim stuff
let g:bufExplorerDefaultHelp=0
let g:bufExplorerShowRelativePath=1
"let g:bufExplorerSortBy = "name"

" Always show the airline bar
set laststatus=2
if !exists('g:airline_symbols')
    let g:airline_symbols = {}
endif
let g:airline#extensions#whitespace#enabled = 1
let g:airline#extensions#whitespace#checks = [ 'trailing' ]
let g:airline_powerline_fonts = 1
let g:airline_symbols.maxlinenr = 'Ξ'

"find recursively tags
set tags=./tags,./../tags,./*/tags,./.git/tags;

"Generate and update tags in the background as files are saved.
let g:gutentags_ctags_tagfile = '.git/tags'
" Only the repo's own files, new ones too, but nothing git ignores (build output)
let g:gutentags_file_list_command = {
    \ 'markers': {'.git': 'git ls-files --cached --others --exclude-standard'},
    \ }

function! InsertMagicHyphen(hyphen)
    let vpos = virtcol(".") - 2
    if vpos < 0
        return a:hyphen
    endif
    let line = getline(".")
    let char = strpart(line, vpos, 1)
    if char =~ '\w'
        if a:hyphen == "-"
            return "_"
        else
            return "-"
        endif
    else
        return a:hyphen
    endif
endfunction

"inoremap <expr> - InsertMagicHyphen("-")
"inoremap <expr> _ InsertMagicHyphen("_")

"Supertab literal
"let g:SuperTabMappingTabLiteral='<c-v>'

"Open ripgrep search
nnoremap <leader>a :Rg

"Ctrl-P stuff
let g:ctrlp_max_files = 20000
let g:ctrlp_max_depth = 10
let g:ctrlp_match_window = 'bottom,order:ttb'
let g:ctrlp_switch_buffer = 0
let g:ctrlp_working_path = 0
let g:ctrlp_user_command = ['.git', 'cd %s && git ls-files', 'rg --files --hidden -g "!.git" %s']

function! s:Shell(...)
    let curline=line ('.')
    if curline < 6
        let start=0
    else
        let start=curline-5
    endif
    let end=curline+15
    execute 'silent !clear'
    execute 'silent !echo -e "\n...\n"'
    execute 'silent !sed ' . start . ',' . end . '\!d %'
    execute 'silent !echo -e "\n...\n"'
    execute 'shell'
endfunction
command! Shell call s:Shell()

"macOS has one clipboard, no PRIMARY selection
let s:copy_primary    = has('mac') ? 'pbcopy'  : 'xsel -pi'
let s:copy_clipboard  = has('mac') ? 'pbcopy'  : 'xsel -bi'
let s:paste_primary   = has('mac') ? 'pbpaste' : 'xsel -po'
let s:paste_clipboard = has('mac') ? 'pbpaste' : 'xsel -bo'

function! Yank(...)
    if a:0
        let response = system(s:copy_primary, a:1)
    else
        let response = system(s:copy_primary, @")
    endif
endfunction

function! YankClip(...)
    if a:0
        let response = system(s:copy_clipboard, a:1)
    else
        let response = system(s:copy_clipboard, @")
    endif
endfunction

function! Paste(paste_before, use_primary)
    let at_q = @q
    if a:use_primary
        let @q = system(s:paste_primary)
    else
        let @q = system(s:paste_clipboard)
    endif
    if a:paste_before
        normal! "qP
    else
        normal! "qp
    endif
    let @q = at_q
endfunction

" This vim is built without +xterm_clipboard, so wire the "+ (CLIPBOARD) and
" "* (PRIMARY) registers to xsel through a clipboard provider (vim 9.2+).
" "+y / "*y / "+p / "*p then work like in any other X app.
if exists('v:clipproviders')
    function! s:XselCopy(reg, type, lines)
        let sel = a:reg ==# '+' ? '--clipboard' : '--primary'
        silent call system('xsel --input ' . sel, a:lines)
    endfunction
    function! s:XselPaste(reg)
        let sel = a:reg ==# '+' ? '--clipboard' : '--primary'
        silent let lines = systemlist('xsel --output ' . sel)
        return ['', lines]
    endfunction
    let v:clipproviders['xsel'] = {
        \ 'available': {-> !empty($DISPLAY) && executable('xsel')},
        \ 'copy':  {'+': function('s:XselCopy'),  '*': function('s:XselCopy')},
        \ 'paste': {'+': function('s:XselPaste'), '*': function('s:XselPaste')},
        \ }
    set clipmethod^=xsel
endif

xnoremap <silent> <leader>y y:call Yank()<cr>
xnoremap <silent> <leader>gy y:call YankClip()<cr>
nnoremap <silent> <leader>yy yy:call Yank()<cr>
nnoremap <silent> <leader>p :call Paste(0, 1)<cr>
nnoremap <silent> <leader>P :call Paste(1, 1)<cr>
nnoremap <silent> <leader>gp :call Paste(0, 0)<cr>
nnoremap <silent> <leader>gP :call Paste(1, 0)<cr>

"highlight DiffAdd cterm=none ctermfg=fg ctermbg=Blue gui=none guifg=fg guibg=Blue
"highlight DiffDelete cterm=none ctermfg=fg ctermbg=Blue gui=none guifg=fg guibg=Blue
"highlight DiffChange cterm=none ctermfg=fg ctermbg=Blue gui=none guifg=fg guibg=Blue
"highlight DiffText cterm=none ctermfg=bg ctermbg=White gui=none guifg=bg guibg=White
highlight Comment cterm=italic

"dirdiff
let g:DirDiffExcludes = "*.d,*.o,*.cmd,*.orig,*.mod,.*.swp"

"clang-format (vim-clang-format)
"Style always comes from the nearest .clang-format (~/.clang-format is the
"kernel style); with no .clang-format above the file, nothing is formatted.
let g:clang_format#detect_style_file = 1
let g:clang_format#enable_fallback_style = 0

"Format C/C++ on save:
"  - file tracked in git: only the lines changed vs the index/HEAD, so
"    saving in someone else's project never reformats code you didn't touch
"  - new/untracked file or not in git: the whole file
":ClangFormatOnSaveToggle or <leader>C turns it off/on; :ClangFormat and
"<leader>cf format by hand (whole file, or the visual selection).
let g:clang_format_on_save = 1

"Line ranges of the buffer that differ from the git index/HEAD version, or
"-1 when the file is not tracked by git.  (vim-clang-format's own
"get_git_diff drops the final newline, so it always flags the last line.)
function! s:GitChangedRanges(file) abort
    let git = 'git -C ' . shellescape(fnamemodify(a:file, ':h'))
    let rel = ':./' . fnamemodify(a:file, ':t')
    let orig = systemlist(git . ' show ' . shellescape(rel))
    if v:shell_error != 0
        return -1
    endif
    let tmp = tempname()
    call writefile(orig, tmp)
    "macOS's diff lacks the GNU options below: read the "@@ -1,2 +3,4 @@" lines
    if has('mac')
        let ranges = []
        for line in systemlist('diff -U0 ' . shellescape(tmp) . ' -', getline(1, '$') + [''])
            let m = matchlist(line, '^@@ -\S\+ +\(\d\+\),\?\(\d*\) @@')
            let n = empty(m) ? 0 : m[2] ==# '' ? 1 : str2nr(m[2])
            if n > 0
                call add(ranges, [str2nr(m[1]), m[1] + n - 1])
            endif
        endfor
        call delete(tmp)
        return ranges
    endif
    "each changed/added hunk prints "first-last;" in new-file line numbers
    let out = system('diff --old-group-format= --unchanged-group-format= ' .
                \ '--new-group-format="%dF-%dL;" --changed-group-format="%dF-%dL;" ' .
                \ shellescape(tmp) . ' -', getline(1, '$') + [''])
    call delete(tmp)
    return map(filter(split(out, ';'), 'v:val =~# ''^\d\+-\d\+$'''),
                \ 'map(split(v:val, "-"), "str2nr(v:val)")')
endfunction

function! s:ClangFormatOnSave() abort
    if !g:clang_format_on_save || clang_format#is_invalid()
        return
    endif
    let ranges = s:GitChangedRanges(expand('%:p'))
    if type(ranges) == v:t_number
        call clang_format#replace(1, line('$'))
    elseif !empty(ranges)
        call clang_format#replace_ranges(ranges)
    endif
endfunction

function! s:ClangFormatOnSaveToggle() abort
    let g:clang_format_on_save = !g:clang_format_on_save
    echo 'clang-format on save: ' . (g:clang_format_on_save ? 'on' : 'off')
endfunction
command! ClangFormatOnSaveToggle call s:ClangFormatOnSaveToggle()
nnoremap <leader>C :ClangFormatOnSaveToggle<CR>

augroup vimrc_clang_format
    autocmd!
    autocmd BufWritePre *.c,*.h,*.cc,*.cpp,*.cxx,*.hh,*.hpp,*.hxx
                \ if &ft =~# '^\(c\|cpp\)$' | call s:ClangFormatOnSave() | endif
    autocmd FileType c,cpp nnoremap <buffer> <leader>cf :<C-u>ClangFormat<CR>
    autocmd FileType c,cpp vnoremap <buffer> <leader>cf :ClangFormat<CR>
augroup END

let g:tex_flavor='latex'
let g:vimtex_view_method=has('mac') ? 'general' : 'zathura'
let g:vimtex_quickfix_mode=0
set conceallevel=1
let g:tex_conceal='abdmg'

"Markdown: fold by heading, colour code blocks (the rest is in .vim/after/ftplugin/markdown.vim)
let g:markdown_folding=1
let g:markdown_fenced_languages=['sh', 'bash=sh', 'shell=sh', 'c', 'cpp', 'python', 'json', 'yaml', 'tcl', 'dts', 'diff', 'make']

"vim-lsp with clangd (C/C++)
"clangd needs compile_commands.json at the project root:
"  kernel: make compile_commands.json  (or scripts/clang-tools/gen_compile_commands.py)
"  cmake : -DCMAKE_EXPORT_COMPILE_COMMANDS=ON,  make: bear -- make
"Add your cross toolchain path to --query-driver, e.g. /opt/*/bin/*-gcc
if executable('clangd')
    augroup vimrc_lsp_clangd
        autocmd!
        autocmd User lsp_setup call lsp#register_server({
                    \ 'name': 'clangd',
                    \ 'cmd': {server_info->['clangd',
                    \     '--background-index',
                    \     '--header-insertion=never',
                    \     '--query-driver=/usr/bin/*gcc,/usr/bin/*g++']},
                    \ 'allowlist': ['c', 'cpp', 'objc', 'objcpp'],
                    \ })
    augroup END
endif

function! s:on_lsp_buffer_enabled() abort
    setlocal omnifunc=lsp#complete      "complete with <C-x><C-o>
    setlocal signcolumn=yes
    nmap <buffer> gd <plug>(lsp-definition)
    nmap <buffer> gD <plug>(lsp-declaration)
    nmap <buffer> gr <plug>(lsp-references)
    nmap <buffer> gi <plug>(lsp-implementation)
    nmap <buffer> gt <plug>(lsp-type-definition)
    nmap <buffer> K <plug>(lsp-hover)
    nmap <buffer> <leader>rn <plug>(lsp-rename)
    nmap <buffer> <leader>ca <plug>(lsp-code-action)
    nmap <buffer> <leader>sh <plug>(lsp-switch-source-header)
    nmap <buffer> [g <plug>(lsp-previous-diagnostic)
    nmap <buffer> ]g <plug>(lsp-next-diagnostic)
    nmap <buffer> <leader>ld <plug>(lsp-document-diagnostics)
endfunction

augroup vimrc_lsp_install
    autocmd!
    autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END

let g:lsp_diagnostics_echo_cursor = 1     "show diagnostic for current line in the cmdline
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_document_highlight_enabled = 0
