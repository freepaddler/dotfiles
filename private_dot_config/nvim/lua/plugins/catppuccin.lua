require('catppuccin').setup({
    flavour = 'macchiato',
    transparent_background = not vim.g.neovide,
    custom_highlights = function(colors)
        local darken = require('catppuccin.utils.colors').darken
        return {
            StatusLine = { fg = colors.text, bg = colors.mantle },
            StatusLineNC = { fg = colors.overlay0, bg = colors.mantle },
            TabLine = { fg = colors.overlay0, bg = colors.mantle },
            TabLineFill = { bg = colors.mantle },
            TabLineSel = { fg = colors.text, bg = colors.surface0 },
            WinSeparator = { fg = colors.surface2 },
            VertSplit = { fg = colors.surface2 },
            DiffChange = { bg = darken(colors.yellow, 0.18, colors.base) },
            DiffText = { bg = darken(colors.yellow, 0.55, colors.base) },
            DiffChangeMarker = { fg = colors.yellow },
            DiffAddMarker = { fg = colors.green },
        }
    end,
    styles = {
        conditionals = {},
    },
    auto_integrations = true,
})
