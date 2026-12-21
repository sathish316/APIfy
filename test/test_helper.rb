ENV['RACK_ENV'] = 'test'
# Point Mongoid at an address with nothing listening, so a test that reaches
# the database fails fast instead of hanging. Tests stub database calls.
ENV['MONGODB_URI'] = 'mongodb://127.0.0.1:1/apify_test?serverSelectionTimeoutMS=100&connectTimeoutMS=100'

require 'minitest/autorun'
require 'rack/test'
require 'socket'
require_relative '../app'

Mongo::Logger.logger.level = Logger::FATAL

module Stubs
  # Replaces a method on one object for the duration of the block.
  def stub_method(object, name, callable)
    original = object.method(name)
    silence_warnings { object.singleton_class.send(:define_method, name, &callable) }
    yield
  ensure
    silence_warnings { object.singleton_class.send(:define_method, name, original) }
  end
end

# Serves fixed HTML on a local port, for scraping tests.
class FakeSite
  attr_reader :url

  def initialize(html)
    @html = html
    @server = TCPServer.new('127.0.0.1', 0)
    @url = "http://127.0.0.1:#{@server.addr[1]}/page"
    @thread = Thread.new { serve }
  end

  def stop
    @thread.kill
    @server.close
  end

  private

  def serve
    loop do
      client = @server.accept
      while (line = client.gets) && line != "\r\n"; end
      client.write "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: #{@html.bytesize}\r\nConnection: close\r\n\r\n#{@html}"
      client.close
    end
  end
end

# Stand-in for a paginated Mongoid criteria in the listing page.
class FakePage < Array
  include Kaminari::PageScopeMethods
  def initialize(items, page = 1, per = 20)
    super(items)
    @page, @per = page, per
  end
  def per(_n) = self
  def catalog(_c) = self
  def asc(_f) = self
  def limit_value = @per
  def offset_value = (@page - 1) * @per
  def total_count = size
  def current_page = @page
  def total_pages = [(size.to_f / @per).ceil, 1].max
end
