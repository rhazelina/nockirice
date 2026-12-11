/**
 * @name Noctalia (wallpaper palette)
 * @description Warna Vesktop mengikuti palette wallpaper aktif dari Noctalia.
 *              Digenerate oleh noctalia — jangan diedit manual.
 *              Sumber: ~/.config/noctalia/templates/vesktop.css
 */

/* system24 reads these custom properties, so overriding them here is enough. */
:root,
.theme-dark,
.theme-light {
    /* text */
    --text-1: {{colors.on_surface.default.hex}};
    --text-2: {{colors.on_surface.default.hex}};
    --text-3: {{colors.on_surface_variant.default.hex}};
    --text-4: {{colors.on_surface_variant.default.hex}};
    --text-5: {{colors.outline.default.hex}};

    /* backgrounds */
    --bg-1: {{colors.surface_variant.default.hex}};
    --bg-2: {{colors.surface_variant.default.hex}};
    --bg-3: {{colors.surface_variant.default.hex}};
    --bg-4: {{colors.surface.default.hex}};
    --bg-floating: {{colors.surface_variant.default.hex}};

    /* states */
    --hover: {{colors.surface_variant.default.hex}};
    --active: {{colors.surface_variant.default.hex}};
    --active-2: {{colors.inverse_primary.default.hex}};
    --message-hover: {{colors.surface_container_high.default.hex}};

    /* accents */
    --accent-1: {{colors.primary.default.hex}};
    --accent-2: {{colors.primary.default.hex}};
    --accent-3: {{colors.primary.default.hex}};
    --accent-4: {{colors.primary.default.hex}};
    --accent-5: {{colors.primary.default.hex}};
    --accent-new: {{colors.error.default.hex}};

    /* status */
    --online: {{colors.primary.default.hex}};
    --dnd: {{colors.error.default.hex}};
    --idle: {{colors.tertiary.default.hex}};
    --streaming: {{colors.secondary.default.hex}};
    --offline: {{colors.outline.default.hex}};

    /* borders */
    --border-light: {{colors.outline.default.hex}};
    --border: {{colors.outline.default.hex}};
    --border-hover: {{colors.primary.default.hex}};
    --button-border: {{colors.outline.default.hex}};

    /* base palette mapped onto system24's five-step ramps */
    --red-1: {{colors.error.default.hex}};
    --red-2: {{colors.error.default.hex}};
    --red-3: {{colors.error.default.hex}};
    --red-4: {{colors.error.default.hex}};
    --red-5: {{colors.error.default.hex}};

    --green-1: {{colors.primary.default.hex}};
    --green-2: {{colors.primary.default.hex}};
    --green-3: {{colors.primary.default.hex}};
    --green-4: {{colors.primary.default.hex}};
    --green-5: {{colors.primary.default.hex}};

    --blue-1: {{colors.secondary.default.hex}};
    --blue-2: {{colors.secondary.default.hex}};
    --blue-3: {{colors.secondary.default.hex}};
    --blue-4: {{colors.secondary.default.hex}};
    --blue-5: {{colors.secondary.default.hex}};

    --yellow-1: {{colors.tertiary.default.hex}};
    --yellow-2: {{colors.tertiary.default.hex}};
    --yellow-3: {{colors.tertiary.default.hex}};
    --yellow-4: {{colors.tertiary.default.hex}};
    --yellow-5: {{colors.tertiary.default.hex}};

    --purple-1: {{colors.tertiary.default.hex}};
    --purple-2: {{colors.tertiary.default.hex}};
    --purple-3: {{colors.tertiary.default.hex}};
    --purple-4: {{colors.tertiary.default.hex}};
    --purple-5: {{colors.tertiary.default.hex}};

    /* Discord's own variables, for elements system24 does not cover */
    --background-primary: {{colors.surface.default.hex}};
    --background-secondary: {{colors.surface_container_high.default.hex}};
    --background-secondary-alt: {{colors.surface_variant.default.hex}};
    --background-tertiary: {{colors.surface_container_low.default.hex}};
    --background-accent: {{colors.primary.default.hex}};
    --background-floating: {{colors.surface_variant.default.hex}};
    --background-modifier-hover: {{colors.surface_variant.default.hex}};
    --background-modifier-active: {{colors.surface_variant.default.hex}};
    --background-modifier-selected: {{colors.surface_variant.default.hex}};
    --text-normal: {{colors.on_surface.default.hex}};
    --text-muted: {{colors.on_surface_variant.default.hex}};
    --text-link: {{colors.primary.default.hex}};
    --header-primary: {{colors.on_surface.default.hex}};
    --header-secondary: {{colors.on_surface_variant.default.hex}};
    --interactive-normal: {{colors.on_surface_variant.default.hex}};
    --interactive-hover: {{colors.on_surface.default.hex}};
    --interactive-active: {{colors.on_surface.default.hex}};
    --interactive-muted: {{colors.outline.default.hex}};
    --channeltextarea-background: {{colors.surface_variant.default.hex}};
    --brand-experiment: {{colors.primary.default.hex}};
    --brand-500: {{colors.primary.default.hex}};
    --scrollbar-thin-thumb: {{colors.outline.default.hex}};
    --scrollbar-auto-thumb: {{colors.outline.default.hex}};
    --scrollbar-auto-track: {{colors.surface_container_high.default.hex}};
}
