# frozen_string_literal: true

require 'cucumber'
require 'cucumber/core/test/location'

module Cucumber
  class FileSpecs
    def initialize(file_specs)
      Cucumber.logger.debug("Features:\n")
      @file_specs = file_specs.map { |spec| FileSpec.new(spec) }
      Cucumber.logger.debug("\n")
    end

    def locations
      @file_specs.map(&:locations).flatten
    end

    def files
      @file_specs.map(&:file).uniq
    end

    class FileSpec
      def initialize(spec)
        @file, lines = file_and_lines(spec)
        Cucumber.logger.debug("  * #{@file}\n")
        @lines = lines.split(':').map { |line| Integer(line) }
      end

      attr_reader :file

      def locations
        return [Core::Test::Location.new(@file)] if @lines.empty?

        @lines.map { |line| Core::Test::Location.new(@file, line) }
      end

      private

      # Splits a trailing ':1:2:3' off the spec. This scans for the trailing run of digits and colons,
      # rather than using a backtracking regex, so that long uncontrolled input can't cause slow matching
      def file_and_lines(spec)
        trailing_start = (spec.rindex(/[^\d:]/) || -1) + 1
        colon = spec.index(':', trailing_start)
        return [spec, ''] if colon.nil? || colon == spec.length - 1

        [spec[0...colon], spec[(colon + 1)..]]
      end
    end
  end
end
