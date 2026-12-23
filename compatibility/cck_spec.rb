# frozen_string_literal: true

require_relative 'support/shared_examples'
require_relative 'support/cucumber/compatibility_kit'

require 'cucumber/compatibility_kit'

# This is the implementation of the CCK testing for cucumber-ruby
# It will run each example from the CCK that is of type "gherkin" (As "markdown" examples aren't implemented in ruby)
#
# All step definition and required supporting logic is contained here, the CCK gem proper contains the source of truth
# of the "golden" NDJSON files and attachments / miscellaneous files
RSpec.describe 'CCK', :cck do
  let(:cucumber_command) { 'bundle exec cucumber --publish-quiet --profile none --format message' }

  # CCK v26 conformance
  # OVERALL: 114 examples, 20 failures, 94 passed
  # SANITIZED: 75 examples, 0 failures, 75 passed

  items_to_fix =
    %w[
      test-run-exception
      hooks-skipped # Has an introduction of new message output from core
      skipped # Has an introduction of new message output from core
      hooks-conditional # Has an introduction of new exception output from core
      retry-pending # Has an introduction of new exception output from core
      pending # To be looked at once we have fixed up all other items
      undefined # To be looked at once we have fixed up all other items
      examples-tables-undefined # To be looked at once we have fixed up all other items
      retry-ambiguous # New exception/message keys from core 21
      ambiguous # New exception/message keys from core 21
      hooks-undefined # New exception/message keys from core 21
      unknown-parameter-type # New exception/message keys from core 21
      retry-undefined # New exception/message keys from core 21
    ]
  _failing, passing = Cucumber::CompatibilityKit.gherkin.partition { |name| items_to_fix.include?(name) }

  passing.each do |example_name|
    describe "'#{example_name}' example" do
      include_examples 'cucumber compatibility kit' do
        let(:example) { example_name }
        let(:extra_args) do
          if File.exist?("#{cck_path}/#{example}.arguments.txt")
            File.read("#{cck_path}/#{example}.arguments.txt").to_s
          else
            ''
          end
        end
        let(:support_code_path) { Cucumber::CompatibilityKit.supporting_code_for(example) }
        let(:messages) { `#{cucumber_command} --require #{support_code_path} #{cck_path} #{extra_args}` }
      end
    end
  end
end
