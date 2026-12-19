" =========================
" Core
" =========================
set nocompatible

if has("termguicolors")
  set termguicolors
endif

syntax on
set showcmd
set number relativenumber
set nowrap
set hlsearch
set tabstop=2
set shiftwidth=2
set expandtab
filetype plugin indent on

" =========================
" Load colorscheme
" =========================
colorscheme codeblocks-light

" =========================
" C-specific tuning
" =========================
let g:c_syntax_for_h = 1

" =========================
" Code Formatting 
" =========================
function! FormatBuffer()
    if &l:equalprg == ''
        echoerr "No external formatter set for this filetype"
        return
    endif

    let view = winsaveview()
    let original_line_count = line('$')

    let input = join(getline(1, '$'), "\n") . "\n"

    " Capture both stdout and stderr.
    let output = systemlist(&l:equalprg . ' 2>&1', input)
    let status = v:shell_error

    if status != 0
        " Convert Verible diagnostics into Vim quickfix entries.
        let filename = expand('%:p')
        let diagnostics = map(copy(output),
            \ {_, line -> substitute(line, '^<stdin>:', filename . ':', '')})

        call setqflist([], 'r', {
            \ 'title': 'Verible formatting errors',
            \ 'lines': diagnostics,
            \ 'efm': '%f:%l:%c: %m'
            \ })

        if !empty(getqflist())
            copen
            echohl ErrorMsg
            echomsg "Verible formatting failed. See quickfix list."
            echohl None
        else
            echoerr "Verible formatting failed. " . join(output, ' ')
        endif

        return
    endif

    if empty(output)
        let output = ['']
    endif

    call setline(1, output)

    if original_line_count > len(output)
        call deletebufline(bufnr('%'), len(output) + 1, '$')
    endif

    call winrestview(view)
endfunction

augroup format_on_save
    autocmd!
    autocmd FileType python setlocal equalprg=/usr/bin/autopep8\ -
    autocmd FileType c,cpp setlocal equalprg=clang-format
    autocmd FileType verilog,systemverilog setlocal equalprg=verible-verilog-format\ --failsafe_success=false\ -
    autocmd BufWritePre *.py,*.c,*.cpp,*.h,*.hpp,*v,*sv call FormatBuffer()
augroup END

" =========================
" Automatically insert closing brackets  
" =========================
inoremap ( ()<left>
inoremap [ []<left>
inoremap { {}<left>
inoremap ( ()<left>
inoremap " ""<left>
inoremap ' ''<left>

" Automatically insert indent new line when pressing enter between braces {}
inoremap {<CR> {<CR>}<Esc>O
