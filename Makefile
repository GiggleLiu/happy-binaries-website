HOST ?= 127.0.0.1
PORT ?= 4321

.DEFAULT_GOAL := help

.PHONY: help install dev build redirects check deploy-local deploy preview serve clean exams exam-keys exam-figures

help:
	@printf '%s\n' 'Targets:'
	@printf '  %-14s %s\n' 'install' 'Install locked npm dependencies'
	@printf '  %-14s %s\n' 'dev' 'Start Astro dev server'
	@printf '  %-14s %s\n' 'build' 'Build production site into dist/'
	@printf '  %-14s %s\n' 'check' 'Build and verify internal links'
	@printf '  %-14s %s\n' 'deploy-local' 'Build, check, and serve production site locally'
	@printf '  %-14s %s\n' 'clean' 'Remove generated Astro output'
	@printf '  %-14s %s\n' 'exams' 'Build student exam PDFs into public/assets/exams'
	@printf '  %-14s %s\n' 'exam-keys' 'Build answer-key PDFs into exams/keys (private)'
	@printf '  %-14s %s\n' 'exam-figures' 'Regenerate exam figures (python3, matplotlib)'
	@printf '%s\n' ''
	@printf '%s\n' 'Examples:'
	@printf '  %s\n' 'make deploy-local'
	@printf '  %s\n' 'make deploy-local PORT=8080'

node_modules/.package-lock.json: package.json package-lock.json
	npm ci

install: node_modules/.package-lock.json

dev: install
	npm run dev -- --host $(HOST) --port $(PORT)

build: install
	npm run build

redirects: build
	node scripts/ci-case-redirects.mjs

check: redirects
	npm run check

deploy-local: check
	npm run preview -- --host $(HOST) --port $(PORT)

deploy: deploy-local

preview: deploy-local

serve: deploy-local

clean:
	rm -rf dist .astro

EXAMS := neutral-atom-qc modern-amo-ii hts-theory scientific-computing-algorithms scientific-computing-engineering tensor-networks fugu-numerical-methods

exams:
	@for e in $(EXAMS); do typst compile --root exams exams/$$e.typ public/assets/exams/$$e.pdf && echo "built $$e"; done
	typst compile --root exams exams/fugu-numerical-methods-cheatsheet.typ public/assets/exams/fugu-numerical-methods-cheatsheet.pdf

exam-keys:
	@for e in $(EXAMS); do typst compile --root exams --input keys=true exams/$$e.typ exams/keys/$$e-key.pdf && echo "key $$e"; done

exam-figures:
	python3 exams/fig/make_figures.py
	python3 exams/fig/make_scicomp_figures.py
	python3 exams/fig/make_tn_figures.py
	python3 exams/fig/make_eng_figures.py
	python3 exams/fig/make_numerics_figures.py
