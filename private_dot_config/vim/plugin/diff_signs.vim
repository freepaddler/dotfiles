" Show native vimdiff changes in the existing sign column.
if !has('diff') || !has('timers') || !exists('*sign_placelist') || !exists('*win_execute')
    finish
endif

sign define VimDiffAdded   text=+ texthl=DiffAdd
sign define VimDiffChanged text=│ texthl=DiffChange
sign define VimDiffDeleted text=− texthl=DiffDelete

function! s:PlaceSigns() abort
    let signs = []
    let buf = bufnr('%')
    let last = line('$')
    let added = hlID('DiffAdd')
    let trailing = diff_filler(last + 1)
    for lnum in range(1, last)
        let hl = diff_hlID(lnum, 1)
        " Filler has no buffer line. Mark the following line, or the last at EOF.
        if diff_filler(lnum) || (lnum == last && trailing)
            let name = 'VimDiffDeleted'
        elseif hl == added
            let name = 'VimDiffAdded'
        elseif hl
            let name = 'VimDiffChanged'
        else
            continue
        endif
        call add(signs, {'group': 'VimDiffGutter', 'id': lnum, 'lnum': lnum,
                    \ 'buffer': buf, 'name': name, 'priority': 5})
    endfor
    call sign_placelist(signs)
endfunction

let s:timer = -1
function! s:Refresh(timer) abort
    try
        call sign_unplace('VimDiffGutter')
        for win in gettabinfo(tabpagenr())[0].windows
            if getwinvar(win, '&diff')
                call win_execute(win, 'call ' . expand('<SID>') . 'PlaceSigns()')
            endif
        endfor
    finally
        let s:timer = -1
    endtry
endfunction

" A diff can update several windows together. Refresh after the layout settles.
function! s:QueueRefresh() abort
    if s:timer == -1
        let s:timer = timer_start(0, function('s:Refresh'))
    endif
endfunction

augroup VimDiffGutter
    autocmd!
    autocmd DiffUpdated,TabEnter * call <SID>QueueRefresh()
    autocmd BufWinEnter,BufWinLeave * if &diff | call <SID>QueueRefresh() | endif
    autocmd OptionSet diff call <SID>QueueRefresh()
augroup END
