#!/usr/bin/env ruby
# frozen_string_literal: true

# Checks the built site in _site for anything that would be a 404:
#
#   - Links, images and other files that the site's own pages, feeds and styles use
#   - Addresses in _addresses.txt, which lists everything the site has published
#
# Links to other sites aren't checked, as those can break at any time.
#
# Usage, after a production build:
#
#   bundle exec ruby check-404s.rb            Check the site
#   bundle exec ruby check-404s.rb --update   Add new addresses to _addresses.txt first

require "addressable/uri"
require "nokogiri"
require "set"
require "yaml"

Dir.chdir(__dir__)

SITE = "_site"
LIST = "_addresses.txt"
HOST = Addressable::URI.parse(YAML.load_file("_config.yml").fetch("url")).host

# This is a set, rather than looking on disk, because GitHub Pages is case-sensitive
# and the disk may not be
FILES = Dir.glob("**/*", File::FNM_DOTMATCH, base: SITE)
           .select { |file| File.file?(File.join(SITE, file)) }
           .to_set { |file| "/#{file}" }

# Follows the way GitHub Pages finds the file for an address
def found?(path)
  indexes = ->(folder) { ["#{folder}index.html", "#{folder}index.xml"] }
  files = path.end_with?("/") ? indexes.(path) : [path, "#{path}.html", *indexes.("#{path}/")]
  files.any? { |file| FILES.include?(file) }
end

def srcset(value)
  value.split(/,\s+/).map { |candidate| candidate.split.first }
end

def links_in(file)
  text = File.read(File.join(SITE, file), encoding: "UTF-8")

  case File.extname(file)
  when ".css"
    text.scan(/url\(\s*["']?([^"')]+)/).flatten
  when ".html", ".xml"
    doc = file.end_with?(".html") ? Nokogiri::HTML5(text) : Nokogiri::XML(text, &:strict)
    doc.remove_namespaces! if doc.xml?

    doc.xpath("//@href | //@src | //@poster | //@data-lightbox").map(&:value) +
      doc.xpath("//@srcset").flat_map { |attribute| srcset(attribute.value) } +
      # Preview images, which have full addresses
      doc.xpath("//meta/@content").map(&:value).grep(%r{\Ahttps?://\S+\z}) +
      # The sitemap
      doc.xpath("//loc").map(&:text)
  else
    []
  end
end

# The path on this site that a link leads to, or nil if it leads to another site
def path_on_site(link, file)
  uri = Addressable::URI.join("https://#{HOST}#{file}", link.strip)
  return unless %w[http https].include?(uri.scheme) && uri.host == HOST

  path = Addressable::URI.unencode_component(uri.path)
  path.empty? ? "/" : path
end

links = 0
broken = Hash.new { |hash, link| hash[link] = [] }

FILES.sort.each do |file|
  links_in(file).uniq.each do |link|
    path = path_on_site(link, file)
    next unless path

    links += 1
    broken[link] << file unless found?(path)
  rescue Addressable::URI::InvalidURIError
    broken[link] << file
  end
end

# Resized images are left out, as their names change with their contents
published = FILES.reject { |file| file.start_with?("/generated/") }
                 .map { |file| file.sub(%r{/index\.(html|xml)\z}, "/") }
listed = File.readlines(LIST, chomp: true, encoding: "UTF-8")

if ARGV.include?("--update")
  listed = (listed | published).sort
  File.write(LIST, listed.map { |address| "#{address}\n" }.join)
end

problems = {
  "Broken links" => broken.map do |link, files|
    others = files.size > 1 ? " and #{files.size - 1} more" : ""
    "#{link} in #{files.first}#{others}"
  end,
  "Published before, but missing now. Add these to redirect_from in the front matter of " \
  "the page that replaces them" => listed.reject { |address| found?(address) },
  "New. Run this with --update to add these to #{LIST}" => (published - listed).sort
}.reject { |_, items| items.empty? }

abort problems.map { |title, items| "#{title}:\n  #{items.join("\n  ")}" }.join("\n\n") if problems.any?

puts "No 404s: checked #{links} links and #{listed.size} published addresses"
