local hyper = { "cmd", "ctrl", "alt", "shift" }

local apps = {
  [","] = "System Settings",
  [";"] = "DataGrip",
  c = "Calculator",
  e = "Microsoft Excel",
  f = "Figma",
  h = "Finder",
  j = "Firefox",
  k = "Ghostty",
  l = "Claude",
  m = "Mail",
  n = "Microsoft OneNote",
  o = "Obsidian",
  p = "Preview",
  s = "Spotify",
  t = "Toggl Track",
  v = "Surfshark",
}

local folders = {
  d = "~/Dev",
  g = "~/Downloads",
  r = "~/OneDrive",
}

for key, app in pairs(apps) do
  hs.hotkey.bind(hyper, key, function()
    hs.application.launchOrFocus(app)
  end)
end

for key, folder in pairs(folders) do
  hs.hotkey.bind(hyper, key, function()
    hs.open(hs.fs.pathToAbsolute(folder))
  end)
end
