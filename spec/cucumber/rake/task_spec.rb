# frozen_string_literal: true

require 'spec_helper'
require 'cucumber/rake/task'
require 'rake'

module Cucumber
  module Rake
    RSpec.describe Task do
      subject(:task) { described_class.new }

      describe '#task_name' do
        it 'can be read' do
          expect(task.task_name).to eq('cucumber')
        end
      end

      describe '#task_name=' do
        it { is_expected.not_to respond_to(:task_name=) }
      end

      describe '#cucumber_opts' do
        before { task.cucumber_opts = opts }

        context 'when set via array' do
          let(:opts) { %w[foo bar] }

          it { expect(task.cucumber_opts).to be opts }
        end

        context 'when set via string' do
          let(:opts) { 'foo=bar' }

          it { expect(task.cucumber_opts).to eq %w[foo=bar] }
        end

        context 'when set via space-delimited string' do
          let(:opts) { 'foo bar' }

          it { expect(task.cucumber_opts).to eq %w[foo bar] }

          it 'emits a warning to suggest using arrays rather than string' do
            expect { task.cucumber_opts = opts }.to output(
              a_string_including(
                'WARNING: consider using an array rather than a space-delimited string with cucumber_opts to avoid undesired behavior.'
              )
            ).to_stderr
          end
        end
      end

      describe '#cucumber_opts_with_profile' do
        before do
          task.cucumber_opts = opts
          task.profile = profile
        end

        context 'with cucumber_opts' do
          let(:opts) { %w[foo bar] }

          context 'without profile' do
            let(:profile) { nil }

            it 'returns just cucumber_opts' do
              expect(task.cucumber_opts_with_profile).to be opts
            end
          end

          context 'with profile' do
            let(:profile) { 'fancy' }

            it 'combines opts and profile into an array, prepending --profile option' do
              expect(task.cucumber_opts_with_profile).to eq %w[foo bar --profile fancy]
            end
          end

          context 'with multiple profiles' do
            let(:profile) { %w[fancy pants] }

            it 'combines opts and each profile into an array, prepending --profile option' do
              expect(task.cucumber_opts_with_profile).to eq %w[foo bar --profile fancy --profile pants]
            end
          end
        end

        context 'without cucumber_opts' do
          let(:opts) { nil }

          context 'without profile' do
            let(:profile) { nil }

            it { expect(task.cucumber_opts_with_profile).to eq [] }
          end

          context 'with profile' do
            let(:profile) { 'fancy' }

            it 'combines opts and profile into an array, prepending --profile option' do
              expect(task.cucumber_opts_with_profile).to eq %w[--profile fancy]
            end
          end

          context 'with multiple profiles' do
            let(:profile) { %w[fancy pants] }

            it 'combines opts and each profile into an array, prepending --profile option' do
              expect(task.cucumber_opts_with_profile).to eq %w[--profile fancy --profile pants]
            end
          end
        end
      end
    end
  end
end
