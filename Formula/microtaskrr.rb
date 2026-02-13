class Microtaskrr < Formula
  desc "Mini-games that pop up while Claude Code thinks"
  homepage "https://github.com/whoisyurii/microtaskrr"
  version "0.1.0"
  license "MIT"

  on_arm do
    url "https://github.com/whoisyurii/microtaskrr/releases/download/v0.1.0/microtaskrr-aarch64-apple-darwin"
    sha256 "2592559d717d4063d290fe0b348faaa3ee60f220973548965024a24241329a82"
  end

  on_intel do
    url "https://github.com/whoisyurii/microtaskrr/releases/download/v0.1.0/microtaskrr-x86_64-apple-darwin"
    sha256 "45d9413dcf5ae46d3259b6e461b4fc7a235485158d5a782f1d0dc09463ae7cff"
  end

  def install
    if Hardware::CPU.arm?
      bin.install "microtaskrr-aarch64-apple-darwin" => "microtaskrr"
    else
      bin.install "microtaskrr-x86_64-apple-darwin" => "microtaskrr"
    end
  end

  def post_install
    settings_path = File.expand_path("~/.claude/settings.json")
    bin_path = "#{HOMEBREW_PREFIX}/bin/microtaskrr"
    hook_cmd = "#{bin_path} show &"

    FileUtils.mkdir_p(File.dirname(settings_path))

    settings = if File.exist?(settings_path)
      JSON.parse(File.read(settings_path)) rescue {}
    else
      {}
    end

    hooks = settings["hooks"] ||= {}

    %w[UserPromptSubmit PreCompact].each do |event|
      entries = hooks[event] ||= []
      already_has = entries.any? do |entry|
        (entry["hooks"] || []).any? { |h| h["command"]&.include?(bin_path) }
      end
      unless already_has
        entries << {
          "matcher" => "",
          "hooks" => [{ "type" => "command", "command" => hook_cmd }]
        }
      end
    end

    File.write(settings_path, JSON.pretty_generate(settings) + "\n")
  end

  service do
    run [opt_bin/"microtaskrr"]
    keep_alive true
  end

  test do
    assert_predicate bin/"microtaskrr", :executable?
  end
end
