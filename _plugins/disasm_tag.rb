# frozen_string_literal: true
require "rouge"

module Jekyll
  class DisasmBlock < Liquid::Block
    TOKEN_CLASS = [
      ["Comment",                "nc_tok_comment"],
      ["Name.Label",             "nc_tok_label"],
      ["Name.Builtin",           "nc_tok_type"],
      ["Name.Variable",          "nc_tok_variable"],
      ["Keyword",                "nc_tok_keyword"],
      ["Literal.Number",         "nc_tok_number"],
      ["Literal.String",         "nc_tok_string"],
      ["Punctuation",            "nc_tok_punctuation"],
      ["Operator",               "nc_tok_punctuation"],
      ["Name.Function",          "nc_tok_function"],
    ].freeze

    ADDRESS = /\A[ \t]*([0-9a-fA-F]{4,16}):?[ \t]+(.*)\z/.freeze

    def initialize(tag_name, markup, options)
      super
      @select = markup.scan(/(?<=select=)([0-9a-fA-F,\s]+)/).flatten.first.to_s.scan(/[0-9a-fA-F]{4,16}/).map(&:downcase)
      @caption = markup[/caption="([^"]*)"/, 1]
    end

    def render(context)
      lines = super.to_s.split("\n")
      lines.shift while lines.first && lines.first.strip.empty?
      lines.pop while lines.last && lines.last.strip.empty?

      rows = lines.map { |line| row(line) }.join
      caption = @caption ? "<figcaption>#{escape(@caption)}</figcaption>" : ""
      %(<figure class="nc_code_block nc_well">) +
        %(<div class="nc_code">#{rows}</div>) + caption + "</figure>"
    end

    private

    def row(line)
      m = ADDRESS.match(line)
      address, body = m ? [m[1], m[2]] : ["", line]
      selected = !address.empty? && @select.include?(address.downcase)
      classes = selected ? "nc_code_line nc_selected" : "nc_code_line"
      %(<div class="#{classes}">) +
        %(<span class="nc_line_number">#{escape(address)}</span>) +
        %(<span>#{spans(body)}</span></div>)
    end

    def spans(text)
      return "" if text.empty?
      lexer.lex(text).map do |token, value|
        klass = class_for(token)
        klass ? %(<span class="#{klass}">#{escape(value)}</span>) : escape(value)
      end.join
    end

    def class_for(token)
      name = token.qualname
      TOKEN_CLASS.each do |prefix, klass|
        return klass if name == prefix || name.start_with?("#{prefix}.")
      end
      nil
    end

    def lexer
      @lexer ||= Rouge::Lexers::PpcAsm.new
    end

    def escape(s)
      s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
    end
  end
end

Liquid::Template.register_tag("disasm", Jekyll::DisasmBlock)
