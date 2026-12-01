# frozen_string_literal: true

Given('a step') do
  # no-op
end

Given('a failing step') do
  raise 'whoops'
end

Given('a pending step') do
  pending('')
end

Given('a skipped step') do
  skip_this_scenario('')
end

Given(/^an ambiguous (.*?)$/) do |_arg1|
  # no-op
end

Given(/^(.*?) ambiguous step$/) do |_arg1|
  # no-op
end
