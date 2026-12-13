#!/usr/bin/env ruby
# frozen_string_literal: true

# Guards gallery anchors. Tilt 2.9+ compiles .html.erb with an engine that
# does not set __in_erb_template, and block `link_to` then drops its <a>
# while leaving the inner image in place. config.rb prefers Middleman's ERB
# template for html.erb; this fails the build if that regresses.

require "yaml"

root = File.expand_path("..", __dir__)
build = File.join(root, "build")

gallery_html = File.read(File.join(build, "galerie/index.html"))
home_html = File.read(File.join(build, "index.html"))

expected_gallery = YAML.safe_load_file(File.join(root, "data/gallery.yml")).size
gallery_links = gallery_html.scan(/<a\b[^>]*\bdata-pswp-width=/).size

unless gallery_links == expected_gallery
  abort "expected #{expected_gallery} <a data-pswp-width> links in build/galerie/index.html, found #{gallery_links}"
end

expected_preview = YAML.safe_load_file(File.join(root, "data/home_gallery.yml")).size
preview_links = home_html.scan(%r{<a href="/galerie/">\s*<img}m).size

unless preview_links == expected_preview
  abort "expected #{expected_preview} homepage preview <a href=\"/galerie/\"> image links in build/index.html, found #{preview_links}"
end

puts "Gallery anchors present: #{gallery_links} photo links, #{preview_links} homepage previews."
