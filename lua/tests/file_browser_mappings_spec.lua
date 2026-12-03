local telescope = require "telescope"
local pickers = require "telescope.pickers"

describe("file browser picker mappings", function()
  it("applies picker-local mappings before extension and Telescope defaults", function()
    local global_mapping = function() end
    local local_mapping = function() end
    local additional_mapping = function() end
    local overridden_default = function() end
    local attached_mapping = function() end

    telescope.setup {
      extensions = {
        file_browser = {
          mappings = { i = { ["<C-y>"] = global_mapping } },
        },
      },
    }
    telescope.load_extension "file_browser"

    local original_new = pickers.new
    local mapped = {}
    pickers.new = function(opts)
      opts.attach_mappings(1, function(mode, key, action)
        mapped[mode .. key] = action
      end)
      return { find = function() end }
    end

    local success, err = pcall(function()
      telescope.extensions.file_browser.file_browser {
        use_fd = false,
        git_status = false,
        mappings = {
          i = {
            ["<C-y>"] = local_mapping,
            ["<C-u>"] = additional_mapping,
            ["<C-h>"] = overridden_default,
          },
        },
        attach_mappings = function(_, map)
          map("i", "<C-s>", attached_mapping)
          return true
        end,
      }
    end)
    pickers.new = original_new
    assert.is_true(success, err)
    assert.equal(local_mapping, mapped["i<C-y>"])
    assert.equal(additional_mapping, mapped["i<C-u>"])
    assert.equal(overridden_default, mapped["i<C-h>"])
    assert.equal(attached_mapping, mapped["i<C-s>"])
  end)
end)
