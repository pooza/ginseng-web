module Ginseng
  module Web
    # ⚠ 判定そのもののテストは `ginseng-core` の `test/public_host_test.rb` にある (#141)。
    # ここでは「別名であること」と「既定の判定が core のものであること」だけを測る。
    # ⚠ 内部アドレスへ実際に接続しないことは `RSS20FeedRendererTest` が測っている。
    class PublicHostTest < Test::Unit::TestCase
      def test_alias_of_core
        assert_same(Ginseng::PublicHost, PublicHost)
      end

      # ⚠ 写しが戻ると、このテストは同じ名前の別物を見て落ちる。
      def test_renderer_uses_core_validator
        validator = RSS20FeedRenderer.new.send(:image_host_validator)

        assert_nil(validator.call('127.0.0.1'))
        assert_same(Ginseng::PublicHost, validator.binding.receiver)
      end
    end
  end
end
