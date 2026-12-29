;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-tokyo-night)

;; Font size
(setq doom-font (font-spec :family "Maple Mono NF CN" :size 20))

;; hide the title at the top
(add-to-list 'default-frame-alist '(undecorated-round . t))
(add-to-list 'default-frame-alist '(undecorated . t))

(when (display-graphic-p)
  (set-frame-parameter nil 'undecorated-round t)
  (set-frame-parameter nil 'undecorated t))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode +1)
(setq display-line-numbers-excluded-modes
      '(pdf-view-mode
        nov-mode
        image-mode))

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/Orgs/")

;; --- 让 Emacs 找到 npm -g 装的 CLI（typescript-language-server / tsserver / prettier
;;     都装在 ~/.local/bin，GUI 启动的 Emacs 的 PATH 里常常没有它）---
(let ((local-bin (expand-file-name "~/.local/bin")))
  (when (file-directory-p local-bin)
    (add-to-list 'exec-path local-bin)
    (setenv "PATH" (concat local-bin path-separator (or (getenv "PATH") "")))))

(marginalia-mode t)
;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; ;; Reader for epub
(add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode))

;;;; Soft wrap
(setq-default fill-column 80)
;; Soft wrap with visual indicators
(global-visual-line-mode 1)
(global-display-fill-column-indicator-mode 1)
;; Customize indicator
(setq display-fill-column-indicator-character ?\u2502)
(set-face-foreground 'fill-column-indicator "#4a4a4a")

;; ;; Images display in org mode
(after! org
  ;; auto display inline images
  (setq org-startup-with-inline-images t)
  ;; more format and zoom
  (setq org-image-actual-width nil)
  (setq org-display-remote-inline-images 'download)
  ;; Enable corfu in org-mode
  (add-hook 'org-mode-hook #'corfu-mode)
  ;; Better completion settings for Org
  (setq org-completion-use-ish t)  ; Fuzzy completion for tags/properties
  ;; Optional: Enable specific completions
  (setq org-use-property-inheritance t)
  ;; imenu / consult-imenu 索引的标题深度，默认只有 2
  (setq org-imenu-depth 6)
  (add-hook 'org-mode-hook
            (lambda ()
              (visual-line-mode 1)
              (adaptive-wrap-prefix-mode 1))))
(add-hook 'org-mode-hook #'org-display-inline-images)

;; --- org-sidebar：org 专用大纲侧栏（树视图）---
(use-package! org-sidebar
  :after org
  :config
  (setq org-sidebar-tree-side 'right              ; 侧栏放右边
        ;; RET 直接跳回源 buffer；默认的 jump-indirect 会另开一个 indirect buffer
        org-sidebar-tree-jump-fn #'org-sidebar-tree-jump-source)
  ;; 侧栏默认可能占掉一半屏幕，打开后收窄到 36 列
  (add-hook 'org-sidebar-window-after-display-hook
            (lambda ()
              (when (> (window-total-width) 36)
                (window-resize (selected-window)
                               (- 36 (window-total-width)) t)))))
;;
;; Set up super-save：空闲 / 窗口失焦 / 切换 buffer 时自动保存
(use-package! super-save
  :demand t
  :config

  (setq super-save-auto-save-when-idle t    ; 空闲时自动保存
        super-save-idle-duration 10         ; 空闲 10 秒后保存
        super-save-when-focus-lost t        ; 鼠标移出时保存
        super-save-when-buffer-switched t   ; 切换 buffer 时保存
        super-save-silent t                 ; 静默保存
        super-save-remote-files nil         ; 不自动保存 TRAMP 远程文件
        super-save-exclude '("\\.gpg$" "\\.age$")) ; 排除加密文件
  (super-save-mode +1))
;;
;; ;; Set up corfu
(after! corfu
  (setq corfu-auto t
        corfu-auto-prefix 2
        corfu-auto-delay 0.2
        corfu-cycle t
        corfu-quit-at-boundary 'separator
        corfu-quit-no-match 'separator
        corfu-preview-current t
        corfu-preselect 'prompt
        corfu-on-exact-match 'insert
        corfu-popupinfo-delay '(0.5 . 0.2))
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))

;;
;; ===================
;; LSP Configurations
;; ===================
;;
;; Generic LSP setup
(after! lsp-mode
  (setq lsp-inlay-hint-enable t
        lsp-idle-delay 0.5
        lsp-completion-provider :capf
        lsp-auto-guess-root nil
        lsp-enable-folding nil
        lsp-enable-snippet nil
        lsp-enable-symbol-highlighting nil
        lsp-enable-text-document-color nil
        lsp-completion-enable-additional-text-edit nil
        ;; Fix content modified errors
        lsp-enable-file-watchers nil
        lsp-response-timeout 10
        lsp-enable-on-type-formatting nil
        lsp-enable-file-notifications nil
        lsp-enable-suggest-on-release-modifiers nil
        lsp-enable-links nil
        lsp-keep-workspace-alive nil
        lsp-restart 'auto-restart
        lsp-file-watch-threshold 2000)

  (add-hook! 'lsp-mode-hook #'lsp-inlay-hints-mode)

  ;;;; Rust
  (setq lsp-rust-analyzer-cargo-watch-command "clippy"
        lsp-rust-analyzer-proc-macro-enable t
        lsp-rust-analyzer-cargo-load-out-dirs-from-check t

        ;; Import settings
        lsp-rust-analyzer-import-granularity "module"
        lsp-rust-analyzer-import-group "std"
        lsp-rust-analyzer-import-prefix "crate"

        ;; Inlay hints
        lsp-rust-analyzer-display-chaining-hints t
        lsp-rust-analyzer-display-parameter-hints t
        lsp-rust-analyzer-display-lifetime-elision-hints-enable "skip_trivial"
        lsp-rust-analyzer-display-closure-return-type-hints t

        lsp-rust-all-features t
                                        ; lsp-rust-analyzer-server-display-inlay-hints t
        lsp-rust-analyzer-diagnostics-disabled '["unresolved-proc-macro"]
        lsp-rust-analyzer-exclude-dirs '[".git" "target"])

  ;;;; C/C++
  (add-to-list 'lsp-language-id-configuration
               '(c-mode . "c"))
  (add-to-list 'lsp-language-id-configuration
               '(c++-mode . "cpp"))

  (setq lsp-clients-clangd-executable "clangd"
        lsp-clients-clangd-args '("--background-index"
                                  "--clang-tidy"
                                  "--header-insertion=iwyu"
                                  "--log=error"
                                  "--compile-commands-dir=."
                                  "--completion-style=detailed"
                                  "--header-insertion-decorators=0"
                                  "--header-insertion=never"
                                  "--pch-storage=memory"
                                  "-j=4"))
  ;; auto format and LSP for C/C++
  (add-hook 'c-mode-hook #'lsp-deferred)
  (add-hook 'c++-mode-hook #'lsp-deferred)

  ;;;; JavaScript / TypeScript (ts-ls = typescript-language-server)
  ;; 安装位置：~/.local/bin/typescript-language-server（npm i -g 装到这里）
  ;; 注意必须搭配 typescript@5（TS 7 不再提供 tsserver.js，ts-ls 无法启动）。
  (setq lsp-clients-typescript-tls-path
        (or (executable-find "typescript-language-server")
            (expand-file-name "~/.local/bin/typescript-language-server"))
        lsp-clients-typescript-server-args '("--stdio")
        ;; 项目里有 node_modules/typescript 就优先用项目自带的版本
        lsp-clients-typescript-prefer-use-project-ts-server t
        lsp-clients-typescript-disable-automatic-typing-acquisition t
        ;; 补全与诊断相关的偏好
        lsp-javascript-suggest-complete-function-calls t
        lsp-typescript-suggest-complete-function-calls t
        lsp-typescript-report-style-checks-as-warnings t
        ;; lsp-mode 自带的 code lens 关掉（与上面的 lsp-lens-enable nil 保持一致）
        lsp-javascript-references-code-lens-enabled nil
        lsp-typescript-references-code-lens-enabled nil
        lsp-typescript-implementations-code-lens-enabled nil)

  ;; `:lang javascript +lsp` 已给 js-mode/js-ts-mode/typescript-mode/
  ;; typescript-ts-mode/tsx-ts-mode 挂好 `lsp!'，此处不再重复加 hook。


  (after! lsp-ui
    (setq lsp-ui-doc-enable t           ; 启用文档悬浮
          lsp-ui-doc-show-with-cursor t
          lsp-ui-doc-show-with-mouse t
          lsp-ui-doc-position 'at-point
          lsp-ui-doc-delay 0.6           ; 延迟显示时间
          lsp-ui-doc-max-height 40       ; 最大高度
          lsp-ui-doc-max-width 120

          lsp-ui-doc-offset 2

          ;; sideline settings
          lsp-ui-sideline-enable nil
          lsp-ui-sideline-show-diagnostics nil
          lsp-ui-sideline-show-hover nil))
  ;;
  ;; ;; Rust LSP setup
  (after! rustic
    (setq rustic-rustfmt-path "rustfmt"
          rustic-rustfmt-args '("--edition" "2024")
          rustic-cargo-path "cargo"
          rustic-lsp-server 'rust-analyzer
          rustic-format-on-save nil
          rustic-cargo-check t
          ;; Reduce conflicts with LSP
                                        ; rustic-analyzer-command '("rust-analyzer")
          rustic-format-trigger-marker nil))
                                        ; (add-hook 'rustic-mode-hook #'lsp-deferred))

  (setq lsp-lens-enable nil  ; Disable code lenses if you don't use them
        lsp-headerline-breadcrumb-enable nil  ; Can be distracting
        lsp-modeline-code-actions-enable nil))  ; Reduces modeline clutter

;;
;;
;; =======================
;; Additional Keybindings
;; =======================
;; ;; global ripgrep
(map! :leader
      "r p" #'consult-ripgrep)

;; Corfu keybindings
(map! :map corfu-map
      "TAB" #'corfu-insert
      "RET" #'corfu-insert
      "C-n" #'corfu-next
      "C-p" #'corfu-previous
      "C-j" #'corfu-next
      "C-k" #'corfu-previous)

(map! :leader
      :desc "Toggle org tree sidebar" "t s" #'org-sidebar-tree-toggle)

(map! :leader
      :desc "LSP Format" "c f" #'lsp-format-buffer
      :desc "LSP Rename" "c r" #'lsp-rename
      :desc "LSP Actions" "c a" #'lsp-execute-code-action)

;; ===================
;; Additional Development Settings
;; ===================

;; Better compilation experience
(setq compilation-scroll-output 'first-error)

;; Code formatting
(after! cc-mode
  (setq c-default-style "linux"
        c-basic-offset 4))

;; Tree-sitter enhancements
;; NOTE: 之前这里写的是 `(after! treesitter ...)`，但 Emacs 里并没有名为
;;   `treesitter` 的 feature（内置包是 `treesit`），所以那段其实从没执行过；
;;   而且用 `setq` 会把 Doom 自带的语法配方整表覆盖掉。改成 `treesit` +
;;   只补缺（已有 Doom 配方就跳过）。
(after! treesit
  (dolist (recipe '((rust . ("https://github.com/tree-sitter/tree-sitter-rust"))
                    (c . ("https://github.com/tree-sitter/tree-sitter-c"))
                    (cpp . ("https://github.com/tree-sitter/tree-sitter-cpp"))
                    (javascript . ("https://github.com/tree-sitter/tree-sitter-javascript"))
                    (typescript . ("https://github.com/tree-sitter/tree-sitter-typescript"
                                   nil "typescript/src"))
                    (tsx . ("https://github.com/tree-sitter/tree-sitter-typescript"
                            nil "tsx/src"))))
    (unless (assq (car recipe) treesit-language-source-alist)
      (add-to-list 'treesit-language-source-alist recipe))))

;; DAP (Debug Adapter Protocol) setup for future debugging
(after! dap-mode
  (setq dap-auto-configure-features '(breakpoints console))
  (dap-ui-mode 1)
  (dap-ui-controls-mode 1)

  ;; Register debuggers
  (require 'dap-gdb-lldb)
  (require 'dap-codellens))
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;;; ---------------------------------------------------------------------------
;;; agent-shell + Pi
;;; ---------------------------------------------------------------------------
;;
;;  Emacs(agent-shell)  <-- ACP -->  pi-acp  <-- RPC -->  pi
;;
;;     ~/.pi/agent/auth.json      <- API key
;;     ~/.pi/agent/settings.json  <- models, themes
;;     ~/.pi/agent/models-store.json <- custom provider / models list
;; 启动方式：
;;   C-c A a  OR
;;   C-c A p
;; ---------------------------------------------------------------------------
(use-package! agent-shell
  :commands (agent-shell
             agent-shell-pi-start-agent
             agent-shell-switch-buffer
             agent-shell-send-region
             agent-shell-send-dwim
             agent-shell-send-file
             agent-shell-help-menu)
  :config

  (setq agent-shell-pi-acp-command
        (list (expand-file-name "~/.local/bin/pi-acp")))

  ;; custom API：
  ;;   (setq agent-shell-pi-environment
  ;;         (agent-shell-make-environment-variables
  ;;          "ANTHROPIC_API_KEY" "sk-ant-..."
  ;;          :inherit-env t))
  (setq agent-shell-pi-environment
        (agent-shell-make-environment-variables :inherit-env t))

  ;;   'new     每次都新建会话
  ;;   'latest  自动恢复该项目最近一次会话
  ;;   'prompt  每次提示选择
  (setq agent-shell-session-strategy 'new)

  ;; 让 `M-x agent-shell` / C-c A a 默认选择 Pi（'pi 是 Pi 配置的 identifier）。
  ;; 若想换成 Claude/Codex 等，改成对应的 identifier。
  (setq agent-shell-preferred-agent-config 'pi)

  ;; 误发消息时的即时补救（见 KEYBINDINGS.md 第 7 节）：
  ;;   * 正在执行中 -> C-c C-c（agent-shell-interrupt）中断当前回合；
  ;;     默认会先问 "Interrupt?"，想一键直接中断可取消注释下面这行。
  ;; (setq agent-shell-confirm-interrupt nil)
  ;;   * 只是排队（agent 忙时按 RET 会把消息排队）-> C-c C-k 清空排队消息，
  ;;     或在多个排队消息里选一条删除。
  (map! :map agent-shell-mode-map
        :desc "Remove queued prompts" "C-c C-k" #'agent-shell-prompt-queue-remove))

;; --- agent-shell 快捷键（见 KEYBINDINGS.md）---
(map! :leader
      (:prefix-map ("A" . "agent")
       ;; 启动 / 切换
       :desc "Start agent shell (Pi by default)" "a" #'agent-shell
       :desc "Start Pi agent shell"              "p" #'agent-shell-pi-start-agent
       :desc "Switch agent shell buffer"         "b" #'agent-shell-switch-buffer
       ;; 把上下文发给 agent（会自动定位到最近使用的 agent-shell）
       :desc "Send region to agent"              "s" #'agent-shell-send-region
       :desc "Send region/error at point"        "d" #'agent-shell-send-dwim
       :desc "Send current file to agent"        "f" #'agent-shell-send-file
       ;; 帮助
       :desc "Agent shell help menu"             "h" #'agent-shell-help-menu))
