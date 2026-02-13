class Microtaskrr < Formula
  desc "Mini-games that pop up while Claude Code thinks"
  homepage "https://github.com/whoisyurii/microtaskrr"
  version "0.1.0"
  license "MIT"

  on_arm do
    url "https://github.com/whoisyurii/microtaskrr/releases/download/v0.1.0/microtaskrr-aarch64-apple-darwin"
    sha256 "980f6dd4c471701d6c458371120f594c14939a35df8146c48d4509d53ea03e04"
  end

  on_intel do
    url "https://github.com/whoisyurii/microtaskrr/releases/download/v0.1.0/microtaskrr-x86_64-apple-darwin"
    sha256 "PLACEHOLDER"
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
