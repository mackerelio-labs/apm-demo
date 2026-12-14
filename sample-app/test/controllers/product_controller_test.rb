require "test_helper"
require "socket"

class ProductControllerTest < ActionDispatch::IntegrationTest
  test "upstream errors do not include the response body" do
    server = TCPServer.new("127.0.0.1", 0)
    original_host = ENV["PRODUCT_INFO_API_HOST"]
    original_port = ENV["PRODUCT_INFO_API_PORT"]
    ENV["PRODUCT_INFO_API_HOST"] = "127.0.0.1"
    ENV["PRODUCT_INFO_API_PORT"] = server.addr[1].to_s
    thread = Thread.new do
      client = server.accept
      while (line = client.gets) && line != "\r\n"
      end
      body = "sensitive upstream details"
      client.write "HTTP/1.1 502 Bad Gateway\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
      client.close
    end

    error = assert_raises(RuntimeError) { ProductsController.new.send(:fetch_product_info, 1) }
    assert_equal "Product info API error (502)", error.message
  ensure
    ENV["PRODUCT_INFO_API_HOST"] = original_host
    ENV["PRODUCT_INFO_API_PORT"] = original_port
    server&.close
    thread&.join
  end
end
