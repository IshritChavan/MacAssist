return function(ctx)
  return {
    id = "toggleStageManager",
    title = "Stage Manager toggle",
    hotkey = { {"cmd", "alt"}, "s" },
    enabledByDefault = true,
    action = function() ctx.stageManager.toggle() end,
  }
end
