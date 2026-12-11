return function(ctx)
  return {
    id = "toggleStageManager",
    category = "Windows",
    title = "Stage Manager toggle",
    description = "Turns Stage Manager on or off.",
    hotkey = { {"cmd", "alt"}, "s" },
    enabledByDefault = true,
    action = function() ctx.stageManager.toggle() end,
  }
end
