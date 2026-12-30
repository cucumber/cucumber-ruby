# frozen_string_literal: true

require 'cucumber/formatter/rerun'
require 'cucumber/core'
require 'cucumber/hooks'
require 'cucumber/core/gherkin/writer'
require 'support/standard_step_actions'
require 'cucumber/configuration'
require 'support/fake_objects'

module Cucumber
  module Formatter
    RSpec.describe Rerun do
      include Cucumber::Core::Gherkin::Writer
      include Cucumber::Core

      let(:config) { Cucumber::Configuration.new(out_stream: io) }
      let(:io) { StringIO.new }

      # after_test_case
      context 'when 2 scenarios fail in the same file' do
        it 'Prints the locations of the failed scenarios' do
          gherkin = gherkin('foo.feature') do
            feature do
              scenario do
                step 'failing'
              end

              scenario do
                step 'failing'
              end

              scenario do
                step 'passing'
              end
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [gherkin], [StandardStepActions.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus
          config.event_bus.test_run_finished

          expect(io.string).to eq 'foo.feature:3:6'
        end
      end

      context 'with failures in multiple files' do
        it 'prints the location of the failed scenarios in each file' do
          foo = gherkin('foo.feature') do
            feature do
              scenario do
                step 'failing'
              end

              scenario do
                step 'failing'
              end

              scenario do
                step 'passing'
              end
            end
          end

          bar = gherkin('bar.feature') do
            feature do
              scenario do
                step 'failing'
              end
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [foo, bar], [StandardStepActions.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus
          config.event_bus.test_run_finished

          expect(io.string).to eq "foo.feature:3:6\nbar.feature:3"
        end
      end

      context 'when there are no failing scenarios' do
        it 'prints nothing' do
          gherkin = gherkin('foo.feature') do
            feature do
              scenario do
                step 'passing'
              end
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [gherkin], [StandardStepActions.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus
          config.event_bus.test_run_finished

          expect(io.string).to eq('')
        end
      end

      context 'when an around hook fails but every step passes' do
        it 'prints the location of the failed scenario' do
          gherkin = gherkin('foo.feature') do
            feature do
              scenario do
                step 'passing'
              end
            end
          end

          failing_around_hook = Class.new(Cucumber::Core::Filter.new) do
            define_method(:test_case) do |test_case|
              hook = Cucumber::Hooks.around_hook do |run_scenario|
                run_scenario.call
                raise 'around hook failure'
              end
              test_case.with_around_hooks([hook]).describe_to(receiver)
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [gherkin], [StandardStepActions.new, failing_around_hook.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus
          config.event_bus.test_run_finished

          expect(io.string).to eq('foo.feature:3')
        end
      end

      context 'with a flaky scenario' do
        it 'prints nothing' do
          gherkin = gherkin('foo.feature') do
            feature do
              scenario do
                step 'flaky'
              end
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [gherkin], [FakeObjects::FlakyStepActions.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus

          config.event_bus.test_run_finished

          expect(io.string).to eq('')
        end

        it 'does not include the same failing scenario more than once' do
          gherkin = gherkin('foo.feature') do
            feature do
              scenario do
                step 'failing'
              end
            end
          end

          described_class.new(config)
          MessageBuilder.new(config)
          execute [gherkin, gherkin], [StandardStepActions.new, Filters::BroadcastTestRunStartedEvent.new(config), Filters::BroadcastTestCaseReadyEvent.new(config)], config.event_bus
          config.event_bus.test_run_finished

          expect(io.string).to eq('foo.feature:3')
        end
      end
    end
  end
end
