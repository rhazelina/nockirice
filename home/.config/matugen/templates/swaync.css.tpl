@define-color surface_container {{colors.surface_container.default.hex}};
@define-color surface_container_high {{colors.surface_container_high.default.hex}};
@define-color surface_variant {{colors.surface_variant.default.hex}};
@define-color on_surface {{colors.on_surface.default.hex}};
@define-color on_surface_variant {{colors.on_surface_variant.default.hex}};
@define-color outline_variant {{colors.outline_variant.default.hex}};
@define-color primary {{colors.primary.default.hex}};
@define-color on_primary {{colors.on_primary.default.hex}};
@define-color primary_container {{colors.primary_container.default.hex}};
@define-color on_primary_container {{colors.on_primary_container.default.hex}};
@define-color error {{colors.error.default.hex}};
@define-color error_container {{colors.error_container.default.hex}};
@define-color on_error_container {{colors.on_error_container.default.hex}};

* {
    font-family: "MesloLGS Nerd Font Mono", "Noto Sans", sans-serif;
}

.notification {
    background: alpha(@surface_container_high, 0.97);
    border: 1px solid @outline_variant;
    border-radius: 14px;
    margin: 6px 8px;
    padding: 10px 12px;
    color: @on_surface;
}

.notification.critical {
    border-color: @error;
}

.summary {
    font-weight: bold;
    font-size: 14px;
    color: @on_surface;
}

.body {
    font-size: 12.5px;
    color: @on_surface_variant;
}

.close-button {
    background: @error_container;
    color: @on_error_container;
    border-radius: 12px;
    min-width: 22px;
    min-height: 22px;
    margin-right: 4px;
}

.notification-action {
    background: @primary_container;
    color: @on_primary_container;
    border-radius: 10px;
    margin: 4px 2px;
    padding: 4px 8px;
}

.notification-action:hover {
    background: @primary;
    color: @on_primary;
}

.control-center {
    background: alpha(@surface_container, 0.97);
    border: 1px solid @outline_variant;
    border-radius: 16px;
    color: @on_surface;
    padding: 10px;
}

.widget-title {
    font-size: 15px;
    font-weight: bold;
    color: @on_surface;
    margin: 2px 6px 10px;
}

.widget-title > button {
    background: @surface_variant;
    color: @on_surface;
    border-radius: 10px;
    padding: 4px 10px;
}

.widget-title > button:hover {
    background: @primary_container;
    color: @on_primary_container;
}

.widget-dnd {
    margin: 2px 6px 10px;
    color: @on_surface_variant;
}

.widget-dnd > switch {
    background: @surface_variant;
    border-radius: 12px;
}

.widget-dnd > switch:checked {
    background: @primary;
}

.widget-volume,
.widget-backlight {
    margin: 2px 6px;
    color: @on_surface_variant;
}

.notification-group-headers {
    font-weight: bold;
    color: @on_surface;
    margin: 6px 8px 2px;
}
