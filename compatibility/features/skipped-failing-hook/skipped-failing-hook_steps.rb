# frozen_string_literal: true

Given('a step that skips') do
  skip_this_scenario('')
end

After do
  raise 'whoops'
end
