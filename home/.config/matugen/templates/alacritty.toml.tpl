[colors.primary]
background = '{{colors.surface.default.hex}}'
foreground = '{{colors.on_surface.default.hex}}'

[colors.cursor]
text = '{{colors.surface.default.hex}}'
cursor = '{{colors.on_surface.default.hex}}'

[colors.vi_mode_cursor]
text = '{{colors.surface.default.hex}}'
cursor = '{{colors.primary.default.hex}}'

[colors.search.matches]
foreground = '{{colors.surface_variant.default.hex}}'
background = '{{colors.tertiary.default.hex}}'

[colors.search.focused_match]
foreground = '{{colors.surface_variant.default.hex}}'
background = '{{colors.primary.default.hex}}'

[colors.footer_bar]
foreground = '{{colors.surface_variant.default.hex}}'
background = '{{colors.on_surface.default.hex}}'

[colors.hints.start]
foreground = '{{colors.surface_variant.default.hex}}'
background = '{{colors.secondary.default.hex}}'

[colors.hints.end]
foreground = '{{colors.surface_variant.default.hex}}'
background = '{{colors.secondary.default.hex}}'

[colors.selection]
text = '{{colors.on_surface_variant.default.hex}}'
background = '{{colors.surface_variant.default.hex}}'

[colors.normal]
black   = '{{colors.surface_variant.default.hex}}'
red     = '{{colors.error.default.hex}}'
green   = '{{colors.primary.default.hex | lighten: -2.0}}'
yellow  = '{{colors.secondary.default.hex}}'
blue    = '{{colors.tertiary.default.hex}}'
magenta = '{{colors.secondary.default.hex | lighten: 10.0}}'
cyan    = '{{colors.tertiary.default.hex}}'
white   = '{{colors.on_surface_variant.default.hex}}'

[colors.bright]
black   = '{{colors.outline.default.hex}}'
red     = '{{colors.on_error_container.default.hex}}'
green   = '{{colors.primary.default.hex | lighten: 8.0}}'
yellow  = '{{colors.secondary.default.hex | lighten: 8.0}}'
blue    = '{{colors.tertiary.default.hex | lighten: 12.0}}'
magenta = '{{colors.primary_fixed.default.hex}}'
cyan    = '{{colors.tertiary.default.hex | lighten: 14.0}}'
white   = '{{colors.on_surface.default.hex}}'

[colors.dim]
black   = '{{colors.surface_variant.default.hex}}'
red     = '{{colors.error.default.hex}}'
green   = '{{colors.primary.default.hex | lighten: -2.0}}'
yellow  = '{{colors.secondary.default.hex}}'
blue    = '{{colors.tertiary.default.hex}}'
magenta = '{{colors.secondary.default.hex | lighten: 10.0}}'
cyan    = '{{colors.tertiary.default.hex}}'
white   = '{{colors.on_surface_variant.default.hex}}'
