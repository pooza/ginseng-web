require 'yaml'
package = YAML.load_file(File.join(__dir__, 'config/lib.yaml'))['package']

Gem::Specification.new do |spec|
  spec.name = 'ginseng-web'
  spec.version = package['version']
  spec.authors = package['authors']
  spec.email = package['email']
  spec.summary = package['description']
  spec.description = package['description']
  spec.homepage = package['url']
  spec.license = package['license']
  spec.metadata['homepage_uri'] = package['url']
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.require_paths = ['lib']
  spec.required_ruby_version = '>=3.4'

  # ⚠⚠ **rack / rack-session / sinatra / tilt / puma はここから外した (#127)。**
  # lib/ がこの 5 つを一行も使っていない（`Ginseng::Web::Sinatra` を消した時点で使う理由が
  # 消えた）のに、**版を決めているのはここだった**という捻れを解いたもの。
  #
  # 🔴 **制約の正本は利用側の Gemfile へ移った。**2025-10 のトークン汚染事故
  # （rack 3.2.3 + Sinatra 4.2.0 で「他のユーザーのトークンで投稿が送信される」）は
  # ⚠⚠ **CVE も upstream の Issue も無く、原因も特定できていない**ため、advisory では
  # 版を判定できない。判定材料（リクエスト単位の同一性）を持つのは利用側だけ。
  #
  #   - 事故の正本: pooza/mulukhiya-toot-proxy の `docs/archive/postmortem-2025-10-rack32.md`
  #   - 現行の制約: pooza/mulukhiya-toot-proxy の `Gemfile`
  #     （`sinatra '~> 4.2.1'` / `rack '~> 3.2.5'`、由来と外す条件をコメントで持っている）
  #   - 経緯: pooza/mulukhiya-toot-proxy#4663（移管）/ #4508（上限が外れた回）/ #128（由来を書いた回）
  #
  # ⚠ **ここへ戻さないこと。**戻すと「版を決める場所」と「事故を再現しうる条件を検査できる場所」が
  # また分かれる。⚠ `config/lib.yaml` の `puma.port` は**設定の既定値**なので残してある
  # （gem の依存とは別物）。
  # 🔴 4 系列に分かれて修正されている（`< 4.0.3.1` / `= 4.0.4` / `>= 5.0.0, < 6.0.1.1` /
  # `>= 6.0.2, < 6.0.4`）ので、低い系列の修正版を床にすると**高い系列の未修正版が入る**。
  # ⚠ `ginseng-core` と同じ床。erb 6.0.4 の required_ruby_version は `>= 3.2` で、
  # この gem の `>=3.4` を満たす。
  spec.add_dependency 'erb', '>=6.0.4' # CVE-2026-41316
  spec.add_dependency 'rss'
  spec.add_dependency 'sassc'
  spec.add_dependency 'slim'
  # ⚠⚠ **`ginseng-core` の床は 7.2.0 (#141)。** `Ginseng::Web::PublicHost` は core の
  # `Ginseng::PublicHost`（2.1.0〜）の別名になった。床を 2.1.0 にしない理由は 2 つ。
  #   - validator が名前を引けないときに `GatewayError`（`rejection: :unresolvable_host`）を
  #     上げる振る舞いは 7.1.0 から（pooza/ginseng-core#695）。5.0.0 はこの振る舞いを約束する
  #   - 🔴 core 7.2.0 が `addressable >=2.10.0`（2.9.1 で直った GHSA 7 件・pooza/ginseng-core#774）と
  #     `httparty >=0.25.1`（別オリジンへ Cookie を送らない・CVE-2025-68696）へ床を上げた。
  #     `fetch_image` は core の `HTTP` を通るので、7.1.x を許すとこの 2 つが届かない
  # ⚠ `addressable` と `resolv` の床（CVE-2026-35611 / CVE-2026-80212 ほか）は、写しを消して
  # この gem が直接使わなくなったので外した。どちらも core 7.2.0 が同じ以上の床を持っている。
  # ⚠ CI は core の HEAD を測っている（`Gemfile` は ref なし）。床ちょうどの版は測っていない。
  # ⚠ それより前の床は 1.23.1（pooza/ginseng-style#120）で、理由は次のとおり（いまも成り立つ）。
  # フィードの描画は利用側の `http_class` を通り（#135 / #136）、`Ginseng::HTTP` はログのマスクを
  # 利用側の `config_class` から読む。core が既定の名前と設定を**合成**するようになったのは 1.23.1（pooza/ginseng-core#586）で、
  # それより古い core では、利用側が名前を列挙した時点で**既定の名前が落ちる**。
  # 🔴 床が無いと `bundle` は通ってしまい、ログに資格情報が出るまで分からない。
  # ⚠ **外してよい条件は無い。** 上げるのは、core の新しい口に乗ったとき。
  # 🔴 `ginseng-core` は rubygems.org に無い。**利用側の `Gemfile` に git の参照が要る**
  # （無ければ解決できずに止まる。いまの利用側は全員書いている）。
  spec.add_dependency 'ginseng-core', '>=7.2.0'
end
