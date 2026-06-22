# frozen_string_literal: true

# Modern, dependency-light reimplementation of the parts of the legacy
# `scrapify` gem (0.0.9) that APIfy relies on. It keeps the original
# public API (`Scrapify::Scraper` and `Scrapify::Base`) so that
# `models/resource.rb` and the files in `examples/` keep working unchanged,
# but it is built on a current Nokogiri and plain Net::HTTP with sane
# defaults (redirect following + a User-Agent) and no dependency on the
# unmaintained upstream gem.

require 'net/http'
require 'uri'
require 'openssl'
require 'json'
require 'nokogiri'
require 'active_support/core_ext/hash/keys'

module Scrapify
  class AttributeDoesNotExist < StandardError
    def initialize(attributes)
      super("The following attributes do not exist: #{Array(attributes).join(', ')}")
    end
  end

  # Declarative DSL mixin. Including classes describe a page (`html`), the
  # attributes to extract (`attribute`) and the unique key (`key`), and then
  # query records via `all`/`first`/`last`/`find`/`where`/`count`.
  module Base
    def self.included(klass)
      klass.extend(ClassMethods)
    end

    attr_reader :attributes

    def initialize(attributes)
      @attributes = attributes
    end

    def method_missing(method, *args, &block)
      return @attributes[method] if @attributes.key?(method)

      super
    end

    def respond_to_missing?(method, include_private = false)
      @attributes.key?(method) || super
    end

    def to_json(*args)
      @attributes.to_json(*args)
    end

    module ClassMethods
      attr_accessor :scrapify_url, :scrapify_doc, :attribute_names

      def html(url)
        self.scrapify_url = url
        define_finders
      end

      def attribute(name, options = {}, &block)
        self.attribute_names ||= []
        self.attribute_names << name

        options = options.symbolize_keys
        parser = options[:xpath] ? :xpath : :css
        selector = options[parser]
        matcher = options[:regex] ? /#{options[:regex]}/ : nil
        to_array = options[:array]

        define_singleton_method("#{name}_values") do
          self.scrapify_doc ||= parse_html
          scrapify_doc.public_send(parser, selector).map do |element|
            if block
              block.call(element)
            elsif matcher
              match_data = element.content.scan(matcher).map(&:first)
              to_array ? match_data : match_data.first
            else
              element.content.strip
            end
          end
        end
      end

      def key(attribute)
        define_singleton_method(:count) { public_send("#{attribute}_values").size }

        define_singleton_method(:find) do |key_value|
          index = public_send("#{attribute}_values").index(key_value)
          find_by_index(index)
        end
      end

      private

      def define_finders
        define_singleton_method(:all) { count.times.map { |index| find_by_index(index) } }
        define_singleton_method(:first) { find_by_index(0) }
        define_singleton_method(:last) { find_by_index(count - 1) }

        define_singleton_method(:find_by_index) do |index|
          return if index.nil? || index < 0

          attributes = attribute_names.to_h do |attribute|
            [attribute, public_send("#{attribute}_values")[index]]
          end
          new(attributes)
        end

        define_singleton_method(:where) do |conditions|
          conditions ||= {}
          missing = conditions.keys - attribute_names
          raise AttributeDoesNotExist, missing unless missing.empty?

          indices = conditions.map do |attribute, value|
            values = public_send("#{attribute}_values")
            values.each_index.select { |index| values[index] == value }
          end
          common_indices = indices.reduce { |a, b| a & b } || []
          common_indices.map { |index| find_by_index(index) }
        end
      end

      def parse_html
        doc = Nokogiri::HTML(html_content)
        doc.css('br').each { |br| br.replace("\n") }
        doc
      end

      def html_content
        fetch(scrapify_url)
      end

      def fetch(url, redirect_limit = 5)
        raise 'Too many HTTP redirects' if redirect_limit <= 0

        uri = URI.parse(url)
        http = Net::HTTP.new(uri.host, uri.port)
        if uri.scheme == 'https'
          http.use_ssl = true
          http.verify_mode = OpenSSL::SSL::VERIFY_NONE
        end

        request = Net::HTTP::Get.new(uri.request_uri)
        request['User-Agent'] =
          'Mozilla/5.0 (compatible; APIfy/1.0; +https://github.com/sathish316/APIfy)'
        response = http.request(request)

        case response
        when Net::HTTPRedirection
          fetch(URI.join(url, response['location']).to_s, redirect_limit - 1)
        else
          response.body
        end
      end
    end
  end

  # Runtime scraper used by APIfy: builds an anonymous class that includes
  # `Scrapify::Base` from a url, a key attribute name and a hash of
  # attribute => selector options (optionally carrying a `:block`).
  class Scraper
    def initialize(url, key_attr, attributes)
      @scraper = Class.new
      @scraper.include(Scrapify::Base)
      @scraper.html(url)
      @scraper.key(key_attr.to_sym)

      attributes.symbolize_keys.each do |attr, options|
        options = options.symbolize_keys
        custom_block = options.delete(:block)
        @scraper.attribute(attr, options, &custom_block)
      end
    end

    def method_missing(method, *args, &block)
      return @scraper.send(method, *args, &block) if @scraper.respond_to?(method)

      super
    end

    def respond_to_missing?(method, include_private = false)
      @scraper.respond_to?(method, include_private) || super
    end
  end
end
