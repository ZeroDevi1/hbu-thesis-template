%% hbuthesis.cls —— 河北大学研究生学位论文 LaTeX 模板
%% 依据：《河北大学研究生学位论文撰写规范（2026 版）》（见 ../spec/）。
%% 引擎：XeLaTeX 或 LuaLaTeX（realtime-tex 只支持 LuaLaTeX；tectonic 为 XeTeX）。
%% 参考文献：gbt7714 + BibTeX（顺序编码制，上标）。
%%
%% 规范对照（表 4-5、5-1、4-2、4-3、5-3）：
%%   页面     A4；上 34 mm、下 25 mm、左右 25 mm；页眉 25 mm、页脚 22 mm
%%   页眉     宋体五号居中；奇数页为本章标题，偶数页为"河北大学硕士/博士学位论文"
%%   页码     小五号居中；摘要至正文前用大写罗马数字，正文起用阿拉伯数字
%%   章标题   黑体三号居中，段前后各 1 行；"第1章" 与题名间空 2 个半角字符
%%   二级标题 黑体小三居左；三级 黑体四号；四级 黑体小四
%%   正文     宋体小四 + Times New Roman，1.5 倍行距，首行缩进 2 字符
%%   图题     图下方，宋体 11 pt 居中，"图 2-1" 后空 1 个汉字；段前 6 磅、段后 12 磅
%%   表题     表上方，宋体 11 pt 居中；三线表上下线 1.5 磅、中线 1 磅；表内 11 pt
%%   表达式   居中，编号 (3.2) 右对齐，Times New Roman 12 pt，段前后 6 磅
%%   参考文献 不编号章标题；条目五号宋体，悬挂缩进 2 字符；GB/T 7714
%%   脚注     序号①②③上标，内容五号宋体单倍行距
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{hbuthesis}[2026/10/11 v1.0 Hebei University thesis template]

% ---------- 类选项 ----------
\RequirePackage{expl3,l3keys2e}
\ExplSyntaxOn
\keys_define:nn { hbu / class }
  {
    master     .code:n = { \tl_set:Nn \l__hbu_degree_tl { 硕士 } },
    doctor     .code:n = { \tl_set:Nn \l__hbu_degree_tl { 博士 } },
    academic   .bool_set:N = \l__hbu_academic_bool,
    academic   .initial:n  = true,
    professional .code:n = { \bool_set_false:N \l__hbu_academic_bool },
  }
\tl_new:N \l__hbu_degree_tl
\tl_set:Nn \l__hbu_degree_tl { 硕士 }
\ProcessKeysOptions { hbu / class }
\ExplSyntaxOff

\LoadClass[a4paper,zihao=-4,UTF8,twoside,openany,linespread=1.5]{ctexbook}
% zihao=-4：正文小四；ctex 行距基数 1.3 倍字号，linespread=1.5 → 12 pt × 1.3 × 1.5 ≈ 23.4 pt，
% 与 Word "1.5 倍行距" 一致。

% ---------- 页面 ----------
\RequirePackage[a4paper,top=34mm,bottom=25mm,left=25mm,right=25mm,
  headheight=5mm,headsep=4mm,footskip=8mm]{geometry}

% ---------- 字体 ----------
\RequirePackage{fontspec}
\setmainfont{Times New Roman}
% 封面/题名页题目要求"方正小标宋简体"，本机没有时退回 Songti SC 粗体。
% 注意须用 \setCJKfamilyfont 而非 \newfontfamily：后者只影响西文字体，中文字符仍由 CJK 字族决定。
\IfFontExistsTF{FZXiaoBiaoSong-B05S}
  {\setCJKfamilyfont{hbutitle}{FZXiaoBiaoSong-B05S}}
  {\IfFontExistsTF{STZhongsong}
    {\setCJKfamilyfont{hbutitle}{STZhongsong}}
    {\setCJKfamilyfont{hbutitle}{Songti SC}[UprightFont={* Bold},BoldFont={* Black}]}}
\newcommand{\hbutitlefont}{\CJKfamily{hbutitle}}

% ---------- 常用宏包 ----------
\RequirePackage{amsmath,amssymb,amsthm,bm}
\RequirePackage{graphicx,booktabs,array,multirow,longtable}
\RequirePackage{caption,subcaption}
\RequirePackage{fancyhdr,tocloft,etoolbox,enumitem}
\RequirePackage{perpage}   % 脚注每页单独排序（规范 4.7）；属于 bigfoot 包
\RequirePackage[sort&compress]{gbt7714}
\setcitestyle{super,square}
\RequirePackage[hidelinks]{hyperref}
\hypersetup{pageanchor=false}   % 封面等无编号页不建页锚，避免 "@page already defined"

% ---------- 元信息 ----------
\ExplSyntaxOn
\keys_define:nn { hbu / info }
  {
    title-zh      .tl_set:N = \hbu@titlezh,
    title-en      .tl_set:N = \hbu@titleen,
    author        .tl_set:N = \hbu@author,
    student-id    .tl_set:N = \hbu@studentid,
    supervisor    .tl_set:N = \hbu@supervisor,
    supervisor2   .tl_set:N = \hbu@supervisortwo,
    degree-type   .tl_set:N = \hbu@degreetype,
    major         .tl_set:N = \hbu@major,
    major-code    .tl_set:N = \hbu@majorcode,
    field         .tl_set:N = \hbu@field,
    department    .tl_set:N = \hbu@department,
    research      .tl_set:N = \hbu@research,
    defense-date  .tl_set:N = \hbu@defensedate,
    secrecy       .tl_set:N = \hbu@secrecy,
    clc           .tl_set:N = \hbu@clc,
    udc           .tl_set:N = \hbu@udc,
    logo          .tl_set:N = \hbu@logo,
  }
\NewDocumentCommand \hbusetup { m } { \keys_set:nn { hbu / info } { #1 } }
\NewDocumentCommand \hbudegree { } { \l__hbu_degree_tl }
\NewDocumentCommand \ifhbuacademic { m m } { \bool_if:NTF \l__hbu_academic_bool { #1 } { #2 } }
\ExplSyntaxOff
\hbusetup{secrecy={},clc={},udc={},logo={figures/hbu-logo.png},supervisor2={},field={},research={},major-code={}}

% ---------- 标题 ----------
\ctexset{
  chapter = {
    name = {第,章}, number = \arabic{chapter},
    format = \centering\heiti\zihao{3}, aftername = \hspace{\ccwd},
    beforeskip = 1.5\baselineskip, afterskip = 1.5\baselineskip,
    pagestyle = fancy,
  },
  section    = {format = \raggedright\heiti\zihao{-3}, aftername = \hspace{\ccwd},
                beforeskip = 0.5\baselineskip, afterskip = 0.3\baselineskip},
  subsection = {format = \raggedright\heiti\zihao{4},  aftername = \hspace{\ccwd},
                beforeskip = 0.3\baselineskip, afterskip = 0.2\baselineskip},
  subsubsection = {format = \raggedright\heiti\zihao{-4}, aftername = \hspace{\ccwd},
                beforeskip = 0.2\baselineskip, afterskip = 0.1\baselineskip},
  contentsname = {目\quad 录},
  listfigurename = {图目录}, listtablename = {表目录},
  bibname = {参考文献}, appendixname = {附录},
}
\setcounter{secnumdepth}{4}
\setcounter{tocdepth}{3}
% 不编号的章（摘要、参考文献、致谢等）：标题样式同章标题，并写入目录
\newcommand{\hbuchapter}[1]{\chapter*{#1}\markboth{#1}{#1}\addcontentsline{toc}{chapter}{#1}}

% ---------- 页眉页脚 ----------
\newcommand*{\hbuevenhead}{河北大学\hbudegree 学位论文}
\newcommand*{\hbu@runningstyle}{%
  \fancyhf{}
  \fancyhead[CE]{\songti\zihao{5}\hbuevenhead}
  \fancyhead[CO]{\songti\zihao{5}\leftmark}
  \fancyfoot[C]{\zihao{-5}\thepage}
  \renewcommand{\headrulewidth}{0pt}
  % 按示例 6.4 绘制上粗下细的双线。抵消双线高度以固定页眉文字基线。
  \renewcommand{\headrule}{%
    \vskip 0.75bp
    \hrule width\headwidth height 1.5bp
    \vskip 0.8bp
    \hrule width\headwidth height 0.75bp
    \vskip -3.8bp\relax}
}
\fancypagestyle{fancy}{\hbu@runningstyle}
\fancypagestyle{plain}{\hbu@runningstyle}
\fancypagestyle{empty}{\fancyhf{}\renewcommand{\headrulewidth}{0pt}\renewcommand{\headrule}{}}
\renewcommand{\chaptermark}[1]{\markboth{\CTEXthechapter\hspace{\ccwd}#1}{}}
\pagestyle{fancy}

% ---------- 目录 ----------
\renewcommand{\cfttoctitlefont}{\hfill\heiti\zihao{-2}}
\renewcommand{\cftaftertoctitle}{\hfill}
\renewcommand{\cftloftitlefont}{\hfill\heiti\zihao{-2}}
\renewcommand{\cftafterloftitle}{\hfill}
\renewcommand{\cftlottitlefont}{\hfill\heiti\zihao{-2}}
\renewcommand{\cftafterlottitle}{\hfill}
% 目录、图目录、表目录各自另起页并设置页眉
\providecommand{\@cfttocstart}{}\renewcommand{\@cfttocstart}{\clearpage\markboth{目\quad 录}{目\quad 录}}
\providecommand{\@cftlofstart}{}\renewcommand{\@cftlofstart}{\clearpage\markboth{图目录}{图目录}}
\providecommand{\@cftlotstart}{}\renewcommand{\@cftlotstart}{\clearpage\markboth{表目录}{表目录}}
\setlength{\cftbeforetoctitleskip}{1\baselineskip}
\setlength{\cftaftertoctitleskip}{1\baselineskip}
\renewcommand{\cftchapfont}{\songti\zihao{4}}
\renewcommand{\cftchappagefont}{\zihao{4}}
\renewcommand{\cftchapleader}{\cftdotfill{\cftdotsep}}
\renewcommand{\cftsecfont}{\songti\zihao{-4}}
\renewcommand{\cftsubsecfont}{\songti\zihao{-4}}
\setlength{\cftchapindent}{0em}
\setlength{\cftsecindent}{2\ccwd}
\setlength{\cftsubsecindent}{4\ccwd}
\setlength{\cftbeforechapskip}{0pt}
\renewcommand{\cftfigfont}{\songti\zihao{4}}
\renewcommand{\cfttabfont}{\songti\zihao{4}}
\renewcommand{\cftfigpresnum}{图~}
\renewcommand{\cfttabpresnum}{表~}
\setlength{\cftfignumwidth}{4em}
\setlength{\cfttabnumwidth}{4em}

% ---------- 图、表、公式 ----------
\renewcommand{\thefigure}{\thechapter-\arabic{figure}}
\renewcommand{\thetable}{\thechapter-\arabic{table}}
\renewcommand{\theequation}{\thechapter.\arabic{equation}}   % 规范表 4-5 示例为 (3.2)
\DeclareCaptionFont{hbucap}{\songti\fontsize{11pt}{13pt}\selectfont}
\captionsetup{font=hbucap,labelsep=quad,justification=centering,singlelinecheck=false}
\captionsetup[figure]{position=bottom,aboveskip=6pt,belowskip=12pt}
\captionsetup[table]{position=top,aboveskip=6pt,belowskip=12pt}
% 中英文对照图表题：\bicaption{中文}{English}，英文另起一行，前缀 Figure/Table 按浮动体类型选择；
% 图表目录只收中文题名。
\def\hbu@figstr{figure}
\newcommand{\bicaption}[2]{\caption[#1]{#1\protect\\
  \ifx\@captype\hbu@figstr Figure\else Table\fi~\csname the\@captype\endcsname\ #2}}
\captionsetup[sub]{font=hbucap,labelformat=parens}
\setlength{\heavyrulewidth}{1.5pt}
\setlength{\lightrulewidth}{1pt}
\AtBeginEnvironment{tabular}{\fontsize{11pt}{13pt}\selectfont}
\AtBeginEnvironment{longtable}{\fontsize{11pt}{13pt}\selectfont}
\setlength{\abovedisplayskip}{6pt}
\setlength{\belowdisplayskip}{6pt}
\setlength{\abovedisplayshortskip}{6pt}
\setlength{\belowdisplayshortskip}{6pt}

% ---------- 脚注：①②③，内容五号宋体单倍行距 ----------
\MakePerPage{footnote}
\renewcommand{\thefootnote}{\textcircled{\scriptsize\arabic{footnote}}}
\renewcommand{\footnotesize}{\zihao{5}\linespread{1}\selectfont}
\renewcommand{\footnoterule}{\vspace{2pt}\hrule width 0.3\textwidth height 0.4pt\vspace{2pt}}

% ---------- 参考文献：条目五号，悬挂缩进 2 字符 ----------
\renewcommand{\bibfont}{\zihao{5}}
\setlength{\bibhang}{2\ccwd}
\setlength{\bibsep}{0pt}
\renewcommand{\bibsection}{\hbuchapter{\bibname}}

% ---------- 封面 ----------
\newcommand{\hbu@coverline}[2]{{\heiti\zihao{4}\makebox[5\ccwd][s]{#1}：#2}}
\newcommand{\makecover}{%
  \clearpage\thispagestyle{empty}
  \begin{flushleft}
    \IfFileExists{\hbu@logo}{\includegraphics[height=14mm]{\hbu@logo}}{\heiti\zihao{2}河北大学}\par
    \vspace{8mm}
    {\songti\zihao{-4}\setlength{\baselineskip}{22pt}
      \makebox[4\ccwd][s]{密级}：\hbu@secrecy\par
      \makebox[4\ccwd][s]{分类号}：\hbu@clc\par
      \makebox[4\ccwd][s]{学校代码}：10075\par
      \makebox[4\ccwd][s]{学号}：\hbu@studentid\par}
    \vspace{18mm}
    \hspace{1\ccwd}{\heiti\zihao{0}\ifhbuacademic{\hbudegree 学位论文}{\hbudegree 专业学位论文}}\par
    \vspace{10mm}
    \hspace{1\ccwd}\parbox[t]{0.85\textwidth}{\hbutitlefont\zihao{-1}\linespread{1.3}\selectfont\hbu@titlezh}\par
    \vspace{28mm}
    \hspace{1\ccwd}\begin{tabular}{@{}l@{}}
      \setlength{\baselineskip}{28pt}
      \hbu@coverline{学位申请人}{\hbu@author}\\[10pt]
      \hbu@coverline{指导教师}{\hbu@supervisor}\\[10pt]
      \ifx\hbu@supervisortwo\@empty\else\hbu@coverline{}{\hbu@supervisortwo}\\[10pt]\fi
      \ifhbuacademic{\hbu@coverline{学位类别}{\hbu@degreetype}\\[10pt]\hbu@coverline{学科专业}{\hbu@major}\\[10pt]}
                    {\hbu@coverline{专业学位类别}{\hbu@degreetype}\\[10pt]\hbu@coverline{专业学位领域}{\hbu@field}\\[10pt]}
      \hbu@coverline{院系名称}{\hbu@department}\\[10pt]
      \hbu@coverline{答辩时间}{\hbu@defensedate}
    \end{tabular}
  \end{flushleft}
  \clearpage
}

% ---------- 题名页（示例 6.2） ----------
\newcommand{\hbu@uline}[1]{\underline{\makebox[14\ccwd][c]{#1}}}
\newcommand{\maketitlepage}{%
  \clearpage\thispagestyle{empty}
  {\songti\zihao{-4}
    \noindent\makebox[0.5\textwidth][l]{中图分类号：\hbu@clc}\makebox[0.5\textwidth][l]{学校代码：10075}\par
    \noindent\makebox[0.5\textwidth][l]{UDC 分类号：\hbu@udc}\makebox[0.5\textwidth][l]{\makebox[2\ccwd][s]{密级}：\hbu@secrecy}\par}
  \vspace{12mm}
  \begin{center}
    {\heiti\zihao{2}\ifhbuacademic{\hbudegree 学位论文}{\hbudegree 专业学位论文}}\par
    \vspace{10mm}
    {\hbutitlefont\zihao{-1}\linespread{1.3}\selectfont\hbu@titlezh\par}
    \vspace{4mm}
    {\bfseries\zihao{-1}\linespread{1.2}\selectfont\hbu@titleen\par}
    \vspace{12mm}
    {\heiti\zihao{4}\setlength{\baselineskip}{26pt}
      \makebox[5\ccwd][s]{学生姓名}：\hbu@uline{\hbu@author}\par
      \makebox[5\ccwd][s]{学号}：\hbu@uline{\hbu@studentid}\par
      \makebox[5\ccwd][s]{指导教师}：\hbu@uline{\hbu@supervisor}\par
      \makebox[5\ccwd][s]{学位类别}：\hbu@uline{\hbu@degreetype}\par
      \makebox[5\ccwd][s]{所属院系}：\hbu@uline{\hbu@department}\par
      \makebox[5\ccwd][s]{学科专业}：\hbu@uline{\hbu@major}\par
      \makebox[5\ccwd][s]{专业代码}：\hbu@uline{\hbu@majorcode}\par
      \makebox[5\ccwd][s]{研究方向}：\hbu@uline{\hbu@research}\par
      \makebox[5\ccwd][s]{培养单位}：\hbu@uline{河北大学}\par}
    \vspace{8mm}
    {\songti\zihao{-4}\hbu@defensedate}
  \end{center}
  \clearpage
}

% ---------- 声明页占位 ----------
% 原创性声明、使用授权说明、保护知识产权声明须从研究生院网站下载打印并手签，
% 此处仅预留页面；有 PDF 时可用 \includepdf（pdfpages 宏包）插入。
\newcommand{\makedeclaration}{%
  \clearpage\thispagestyle{empty}
  \begin{center}\heiti\zihao{-2}学位论文原创性声明、使用授权说明及保护知识产权声明\end{center}
  \vspace{2em}\noindent 本页由研究生院统一模板打印并签名后装订，电子版此处留空。
  \clearpage
}

% ---------- 摘要 ----------
\newenvironment{abstract-zh}{%
  \clearpage\markboth{摘\quad 要}{摘\quad 要}
  \addcontentsline{toc}{chapter}{摘\quad 要}
  \begin{center}\vspace{1\baselineskip}{\heiti\zihao{-2}摘\quad 要}\vspace{1\baselineskip}\end{center}
  % center 环境结束后紧跟的正文会被当作续段而不缩进，\par 恢复首段首行缩进
  \par
}{\par}
\newenvironment{abstract-en}{%
  \clearpage\markboth{Abstract}{Abstract}
  \addcontentsline{toc}{chapter}{Abstract}
  \begin{center}\vspace{1\baselineskip}{\bfseries\zihao{-2}Abstract}\vspace{1\baselineskip}\end{center}
  % 同上，恢复首段首行缩进
  \par
}{\par}
\newcommand{\keywordszh}[1]{\par\vspace{1\baselineskip}\noindent{\heiti\bfseries 关键词}\hspace{\ccwd}#1\par}
\newcommand{\keywordsen}[1]{\par\vspace{1\baselineskip}\noindent{\bfseries Key Words}\hspace{\ccwd}#1\par}

% ---------- 前置/正文/结尾切换 ----------
% 不用 book 类原始定义：其 \cleardoublepage 会在双面模式下插入带页眉的空白页
\renewcommand{\frontmatter}{\clearpage\@mainmatterfalse\pagestyle{fancy}\pagenumbering{Roman}}
\renewcommand{\mainmatter}{\clearpage\@mainmattertrue\pagenumbering{arabic}\hypersetup{pageanchor=true}}
% 附录：标题 "附录A  xxx"，图表公式按 A-1 编号
\let\hbu@appendix\appendix
\renewcommand{\appendix}{\hbu@appendix
  \ctexset{chapter={name={附录,}, number=\Alph{chapter}}}
  \renewcommand{\thefigure}{\thechapter-\arabic{figure}}
  \renewcommand{\thetable}{\thechapter-\arabic{table}}
  \renewcommand{\theequation}{\thechapter.\arabic{equation}}}
\newenvironment{acknowledgements}{\hbuchapter{致\quad 谢}}{\par}
\newenvironment{resume}{\hbuchapter{个人简介及攻读学位期间取得的研究成果}}{\par}
\newenvironment{symbols}{\hbuchapter{主要符号对照表}}{\par}

% ---------- 定理环境 ----------
\newtheorem{theorem}{定理}[chapter]
\newtheorem{lemma}[theorem]{引理}
\newtheorem{definition}[theorem]{定义}
\renewcommand{\proofname}{\heiti 证明}

\endinput
