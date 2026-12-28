;;; -*- lexical-binding: nil; -*-
;;----------------------------------------------------------------------
;; package
;;----------------------------------------------------------------------

(require 'package)
;; MELPAを追加
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; MELPA-stableを追加
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/") t)
;; Orgを追加
;; 初期化
(package-initialize)

(unless (require 'use-package nil t)
  (unless package-archive-contents (package-refresh-contents))
  (package-install 'use-package))

;;----------------------------------------------------------------------
;; init loader (デーモン起動対応)
;;----------------------------------------------------------------------

(use-package init-loader
  :ensure t
  :config
  ;; デーモン起動時は最初のフレーム作成時に一度だけ設定をロードする
  ;; GUIフレームで設定を読み込み、再実行を防ぐためフックを解除する
  (if (daemonp)
      (progn
        (defun my/init-loader-load-on-first-frame (frame)
          ;; GUIフレームが作成されるまでフックを維持する
          (when (display-graphic-p frame)
            (remove-hook 'after-make-frame-functions
                         #'my/init-loader-load-on-first-frame)
            (with-selected-frame frame
              (init-loader-load
               (expand-file-name "init" user-emacs-directory)))))
        (add-hook 'after-make-frame-functions
                  #'my/init-loader-load-on-first-frame))
    (setq init-loader-show-log-after-init nil) ; ログを表示しない設定
    ;; 通常起動の場合は即座にロード
    (init-loader-load (expand-file-name "init" user-emacs-directory))))
;;----------------------------------------------------------------------
;; server / emacsclient 設定
;;----------------------------------------------------------------------

;; (require 'server)
;; ;; すでにサーバーが動いていない場合のみ起動
;; (unless (server-running-p)
;;   (server-start))

;; ;; 編集終了時にフレームをアイコン化する設定（元の設定を維持）
;; (defun iconify-emacs-when-server-is-done ()
;;   (unless server-clients (iconify-frame)))

;; (add-hook 'server-done-hook 'iconify-emacs-when-server-is-done)

;; C-x C-c で Emacs を終了させず、サーバー編集終了（clientを閉じる）にする
;; (global-set-key (kbd "C-x C-c") 'server-edit)

;;----------------------------------------------------------------------
;; Custom-file 設定
;;----------------------------------------------------------------------
;; 変数 custom-file を設定するとカスタム内容が書き込まれるファイルを分離できる
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))
