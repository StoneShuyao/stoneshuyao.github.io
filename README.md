# Shuyao Shi · 个人主页

[About](https://stoneshuyao.github.io/) · [Publications](https://stoneshuyao.github.io/publications/) · [Projects](https://stoneshuyao.github.io/projects/) · [Teaching & Service](https://stoneshuyao.github.io/teaching-service/) · [Awards](https://stoneshuyao.github.io/awards/)

本网站基于 [al-folio v1](https://github.com/alshedivat/al-folio/tree/142556330922005ac11aa0ac888a13fcf8afd92f) 和官方 `al_folio_core` 主题，包含五个主要页面和三个项目详情页。依赖版本由 `Gemfile.lock` 锁定。

## 本地工作流

使用 Ruby 4.0 和 Bundler 4。在项目目录运行 `bin/site install` 安装依赖，随后运行 `bin/site serve` 预览。

| 命令 | 用途 |
| --- | --- |
| `bin/site serve` | 生成预览并启动本机网站。在浏览器打开 [本地首页](http://127.0.0.1:4000/)，按 Ctrl+C 停止。 |
| `bin/site preview` | 生成完整网站、单文件首页和旧版预览网址的跳转页。服务运行时执行此命令，随后刷新浏览器即可。 |
| `bin/site build` | 独立构建完整网站，不生成本地预览专用文件。 |
| `bin/site release` | 在本机生成正式版到 `_release/`，自动运行 `bin/check --release`。此命令不会上传文件。 |
| `bin/check` | 检查全部页面的导航、本地链接、原图与缩略图，以及论文、项目、教学、服务和奖项记录。 |
| `bin/thumbnails` | 替换照片、论文或项目原图后，重新生成各尺寸的 WebP 文件和尺寸清单。 |
| `bin/site audit` | 对比本站定制模板和官方主题版本。 |
| `bin/site install` | 首次安装依赖或在切换 Ruby 后重新安装。 |

预览命令还会生成 [单文件首页](_site/About-Preview.html)，可在只加载单个文件的预览窗口中查看排版、照片与配图。跨页导航、PDF 和视频请在浏览器中查看。

本地预览和正式版都构建过之后，可在浏览器中打开[搜索与分享预览](http://127.0.0.1:4000/Sharing-Preview.html)。该示意页读取最近一次正式构建的标题、摘要和图片。修改这些内容后，重新运行 `bin/site release` 并刷新示意页。实际显示取决于各平台。

构建输出位于 `_site`，这里的文件会在下次构建时替换。桌面及手机参考截图留在 `_previews`。迁移到其他电脑时可用 Ruby 4.0 和 Bundler 4 执行 `bundle install` 和 `bundle exec jekyll build`。

## 内容位置

| 内容 | 源文件 |
| --- | --- |
| 个人介绍、职位、单位和办公地址 | `_pages/about.md` |
| 研究兴趣、学术经历 | `_includes/research.md` 和 `_includes/highlights.md` |
| 邮箱、学术账号和 CV 链接 | `_data/socials.yml` |
| 照片和简历 | `assets/img/shuyao-shi.jpg` 和 `assets/pdf/Shuyao-Shi-CV.pdf` |
| 论文引用和摘要 | `_bibliography/papers.bib` 和 `_data/abstracts.json` |
| 论文顺序、显示标题、会议、奖项及链接 | `_data/papers.yml` |
| 论文 PDF 与配图 | `assets/pdf/<id>.pdf` 和 `assets/publications/<id>.webp` |
| 项目标题、简介、论文分组与图注 | `_projects/<slug>.md` |
| 项目子页配图及本地视频 | `assets/projects/` |
| 课程、学术服务和学生指导 | `_pages/teaching-service.md` |
| 研究奖项、奖学金及荣誉 | `_pages/awards.md` |
| 导航 | `_data/navigation.yml` |

### 图片与公开文件

- 原图在 `assets/img/`、`assets/publications/` 和 `assets/projects/`。沿用头像文件名 `shuyao-shi.jpg`。缩略图在 `assets/thumbs/`，尺寸清单位于 `_data/image_sizes.json`。更新图片时依次运行 `bin/thumbnails`、`bin/site preview`、`bin/check`。生成缩略图需要 Python 3 及 libwebp 的 `cwebp`、`webpinfo`。部署时直接带上生成文件即可。
- 列表使用响应式缩略图。点击图片时读取原图，项目详情页也可按显示密度直接使用高清图。替换原图时请同时更新替代文字。若从网站撤下一张图片，也要移除对应缩略图。
- 站内 CV 使用 Overleaf 公开版编译的 PDF。该文件中的邮箱与首页邮件图标分开维护。
- 可选工具 `bin/clean-pdf-paths.py` 仅移除 TeX 记录的 `/PTEX.FileName` 字段，适用于无签名、无表单的论文。它在临时目录中处理副本，逐页比较文字、链接和渲染结果，校验通过后生成新文件，拒绝覆盖已有文件。它不会自动替换站内 PDF，也不会清除正文或其他元数据中的个人信息。

HEVEN 和 milliEye 的站内副本已清理。后续替换原稿时，可在安装了 `pikepdf` 和 `PyMuPDF` 的环境中运行以下示例。请把输入路径换成未清理的原稿，检查输出后再更新站内副本。

```sh
python3 bin/clean-pdf-paths.py ../paper-original.pdf ../paper-clean.pdf
```

### 维护论文

- 有正式引用的论文在 `papers.bib` 中各占一个条目。每条以行首的 `@` 开始，文件只存引用原文。Jekyll Scholar 按引用键读取论文，下载文件和 BIB 展开内容共用该条引用。
- `papers.yml` 的顶级键对应 BibTeX 引用键，`id` 对应文件名和摘要键。Publications 按 `year` 倒序分组，同一年沿用文件中的排列顺序。首页按文件顺序展示 `selected: true` 的条目。会议年份与预印本年份可以不同。
- 新增论文时，把 PDF 放进 `assets/pdf`，用同一个 `id` 补充摘要。入选首页的论文还需要配图、图注和替代文字。可选的 `nowrap` 列表用于在 Publications 页保持标题中的特定词组不换行。
- LociNav 和 HEVEN 暂用 `pending: true`，只在 YAML 保存显示信息。取得公开引用后，将条目放入 `papers.bib`，把 YAML 顶级键改为新引用键，移除 `pending`、临时标题和作者列表，保留原来的 `id`。重新构建即可启用 BIB。
- Motion-MLLM 使用 Google Scholar 条目 `shi2026feeling`。该引用对应 arXiv:2603.17980，作者姓名的显示修正只作用于网页。
- 当前独立构建包含 12 篇论文及 CV。首页列出其中 6 篇。两页的 ABS 和 BIB 使用同一套按钮逻辑，Publications 另按可用行宽折叠作者名单。

### 维护项目

- 每个项目对应 `_projects/` 中的一个 Markdown 文件。文件名决定子页地址和总览锚点，`order` 决定排列顺序，`cover` 指向已有论文配图的 ID。
- 每条 `papers` 记录通过 `id` 复用论文标题、会议简称、摘要和 PDF。总览显示 `topic`，子页显示 `figures` 中的系统图或部署图。摘要以 `\n\n` 分段，About 和 Publications 展开摘要时保持单段格式。
- 子页可用 `local_video` 指定站内演示视频，或用 `talk` 和 `talk_title` 指定会议报告。其余视频沿用论文的 YouTube 链接，点击播放时才加载播放器。
- 修改源文件后运行 `bin/site preview` 和 `bin/check`，在浏览器中刷新页面。单独构建用 `bin/site build`，不需要旧预览目录。

### 维护教学、服务和奖项

- 课程信息按 `courses` 的顺序显示。学术服务按 `service` 中的角色分组，以纯文字展示。指导学生的论文列表 `mentoring.papers` 通过论文 ID 引用名称及会议简称。
- 与论文关联的研究奖项填写 `paper` 和 `venue`，奖项名称、年份和论文简称由 `_data/papers.yml` 提供。其他研究奖项直接填写 `title`、`venue` 和 `year`。奖学金与荣誉放入 `scholarships`。
- 两页底部的 CV 链接与 About 共用 `_data/socials.yml` 中的 CV 地址。

## 自动发布

推送到 `main` 后，[GitHub Actions](https://github.com/StoneShuyao/stoneshuyao.github.io/actions/workflows/pages.yml) 自动运行 `bin/site release`。检查通过后，工作流将 `_release/` 发布到 GitHub Pages。若构建或检查失败，原网站保持不变。可在 Actions 中选中 `main` 手动重跑。

仓库中的源码、图片和 PDF 在推送时即公开。更新前请检查 `git diff --cached --stat` 和待提交的 PDF。本地修改、预览和提交均不会触发上线。

本地预览使用 `noindex,nofollow`。正式版叠加 `_config.production.yml`，以 `https://stoneshuyao.github.io/` 为根网址，生成规范链接、分享卡片、`sitemap.xml` 和 `robots.txt`。头像沿用 About 的照片，摘要取自各页的 `description` 或站点简介。

发布时只使用通过检查的 `_release/` 静态文件。该目录和 `_site/`、`_previews/` 都已由 Git 忽略。站点的源文件目录是这个项目本身，CV 和论文只需加入确认可公开的 PDF。Overleaf 工程、私人资料、旧预览和本机工具都放在项目之外。
