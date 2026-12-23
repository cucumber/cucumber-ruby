# frozen_string_literal: true

require 'spec_helper'
require 'cucumber/messages/helpers/id_generator'

RSpec.shared_examples 'events are fired when applying hooks' do
  let(:id_generator) { Cucumber::Messages::Helpers::IdGenerator::Incrementing.new }
  let(:scenario) { double }
  let(:event_bus) { double }
  let(:hooks) { [hook] }
  let(:hook) { double }
  let(:test_case) { double }

  before do
    allow(test_case).to receive(:with_steps)
    allow(test_case).to receive(:test_steps).and_return([])
    allow(hook).to receive(:location)
    allow(event_bus).to receive(:hook_test_step_created)
  end

  it 'fires a :hook_test_step_created event for each created step' do
    expect(event_bus).to receive(:hook_test_step_created)

    subject.apply_to(test_case)
  end

  context 'when multiple hooks are applied' do
    let(:hooks) { [hook, hook, hook] }

    it 'fires a :hook_test_step_created event for each step' do
      expect(event_bus).to receive(:hook_test_step_created).exactly(3).times

      subject.apply_to(test_case)
    end
  end
end
