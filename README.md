# 河北大学研究生学位论文模板（LaTeX + Typst）

本项目是依据 [《河北大学研究生学位论文撰写规范（2026 版）》](spec/河北大学研究生学位论文撰写规范(2026版).pdf)（学位评定委员会办公室，2026 年 1 月）整理的非官方模板。
可选择 LaTeX 或 Typst 版本。写作方法和格式调整位置见 [使用说明.md](使用说明.md)。

```
template/
├── spec/                  规范原文 PDF
├── degree-thesis-latex/   hbuthesis.cls（文档类）、main.tex（示例）、refs.bib、figures/
└── degree-thesis-typst/   hbuthesis.typ（模板库）、main.typ（示例）、refs.bib、figures/
```

## 编译

LaTeX（XeLaTeX 或 LuaLaTeX；参考文献用 BibTeX + gbt7714）：

```bash
cd degree-thesis-latex && latexmk -xelatex main.tex
```

```bash
cd degree-thesis-latex && tectonic -X compile main.tex
```

Typst（≥ 0.13）：

```bash
cd degree-thesis-typst && typst compile main.typ
```

## 规范对照

| 项目 | 规范要求（表 4-2 / 4-3 / 4-5 / 5-1 / 5-3） | 模板实现 |
|---|---|---|
| 页面 | A4；上 34 mm、下 25 mm、左右 25 mm；页眉 25 mm、页脚 22 mm | geometry / `page.margin` |
| 页眉 | 宋体五号居中，奇数页本章标题，偶数页“河北大学博士/硕士学位论文” | 参照示例 6.4，页眉文字下方留白，双线为上粗下细 |
| 页码 | 小五号居中；摘要起大写罗马数字，正文起阿拉伯数字 | `\frontmatter` `\mainmatter` / `set page(numbering)` |
| 章标题 | 黑体三号居中，段前后各 1 行，"第1章"后空 2 个半角字符 | ctexset chapter / `show heading.where(level: 1)` |
| 二、三、四级标题 | 黑体小三 / 四号 / 小四，居左 | 同上 |
| 正文 | 宋体小四 + Times New Roman，1.5 倍行距，首行缩进 2 字符 | `zihao=-4, linespread=1.5` / `par(leading: 0.84em)` |
| 摘要标题 | 黑体小二居中；关键词三字黑体加粗 | `abstract-zh` / `abstract-en` |
| 目录 | 标题黑体小二；章 宋体四号，二三级 小四，缩进 2/4 字符 | tocloft / `outline` |
| 图题 | 图下方，宋体 11 pt 居中，"图 2-1"后空 1 字；英文图题另起一行 | `\bicaption{中}{英}` / `bicap[中][英]` |
| 表题 | 表上方，同上；三线表上下线 1.5 磅、中线 1 磅，表内 11 pt | booktabs / `three-line-table` |
| 表达式 | 居中，编号 (3.2) 右对齐，段前后 6 磅 | amsmath / `math.equation` |
| 文献引用 | 上角标 [1]，GB/T 7714 顺序编码制；条目五号，悬挂缩进 2 字符 | gbt7714 / `gb-7714-2015-numeric` |
| 脚注 | 序号 ①②③ 上标，内容五号宋体单倍行距 | `\textcircled` / `footnote(numbering: "①")` |
| 封面、题名页 | 示例 6.1、6.2；题目方正小标宋小一，信息项黑体四号 | `\makecover` `\maketitlepage` / `cover` `title-page` |
| 参考文献、附录、致谢、个人简介 | 不编号章标题样式 | `\hbuchapter` / `plain-chapter` |

## 使用说明

- 论文信息：LaTeX 在 `\hbusetup{...}` 填写，类选项 `master|doctor`、`academic|professional`；Typst 在 `main.typ` 顶部的 `info` 字典填写。
- 校徽：放到 `figures/hbu-logo.png`。LaTeX 文件不存在时自动改为文字；Typst 在 `info.logo` 传入 `image(...)`，`none` 时为文字。
- 声明页（原创性声明、使用授权说明、保护知识产权声明）须从研究生院网站下载打印并手签，模板只留占位页。
- 封面题目要求"方正小标宋简体"，本机未安装时退回宋体粗体；安装后 LaTeX 自动识别 `FZXiaoBiaoSong-B05S`，Typst 需在 `hbuthesis.typ` 的 `title-font` 前加该字体名。
- 字体按 macOS 自带字体配置（Songti SC、Heiti SC、Times New Roman）；Windows/Linux 改为 SimSun、SimHei 或 Fandol 系列。
- Typst 内置的 GB/T 7714 样式为 2015 版，规范引用的是 2025 版，著录格式差异很小，提交前按 4.9.4 节核对即可。
- `main.tex` 已用 tectonic（XeTeX）和 realtime-tex 自带的 LuaLaTeX（TeX Live 2026）编译通过；`main.typ` 用 Typst 0.15 编译通过。

## 安装 TeX Live 2026（Homebrew）

realtime-tex 只支持 LuaLaTeX，需要一套完整的 TeX Live。推荐装无 GUI 的 MacTeX（即 TeX Live 2026 全集，约 5 GB，安装器会要求管理员密码）：

```bash
brew install --cask mactex-no-gui
```

安装后新开终端，确认版本：

```bash
/Library/TeX/texbin/lualatex --version
```

如果嫌大，可以装精简版 BasicTeX（约 100 MB）再按需补包：

```bash
brew install --cask basictex
```

```bash
sudo tlmgr update --self && sudo tlmgr install ctex xecjk luatexja fandol gbt7714 fancyhdr tocloft caption subcaption booktabs multirow enumitem latexmk
```

realtime-tex 对接：按其 README，设置 `RTEX_TEXLIVE_BIN=/Library/TeX/texbin` 指向已装好的 TeX Live，或让它首次使用时自行下载最小 TeX Live；之后用 `rtex doctor` 确认能找到 LuaLaTeX。模板不依赖 tectonic。

realtime-tex 自带的最小 TeX Live 缺 `tocloft`、`gbt7714` 和 `bigfoot`（提供 perpage），用它自己的 tlmgr 补装一次即可（无需 sudo）：

```bash
"$HOME/Library/Application Support/Devin/User/globalStorage/henryxiaoyang.realtime-tex/texlive/build/texlive/bin/universal-darwin/tlmgr" install tocloft gbt7714 bigfoot
```

以后类文件再引入新宏包，用同一命令 `tlmgr install <包名>` 补装。
