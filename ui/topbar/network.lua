local capi = Capi
local setmetatable = setmetatable
local wibox = require("wibox")
local beautiful = require("theme.theme")
local network_service = require("services.network")
local humanizer = require("utils.humanizer")
local gtable = require("gears.table")
local capsule = require("widget.capsule")
local pango = require("utils.pango")
local css = require("utils.css")
local hui = require("utils.thickness")


local network_widget = { mt = {} }

local mb = 1000 * 1000
local max_download_speed = 1 * mb
local max_upload_speed = 1 * mb
local download_factor = 1
local upload_factor = 1

local speed_units = {
    space = pango.thin_space,
    { format = "%4.0f%s%s", text = "B/s ", to = 1000 },
    { format = "%4.2f%s%s", text = "kB/s", to = 1000 * 9.99, next = false },
    { format = "%4.1f%s%s", text = "kB/s", to = 1000 * 99.9, next = false },
    { format = "%4.0f%s%s", text = "kB/s", to = 1000 * 1000 },
    { format = "%4.2f%s%s", text = "MB/s", to = 1000 * 1000 * 9.99, next = false },
    { format = "%4.1f%s%s", text = "MB/s", to = 1000 * 1000 * 99.9, next = false },
    { format = "%4.0f%s%s", text = "MB/s", to = 1000 * 1000 * 1000 },
    { format = "%4.1f%s%s", text = "GB/s", to = 1000 * 1000 * 1000 * 1000 },
}

local styles = {
    connected = setmetatable({
    }, { __index = beautiful.capsule.styles.normal }),
    disconnected = setmetatable({
        text = "Disconnected",
        icon = "lan-disconnect",
    }, { __index = beautiful.capsule.styles.palette.yellow }),
    error = setmetatable({
        text = "Error",
        icon = "lan-disconnect",
    }, { __index = beautiful.capsule.styles.palette.red }),
    loading = setmetatable({
        text = "Loading",
        icon = "lan-pending",
    }, { __index = beautiful.capsule.styles.disabled }),
}

local function refresh_info(container_widget, style, text, icon)
    local text_widget = container_widget:get_children_by_id("text")[1]
    text = style.text or text or ""
    text_widget:set_markup(pango.span { fgcolor = style.fg, text })

    local icon_widget = container_widget:get_children_by_id("icon")[1]
    icon = style.icon or icon
    if icon then
        icon_widget:set_image(beautiful.icon(icon .. ".svg"))
    end
    icon_widget:set_stylesheet(css.style { path = { fill = style.fg } })
end

function network_widget:refresh()
    local status = network_service.status
    local widgets = self._private.widgets

    if status.success and status.connected then
        local style = styles.connected

        refresh_info(widgets.connected.children[1], style, humanizer.humanize_units(speed_units, status.download))
        refresh_info(widgets.connected.children[2], style, humanizer.humanize_units(speed_units, status.upload))

        self:apply_style(style)
        self:set_widget(widgets.connected)
    else
        local style = status.success == nil
            and styles.loading
            or (status.success and styles.disconnected or styles.error)

        refresh_info(widgets.disconnected, style)

        self:apply_style(style)
        self:set_widget(widgets.disconnected)
    end
end

function network_widget.new(wibar)
    local self = wibox.widget {
        widget = capsule,
        enable_overlay = false,
        margins = hui.new {
            top = beautiful.wibar.paddings.top,
            right = beautiful.capsule.default_style.margins.right,
            bottom = beautiful.wibar.paddings.bottom,
            left = beautiful.capsule.default_style.margins.left,
        },
    }

    gtable.crush(self, network_widget, true)

    self._private.wibar = wibar

    self._private.widgets = {
        connected = wibox.widget {
            layout = wibox.layout.fixed.horizontal,
            spacing = beautiful.capsule.item_spacing,
            wibox.widget {
                layout = wibox.layout.fixed.horizontal,
                spacing = beautiful.capsule.item_content_spacing,
                {
                    id = "icon",
                    widget = wibox.widget.imagebox,
                    resize = true,
                    image = beautiful.icon("download.svg"),
                },
                {
                    id = "text",
                    widget = wibox.widget.textbox,
                },
            },
            wibox.widget {
                layout = wibox.layout.fixed.horizontal,
                spacing = beautiful.capsule.item_content_spacing,
                {
                    id = "icon",
                    widget = wibox.widget.imagebox,
                    resize = true,
                    image = beautiful.icon("upload.svg"),
                },
                {
                    id = "text",
                    widget = wibox.widget.textbox,
                },
            },
        },
        disconnected = wibox.widget {
            layout = wibox.layout.fixed.horizontal,
            spacing = beautiful.capsule.item_content_spacing,
            {
                id = "icon",
                widget = wibox.widget.imagebox,
                resize = true,
            },
            {
                id = "text",
                widget = wibox.widget.textbox,
            },
        },
    }

    capi.awesome.connect_signal("network::updated", function() self:refresh() end)

    self:refresh()

    return self
end

function network_widget.mt:__call(...)
    return network_widget.new(...)
end

return setmetatable(network_widget, network_widget.mt)
