// hbuthesis.typ —— 河北大学研究生学位论文 Typst 模板（Typst ≥ 0.13）
// 依据：《河北大学研究生学位论文撰写规范（2026 版）》（见 ../spec/）。
// 用法见 main.typ。规范对照见 hbuthesis.cls 文件头或 ../README.md。

// ---------- 字号（磅） ----------
#let zh-size = (
  xiaochu: 36pt, yihao: 26pt, xiaoyi: 24pt, erhao: 22pt, xiaoer: 18pt,
  sanhao: 16pt, xiaosan: 15pt, sihao: 14pt, xiaosi: 12pt, wuhao: 10.5pt, xiaowu: 9pt,
)

// ---------- 字体（macOS 自带字体；Windows 可改为 "SimSun"/"SimHei"；装有方正小标宋时在
// title-font 前加 "FZXiaoBiaoSong-B05S"。列表中不存在的字体 Typst 会报 warning） ----------
#let song = ("Times New Roman", "Songti SC")
#let hei = ("Times New Roman", "Heiti SC")
#let title-font = ("Songti SC",)

// ---------- 内部状态 ----------
#let degree-state = state("hbu-degree", "硕士")
#let appendix-state = state("hbu-appendix", false)

// 按章编号："1-1"（图表）、"(1.1)"（公式）；附录为 "A-1"、"(A.1)"
#let chap-num() = context {
  let n = counter(heading).get().first()
  if appendix-state.get() { numbering("A", n) } else { str(n) }
}
// pattern 中 "#" 为章号、"@" 为本章内序号，例如 "(#.@)" → (2.1)，"#-@" → 2-1
#let chap-numbering(pattern) = (..n) => {
  let c = counter(heading).get().first()
  let chap = if appendix-state.get() { numbering("A", c) } else { str(c) }
  pattern.replace("@", str(n.pos().first())).replace("#", chap)
}

// ---------- 全局样式 ----------
#let setup(degree: "硕士", body) = {
  degree-state.update(degree)

  set page(paper: "a4",
    margin: (top: 34mm, bottom: 25mm, left: 25mm, right: 25mm),
    header-ascent: 2.7mm, footer-descent: 4mm,
    header: context {
      // 奇数页：本章标题；偶数页：河北大学 xx 学位论文
      let pn = counter(page).get().first()
      let title = if calc.even(pn) {
        [河北大学#degree-state.get()学位论文]
      } else {
        // 取本页及之前最近的一级标题（含本页，before(here()) 会漏掉章首页）
        let hs = query(heading.where(level: 1)).filter(x => x.location().page() <= here().page())
        if hs.len() == 0 { [] } else {
          let hd = hs.last()
          if hd.numbering == none { hd.body } else {
            [#numbering(hd.numbering, ..counter(heading).at(hd.location()))#h(1em)#hd.body]
          }
        }
      }
      set text(font: song, size: zh-size.wuhao, bottom-edge: "baseline")
      // 按示例 6.4 留出文字下方和两线之间的空隙，双线从上到下排列。
      set align(center)
      stack(dir: ttb,
        title,
        4.4pt,
        rect(width: 100%, height: 1.5pt, fill: black, stroke: none),
        0.8pt,
        rect(width: 100%, height: 0.75pt, fill: black, stroke: none),
      )
    },
    footer: context {
      if page.numbering != none {
        align(center, text(size: zh-size.xiaowu, counter(page).display(page.numbering)))
      }
    },
  )
  set text(font: song, size: zh-size.xiaosi, lang: "zh", region: "cn")
  // 1.5 倍行距：Word 中小四宋体 1.5 倍行距基线间距约 23.4 pt，此处 leading ≈ 0.84em
  set par(justify: true, leading: 0.84em, spacing: 0.84em, first-line-indent: (amount: 2em, all: true))

  // ----- 标题 -----
  set heading(numbering: (..n) => {
    let nums = n.pos()
    let app = appendix-state.get()
    if nums.len() == 1 {
      if app { "附录" + numbering("A", nums.first()) } else { "第" + str(nums.first()) + "章" }
    } else {
      if app { numbering("A.1", ..nums) } else { numbering("1.1", ..nums) }
    }
  })
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    counter(math.equation).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: "theorem")).update(0)
    set align(center)
    // 摘要、目录等前置部分标题为黑体小二（supplement 标记为 front），其余章标题为黑体三号
    let size = if it.supplement == [front] { zh-size.xiaoer } else { zh-size.sanhao }
    set text(font: hei, size: size, weight: "medium")
    set par(first-line-indent: 0em)
    v(zh-size.sanhao * 1.5)
    if it.numbering != none [#counter(heading).display(it.numbering)#h(1em)#it.body] else { it.body }
    v(zh-size.sanhao * 1.5)
  }
  let sub-heading(size) = it => {
    set text(font: hei, size: size, weight: "medium")
    set par(first-line-indent: 0em)
    block(above: 1.2em, below: 0.9em)[#counter(heading).display(it.numbering)#h(1em)#it.body]
  }
  show heading.where(level: 2): sub-heading(zh-size.xiaosan)
  show heading.where(level: 3): sub-heading(zh-size.sihao)
  show heading.where(level: 4): sub-heading(zh-size.xiaosi)

  // ----- 公式：居中，编号 (1.1) 右对齐，段前后 6 磅 -----
  set math.equation(numbering: chap-numbering("(#.@)"), supplement: [式])
  show math.equation.where(block: true): set block(above: 1.2em, below: 1.2em)

  // ----- 图表 -----
  set figure(numbering: chap-numbering("#-@"), gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 1.4em, below: 1.4em)
  show figure.where(kind: table): set text(size: 11pt)
  show figure.caption: it => {
    // 支持 bicap(中文, English)：英文题名另起一行，前缀 Figure/Table
    let kids = if it.body.has("children") { it.body.children } else { (it.body,) }
    let meta = kids.find(k => k.func() == metadata)
    let zh = kids.filter(k => k.func() != metadata).join()
    set text(font: song, size: 11pt)
    set par(first-line-indent: 0em, leading: 0.65em)
    let num = context it.counter.display(it.numbering)
    [#it.supplement #num#h(1em)#zh]
    if meta != none {
      let en-supp = if it.supplement == [图] { "Figure" } else { "Table" }
      linebreak()
      [#en-supp #num #h(0.5em) #meta.value]
    }
  }
  set table(stroke: none, inset: (x: 6pt, y: 5pt))
  show figure.where(kind: "theorem"): it => {
    set align(left)
    set par(first-line-indent: 0em, justify: true)
    block(width: 100%, above: 1em, below: 1em)[
      *#it.supplement #context it.counter.display(it.numbering)*#h(0.5em)#emph(it.body)
    ]
  }

  // ----- 脚注：①②③ 上标，内容五号宋体单倍行距 -----
  set footnote(numbering: "①")
  // 带圈数字在 Typst 默认的排印上标（0.6em）下会缩得过小，改为合成上标并放大
  show footnote: set super(typographic: false, size: 0.8em, baseline: -0.35em)
  show footnote.entry: set super(typographic: false, size: 1em, baseline: 0em)
  show footnote.entry: set text(size: zh-size.wuhao)
  show footnote.entry: set par(leading: 0.5em, first-line-indent: 0em)

  // ----- 目录 -----
  set outline(indent: 2em, depth: 3)
  show outline.entry.where(level: 1): set text(size: zh-size.sihao)
  show outline.entry: set par(leading: 0.84em, first-line-indent: 0em)
  show outline.entry: set block(above: 0.84em)

  // ----- 参考文献：条目五号，引用上标 -----
  show bibliography: set text(size: zh-size.wuhao)
  show bibliography: set par(leading: 0.7em, first-line-indent: 0em)

  body
}

// ---------- 辅助 ----------
/// 中英文对照图表题：英文另起一行，自动加 Figure/Table 前缀；图表目录只收中文
#let bicap(zh, en) = [#zh#metadata(en)]

/// 三线表：上下线 1.5 磅，中线 1 磅
#let three-line-table(columns: auto, align: center, header: (), ..rows) = table(
  columns: columns, align: align,
  table.hline(stroke: 1.5pt),
  table.header(..header),
  table.hline(stroke: 1pt),
  ..rows.pos(),
  table.hline(stroke: 1.5pt),
)

/// 定理类环境（定理、引理、定义），按章编号
#let thm(supp, body) = figure(kind: "theorem", supplement: supp, caption: none, placement: none,
  numbering: chap-numbering("#.@"), body)
#let theorem = thm.with([定理])
#let lemma = thm.with([引理])
#let definition = thm.with([定义])
#let proof(body) = block(width: 100%, above: 1em, below: 1em)[
  #set par(first-line-indent: 0em)
  #text(font: hei)[证明]#h(0.5em)#body#h(1fr)$square$
]

/// 不编号的章（参考文献、致谢等），样式同章标题并进入目录
#let plain-chapter(title) = heading(numbering: none, level: 1, title)
/// 前置部分标题（摘要、目录等）：黑体小二；outlined 控制是否进入目录
#let front-chapter(title, outlined: true) = heading(numbering: none, level: 1, supplement: [front], outlined: outlined, title)

/// 引用辅助：式 (2.1)、图 2-1、表 2-1
#let eqref(l) = [式#ref(l, supplement: none)]
#let figref(l) = [图#ref(l, supplement: none)]
#let tabref(l) = [表#ref(l, supplement: none)]
#let thmref(l) = [定理#ref(l, supplement: none)]

#let stretch-box(width, body) = box(width: width, {
  // 分散对齐：把字符均匀撑满宽度，用于"学 位 申 请 人："这类标签
  let chars = body.text.clusters()
  chars.join(h(1fr))
})

// ---------- 封面（示例 6.1） ----------
#let cover(info) = page(header: none, footer: none, numbering: none, margin: (top: 30mm, left: 30mm, right: 25mm))[
  #set par(first-line-indent: 0em)
  #let degree = info.at("degree", default: "硕士")
  #let academic = info.at("academic", default: true)
  #let secrecy = info.at("secrecy", default: "")
  #if info.at("logo", default: none) != none { info.logo } else {
    text(font: hei, size: zh-size.erhao, weight: "medium")[河北大学]
  }
  #v(8mm)
  #set text(size: zh-size.xiaosi)
  #block(spacing: 10pt)[
    #stretch-box(4em)[密级]：#secrecy \
    #stretch-box(4em)[分类号]：#info.at("clc", default: "") \
    #stretch-box(4em)[学校代码]：10075 \
    #stretch-box(4em)[学号]：#info.at("student-id", default: "")
  ]
  #v(18mm)
  #h(1em)#text(font: hei, size: zh-size.xiaochu, weight: "medium")[#degree#if academic [学位论文] else [专业学位论文]]
  #v(10mm)
  #h(1em)#box(width: 85%, text(font: title-font, size: zh-size.xiaoyi, weight: "bold", info.title-zh))
  #v(28mm)
  #let row(label, value) = [#stretch-box(5em, label)：#value]
  #set text(font: hei, size: zh-size.sihao, weight: "medium")
  #block(inset: (left: 1em), spacing: 1.6em)[
    #row[学位申请人][#info.author] \
    #row[指导教师][#info.supervisor] \
    #if info.at("supervisor2", default: none) != none [#stretch-box(5em)[]#h(0.6em)#info.supervisor2 \ ]
    #if academic [
      #row[学位类别][#info.at("degree-type", default: "")] \
      #row[学科专业][#info.at("major", default: "")] \
    ] else [
      #row[专业学位类别][#info.at("degree-type", default: "")] \
      #row[专业学位领域][#info.at("field", default: "")] \
    ]
    #row[院系名称][#info.at("department", default: "")] \
    #row[答辩时间][#info.at("defense-date", default: "")]
  ]
]

// ---------- 题名页（示例 6.2） ----------
#let title-page(info) = page(header: none, footer: none, numbering: none)[
  #set par(first-line-indent: 0em)
  #let degree = info.at("degree", default: "硕士")
  #let academic = info.at("academic", default: true)
  #set text(size: zh-size.xiaosi)
  #grid(columns: (1fr, 1fr), row-gutter: 10pt,
    [中图分类号：#info.at("clc", default: "")], [学校代码：10075],
    [UDC 分类号：#info.at("udc", default: "")], [#stretch-box(2em)[密级]：#info.at("secrecy", default: "")])
  #v(12mm)
  #align(center)[
    #text(font: hei, size: zh-size.erhao, weight: "medium")[#degree#if academic [学位论文] else [专业学位论文]]
    #v(10mm)
    #text(font: title-font, size: zh-size.xiaoyi, weight: "bold", info.title-zh)
    #v(2mm)
    #text(size: zh-size.xiaoyi, weight: "bold", info.at("title-en", default: ""))
    #v(12mm)
    #let uline(v) = box(width: 14em, stroke: (bottom: 0.6pt), inset: (bottom: 3pt), align(center, v))
    #set text(font: hei, size: zh-size.sihao, weight: "medium")
    #let row(label, value) = [#stretch-box(5em, label)：#uline(value)]
    #block(spacing: 1.5em)[
      #row[学生姓名][#info.author] \
      #row[学号][#info.at("student-id", default: "")] \
      #row[指导教师][#info.supervisor] \
      #row[学位类别][#info.at("degree-type", default: "")] \
      #row[所属院系][#info.at("department", default: "")] \
      #row[学科专业][#info.at("major", default: "")] \
      #row[专业代码][#info.at("major-code", default: "")] \
      #row[研究方向][#info.at("research", default: "")] \
      #row[培养单位][河北大学]
    ]
    #v(8mm)
    #text(font: song, size: zh-size.xiaosi, weight: "regular", info.at("defense-date", default: ""))
  ]
]

// ---------- 声明页占位 ----------
#let declaration() = page(header: none, footer: none, numbering: none)[
  #set par(first-line-indent: 0em)
  #align(center, text(font: hei, size: zh-size.xiaoer, weight: "medium")[学位论文原创性声明、使用授权说明及保护知识产权声明])
  #v(2em)
  本页由研究生院统一模板打印并签名后装订，电子版此处留空。
]

// ---------- 摘要 ----------
#let abstract-zh(keywords: (), body) = {
  pagebreak(weak: true)
  front-chapter[摘#h(1em)要]
  body
  v(1em)
  par(first-line-indent: 0em)[#text(font: hei, weight: "medium")[关键词]#h(1em)#keywords.join(h(1em))]
}
#let abstract-en(keywords: (), body) = {
  pagebreak(weak: true)
  front-chapter(text(weight: "bold")[Abstract])
  body
  v(1em)
  par(first-line-indent: 0em)[#text(weight: "bold")[Key Words]#h(1em)#keywords.join(h(1em))]
}

// ---------- 目录 ----------
#let toc() = {
  front-chapter(outlined: false)[目#h(1em)录]
  outline(title: none, depth: 3)
}
#let list-of-figures() = {
  front-chapter(outlined: false)[图目录]
  outline(title: none, target: figure.where(kind: image))
}
#let list-of-tables() = {
  front-chapter(outlined: false)[表目录]
  outline(title: none, target: figure.where(kind: table))
}
#let symbols(body) = { plain-chapter[主要符号对照表]; body }

// ---------- 附录与结尾 ----------
#let appendix() = {
  pagebreak(weak: true)
  appendix-state.update(true)
  counter(heading).update(0)
}
#let references(path, style: "gb-7714-2015-numeric") = {
  plain-chapter[参考文献]
  bibliography(path, title: none, style: style)
}
#let acknowledgements(body) = { plain-chapter[致#h(1em)谢]; body }
#let resume(body) = { plain-chapter[个人简介及攻读学位期间取得的研究成果]; body }
