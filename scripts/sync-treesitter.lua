local sync = require 'config.treesitter-sync'
sync(function(task)
  return task:wait(300000)
end)
