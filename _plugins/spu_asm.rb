# frozen_string_literal: true
require "rouge"

module Rouge
  module Lexers
    class SpuAsm < Rouge::RegexLexer
      title "SPU assembly"
      desc "Cell Synergistic Processor Unit assembly (Sony/Toshiba/IBM)"
      tag "spuasm"
      aliases "spu", "spu-asm"
      filenames "*.spu.s"

      def self.flow
        @flow ||= Set.new %w(
      bi bid bie bif bifd bife bihf bihfd
      bihfe bihnz bihnzd bihnze biht bihtd bihte bihz
      bihzd bihze binz binzd binze bisl bisld bisle
      bisled bisledd bislede bit bitd bite biz bizd
      bize br bra brasl brhnz brhz brnz brsl
      brz dsync iret iretd irete orx stop stopd
      sync syncc
        )
      end

      def self.pseudo
        @pseudo ||= Set.new %w(lnop nop)
      end

      def self.instructions
        @instructions ||= Set.new %w(
      a absdb addx ah ahi ai and andbi
      andc andhi andi avgb bg bgx cbd cbx
      cdd cdx ceq ceqb ceqbi ceqh ceqhi ceqi
      cflts cfltu cg cgt cgtb cgtbi cgth cgthi
      cgti cgx chd chx clgt clgtb clgtbi clgth
      clgthi clgti clz cntb csflt cuflt cwd cwx
      dfa dfm dfma dfms dfnma dfnms dfs eqv
      fa fceq fcgt fcmeq fcmgt fesd fi fm
      fma fms fnms frds frest frsqest fs fscrrd
      fscrwr fsm fsmb fsmbi fsmh gb gbb gbh
      hbr hbra hbrp hbrr heq heqi hgt hgti
      hlgt hlgti il ila ilh ilhu iohl lqa
      lqd lqr lqx lr mfspr mpy mpya mpyh
      mpyhh mpyhha mpyhhau mpyhhu mpyi mpys mpyu mpyui
      mtspr nand nor or orbi orc orhi ori
      rchcnt rdch rot roth rothi rothm rothmi roti
      rotm rotma rotmah rotmahi rotmai rotmi rotqbi rotqbii
      rotqby rotqbybi rotqbyi rotqmbi rotqmbii rotqmby rotqmbybi rotqmbyi
      selb sf sfh sfhi sfi sfx shl shlh
      shlhi shli shlqbi shlqbii shlqby shlqbybi shlqbyi shufb
      stqa stqd stqr stqx sumb syscall wrch xor
      xorbi xorhi xori xsbh xshw xswd
        )
      end

      def self.directives
        @directives ||= Set.new %w(
      align ascii asciz bss byte comm data def
      dfloat else endif endm endr equ eqv extern
      ffloat file fill global globl half hidden if
      include int lcomm loc local long macro org
      p2align protected quad rept section set size skip
      space string text type weak word zero
        )
      end

      state :root do
        rule %r/\s+/, Text::Whitespace
        rule %r/#.*/, Comment::Single
        rule %r(/\*.*?\*/)m, Comment::Multiline

        # a label at the start of a line
        rule %r/^[ \t]*([.$\w]+)(:)/ do |m|
          token Name::Label, m[1]
          token Punctuation, m[2]
        end

        # .directive
        rule %r/\.[\w.]+/ do |m|
          if self.class.directives.include?(m[0][1..])
            token Keyword::Declaration
          else
            token Name::Decorator
          end
        end

        # registers, by ABI role
        rule %r/\$(?:lr|sp|vfp|vap)\b/, Name::Builtin
        rule %r/\$(\d{1,3})\b/ do |m|
          n = m[1].to_i
          token(case n
                when 0, 1 then Name::Builtin
                when 2 then Name::Variable::Global
                when 3..79 then Name::Variable
                when 80..127 then Name::Variable::Instance
                else Name::Variable
                end)
        end

        rule %r/[A-Za-z_][\w.$]*/ do |m|
          w = m[0].downcase
          if self.class.flow.include?(w)
            token Keyword::Reserved
          elsif self.class.pseudo.include?(w)
            token Keyword::Pseudo
          elsif self.class.instructions.include?(w)
            token Keyword
          else
            token Name
          end
        end

        rule %r/@(?:h|l|ppu)\b/, Name::Decorator
        rule %r/%(?:hi|lo)(?=\()/, Name::Decorator

        rule %r/0[xX][0-9a-fA-F]+/, Num::Hex
        rule %r/\d+\.\d+(?:[eE][-+]?\d+)?/, Num::Float
        rule %r/\d+/, Num::Integer

        rule %r/"/, Str, :string
        rule %r/'(?:\\.|[^'\\])'/, Str::Char

        rule %r/[-+*\/|&^~<>!=]/, Operator
        rule %r/[\[\](),:;]/, Punctuation
        rule %r/./, Text
      end

      state :string do
        rule %r/"/, Str, :pop!
        rule %r/\\./, Str::Escape
        rule %r/[^"\\]+/m, Str
      end
    end
  end
end
