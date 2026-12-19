;;; init.el --- Personal configuration -*- lexical-binding: t -*-
;; for Emacs 3.1
(setq warning-minimum-level :error)

(setq gc-cons-threshold (* 128 1000 1000))

(setq inhibit-startup-screen t)
(setq confirm-kill-emacs 'yes-or-no-p)
(menu-bar-mode -1) ;; to visit menu options,  M-x tmm-menubar

(tool-bar-mode -1)
(scroll-bar-mode -1)


(fset 'yes-or-no-p 'y-or-n-p)
(column-number-mode t)
(put 'upcase-region 'disabled nil)

(defvar default-font "Sarasa Fixed HC-16.0:weight=light")
(add-to-list 'default-frame-alist `(font . ,default-font))

;;(defvar default-font "Iosevka Term-16.0:weight=light")
;;(add-to-list 'default-frame-alist `(font . ,default-font))
;;
;;;; CJK Unified Ideographs 基本区
;;(set-fontset-font t
;;                  '(#x4e00 . #x9fff)
;;                  ;(font-spec :family "KingHwaOldSong")
;;                  (font-spec :family "Source Han Serif HC VF")
;;		  )

(setq-default auto-save-default  nil
              make-backup-files  nil
              linum-format  "%4d "
              ediff-forward-word-function  'forward-char
              diff-switches "-u")

;; when height of screen size > 160 rows, try to split the screen vertically
;; for a large 16:9 monitor
(setq split-height-threshold 160)

;; set ediff control panel not to split apart from main gui frame
(setq ediff-window-setup-function 'ediff-setup-windows-plain)

;;; (setq-default default-case-fold-search nil) ;;; :set ignorecase

;;; C-u C-SPC C-SPC C-SPC ...
;;; or Cu C-@ C-@ C-@ ...
(setq set-mark-command-repeat-pop t)

;;; config melpa
(require 'package)

;;    ("gnu"    . "https://elpa.gnu.org/packages/")
;;    ("nongnu" . "https://elpa.nongnu.org/nongnu/")
;;    ("melpa-stable" . "https://stable.melpa.org/packages/")
;;    ("melpa"  . "https://melpa.org/packages/")

(dolist (p '(
	     ("melpa"  . "https://melpa.org/packages/")
	     ("melpa-stable" . "https://stable.melpa.org/packages/")
	     ))
  (add-to-list 'package-archives p t))
(package-initialize)

;(require 'benchmark-init)
;; To disable collection of benchmark data after init is done.
;(add-hook 'after-init-hook 'benchmark-init/deactivate)

(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(unless (package-installed-p 'quelpa-use-package)
  (package-install 'quelpa-use-package))

(unless (package-installed-p 'vc-use-package)
  (package-vc-install "https://github.com/slotThe/vc-use-package"))
(require 'vc-use-package)

(use-package exec-path-from-shell
  :ensure t  ;; 确保该包被安装
  :config
  (exec-path-from-shell-initialize)

  ;; 如果你需要从 shell 复制除 PATH 和 MANPATH 之外的其他环境变量，
  ;; 可以在这里添加：
  ;; (exec-path-from-shell-copy-envs '("PYTHONPATH" "JAVA_HOME" "GOPATH"))
  ;; 可以选择性地禁用某些变量的复制，例如，如果你希望 Emacs 内部的某些变量不受 shell 影响：
  ;; (setq exec-path-from-shell-variables-to-exclude '("TERM" "LS_COLORS"))
  )


;; =====================================================================
;; 1. 垂直界面展示：Vertico
;; =====================================================================
(use-package savehist
  :init
  (savehist-mode 1))

(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)
  :config
  ;; 屏蔽当前模式下不可用的命令
  (setq read-extended-command-predicate #'command-completion-default-include-p)
  ;;; 开启无限循环滚动（当光标到最底部时自动回到最顶部）
  ;;(setq vertico-cycle t)
  :custom-face
  (vertico-current ((t (:background "black" :foreground "gray")))))

(use-package vertico-directory
  :after vertico
  :ensure nil  ;; 随 vertico 自带，设为 nil 避免重复下载
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook
  ;; 输入 `~/` 或 `/` 切换根目录时，自动清理掉前面被阴影覆盖的旧路径
  (rfn-eshadow-update-overlay . vertico-directory-tidy))

;; 启用 Corfu：在光标原地弹出精致的候选列表，并自动接管 completion-at-point
(use-package corfu
  :ensure t
  :custom
  ;; 开启循环选择（按 C-n 到底部后自动回到顶部）
  ;(corfu-cycle t)
  ;; 允许在补全弹窗中用空格分隔关键词，触发 Orderless 模糊匹配！
  (corfu-separator ?\s)
  ;; 如果你希望像现代 IDE 一样边打字边自动弹出补全（无需手动按 TAB），可取消下面两行注释：
  ;; (corfu-auto t)
  ;; (corfu-auto-delay 0.2)
  :custom-face
  :bind
  (:map corfu-map
        ;; 按空格键插入分隔符（而非直接确认上屏），从而实现多关键词无序模糊搜索
        ("SPC" . corfu-insert-separator)
        ;; 习惯用 C-n / C-p 或方向键选择，按 TAB 或回车上屏
        ("TAB" . corfu-insert)
        ([tab] . corfu-insert))
  :init
  ;; 优化 TAB 键行为：优先缩进，如果已经缩进到位则直接触发 completion-at-point
  ;(setq tab-always-indent 'complete)
  (global-corfu-mode 1))

;; =====================================================================
;; 2. 神级模糊匹配：Orderless
;; =====================================================================
(use-package orderless
  :ensure t
  :config
  ;; 开启快捷键前缀/后缀微调匹配模式（无需全局切换，针对单个词即时生效）
  (setq orderless-style-dispatchers
        '(orderless-affix-dispatch)) ; 启用内置的标准前后缀分发器
  ;; 自定义前后缀符号含义：
  ;; - 开头或结尾加 `=` ：纯字面量匹配（不把 . * ? 当作正则，例如 `foo.bar=`）
  ;; - 开头或结尾加 `~` ：极致模糊/首字母跳跃匹配（类似 flex，例如 `fb~` 匹配 `foo_bar`）
  ;; - 开头或结尾加 `!` ：排除/取反匹配（例如 `!test`）
  ;; - 开头或结尾加 `,` ：首字母缩写匹配（例如 `fb,` 匹配 `foo-bar`）
  ;;
  ;;
  ;; 如果待匹配的原文中本身就包含 !、=、~、^、& 这些修饰符，有以下 3 种处理方式：
  ;; 
  ;; 1. 只在“开头”或“结尾”出现时才触发（中间出现直接输入即可）
  ;; 
  ;; orderless-affix-dispatch 顾名思义是前后缀调度器，它只检测单个搜索词的最开头或最末尾。
  ;; • 如果这些符号出现在单词中间，比如 foo=bar、a~b、C++、!important 以外的 not!here，它们不会被当作修饰符，直接按普通字符输入即可。
  ;; 
  ;; 2. 符号在开头或结尾时：用 = 显式声明为字面量（最快捷）
  ;; 
  ;; 如果待匹配的原文确实以这些符号开头或结尾（例如你想搜索 Emacs 中的破坏性函数 nreverse 之外的 setcar! 或变量 *foo*，或者以 = 开头的字符串 =value）：
  ;;    • 在最前面加一个 =：因为 orderless-affix-dispatch 只剥离最外层的修饰符，里面的符号会原封不动地交给 orderless-literal（纯字面量匹配）。
  ;; 	• 想匹配原文 !important：输入 =!important（第一个 = 触发字面量模式，后面的 !important 会作为纯文本完整匹配）。
  ;; 	• 想匹配原文 =100：输入 ==100（第一个 = 触发字面量模式，第二个 = 被当作普通字符）。
  ;; 	• 想匹配以 ~ 结尾的备份文件 init.el~：输入 =init.el~（开头的 = 已经消费了修饰符位置，末尾的 ~ 会被当作普通字符匹配）。
  ;; 
  ;; 3. 临时用正则或转义（兜底方案）
  ;; • 用正则占位：Orderless 默认模式就是正则表达式，可以用字符集 [!] 或 [=] 包裹特殊字符，例如输入 [!]important 或 init\.el[~]，这样它就不再位于词首/词尾，从而绕过前后缀检测。

  :init
  ;; 让 Emacs 核心补全机制全面采用 Orderless 算法
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion))))
  :hook
  (minibuffer-setup . (lambda ()
                        (when (memq this-command '(execute-extended-command embark-act))
                          (insert "~")))))

(use-package vertico-prescient
  :ensure t
  :after (vertico orderless)
  :init
  ;; 黄金法则：禁用自带过滤，把强大的模糊搜索权完全留给 Orderless
  (setq vertico-prescient-enable-filtering nil)
  ;; 重新确保 orderless 位于 completion-styles 首位
  (setq completion-styles '(orderless basic))
  :config
  (vertico-prescient-mode 1)
  (prescient-persist-mode 1))

;; =====================================================================
;; 3. 侧边栏精美注解：Marginalia
;; =====================================================================
(use-package marginalia
  :ensure t

  :init
  ;; 开启后，M-x 会在右侧显示快捷键和文档，C-x C-f 会显示文件权限和大小
  (marginalia-mode 1)
  :config

  (defun my/marginalia-annotate-file-simple (cand)
    "精简的文件注解函数：仅显示 [文件大小] 和 [修改时间]"
    (when-let* ((attributes (file-attributes (substitute-in-file-name
                                              (marginalia--full-candidate cand))
                                             'integer)))
      (marginalia--fields
       ((file-size-human-readable (file-attribute-size attributes))
        :face 'marginalia-size :width -7)
       ((marginalia--time (file-attribute-modification-time attributes))
        :face 'marginalia-date :width -12))))

  (setf (alist-get 'file marginalia-annotators)
        '(my/marginalia-annotate-file-simple builtin none)))

;; =====================================================================
;; 4. 增强型搜索与预览命令：Consult
;; =====================================================================
(use-package recentf
  :ensure nil
  :init
  (recentf-mode 1)
  :config
  (setq recentf-max-saved-items 200)
  ;; 排除掉无需记录的临时文件或自动保存文件
  (add-to-list 'recentf-exclude "\\.git/.*\\'")
  (add-to-list 'recentf-exclude "/elpa/.*\\'"))

(use-package consult
  :ensure t
  :bind (;; 平替 ivy-switch-buffer (整合了 Buffer、最近打开文件、书签)
         ("C-x b" . consult-buffer)
         ;; 平替 swiper (当前文件内实时搜索)
         ("C-M-s" . consult-line)
         ;; 平替 counsel-rg (全局项目全局 ripgrep 搜索，请确保系统已安装 rg)
         ("C-c r" . consult-ripgrep)
	 ;; counsel-fzf 平替，even better
	 ("C-x C-M-f" . consult-fd)
         ;; 额外赠送：精美的当前 Buffer 纲要/函数大纲跳转
         ("M-g i" . consult-imenu))
  :config
  (setq	enable-recursive-minibuffers t)
  (minibuffer-depth-indicate-mode 1)

  :custom
  (consult-fd-args
   '((if (executable-find "fdfind" 'remote) "fdfind" "fd")
     "--color=never -H -F"))

  ;; (consult-preview-key 'any) ;; 优化配置：在 minibuffer 滚动候选词时，主界面会实时“动态预览”对应内容
  (consult-preview-key nil)
  )

(use-package consult-zoxide
  :ensure t

  :defer
  )

;; =====================================================================
;; 5. 上下文菜单与导出（ivy-occur 平替）：Embark
;; =====================================================================
(use-package embark
  :ensure t
  :bind (;; 全局唤醒动作菜单 (键盘流的“右键菜单”)
         ("C-." . embark-act)
	 ("C-c ." . embark-act)
         ;; 默认智能操作（比如在 URL 上直接调用浏览器打开）
         ("C-;" . embark-dwim)
         ;; 让 Vertico 弹窗处于激活状态时，也能随时用 C-. 呼出操作
         :map vertico-map
         ("C-." . embark-act)
         ("M-o" . embark-act)
	 ("C-c C-o" . embark-export)
         (;; use below key binding, or just press `q` in embark menu first to get the same effect
	  "C-M-o" . my/embark-act-stay))

  :init
  (setq which-key-use-C-h-commands nil)  ;; fix C-h to call help

  :config
  (defun my/embark-act-stay ()
    (interactive)
    (let ((embark-quit-after-action nil))
      (call-interactively #'embark-act)))

  (defun embark-which-key-indicator ()
    "使用 which-key 显示 Embark 动作菜单。"
    (require 'which-key)
    (lambda (&optional keymap targets prefix)
      (if (null keymap)
          (which-key--hide-popup-ignore-command)
	(which-key--show-keymap
	 (if (eq (plist-get (car targets) :type) 'embark-become)
             "Become"
           (format "Act on %s '%s'%s"
                   (plist-get (car targets) :type)
                   (embark--truncate-target (plist-get (car targets) :target))
                   (if (cdr targets) "…" "")))
	 (if prefix
             (pcase (lookup-key keymap prefix 'accept-default)
               ((and (pred keymapp) km) km)
               (_ (key-binding prefix 'accept-default)))
           keymap)
	 nil nil t (lambda (binding)
                     (not (string-suffix-p "-argument" (cdr binding))))))))
  :custom
  (embark-indicators
   '(embark-which-key-indicator
     embark-highlight-indicator
     embark-isearch-highlight-indicator))

  (embark-prompter 'embark-keymap-prompter)
  )

;; 桥接插件：让 Embark 能够彻底理解 Consult 产生的数据结构
(use-package embark-consult
  :ensure t
  :after (embark consult)
  )

;; =====================================================================
;; 6. 原地批量编辑支持：Wgrep
;; =====================================================================
(use-package wgrep
  :ensure t
  :config
  ;; 当你在导出的 Grep Buffer 里改完代码按 C-c C-c 时，
  ;; 自动在后台把所有关联的物理文件保存，无需手动一个个去敲 C-x C-s
  (setq wgrep-auto-save-buffer t))


(use-package register-jump
  :vc (:fetcher github :repo leoliu/register-jump.el)
  :defer t
  :init
  (define-key ctl-x-r-map "j" 'register-jump))

(use-package j-mode

  :defer t
  :config
  ;; for j90x
  (setq j-console-cmd "jconsole"))

(use-package gptel

  :defer t
  :init
  (setq my-gptel-conf "~/gptel/gptel.el")
  (when (file-exists-p my-gptel-conf)
    (load my-gptel-conf))
  :hook (gptel-mode . gptel-highlight-mode)
  :config
  (setopt gptel-highlight-methods '(fringe))
  :bind
  (("C-c g s" . gptel-send)
   ("C-c g r" . gptel-rewrite)
   ("C-c g k" . gptel-abort)
   ("C-c g g" . gptel)
   ("C-c g h" . gptel-highlight-mode)))

(use-package gptel-agent

  :defer t
  :config
  ;; websearch use eww default search setting
  ;; (setq eww-search-prefix "https://www.bing.com/search?q=")
  (setq my-gptel-agents-dir "~/gptel/agents")
  (when (file-exists-p my-gptel-agents-dir)
    (unless (member my-gptel-agents-dir gptel-agent-dirs)
      (setq gptel-agent-dirs
	    (append gptel-agent-dirs `(,my-gptel-agents-dir)))))
  (gptel-agent-update)
  :bind
  (("C-c g  a" . gptel-agent)))

(use-package gptel-inline

  :defer t
  :bind
  ("C-c g i" . gptel-inline)
  (:map gptel-inline--response-overlay-mode-map
        ;("C-M-S-v" . gptel-inline--response-overlay-pageup)
        ("C-M-g" . gptel-inline--response-overlay-pageup)))

(use-package i-ching
  :ensure t
  :defer t
  :custom
  (i-ching-randomness-source 'random)
  (i-ching-divination-method '3-coins))

(use-package magit
  :defer t
  )

(use-package ghostel
  :defer t
  :config
  (let* ((font-family "Sarasa Fixed Slab HC")
         (term-font (font-spec :family font-family))
         ;; 1. 基于目标字体创建独立的 fontset
         (ghostel-fontset (create-fontset-from-fontset-spec
                           (font-xlfd-name (font-spec :family font-family
                                                      :registry "fontset-ghostel")))))

    ;; 2. 批量将目标字符集绑定到 term-font
    (dolist (charset '(ascii han cjk-misc symbol))
      (set-fontset-font ghostel-fontset charset term-font))

    ;; 3. 应用到 ghostel-default
    (set-face-attribute 'ghostel-default nil
                        :family font-family
                        :fontset ghostel-fontset
                        ;; :height 140
			)))

(use-package vterm
  :defer t
  :init
  (setq vterm-max-scrollback 100000)
  :bind*
  ;; input C-x to vterm by C-q C-x
  ;; ("C-q" . 'vterm-send-next-key)
  ;; C-q bind to quoted-insert by defult
  ;;     ,use :map to limit the map just bind in vterm
  (:map vterm-mode-map
	("C-c C-t" . 'vterm-copy-mode)
	("C-q" . 'vterm-send-next-key)))

(use-package howm
  :ensure t
  :defer t
  :init
  ;; Use the_silvers_searcher as grep
  (setq howm-view-use-grep t)
  (setq howm-view-grep-command "ag")
  (setq howm-view-grep-option "-H --numbers --no-color --noheading")
  (setq howm-view-grep-extended-option nil)
  (setq howm-view-grep-fixed-option "-F")
  (setq howm-view-grep-expr-option nil)
  (setq howm-view-grep-file-stdin-option nil)
  :custom-face
  (howm-mode-title-face ((t (:foreground "LightGreen"))))
  (howm-reminder-normal-face ((t (:foreground "LightGreen"))))
  )

(use-package bqn-mode
  :ensure t
  :defer t
  :init
  :custom-face
  (bqn-default ((t (:family "Iosevka")))))

(use-package nov
  :defer t
  :init
  (add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode)))

(use-package easysession
  :defer t
  )

(use-package meow-keymap
  :defer t
  :bind*
  (:map  meow-insert-state-keymap
	 ("ESC" . 'meow-insert-exit)))

(use-package undo-fu
  :ensure t
  :bind (("C-/" . undo-fu-only-undo)
         ("C-_" . undo-fu-only-redo)
         ))

(use-package vundo
  :ensure t
  :bind ("C-x u" . vundo)
  :init
  (setq undo-limit         32000000)
  (setq undo-strong-limit  64000000)
  (setq undo-outer-limit  640000000)
  :config
  (setq vundo-compact-display nil))

(use-package avy
  :bind
  ("C-c w" . avy-goto-word-0)
  ("C-c l" . avy-goto-line)
  ("C-c z" . consult-zoxide)
  )

(use-package ace-window
  :ensure t
  :defer t
  :bind
  ("M-o" . 'ace-window)
  :custom-face
  (aw-leading-char-face ((t (:background "white" :foreground "black" :height 2.0)))))

(use-package elpy
  ;; to activate, M-: (elpy-enable)
  :defer t
  :commands elpy-enable
  :init
  (setq python-shell-interpreter "python3"))

(use-package view
  :config
  ;; 定义 advice 逻辑
  (defun my-ad-sync-view-with-read-only (orig-fun &rest args)
    "使 read-only-mode 与 view-mode 保持同步。"
    (apply orig-fun args)
    (if buffer-read-only
        (unless view-mode (view-mode 1))
      (when view-mode (view-mode -1))))
  ;; 注入 advice
  (advice-add 'read-only-mode :around #'my-ad-sync-view-with-read-only)

  :bind
  (:map view-mode-map
    ("e" . 'View-scroll-line-forward)))

;(use-package dired-single
;  :vc (:fetcher github :repo emacsattic/dired-single)
;  :defer t)

;; learned from xahlee ;; or just (require 'dired-single) than M-x dired-single-magic-buffer
;; press "o" to open file in another window
(use-package dired
  :defer t
  :config
  (put 'dired-find-alternate-file 'disabled nil)
  (setq dired-listing-switches "-alht")
  :bind (:map dired-mode-map
	      ("RET" . 'dired-find-alternate-file)
	      ("^" . (lambda () (interactive) (find-alternate-file "..")))))

(use-package ls-lisp
  :init
  ;; (delq 'links ls-lisp-verbosity)
  ;; (delq 'uid ls-lisp-verbosity)
  (setq ls-lisp-use-insert-directory-program nil
	ls-lisp-dirs-first t
	ls-lisp-verbosity nil))

(use-package doc-view
  ;; try to `M-x doc-view-clear-cache`, if nothing showed better
  :defer t
  :config
  (setq doc-view-resolution 260))

(use-package image
  :defer t
  :hook
  (image-mode . (lambda ()
                  "hook function to display image on the center of window"
                  (let* ((window-width  (window-total-width))
                         (window-height (window-total-height))
	                 (image-width   (car (image-size (image-get-display-property))))
                         (image-height  (cdr (image-size (image-get-display-property))))
                         (margin-width  (truncate (/ (- window-width  image-width)  2)))
                         (margin-height (truncate (/ (- window-height image-height) 2)))
	                 (inhibit-read-only t))
                    (progn (goto-line 1)
	                   (insert (make-string margin-height ?\n))
	                   (goto-line (+ 1 margin-height))
	                   (insert (make-string margin-width ?\s)))
                    (set-buffer-modified-p nil))
                  (define-key image-mode-map (kbd ".") 'image-next-file)
                  (define-key image-mode-map (kbd ",") 'image-previous-file))))

(use-package calendar
  :defer t
  :config
  (calendar-set-date-style 'iso)
  :custom-face
  (diary ((t (:background "dark green" :foreground "#F0DFAF")))))

(defvar my/packages
  ;;; packages in elpa & melpa-stable
  '(ag                    ;A front-end for ag ('the silver searcher'), the C ack replacement.
    ;ace-window            ;Quickly switch windows.
    wgrep-ag              ;Writable ag buffer and apply the changes to files
    zoom                  ;Fixed and automatic balanced window layout
    pyim                  ;A Chinese input method support quanpin, shuangpin, wubi, cangjie and rime.
    pyim-basedict         ;The default pinyin dict of pyim
    ;dired-single          ;Reuse the current dired buffer to visit a directory (not in elpa already)
    evil                  ;Extensible Vi layer for Emacs.
    benchmark-init        ;Benchmarks Emacs require and load calls
    afternoon-theme       ;Dark color theme with a deep blue background
    monokai-theme         ;A fruity color theme for Emacs.
    darktooth-theme       ; the darkness... it watches
    ample-theme           ;Dark Theme for Emacs
    material-theme        ;Theme based on the colors of the Google Material Design
    sexy-monochrome-theme ;A sexy dark Emacs >= 24 theme for your sexy code
    tao-theme             ; package provides two parametrized uncoloured color themes for Emacs: tao-yin and tao-yang.
    ;use-package           ;A configuration macro for simplifying your .emacs
    ;magit                 ;A Git porcelain inside Emacs.
    vundo                 ;Visual undo tree
    ;;; some other packages
    ;elpy                  ;Emacs Python Development Environment
    ;geiser                ;GNU Emacs and Scheme talk to each other
    ;geiser-chez           ;Chez Scheme's implementation of the geiser protocols
    ;;;   (setq geiser-chez-binary "chez") ;; for mac
    ;geiser-chibi          ;Chibi Scheme's implementation of the geiser protocols
    ;geiser-gambit         ;Gambit's implementation of the geiser protocols
    ;geiser-guile          ;Guile's implementation of the geiser protocols
    ;geiser-mit            ;MIT/GNU Scheme's implementation of the geiser protocols
    ;geiser-racket         ;Support for Racket in Geiser
    ;sml-mode              ;Major mode for editing (Standard) ML
    ;lispy                 ;vi-like Paredit
    vlf                   ;View Large Files
    qrencode              ;QRCode encoder
    gnu-elpa-keyring-update         ;Emacs's GPG keyring for GNU ELPA
    ))

(defvar my/packages-melpa
  '(;;; packages in melpa
    magit                 ;A Git porcelain inside Emacs.
    w3m                   ;an Emacs interface to w3m
    nov                   ;Featureful EPUB reader mode
    sicp                  ;Structure and Interpretation of Computer Programs in info format
    phoenix-dark-mono-theme ;Monochromatic version of the Phoenix theme
    solarized-theme       ;The Solarized color theme
    nova-theme            ;A dark, pastel color theme
    nimbus-theme          ;An awesome dark theme
    color-theme-sanityinc-tomorrow ;A version of Chris Kempson's "tomorrow" themes
    eziam-themes          ;mostly monochrome Eziam theme family.
    j-mode                ;Major mode for editing J programs
    bqn-mode              ;Emacs mode for BQN
    vterm                 ;Fully-featured terminal emulator
    multi-vterm           ;Like multi-term.el but for vterm
    meow                  ;modal editng with multi cursors and leader key support
    rg                    ;A search tool based on ripgrep
    pdf-tools             ;Support library for PDF documents
    markdown-ts-mode      ;Major mode for Markdown using Treesitter
    aria2                 ;aria2c commandline tool from Emacs.
    zoxide                ;Find file by zoxide
    ;picpocket            ;Image browser, with particular support for tag edit & filter
    base16-theme          ;base16-grayscale-dark
 ))

(defun my/packages-not-installed (pkgs)
  (seq-filter (lambda (x) (not (package-installed-p x))) pkgs))

(dolist (pkg (my/packages-not-installed (append my/packages
						my/packages-melpa)))
    (package-install pkg))


;;; for emacsclient
;;; alias em='emacsclient -t -a "emacs -Q -l ~/mg_init/init.el " '
(server-start)


(load-theme 'solarized-zenburn 1)

(setq gc-cons-threshold (* 2 1000 1000))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("36d4b9573ed57b3c53261cb517eef2353058b7cf95b957f691f5ad066933ae84"
     "285d1bf306091644fb49993341e0ad8bafe57130d9981b680c1dbd974475c5c7"
     "7fea145741b3ca719ae45e6533ad1f49b2a43bf199d9afaee5b6135fd9e6f9b8"
     "2b0fcc7cc9be4c09ec5c75405260a85e41691abb1ee28d29fcd5521e4fca575b"
     "6bdc4e5f585bb4a500ea38f563ecf126570b9ab3be0598bdf607034bb07a8875"
     "b11edd2e0f97a0a7d5e66a9b82091b44431401ac394478beb44389cf54e6db28"
     "6fc9e40b4375d9d8d0d9521505849ab4d04220ed470db0b78b700230da0a86c1"
     "04aa1c3ccaee1cc2b93b246c6fbcd597f7e6832a97aaeac7e5891e6863236f9f"
     "76ddb2e196c6ba8f380c23d169cf2c8f561fd2013ad54b987c516d3cabc00216"
     "0281422e7ac95350d1c8593a0107860ed7045f30e51c59526fa2facb693f5262"
     "d89e15a34261019eec9072575d8a924185c27d3da64899905f8548cbd9491a36"
     "7f1d414afda803f3244c6fb4c2c64bea44dac040ed3731ec9d75275b9e831fe5"
     "0489e00d609dd8d3262d03e2c72b1da0a040c25806c230c6602005be1db01e46"
     "830877f4aab227556548dc0a28bf395d0abe0e3a0ab95455731c9ea5ab5fe4e1"
     "833ddce3314a4e28411edf3c6efde468f6f2616fc31e17a62587d6a9255f4633"
     "fee7287586b17efbfda432f05539b58e86e059e78006ce9237b8732fde991b4c"
     "3e200d49451ec4b8baa068c989e7fba2a97646091fd555eca0ee5a1386d56077"
     "fdb9f6f42170d8bb9255ac3e0cdf370f2e65ba55b515c7456dac9379abb40e15"
     "c5e7a36784b1955b28a89a39fef7c65ddc455b8e7fd70c6f5635cb21e4615670"
     "524fa911b70d6b94d71585c9f0c5966fe85fb3a9ddd635362bfabd1a7981a307"
     "02fefdfc9a0c7256a10c8794a4985c9c70c5fbf674873b66807e8143e02c81a7"
     "763bf89898a06b03f7b65fbc29857a1c292e4350246093702fdbd6c4e46e2cf0"
     "51ec7bfa54adf5fff5d466248ea6431097f5a18224788d0bd7eb1257a4f7b773"
     "d92c1c36a5181cf629749bf6feee1886cf6bce248ab075c9d1b1f6096fea9539"
     "07885feecd236e4ba3837e7ff15753d47694e1f9a8049400c114b3298285534e"
     "77f1e155387d355fbbb3b382a28da41cc709b2a1cc71e7ede03ee5c1859468d2"
     "de8f2d8b64627535871495d6fe65b7d0070c4a1eb51550ce258cd240ff9394b0"
     "e7820b899036ae7e966dcaaec29fd6b87aef253748b7de09e74fdc54407a7a02"
     "fffd03886983720ef3e4dd2df3cb65b51fa9ab5ec7fb5d6b5da838e64da6cc7d"
     "84f3df540486422ffd00faeae12dee08ac0da8ca317b80dd6167e0877b20edc7"
     "97cc75eac251451d5e20a9d5ac305231edcfbb7f76f4aa49baebeb04e53c4e53"
     "f5507a4256837202b3cf81c8e3b292c5a5ef73964bac2a43bf6b6c0b3d788686"
     "57a29645c35ae5ce1660d5987d3da5869b048477a7801ce7ab57bfb25ce12d3e"
     "efcecf09905ff85a7c80025551c657299a4d18c5fcfedd3b2f2b6287e4edd659"
     "00445e6f15d31e9afaa23ed0d765850e9cd5e929be5e8e63b114a3346236c44c"
     "4c56af497ddf0e30f65a7232a8ee21b3d62a8c332c6b268c81e9ea99b11da0d3"
     "90a6f96a4665a6a56e36dec873a15cbedf761c51ec08dd993d6604e32dd45940"
     "f149d9986497e8877e0bd1981d1bef8c8a6d35be7d82cba193ad7e46f0989f6a"
     "a9e17ed60edf45b8aed389713f0826cde71c24aa464e1b1d36f71a0504699520"
     "c335adbb7d7cb79bc34de77a16e12d28e6b927115b992bccc109fb752a365c72"
     "551629d1e63bb66423dd80b3ec2d1a67611d1fa570e7238201e65b25a3b3834f"
     "1a6d120936f9df3f44953124dbf9e56b399e021702ca7d1844e6c5e1658b692b"
     default))
 '(display-time-24hr-format t)
 '(large-file-warning-threshold nil)
 '(package-selected-packages
   '(0blayout 0x0 ace-window afternoon-theme ag ample-theme arduino-mode
	      aria2 benchmark-init blimp bqn-mode
	      color-theme-sanityinc-tomorrow consult-zoxide corfu
	      darktooth-theme deft dired-single easysession
	      embark-consult evil exec-path-from-shell eziam-themes f
	      fzf ghostel gnu-elpa-keyring-update gptel-agent
	      gptel-inline haskell-mode haskell-ts-mode howm hydra
	      i-ching iedit j-mode key-assist kv magit marginalia
	      markdown-mode markdown-ts-mode material-theme meow
	      monokai-theme multi-vterm nimbus-theme nov nova-theme
	      org-roam pdf-tools phoenix-dark-mono-theme pyim-basedict
	      qrencode quelpa-use-package queue ragmacs register-jump
	      rg sexy-monochrome-theme sicp sml-mode solarized-theme
	      tao-theme tsc typescript-mode undo-fu vc-use-package
	      vertico-prescient vlf vundo w3m websocket wgrep-ag zoom
	      zoutline zoxide))
 '(package-vc-selected-packages
   '((ragmacs :vc-backend Git :url
	      "https://github.com/positron-solutions/ragmacs"))))
(put 'scroll-left 'disabled nil)
(put 'magit-diff-edit-hunk-commit 'disabled nil)

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
