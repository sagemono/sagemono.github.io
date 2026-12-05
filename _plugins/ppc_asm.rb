# frozen_string_literal: true
require "rouge"

module Rouge
  module Lexers
    class PpcAsm < Rouge::RegexLexer
      title "PowerPC assembly"
      desc "PowerPC and PowerPC64 assembly, for annotated disassembly"
      tag "ppcasm"
      aliases "ppc", "powerpc", "ppc64"
      filenames "*.ppc.s"

      def self.flow
        @flow ||= Set.new %w(
      b ba bbf bbfa bbfl bbfla
      bbfr bbfrl bbt bbta bbtl bbtla
      bbtr bbtrl bc bc+ bc- bca
      bca+ bca- bcc bccl bcctr bcctre
      bcctrel bcctrl bce bcea bcel bcela
      bcl bcl+ bcl- bcla bcla+ bcla-
      bclr bclre bclrel bclrl bcr bcrl
      bctr bctrl bdn bdna bdnl bdnla
      bdnz bdnz+ bdnz- bdnza bdnza+ bdnza-
      bdnzf bdnzf+ bdnzf- bdnzfa bdnzfa+ bdnzfa-
      bdnzfl bdnzfl+ bdnzfl- bdnzfla bdnzfla+ bdnzfla-
      bdnzflr bdnzflr+ bdnzflr- bdnzflrl bdnzflrl+ bdnzflrl-
      bdnzl bdnzl+ bdnzl- bdnzla bdnzla+ bdnzla-
      bdnzlr bdnzlr+ bdnzlr- bdnzlrl bdnzlrl+ bdnzlrl-
      bdnzt bdnzt+ bdnzt- bdnzta bdnzta+ bdnzta-
      bdnztl bdnztl+ bdnztl- bdnztla bdnztla+ bdnztla-
      bdnztlr bdnztlr+ bdnztlr- bdnztlrl bdnztlrl+ bdnztlrl-
      bdz bdz+ bdz- bdza bdza+ bdza-
      bdzf bdzf+ bdzf- bdzfa bdzfa+ bdzfa-
      bdzfl bdzfl+ bdzfl- bdzfla bdzfla+ bdzfla-
      bdzflr bdzflr+ bdzflr- bdzflrl bdzflrl+ bdzflrl-
      bdzl bdzl+ bdzl- bdzla bdzla+ bdzla-
      bdzlr bdzlr+ bdzlr- bdzlrl bdzlrl+ bdzlrl-
      bdzt bdzt+ bdzt- bdzta bdzta+ bdzta-
      bdztl bdztl+ bdztl- bdztla bdztla+ bdztla-
      bdztlr bdztlr+ bdztlr- bdztlrl bdztlrl+ bdztlrl-
      be bea bel bela beq beq+
      beq- beqa beqa+ beqa- beqctr beqctr+
      beqctr- beqctrl beqctrl+ beqctrl- beql beql+
      beql- beqla beqla+ beqla- beqlr beqlr+
      beqlr- beqlrl beqlrl+ beqlrl- beqr beqrl
      bf bf+ bf- bfa bfa+ bfa-
      bfctr bfctr+ bfctr- bfctrl bfctrl+ bfctrl-
      bfl bfl+ bfl- bfla bfla+ bfla-
      bflr bflr+ bflr- bflrl bflrl+ bflrl-
      bge bge+ bge- bgea bgea+ bgea-
      bgectr bgectr+ bgectr- bgectrl bgectrl+ bgectrl-
      bgel bgel+ bgel- bgela bgela+ bgela-
      bgelr bgelr+ bgelr- bgelrl bgelrl+ bgelrl-
      bger bgerl bgt bgt+ bgt- bgta
      bgta+ bgta- bgtctr bgtctr+ bgtctr- bgtctrl
      bgtctrl+ bgtctrl- bgtl bgtl+ bgtl- bgtla
      bgtla+ bgtla- bgtlr bgtlr+ bgtlr- bgtlrl
      bgtlrl+ bgtlrl- bgtr bgtrl bl bla
      ble ble+ ble- blea blea+ blea-
      blectr blectr+ blectr- blectrl blectrl+ blectrl-
      blel blel+ blel- blela blela+ blela-
      blelr blelr+ blelr- blelrl blelrl+ blelrl-
      bler blerl blr blrl blt blt+
      blt- blta blta+ blta- bltctr bltctr+
      bltctr- bltctrl bltctrl+ bltctrl- bltl bltl+
      bltl- bltla bltla+ bltla- bltlr bltlr+
      bltlr- bltlrl bltlrl+ bltlrl- bltr bltrl
      bne bne+ bne- bnea bnea+ bnea-
      bnectr bnectr+ bnectr- bnectrl bnectrl+ bnectrl-
      bnel bnel+ bnel- bnela bnela+ bnela-
      bnelr bnelr+ bnelr- bnelrl bnelrl+ bnelrl-
      bner bnerl bng bng+ bng- bnga
      bnga+ bnga- bngctr bngctr+ bngctr- bngctrl
      bngctrl+ bngctrl- bngl bngl+ bngl- bngla
      bngla+ bngla- bnglr bnglr+ bnglr- bnglrl
      bnglrl+ bnglrl- bngr bngrl bnl bnl+
      bnl- bnla bnla+ bnla- bnlctr bnlctr+
      bnlctr- bnlctrl bnlctrl+ bnlctrl- bnll bnll+
      bnll- bnlla bnlla+ bnlla- bnllr bnllr+
      bnllr- bnllrl bnllrl+ bnllrl- bnlr bnlrl
      bns bns+ bns- bnsa bnsa+ bnsa-
      bnsctr bnsctr+ bnsctr- bnsctrl bnsctrl+ bnsctrl-
      bnsl bnsl+ bnsl- bnsla bnsla+ bnsla-
      bnslr bnslr+ bnslr- bnslrl bnslrl+ bnslrl-
      bnsr bnsrl bnu bnu+ bnu- bnua
      bnua+ bnua- bnuctr bnuctr+ bnuctr- bnuctrl
      bnuctrl+ bnuctrl- bnul bnul+ bnul- bnula
      bnula+ bnula- bnulr bnulr+ bnulr- bnulrl
      bnulrl+ bnulrl- br brl bso bso+
      bso- bsoa bsoa+ bsoa- bsoctr bsoctr+
      bsoctr- bsoctrl bsoctrl+ bsoctrl- bsol bsol+
      bsol- bsola bsola+ bsola- bsolr bsolr+
      bsolr- bsolrl bsolrl+ bsolrl- bsor bsorl
      bt bt+ bt- bta bta+ bta-
      btctr btctr+ btctr- btctrl btctrl+ btctrl-
      btl btl+ btl- btla btla+ btla-
      btlr btlr+ btlr- btlrl btlrl+ btlrl-
      bun bun+ bun- buna buna+ buna-
      bunctr bunctr+ bunctr- bunctrl bunctrl+ bunctrl-
      bunl bunl+ bunl- bunla bunla+ bunla-
      bunlr bunlr+ bunlr- bunlrl bunlrl+ bunlrl-
        )
      end

      def self.instructions
        @instructions ||= Set.new %w(
      a a. abs abs. abso abso.
      add add. addc addc. addco addco.
      adde adde. adde64 adde64o addeo addeo.
      addi addic addic. addis addme addme.
      addme64 addme64o addmeo addmeo. addo addo.
      addze addze. addze64 addze64o addzeo addzeo.
      ae ae. aeo aeo. ai ai.
      ame ame. ameo ameo. and and.
      andc andc. andi. andil. andis. andiu.
      ao ao. attn attn. aze aze.
      azeo azeo. bbelr bblels bcctr+ bcctr-
      bcctrl+ bcctrl- bclr+ bclr- bclrl+ bclrl-
      brinc cal cau cax cax. caxo
      caxo. clcs clf cli clrldi clrldi.
      clrlsldi clrlsldi. clrlslwi clrlslwi. clrlwi clrlwi.
      clrrdi clrrdi. clrrwi clrrwi. cmp cmpd
      cmpdi cmpi cmpl cmpld cmpldi cmpli
      cmplw cmplwi cmpw cmpwi cntlz cntlz.
      cntlzd cntlzd. cntlzw cntlzw. crand crandc
      crclr creqv crmove crnand crnor crnot
      cror crorc crset crxor dcba dcbae
      dcbf dcbfe dcbfl dcbi dcbie dcblc
      dcblce dcbst dcbste dcbt dcbte dcbtls
      dcbtlse dcbtst dcbtste dcbtstls dcbtstlse dcbz
      dcbze dcbzl dccci dclst dclz dcread
      dcs div div. divd divd. divdo
      divdo. divdu divdu. divduo divduo. divo
      divo. divs divs. divso divso. divw
      divw. divwo divwo. divwu divwu. divwuo
      divwuo. dlmzb dlmzb. doz doz. dozi
      dozo dozo. dss dssall dst dstst
      dststt dstt eciwx ecowx efdabs efdadd
      efdcfs efdcfsf efdcfsi efdcfsid efdcfuf efdcfui
      efdcfuid efdcmpeq efdcmpgt efdcmplt efdctsf efdctsi
      efdctsidz efdctsiz efdctuf efdctui efdctuidz efdctuiz
      efddiv efdmul efdnabs efdneg efdsub efdtsteq
      efdtstgt efdtstlt efsabs efsadd efscfd efscfsf
      efscfsi efscfuf efscfui efscmpeq efscmpgt efscmplt
      efsctsf efsctsi efsctsiz efsctuf efsctui efsctuiz
      efsdiv efsmul efsnabs efsneg efssub efststeq
      efststgt efststlt eieio eqv eqv. evabs
      evaddiw evaddsmiaaw evaddssiaaw evaddumiaaw evaddusiaaw evaddw
      evand evandc evcmpeq evcmpgts evcmpgtu evcmplts
      evcmpltu evcntlsw evcntlzw evdivws evdivwu eveqv
      evextsb evextsh evfsabs evfsadd evfscfsf evfscfsi
      evfscfuf evfscfui evfscmpeq evfscmpgt evfscmplt evfsctsf
      evfsctsi evfsctsiz evfsctuf evfsctui evfsctuiz evfsdiv
      evfsmul evfsnabs evfsneg evfssub evfststeq evfststgt
      evfststlt evldd evlddx evldh evldhx evldw
      evldwx evlhhesplat evlhhesplatx evlhhossplat evlhhossplatx evlhhousplat
      evlhhousplatx evlwhe evlwhex evlwhos evlwhosx evlwhou
      evlwhoux evlwhsplat evlwhsplatx evlwwsplat evlwwsplatx evmergehi
      evmergehilo evmergelo evmergelohi evmhegsmfaa evmhegsmfan evmhegsmiaa
      evmhegsmian evmhegumiaa evmhegumian evmhesmf evmhesmfa evmhesmfaaw
      evmhesmfanw evmhesmi evmhesmia evmhesmiaaw evmhesmianw evmhessf
      evmhessfa evmhessfaaw evmhessfanw evmhessiaaw evmhessianw evmheumi
      evmheumia evmheumiaaw evmheumianw evmheusiaaw evmheusianw evmhogsmfaa
      evmhogsmfan evmhogsmiaa evmhogsmian evmhogumiaa evmhogumian evmhosmf
      evmhosmfa evmhosmfaaw evmhosmfanw evmhosmi evmhosmia evmhosmiaaw
      evmhosmianw evmhossf evmhossfa evmhossfaaw evmhossfanw evmhossiaaw
      evmhossianw evmhoumi evmhoumia evmhoumiaaw evmhoumianw evmhousiaaw
      evmhousianw evmr evmra evmwhsmf evmwhsmfa evmwhsmi
      evmwhsmia evmwhssf evmwhssfa evmwhumi evmwhumia evmwlsmiaaw
      evmwlsmianw evmwlssiaaw evmwlssianw evmwlumi evmwlumia evmwlumiaaw
      evmwlumianw evmwlusiaaw evmwlusianw evmwsmf evmwsmfa evmwsmfaa
      evmwsmfan evmwsmi evmwsmia evmwsmiaa evmwsmian evmwssf
      evmwssfa evmwssfaa evmwssfan evmwumi evmwumia evmwumiaa
      evmwumian evnand evneg evnor evnot evor
      evorc evrlw evrlwi evrndw evsel evslw
      evslwi evsplatfi evsplati evsrwis evsrwiu evsrws
      evsrwu evstdd evstddx evstdh evstdhx evstdw
      evstdwx evstwhe evstwhex evstwho evstwhox evstwwe
      evstwwex evstwwo evstwwox evsubfsmiaaw evsubfssiaaw evsubfumiaaw
      evsubfusiaaw evsubfw evsubifw evsubiw evsubw evxor
      extldi extldi. extlwi extlwi. extrdi extrdi.
      extrwi extrwi. exts exts. extsb extsb.
      extsh extsh. extsw extsw. fa fa.
      fabs fabs. fadd fadd. fadds fadds.
      fcfid fcfid. fcir fcir. fcirz fcirz.
      fcmpo fcmpu fctid fctid. fctidz fctidz.
      fctiw fctiw. fctiwz fctiwz. fd fd.
      fdiv fdiv. fdivs fdivs. fm fm.
      fma fma. fmadd fmadd. fmadds fmadds.
      fmr fmr. fms fms. fmsub fmsub.
      fmsubs fmsubs. fmul fmul. fmuls fmuls.
      fnabs fnabs. fneg fneg. fnma fnma.
      fnmadd fnmadd. fnmadds fnmadds. fnms fnms.
      fnmsub fnmsub. fnmsubs fnmsubs. fre fre.
      fres fres. frim frim. frin frin.
      frip frip. friz friz. frsp frsp.
      frsqrte frsqrte. frsqrtes frsqrtes. fs fs.
      fsel fsel. fsqrt fsqrt. fsqrts fsqrts.
      fsub fsub. fsubs fsubs. hrfid icbi
      icbie icblc icblce icbt icbte icbtls
      icbtlse iccci icread ics inslwi inslwi.
      insrdi insrdi. insrwi insrwi. isel iseleq
      iselgt isellt isync l la lbrx
      lbz lbze lbzu lbzue lbzux lbzuxe
      lbzx lbzxe ld ldarx ldbrx lde
      ldu ldue ldux lduxe ldx ldxe
      lfd lfde lfdu lfdue lfdux lfduxe
      lfdx lfdxe lfq lfqu lfqux lfqx
      lfs lfse lfsu lfsue lfsux lfsuxe
      lfsx lfsxe lha lhae lhau lhaue
      lhaux lhauxe lhax lhaxe lhbrx lhbrxe
      lhz lhze lhzu lhzue lhzux lhzuxe
      lhzx lhzxe li lil lis liu
      lm lmw lq lscbx lscbx. lsi
      lswi lswx lsx lu lux lvebx
      lvehx lvewx lvlx lvlxl lvrx lvrxl
      lvsl lvsr lvx lvxl lwa lwarx
      lwarxe lwaux lwax lwbrx lwbrxe lwsync
      lwz lwze lwzu lwzue lwzux lwzuxe
      lwzx lwzxe lx macchw macchw. macchwo
      macchwo. macchws macchws. macchwso macchwso. macchwsu
      macchwsu. macchwsuo macchwsuo. macchwu macchwu. macchwuo
      macchwuo. machhw machhw. machhwo machhwo. machhws
      machhws. machhwso machhwso. machhwsu machhwsu. machhwsuo
      machhwsuo. machhwu machhwu. machhwuo machhwuo. maclhw
      maclhw. maclhwo maclhwo. maclhws maclhws. maclhwso
      maclhwso. maclhwsu maclhwsu. maclhwsuo maclhwsuo. maclhwu
      maclhwu. maclhwuo maclhwuo. maskg maskg. maskir
      maskir. mbar mcrf mcrfs mcrxr mcrxr64
      mfapidi mfasr mfbar mfbbear mfbbtar mfbear
      mfbesr mfbr0 mfbr1 mfbr2 mfbr3 mfbr4
      mfbr5 mfbr6 mfbr7 mfccr0 mfcdbcr mfcmpa
      mfcmpb mfcmpc mfcmpd mfcmpe mfcmpf mfcmpg
      mfcmph mfcounta mfcountb mfcr mfcsrr0 mfcsrr1
      mfctr mfctrl mfdac1 mfdac2 mfdar mfdbatl
      mfdbatu mfdbcr0 mfdbcr1 mfdbcr2 mfdbsr mfdc_adr
      mfdc_cst mfdc_dat mfdccr mfdcr mfdcrx mfdcwr
      mfdear mfdec mfder mfdmacc0 mfdmacc1 mfdmacc2
      mfdmacc3 mfdmacr0 mfdmacr1 mfdmacr2 mfdmacr3 mfdmact0
      mfdmact1 mfdmact2 mfdmact3 mfdmada0 mfdmada1 mfdmada2
      mfdmada3 mfdmasa0 mfdmasa1 mfdmasa2 mfdmasa3 mfdmasr
      mfdpdr mfdpir mfdsisr mfdvc1 mfdvc2 mfear
      mfesr mfevpr mfexier mfexisr mffs mffs.
      mfiac1 mfiac2 mfiac3 mfiac4 mfibatl mfibatu
      mfic_adr mfic_cst mfic_dat mficcr mficdbdr mficr
      mfictc mfictrl mfimmr mfiocr mfivor0 mfivor1
      mfivor10 mfivor11 mfivor12 mfivor13 mfivor14 mfivor15
      mfivor2 mfivor3 mfivor32 mfivor33 mfivor34 mfivor35
      mfivor4 mfivor5 mfivor6 mfivor7 mfivor8 mfivor9
      mfivpr mfl2cr mflctrl1 mflctrl2 mflr mfm_casid
      mfm_tw mfmcar mfmcsr mfmcsrr0 mfmcsrr1 mfmd_ap
      mfmd_ctr mfmd_dbcam mfmd_dbram0 mfmd_dbram1 mfmd_epn mfmd_rpn
      mfmd_twb mfmd_twc mfmi_ap mfmi_ctr mfmi_dbcam mfmi_dbram0
      mfmi_dbram1 mfmi_epn mfmi_rpn mfmi_twc mfmmcr0 mfmmcr1
      mfmq mfmsr mfocrf mfpbl1 mfpbl2 mfpbu1
      mfpbu2 mfpid mfpir mfpit mfpmc1 mfpmc2
      mfpmc3 mfpmc4 mfpmr mfpvr mfrtcl mfrtcu
      mfsdr0 mfsdr1 mfsgr mfsia mfsler mfspefscr
      mfspr mfsprg mfsprg0 mfsprg1 mfsprg2 mfsprg3
      mfsprg4 mfsprg5 mfsprg6 mfsprg7 mfsr mfsri
      mfsrin mfsrr0 mfsrr1 mfsrr2 mfsrr3 mfsu0r
      mftb mftbhi mftbl mftblo mftbu mftcr
      mfthrm1 mfthrm2 mfthrm3 mftid mftsr mfummcr0
      mfummcr1 mfupmc1 mfupmc2 mfupmc3 mfupmc4 mfusia
      mfusprg0 mfvrsave mfvscr mfxer mfzpr mr
      mr. msync mtasr mtbar mtbbear mtbbtar
      mtbear mtbesr mtbr0 mtbr1 mtbr2 mtbr3
      mtbr4 mtbr5 mtbr6 mtbr7 mtccr0 mtcdbcr
      mtcmpa mtcmpb mtcmpc mtcmpd mtcmpe mtcmpf
      mtcmpg mtcmph mtcounta mtcountb mtcr mtcrf
      mtcsrr0 mtcsrr1 mtctr mtctrl mtdac1 mtdac2
      mtdar mtdbatl mtdbatu mtdbcr0 mtdbcr1 mtdbcr2
      mtdbsr mtdccr mtdcr mtdcrx mtdcwr mtdear
      mtdec mtdecar mtder mtdmacc0 mtdmacc1 mtdmacc2
      mtdmacc3 mtdmacr0 mtdmacr1 mtdmacr2 mtdmacr3 mtdmact0
      mtdmact1 mtdmact2 mtdmact3 mtdmada0 mtdmada1 mtdmada2
      mtdmada3 mtdmasa0 mtdmasa1 mtdmasa2 mtdmasa3 mtdmasr
      mtdsisr mtdvc1 mtdvc2 mtear mtesr mtevpr
      mtexier mtexisr mtfsb0 mtfsb0. mtfsb1 mtfsb1.
      mtfsf mtfsf. mtfsfi mtfsfi. mtiac1 mtiac2
      mtiac3 mtiac4 mtibatl mtibatu mticcr mticdbdr
      mticr mtictc mtictrl mtiocr mtivor0 mtivor1
      mtivor10 mtivor11 mtivor12 mtivor13 mtivor14 mtivor15
      mtivor2 mtivor3 mtivor32 mtivor33 mtivor34 mtivor35
      mtivor4 mtivor5 mtivor6 mtivor7 mtivor8 mtivor9
      mtivpr mtl2cr mtlctrl1 mtlctrl2 mtlr mtmcsr
      mtmcsrr0 mtmcsrr1 mtmmcr0 mtmmcr1 mtmq mtmsr
      mtmsrd mtocrf mtpbl1 mtpbl2 mtpbu1 mtpbu2
      mtpid mtpit mtpmc1 mtpmc2 mtpmc3 mtpmc4
      mtpmr mtrtcl mtrtcu mtsdr0 mtsdr1 mtsgr
      mtsia mtsler mtspefscr mtspr mtsprg mtsprg0
      mtsprg1 mtsprg2 mtsprg3 mtsprg4 mtsprg5 mtsprg6
      mtsprg7 mtsr mtsrd mtsrdin mtsri mtsrin
      mtsrr0 mtsrr1 mtsrr2 mtsrr3 mtsu0r mttbhi
      mttbl mttblo mttbu mttcr mtthrm1 mtthrm2
      mtthrm3 mttid mttsr mtummcr0 mtummcr1 mtupmc1
      mtupmc2 mtupmc3 mtupmc4 mtusia mtusprg0 mtvrsave
      mtvscr mtxer mtzpr mul mul. mulchw
      mulchw. mulchwu mulchwu. mulhd mulhd. mulhdu
      mulhdu. mulhhw mulhhw. mulhhwu mulhhwu. mulhw
      mulhw. mulhwu mulhwu. muli mulld mulld.
      mulldo mulldo. mullhw mullhw. mullhwu mullhwu.
      mulli mullw mullw. mullwo mullwo. mulo
      mulo. muls muls. mulso mulso. nabs
      nabs. nabso nabso. nand nand. neg
      neg. nego nego. nmacchw nmacchw. nmacchwo
      nmacchwo. nmacchws nmacchws. nmacchwso nmacchwso. nmachhw
      nmachhw. nmachhwo nmachhwo. nmachhws nmachhws. nmachhwso
      nmachhwso. nmaclhw nmaclhw. nmaclhwo nmaclhwo. nmaclhws
      nmaclhws. nmaclhwso nmaclhwso. nop nor nor.
      not not. or or. orc orc.
      ori oril oris oriu popcntb ptesync
      rac rfci rfi rfid rfmci rfscv
      rfsvc rldcl rldcl. rldcr rldcr. rldic
      rldic. rldicl rldicl. rldicr rldicr. rldimi
      rldimi. rlimi rlimi. rlinm rlinm. rlmi
      rlmi. rlnm rlnm. rlwimi rlwimi. rlwinm
      rlwinm. rlwnm rlwnm. rotld rotld. rotldi
      rotldi. rotlw rotlw. rotlwi rotlwi. rotrdi
      rotrdi. rotrwi rotrwi. rrib rrib. sc
      sf sf. sfe sfe. sfeo sfeo.
      sfi sfme sfme. sfmeo sfmeo. sfo
      sfo. sfze sfze. sfzeo sfzeo. sl
      sl. slbia slbie slbmfee slbmfev slbmte
      sld sld. sldi sldi. sle sle.
      sleq sleq. sli sli. sliq sliq.
      slliq slliq. sllq sllq. slq slq.
      slw slw. slwi slwi. sr sr.
      sra sra. srad srad. sradi sradi.
      srai srai. sraiq sraiq. sraq sraq.
      sraw sraw. srawi srawi. srd srd.
      srdi srdi. sre sre. srea srea.
      sreq sreq. sri sri. sriq sriq.
      srliq srliq. srlq srlq. srq srq.
      srw srw. srwi srwi. st stb
      stbe stbrx stbu stbue stbux stbuxe
      stbx stbxe std stdbrx stdcx. stdcxe.
      stde stdu stdue stdux stduxe stdx
      stdxe stfd stfde stfdu stfdue stfdux
      stfduxe stfdx stfdxe stfiwx stfiwxe stfq
      stfqu stfqux stfqx stfs stfse stfsu
      stfsue stfsux stfsuxe stfsx stfsxe sth
      sthbrx sthbrxe sthe sthu sthue sthux
      sthuxe sthx sthxe stm stmw stq
      stsi stswi stswx stsx stu stux
      stvebx stvehx stvewx stvlx stvlxl stvrx
      stvrxl stvx stvxl stw stwbrx stwbrxe
      stwcx. stwcxe. stwe stwu stwue stwux
      stwuxe stwx stwxe stx sub sub.
      subc subc. subco subco. subf subf.
      subfc subfc. subfco subfco. subfe subfe.
      subfe64 subfe64o subfeo subfeo. subfic subfme
      subfme. subfme64 subfme64o subfmeo subfmeo. subfo
      subfo. subfze subfze. subfze64 subfze64o subfzeo
      subfzeo. subi subic subic. subis subo
      subo. support svc svca svcl svcla
      sync t td tdeq tdeqi tdge
      tdgei tdgt tdgti tdi tdle tdlei
      tdlge tdlgei tdlgt tdlgti tdlle tdllei
      tdllt tdllti tdlng tdlngi tdlnl tdlnli
      tdlt tdlti tdne tdnei tdng tdngi
      tdnl tdnli teq teqi tge tgei
      tgt tgti ti tlbi tlbia tlbie
      tlbiel tlbivax tlbivaxe tlbld tlbli tlbre
      tlbrehi tlbrelo tlbsx tlbsx. tlbsxe tlbsxe.
      tlbsync tlbwe tlbwehi tlbwelo tle tlei
      tlge tlgei tlgt tlgti tlle tllei
      tllt tllti tlng tlngi tlnl tlnli
      tlt tlti tne tnei tng tngi
      tnl tnli trap tw tweq tweqi
      twge twgei twgt twgti twi twle
      twlei twlge twlgei twlgt twlgti twlle
      twllei twllt twllti twlng twlngi twlnl
      twlnli twlt twlti twne twnei twng
      twngi twnl twnli vaddcuw vaddfp vaddsbs
      vaddshs vaddsws vaddubm vaddubs vadduhm vadduhs
      vadduwm vadduws vand vandc vavgsb vavgsh
      vavgsw vavgub vavguh vavguw vcfsx vcfux
      vcmpbfp vcmpbfp. vcmpeqfp vcmpeqfp. vcmpequb vcmpequb.
      vcmpequh vcmpequh. vcmpequw vcmpequw. vcmpgefp vcmpgefp.
      vcmpgtfp vcmpgtfp. vcmpgtsb vcmpgtsb. vcmpgtsh vcmpgtsh.
      vcmpgtsw vcmpgtsw. vcmpgtub vcmpgtub. vcmpgtuh vcmpgtuh.
      vcmpgtuw vcmpgtuw. vctsxs vctuxs vexptefp vlogefp
      vmaddfp vmaxfp vmaxsb vmaxsh vmaxsw vmaxub
      vmaxuh vmaxuw vmhaddshs vmhraddshs vminfp vminsb
      vminsh vminsw vminub vminuh vminuw vmladduhm
      vmrghb vmrghh vmrghw vmrglb vmrglh vmrglw
      vmsummbm vmsumshm vmsumshs vmsumubm vmsumuhm vmsumuhs
      vmulesb vmulesh vmuleub vmuleuh vmulosb vmulosh
      vmuloub vmulouh vnmsubfp vnor vor vperm
      vpkpx vpkshss vpkshus vpkswss vpkswus vpkuhum
      vpkuhus vpkuwum vpkuwus vrefp vrfim vrfin
      vrfip vrfiz vrlb vrlh vrlw vrsqrtefp
      vsel vsl vslb vsldoi vslh vslo
      vslw vspltb vsplth vspltisb vspltish vspltisw
      vspltw vsr vsrab vsrah vsraw vsrb
      vsrh vsro vsrw vsubcuw vsubfp vsubsbs
      vsubshs vsubsws vsububm vsububs vsubuhm vsubuhs
      vsubuwm vsubuws vsum2sws vsum4sbs vsum4shs vsum4ubs
      vsumsws vupkhpx vupkhsb vupkhsh vupklpx vupklsb
      vupklsh vxor wrtee wrteei xor xor.
      xori xoril xoris xoriu
        )
      end

      def self.directives
        @directives ||= Set.new %w(
      ascii asciz bb bc bf bi
      bs byte comm csect data eb
      ec ef ei else endif endm
      endr equ es extern file fill
      function globl hidden if include lcomm
      lglobl llong loc local long machine
      macro org p2align pdata previous protected
      quad rdata reldata rename rept rodata
      section short size skip space stabx
      tc tc32 text toc tocd type
      ualong vbyte weak word ydata zero
      znop
        )
      end

      FIXED = [1, 2, 13].freeze
      ARGS = (3..10).freeze
      SAVED = (14..31).freeze

      state :root do
        rule %r/[ \t]+/, Text::Whitespace
        rule %r/\n/, Text::Whitespace

        rule %r/^[0-9a-f]{4,16}(?=[ \t:])/, Name::Label
        rule %r/^[ \t]*[0-9a-f]{4,16}:/, Name::Label

        rule %r/[#;].*/, Comment::Single
        rule %r(/\*.*?\*/)m, Comment::Multiline

        rule %r/^[ \t]*([.$\w]+)(:)/ do |m|
          token Name::Label, m[1]
          token Punctuation, m[2]
        end

        rule %r/\.[\w.]+/ do |m|
          if self.class.directives.include?(m[0][1..])
            token Keyword::Declaration
          else
            token Name::Decorator
          end
        end

        rule %r/\br(\d{1,2})\b/ do |m|
          n = m[1].to_i
          token(if FIXED.include?(n) then Name::Builtin
                elsif SAVED.include?(n) then Name::Variable::Instance
                elsif ARGS.include?(n) then Name::Variable
                else Name::Variable::Global
                end)
        end
        rule %r/\bf(\d{1,2})\b/ do |m|
          token(m[1].to_i >= 14 ? Name::Variable::Instance : Name::Variable)
        end
        rule %r/\b(?:cr[0-7]|lr|ctr|xer|msr|hid[0-7]|sprg\d)\b/, Name::Builtin
        rule %r/\bv(?:\d{1,2})\b/, Name::Variable

        rule %r/[A-Za-z_][\w.+-]*/ do |m|
          w = m[0].downcase
          if self.class.flow.include?(w)
            token Keyword::Reserved
          elsif self.class.instructions.include?(w)
            token Keyword
          else
            token Name
          end
        end

        rule %r/@(?:h|l|ha|higher|highest|got|plt|toc|tprel|dtprel)\b/,
             Name::Decorator

        rule %r/0[xX][0-9a-fA-F]+/, Num::Hex
        rule %r/-?\d+\.\d+(?:[eE][-+]?\d+)?/, Num::Float
        rule %r/-?\d+/, Num::Integer

        rule %r/"/, Str, :string
        rule %r/'(?:\\.|[^'\\])'/, Str::Char

        rule %r/[-+*\/|&^~<>!=]/, Operator
        rule %r/[\[\](),:]/, Punctuation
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
