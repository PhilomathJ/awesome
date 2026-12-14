-- DEPENDENCIES (feature flag "brightness_widget"): ddcutil

local config = require("rice.config")
if not config.features.brightness_widget then
    return
end

local ipairs = ipairs
local math = math
local string = string
local table = table
local tonumber = tonumber
local awful = require("awful")
local wibox = require("wibox")
local binding = require("core.binding")
local btn = binding.button
local beautiful = require("theme.theme")
local dpi = Dpi
local capsule = require("widget.capsule")
local gshape = require("gears.shape")
local gtable = require("gears.table")
local gtimer = require("gears.timer")
local hui = require("utils.thickness")
local mouse_helper = require("core.mouse")
local pango = require("utils.pango")
local css = require("utils.css")
local umath = require("utils.math")


local brightness_widget = { mt = {} }

local min_brightness = 0
local max_brightness = 100
local default_brightness = 50
local brightness_step = 5
local wheel_debounce_seconds = 0.2
local sleep_multiplier = "0.1"
local text_format = "%3d" .. pango.thin_space .. "%%"
local unknown_text = " --" .. pango.thin_space .. "%"
local style = beautiful.capsule.styles.normal

---@param brightness? number
---@return number
local function clamp(brightness)
    if not brightness then
        brightness = default_brightness
    end

    return umath.clamp(umath.round(brightness), min_brightness, max_brightness)
end

---@param raw_output string
---@return string[]
local function parse_buses(raw_output)
    local buses = {}
    for bus in string.gmatch(raw_output, "I2C bus:%s*/dev/i2c%-(%d+)") do
        buses[#buses + 1] = bus
    end
    return buses
end

---@param raw_output string
---@return number?
local function parse_average_brightness(raw_output)
    local total = 0
    local count = 0
    for current, max_val in string.gmatch(raw_output, "VCP 10 C (%d+) (%d+)") do
        local c = tonumber(current)
        local m = tonumber(max_val)
        if c and m and m > 0 then
            total = total + (c / m) * 100
            count = count + 1
        end
    end
    if count == 0 then
        return nil
    end
    return clamp(total / count)
end

function brightness_widget:refresh()
    local data = self._private.data

    local brightness_text = data.brightness and string.format(text_format, data.brightness) or unknown_text
    local text_widget = self:get_children_by_id("text")[1]
    text_widget:set_markup(brightness_text)

    local bar_widget = self:get_children_by_id("bar")[1]
    local bar_value = data.brightness
        and umath.translate(data.brightness, min_brightness, max_brightness, 0, 1)
        or 0
    bar_widget:set_value(bar_value)
end

function brightness_widget:update_local_only(brightness)
    self._private.data.brightness = clamp(brightness)
    self:refresh()
end

function brightness_widget:apply(brightness)
    brightness = clamp(brightness)

    if self._private.is_busy then
        self._private.pending_brightness = brightness
        return
    end

    if #self._private.buses == 0 then
        self._private.pending_brightness = brightness
        self:discover_buses()
        return
    end

    self._private.is_busy = true

    local parts = {}
    for _, bus in ipairs(self._private.buses) do
        parts[#parts + 1] = string.format(
            "ddcutil --bus %s --noverify --sleep-multiplier %s setvcp 10 %d &",
            bus,
            sleep_multiplier,
            brightness
        )
    end
    parts[#parts + 1] = "wait"

    awful.spawn.easy_async({ "sh", "-c", table.concat(parts, " ") }, function()
        self._private.is_busy = false
        local pending = self._private.pending_brightness
        if pending ~= nil then
            self._private.pending_brightness = nil
            self:apply(pending)
        end
    end)
end

function brightness_widget:read_current()
    if self._private.is_busy or #self._private.buses == 0 then
        return
    end

    self._private.is_busy = true

    local parts = {}
    for _, bus in ipairs(self._private.buses) do
        parts[#parts + 1] = string.format(
            "ddcutil --bus %s --terse --sleep-multiplier %s getvcp 10 &",
            bus,
            sleep_multiplier
        )
    end
    parts[#parts + 1] = "wait"

    awful.spawn.easy_async({ "sh", "-c", table.concat(parts, " ") }, function(stdout)
        self._private.is_busy = false

        local pending = self._private.pending_brightness
        if pending ~= nil then
            self._private.pending_brightness = nil
            self:apply(pending)
            return
        end

        if not self._private.user_interacted then
            local avg = parse_average_brightness(stdout or "")
            if avg then
                self:update_local_only(avg)
            end
        end
    end)
end

function brightness_widget:discover_buses()
    if self._private.is_discovering then
        return
    end
    self._private.is_discovering = true

    awful.spawn.easy_async({ "ddcutil", "detect", "--terse" }, function(stdout, _, exitreason, exitcode)
        self._private.is_discovering = false
        if exitreason == "exit" and exitcode == 0 then
            self._private.buses = parse_buses(stdout or "")
        end

        if #self._private.buses > 0 then
            local pending = self._private.pending_brightness
            if pending ~= nil then
                self._private.pending_brightness = nil
                self:apply(pending)
            else
                self:read_current()
            end
        end
    end)
end

function brightness_widget:update(brightness)
    self._private.user_interacted = true
    self._private.wheel_timer:stop()
    self:update_local_only(brightness)
    self:apply(self._private.data.brightness)
end

function brightness_widget.new(wibar, on_dashboard)
    local self = wibox.widget {
        widget = capsule,
        margins = not on_dashboard
            and hui.new {
                top = beautiful.wibar.paddings.top,
                right = beautiful.capsule.default_style.margins.right,
                bottom = beautiful.wibar.paddings.bottom,
                left = beautiful.capsule.default_style.margins.left,
            }
            or nil,
        {
            layout = wibox.layout.fixed.horizontal,
            spacing = beautiful.capsule.item_content_spacing,
            {
                id = "icon",
                widget = wibox.widget.imagebox,
                resize = true,
                image = beautiful.icon("brightness-6.svg"),
                stylesheet = css.style { path = { fill = style.fg } },
            },
            {
                id = "text",
                widget = wibox.widget.textbox,
            },
            {
                id = "bar_container",
                layout = wibox.container.place,
                valign = "center",
                {
                    id = "bar",
                    widget = wibox.widget.progressbar,
                    shape = function(cr, width, height) gshape.rounded_rect(cr, width, height, dpi(4)) end,
                    bar_shape = function(cr, width, height) gshape.rounded_rect(cr, width, height, dpi(4)) end,
                    forced_width = not on_dashboard and beautiful.capsule.bar_width,
                    forced_height = beautiful.capsule.bar_height,
                    color = style.fg,
                    background_color = beautiful.get_progressbar_bg(style.fg),
                },
            },
        },
    }

    gtable.crush(self, brightness_widget, true)

    self._private.data = {}
    self._private.wibar = wibar
    self._private.buses = {}
    self._private.is_busy = false
    self._private.is_discovering = false
    self._private.user_interacted = false
    self._private.pending_brightness = nil

    self._private.wheel_timer = gtimer {
        timeout = wheel_debounce_seconds,
        single_shot = true,
        callback = function()
            if self._private.data.brightness ~= nil then
                self:apply(self._private.data.brightness)
            end
        end,
    }

    self.buttons = binding.awful_buttons {
        binding.awful({}, btn.middle, function() self:update() end),
        binding.awful({}, {
            { trigger = btn.wheel_up, direction = 1 },
            { trigger = btn.wheel_down, direction = -1 },
        }, function(trigger)
            self._private.user_interacted = true
            local current = self._private.data.brightness or default_brightness
            self:update_local_only(current + (trigger.direction * brightness_step))
            self._private.wheel_timer:again()
        end),
    }

    mouse_helper.attach_slider {
        wibox = self._private.wibar,
        widget = self:get_children_by_id("bar_container")[1],
        minimum = min_brightness,
        maximum = max_brightness,
        update = function(brightness)
            self._private.user_interacted = true
            self._private.wheel_timer:stop()
            self:update_local_only(brightness)
        end,
        finish = function(brightness)
            self:update(brightness)
        end,
    }

    self:refresh()
    self:discover_buses()

    return self
end

function brightness_widget.mt:__call(...)
    return brightness_widget.new(...)
end

return setmetatable(brightness_widget, brightness_widget.mt)
