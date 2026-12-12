module Ginseng
  module Web
    # 外部が決めた URL を取りにいくときの、**公開アドレスだけを通す** host_validator (#138)。
    #
    # ⚠⚠ **`ginseng-core` の `Ginseng::PublicHost` の別名 (#141)。** 判定の本体も、
    # 予約レンジの表も、テストもあちらにある。
    # 🔴 4.0.0 までは写しを持っていた。予約レンジの表は足されていく種類のもので、
    # **写しは必ずずれる**ので、core の床を上げて写しを消した。
    # ⚠ 名前は残す（利用側が `Ginseng::Web::PublicHost` で参照してよい）。
    PublicHost = Ginseng::PublicHost
  end
end
