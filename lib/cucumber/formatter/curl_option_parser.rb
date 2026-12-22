# frozen_string_literal: true

require 'shellwords'

module Cucumber
  module Formatter
    class CurlOptionParser
      def self.parse(options)
        new(options).parse
      end

      def initialize(options)
        @options = options
        @headers = {}
        @http_method = 'PUT'
      end

      # NB: Calling parse twice on one instance will cause unexpected failures. This entire class should have a single instance
      # that is used and then fresh items passed in additionally
      def parse
        args = Shellwords.split(@options)

        until args.empty?
          arg = args.shift
          case arg
          when '-X', '--request' then @http_method = remove_arg_for(args, arg)
          when '-H' then @headers.merge!(parse_header(remove_arg_for(args, arg)))
          else assign_url(arg)
          end
        end
        raise StandardError, "#{@options} was not a valid curl command" unless @url

        [@url, @http_method, @headers]
      end

      private

      def assign_url(arg)
        raise StandardError, "#{@options} was not a valid curl command. Can't set url to #{arg} it is already set to #{@url}" if @url

        @url = arg
      end

      def parse_header(header_arg)
        parts = header_arg.split(':', 2)
        raise StandardError, "#{header_arg} was not a valid header" unless parts.length == 2

        { parts[0].strip => parts[1].strip }
      end

      def remove_arg_for(args, arg)
        return args.shift unless args.empty?

        raise StandardError, "Missing argument for #{arg}"
      end
    end
  end
end
