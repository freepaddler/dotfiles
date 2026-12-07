require('which-key').setup({
    preset = 'modern',
    filter = function(mapping)
        if vim.startswith(mapping.desc or '', 'Diff: ') then
            return vim.wo.diff and (mapping.mode ~= 'o' or vim.v.operator == 'd')
        end
        return true
    end,
    spec = {
        { '[c', desc = 'Diff: previous change' },
        { ']c', desc = 'Diff: next change' },
        { 'o', mode = 'o', desc = 'Diff: get block' },
        { 'p', mode = 'o', desc = 'Diff: put block' },
        { '<leader><Tab>', group = 'tabs' },
        { '<leader>b', group = 'buffers' },
        { '<leader>c', group = 'code / LSP' },
        { '<leader>d', group = 'debugger' },
        { '<leader>e', group = 'explorer' },
        { '<leader>f', group = 'find' },
        { '<leader>g', group = 'git' },
        { '<leader>gg', group = 'git pickers' },
        { '<leader>gm', group = 'git merge' },
        { '<leader>gr', group = 'git rebase' },
        { '<leader>r', group = 'run' },
        { '<leader>s', group = 'search' },
        { '<leader>t', group = 'tests' },
        { '<leader>u', group = 'UI toggles' },
        { '<leader>v', group = 'registers / void' },
        { '<leader>w', group = 'windows' },
        { '<leader>x', group = 'diagnostics / lists' },
    },
    win = {
        border = 'rounded',
    },
})
