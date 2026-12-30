# frozen_string_literal: true

require 'spec_helper'
require 'cucumber/glue/invoke_in_world'

module Cucumber
  module Glue
    RSpec.describe InvokeInWorld do
      describe '.replace_instance_exec_invocation_line!' do
        let(:invocation_line) { 'invoke_in_world.rb:10:in instance_exec' }

        def replace(backtrace, pseudo_method)
          mutable = backtrace.map(&:dup)
          described_class.replace_instance_exec_invocation_line!(mutable, invocation_line, pseudo_method)
          mutable
        end

        it 'replaces the method label on a pre-3.4 style backtrace line' do
          backtrace = ["steps.rb:12:in `block in <top (required)>'", 'a.rb:1', 'b.rb:2', invocation_line, 'c.rb:3']

          expect(replace(backtrace, 'My step')).to eq(["steps.rb:12:in `My step'"])
        end

        it 'replaces the method label on a 3.4+ style backtrace line' do
          backtrace = ["steps.rb:12:in 'Foo.bar'", 'a.rb:1', 'b.rb:2', invocation_line, 'c.rb:3']

          expect(replace(backtrace, 'My step')).to eq(["steps.rb:12:in `My step'"])
        end

        it 'leaves the label alone when there is no pseudo method' do
          backtrace = ["steps.rb:12:in `block in <top (required)>'", 'a.rb:1', 'b.rb:2', invocation_line, 'c.rb:3']

          expect(replace(backtrace, nil)).to eq(["steps.rb:12:in `block in <top (required)>'"])
        end

        it 'does nothing when the invocation line is not in the backtrace' do
          backtrace = ["steps.rb:12:in `foo'"]

          expect(replace(backtrace, 'My step')).to eq(["steps.rb:12:in `foo'"])
        end
      end
    end
  end
end
