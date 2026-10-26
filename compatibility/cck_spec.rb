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
  # OVERALL: 114 examples, 2 failures, 112 passed
  # SANITIZED: 111 examples, 0 failures, 111 passed

  # CCK v29 conformance
  # Iteration 1: 126 examples, 19 failures, 107 passed
  # SANITIZED: 102 examples, 0 failures, 102 passed

  items_to_fix =
    %w[
      test-run-exception
      skipped-failing-hook
      all-statuses
      attachments
      retry-pending
      skipped-exception
      pending
      pending-exception
      failedish-combinations
    ]
  _failing, passing = Cucumber::CompatibilityKit.gherkin.partition { |name| items_to_fix.include?(name) }

  %w[all-statuses retry-pending].each do |example_name|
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
