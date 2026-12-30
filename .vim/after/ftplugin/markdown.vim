"Easier reading: hide **, ` and link addresses, except on the cursor's line
setlocal conceallevel=2 concealcursor=

"Wrapped lines line up with their text, also in lists, without the >> sign
setlocal wrap linebreak breakindent showbreak=NONE breakindentopt=list:-1

"Move by screen line in long paragraphs (5j still counts real lines)
nnoremap <buffer> <expr> j v:count ? 'j' : 'gj'
nnoremap <buffer> <expr> k v:count ? 'k' : 'gk'

"Open as an outline: za opens a section, zR all, zM closes all
setlocal foldlevel=1

",m: the formatted page (glow) next to the text, or in a tab if the screen is
"narrow. Unsaved changes are included. q closes it.
nnoremap <buffer> <silent> <leader>m :call <SID>Glow()<CR>

if exists('*s:Glow')
    finish
endif

function! s:Glow() abort
    if !executable('glow')
        echo 'glow is not installed (github.com/charmbracelet/glow)'
        return
    endif
    let src = bufnr('%')
    execute &columns >= 140 ? 'rightbelow vertical new' : 'tabnew'
    let win = win_getid()
    call term_start(['glow', '-s', &background, '-w', min([winwidth(0) - 2, 120]), '-'], {
                \ 'curwin': 1, 'in_io': 'buffer', 'in_buf': src,
                \ 'term_name': 'glow ' . fnamemodify(bufname(src), ':t'),
                \ 'term_finish': 'open', 'term_opencmd': 'let g:_glow = %d',
                \ 'exit_cb': {job, status -> timer_start(50, {-> win_execute(win, 'normal! gg0')})},
                \ })
    setlocal bufhidden=wipe nonumber norelativenumber signcolumn=no
    nnoremap <buffer> <silent> q :close<CR>
endfunction
