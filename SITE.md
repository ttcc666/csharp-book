# csharp-book Website Guide

这个学习目录本身就是一个 `mdBook` 项目，可以直接生成静态网站。

## 1) 本地构建

在项目根目录执行：

```powershell
& '.\scripts\build-site.ps1'
```

构建完成后，网站文件在 `book/` 目录，入口是 `book/index.html`。

## 2) 本地预览

```powershell
& '.\scripts\serve-site.ps1'
```

默认地址：`http://127.0.0.1:3000`

如果不希望自动打开浏览器：

```powershell
& '.\scripts\serve-site.ps1' -NoOpen
```

如果要改端口：

```powershell
& '.\scripts\serve-site.ps1' -Port 4000
```

## 3) GitHub Pages 自动发布（推荐）

仓库里已经提供工作流：`.github/workflows/deploy-book.yml`。

你只需要：

1. 把这个目录放进一个 GitHub 仓库并推送到 `main` 或 `master` 分支。
2. 在 GitHub 仓库设置里开启 Pages：`Settings` -> `Pages` -> `Source` 选择 `GitHub Actions`。
3. 之后每次 `git push`，都会自动构建并发布网站。

如果部署失败，先检查这三项：

1. `Settings` -> `Pages` -> `Source` 是否已经选择 `GitHub Actions`
2. `Actions` 页里 `Deploy mdBook to GitHub Pages` 的失败步骤是 `build` 还是 `deploy`
3. 仓库默认分支是否为 `main` 或 `master`

## 4) 目录说明

- `src/`：书籍 Markdown 源内容
- `book.toml`：mdBook 配置
- `.tools/bin/`：项目内工具（`mdbook.exe`、`mdbook-mermaid.exe`）
- `book/`：生成后的静态网站
- `.github/workflows/deploy-book.yml`：GitHub Pages 自动发布配置
