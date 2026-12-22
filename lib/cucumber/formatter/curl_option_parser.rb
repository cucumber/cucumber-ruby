# frozen_string_literal: true

require 'shellwords'

module Cucumber
  module Formatter
    class CurlOptionParser
      class << self
        def parse(options)
          args = Shellwords.split(options)
          http_method = 'PUT'
          headers = {}
          url = nil

          until args.empty?
            arg = args.shift
            case arg
            when '-X', '--request' then http_method = remove_arg_for(args, arg)
            when '-H' then headers = headers.merge(parse_header(remove_arg_for(args, arg)))
            else url = next_url(options, url, arg)
            end
          end
          raise StandardError, "#{options} was not a valid curl command" unless url

          [url, http_method, headers]
        end

        private

        def next_url(options, url, arg)
          raise StandardError, "#{options} was not a valid curl command. Can't set url to #{arg} it is already set to #{url}" if url

          arg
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
end
