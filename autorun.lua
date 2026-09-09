-- requirements
-- ~~~~~~~~~~~~
-- local capi = {
--     screen = screen,
--     mouse = mouse,
--     client = client
-- }
local awful = require "awful"
local capi = Capi

-- autostart
-- ~~~~~~~~~

-- startup apps runner
local function run(command, pidof)
  local findme = command
  local firstspace = command:find(" ")
  if firstspace then
    findme = command:sub(0, firstspace - 1)
  end

  awful.spawn.easy_async_with_shell(string.format("pgrep -u $USER -x %s > /dev/null || (%s)", pidof or findme, command))
end


-- KDE Polkit authentication agent with run_once logic
-- This prevents multiple instances when reloading Awesome config
local function run_once(cmd)
  local findme = cmd
  local firstspace = cmd:find(" ")
  if firstspace then
    findme = cmd:sub(0, firstspace - 1)
  end

  awful.spawn.with_shell(string.format("pgrep -u $USER -x %s > /dev/null || (%s)", findme, cmd))
end

-- Start KDE polkit agent (required for GUI authentication like Pamac)
run_once("/usr/lib/polkit-kde-authentication-agent-1")

-- Lock screen before suspend / sleep
run_once("xss-lock --transfer-sleep-lock -- i3lock --nofork -c 000000")

local applications = {
  -- "nitrogen --restore", -- wallpaper
  "touchegg", -- Trackpad gestures,
  -- "signal-desktop",
  -- "brave-browser --profile-directory=Default --app-id=hpfldicfbfomlpcikngkocigghgafkph", -- Google Messages PWA
  -- "/usr/bin/Discord",
  -- "brave-browser --profile-directory=Default --app-id=agimnkijcaahngcdmfeangaknmldooml" -- YouTube PWA
  -- "feh --no-fehbg --bg-fill ~/Immagini/Arch/Arch-abstract2.jpg --bg-fill ~/Immagini/Arch/Arch-abstract1.jpg",
  -- "picom --config $HOME/.config/awesome/misc/picom/panthom.conf &",
  -- "$HOME/.conky/conky-startup.sh",
  -- "solaar --window=hide",
}

for _, prc in ipairs(applications) do
  run(prc)
end
-------------------------------------------------------------------------
-- only-one-time applications
local function run_once(command)
  local is_running = false -- flag is an instance is already running

  for _, c in ipairs(capi.client.get()) do
    if c.instance == "crx_hpfldicfbfomlpcikngkocigghgafkph" then
      is_running = true
    end
  end

  if is_running then return end -- TODO: apply focus

  awful.spawn.easy_async_with_shell(command)
end

local one_time_applications = {
  -- "dex $HOME/.local/share/brave-hpfldicfbfomlpcikngkocigghgafkph.desktop",
  -- "brave-browser --profile-directory=Default --app-id=agimnkijcaahngcdmfeangaknmldooml" -- YouTube PWA
  "brave-browser --profile-directory=Default --app-id=hpfldicfbfomlpcikngkocigghgafkph", -- Google Messages
}

-- for _, prc in ipairs(one_time_applications) do
--     run_once(prc)
-- end

-- awful.spawn.with_shell("~/.config/awesome/scripts/autorun.sh")
