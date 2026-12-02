// 河北大学研究生学位论文 Typst 模板示例。编译：typst compile main.typ
#import "hbuthesis.typ": *

#let info = (
  degree: "硕士",            // 硕士 | 博士
  academic: true,            // true 学术学位；false 专业学位（封面改用 专业学位类别 / 专业学位领域）
  title-zh: "基于低秩矩阵分解的医疗病历生成大模型参数高效微调方法研究",
  title-en: "Parameter-Efficient Fine-Tuning of Clinical Note Generation Models via Low-Rank Matrix Factorization",
  author: "某某某",
  student-id: "2025xxxxxx",
  supervisor: "某某某　教授",
  // supervisor2: "某某某　高级工程师",
  degree-type: "工学硕士",
  major: "控制科学与工程",
  major-code: "081100",
  field: "",
  research: "医学人工智能",
  department: "电子信息工程学院",
  defense-date: "二〇二七年五月",
  secrecy: "公开",
  clc: "TP391",
  udc: "004.8",
  logo: none,                // 有校徽时：image("figures/hbu-logo.png", height: 14mm)
)

#show: setup.with(degree: info.degree)

// ===== 前置部分 =====
#cover(info)
#title-page(info)
#declaration()

#set page(numbering: "I")
#counter(page).update(1)

#abstract-zh(keywords: ("低秩分解", "奇异值分解", "参数高效微调", "医疗病历生成"))[
  摘要的文字部分，主要内容。文字用小四号宋体。主要是简要说明研究工作的目的、方法、结果和结论，重点说明本论文的成果和新见解。硕士学位中文论文摘要字数要在 800–1000 字之间，博士学位论文在 1500–3000 字之间；不标注引用文献编号，避免使用公式、图表。
]

#abstract-en(keywords: ("low-rank factorization", "singular value decomposition", "parameter-efficient fine-tuning"))[
  The abstract in English should correspond to the Chinese abstract. It plays an important part in many aspects, such as studying and solving the practical problems of language application, and so on.
]

#toc()
#list-of-figures()   // 图表较多时保留，否则删除
#list-of-tables()

#symbols[
  #table(columns: 2, align: left,
    [$W_0$], [预训练权重矩阵],
    [$Delta W$], [微调引起的权重更新],
    [$r$], [低秩适配器的秩])
]

// ===== 正文 =====
#set page(numbering: "1")
#counter(page).update(1)

= 绪论
== 研究背景与意义
正文中文字体为宋体，英文字体为 Times New Roman，正文采用小四号字，段落行间距为 1.5 倍行距，段落前后间距为 0，首行缩进 2 字符。文中引用参考文献采用上角标 @hu2022lora，多篇文献连续标注 @eckart1936 @mirsky1960。需要注释时采用脚注#footnote[脚注序号用带圈数字上标，内容五号宋体，单倍行距。]。

=== 三级标题示例
==== 四级标题示例
四级标题为黑体小四，居左。

== 图、表与表达式
图应随文出现，图题置于图下方；如需中英文对照，英文图题另起一行。见#figref(<fig-example>)。

#figure(image("figures/example.svg", width: 60%),
  caption: bicap[截断奇异值分解相对误差随秩 $r$ 的变化][Relative error of truncated SVD versus rank $r$]) <fig-example>

表采用三线表，表题置于表上方，见#tabref(<tab-example>)。表中参数应标明量和单位的符号。

#figure(
  three-line-table(columns: 6,
    header: ([塔板型号], [筛板数量], [筛板旋角/(°)], [塔板高度/mm], [筛孔直径/mm], [筛板开孔率/%]),
    [A], [8], [90], [50], [4], [24.3],
    [B#sub[1]], [6], [90], [50], [4], [24.3],
    [C#sub[1]], [8], [60], [50], [4], [23.1]),
  caption: bicap[塔板型号及变化结构参数][Tray types and variable structural parameters]) <tab-example>

表达式居中，序号加圆括号置于右端。对任意秩不超过 $r$ 的矩阵 $X$，有
$ norm(M - X)_"F" >= norm(M - M_r)_"F" = sqrt(sum_(i=r+1)^p sigma_i^2), $ <eq-eym>
由#eqref(<eq-eym>)可知截断奇异值分解为最优低秩逼近 @eckart1936。较长的表达式应在"="或"+"等运算符之后转行，上下行尽可能在"="处对齐：
$ h &= W_0 x + Delta W x \
    &= W_0 x + alpha / r B A x . $ <eq-lora>

#theorem[（Eckart–Young–Mirsky）截断奇异值分解 $M_r$ 是 Frobenius 范数与谱范数意义下的最优秩 $r$ 逼近。] <thm-eym>

= 主体章节示例
== 第二章第一节
每一章从新页开始。本章内容略。由#thmref(<thm-eym>)可知……

= 结论
结论是对论文主要研究内容、结果和核心论点的提炼与概括。

// ===== 参考文献 =====
#references("refs.bib")

// ===== 附录 =====
#appendix()
= 仿真代码
每一附录均需另起页。附录中的图、表、公式按附录字母编号，如图 A-1、式 (A.1)。
$ E = m c^2 . $ <eq-app>
#eqref(<eq-app>)。

// ===== 结尾部分 =====
#acknowledgements[
  致谢内容可以包括国家科学基金、资助研究工作的奖学金基金，协助完成研究工作的组织或个人等。
]

#resume[
  #par(first-line-indent: 0em)[*个人简介*]
  某某某，男，1999 年生。2021 年获某大学学士学位，2025 年起于河北大学攻读硕士学位。

  #par(first-line-indent: 0em)[*攻读学位期间取得的研究成果*]
  + 某某某, 某某某. 论文题目[J]. 期刊名, 2026, 1(1): 1–10.
]
