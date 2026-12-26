--- @since 25.5.31
--- @sync entry

local markers = {
  { '.git' },
  {
    'Cargo.toml',
    'go.mod',
    'meson.build',
    'CMakeLists.txt',
    'Makefile',
    'package.json',
    'flake.nix',
  },
}

local function find_root(start)
  for _, group in ipairs(markers) do
    local dir = start
    while dir do
      for _, name in ipairs(group) do
        local f = io.open(tostring(dir) .. '/' .. name, 'r')
        if f then
          f:close()
          return tostring(dir)
        end
      end
      dir = dir.parent
    end
  end
  return tostring(start)
end

local function entry(self)
  local h = cx.active.current.hovered
  if not h then
    return
  end

  if h.cha.is_dir then
    ya.emit('enter', {})
    return
  end

  if os.getenv('TMUX_PICKER') or not os.getenv('TMUX') then
    ya.emit('open', {})
    return
  end

  local file = ya.quote(tostring(h.url))
  local root = ya.quote(find_root(h.url.parent))

  local cmd = ya.quote('$EDITOR ' .. file)

  ya.emit('shell', {
    'pane=$(tmux new-window -P -F "#{pane_id}" -t =main: -c '
      .. root
      .. ') && tmux send-keys -t "$pane" '
      .. cmd
      .. ' Enter && tmux switch-client -t =main',
    orphan = true,
  })
end

return { entry = entry }
