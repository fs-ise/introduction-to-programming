QUARTO ?= quarto
PYTHON ?= python
DOCKER_IMAGE ?= introduction-to-programming-decktape
DECKTAPE_STAMP := .build/decktape-image.stamp
DECKTAPE_IMAGE_DEPS := Dockerfile
SRC_SLIDES_DIR := slides
OUT_DIR := _site
SLIDES_DIR := $(OUT_DIR)/slides
SLIDES_QMD := $(shell find $(SRC_SLIDES_DIR) -type f -name '*.qmd' 2>/dev/null)
SLIDES_HTML := $(patsubst $(SRC_SLIDES_DIR)/%.qmd,$(SLIDES_DIR)/%.html,$(SLIDES_QMD))
SLIDES_PDF := $(SLIDES_HTML:.html=.pdf)
NOTES_QMD := $(addprefix notes/session_,$(addsuffix .qmd,01 02 03 04 05 06 07 08 09 10 11))
TEACHING_CHECKLIST := notes/teaching_checklist.qmd
GROUP_SCHEDULE := _groups.qmd
NOTES_PDF := $(OUT_DIR)/notes.pdf
NOTES_COMBINED := _pdf-tmp/notes.qmd
CHEAT_SHEET_PDF := materials/excel-cheat-sheet.pdf
.PHONY: help site site-fast pdfs notes cheat-sheet exercises all sync-events clean decktape-image decktape-image-check
help:
	@echo "Targets: site, pdfs, notes, cheat-sheet, exercises (assignment and solution PDFs), all, sync-events, decktape-image, clean"
site-fast:
	$(QUARTO) render --no-clean
site: exercises site-fast
all: cheat-sheet site pdfs notes
exercises:
	@rm -rf _pdf-tmp/exercises-assign _pdf-tmp/exercises-solution
	@mkdir -p _pdf-tmp _site/exercises
	$(QUARTO) render exercises --profile assign --to pdf --output-dir $(abspath _pdf-tmp/exercises-assign) --no-clean
	@for f in _pdf-tmp/exercises-assign/*.pdf; do [ -e "$$f" ] || continue; name=$${f##*/}; mv "$$f" "_site/exercises/$${name%.pdf}_assign.pdf"; done
	$(QUARTO) render exercises --profile solution --to pdf --output-dir $(abspath _pdf-tmp/exercises-solution) --no-clean
	@for f in _pdf-tmp/exercises-solution/*.pdf; do [ -e "$$f" ] || continue; name=$${f##*/}; mv "$$f" "_site/exercises/$${name%.pdf}_solution.pdf"; done
pdfs: $(SLIDES_PDF)

$(DECKTAPE_STAMP): $(DECKTAPE_IMAGE_DEPS)
	@echo "Building DeckTape Docker image: $(DOCKER_IMAGE)"
	docker build --tag "$(DOCKER_IMAGE)" .
	@mkdir -p "$(dir $@)"
	@touch "$@"

decktape-image-check: $(DECKTAPE_STAMP)
	@if ! docker image inspect "$(DOCKER_IMAGE)" >/dev/null 2>&1; then \
		echo "DeckTape Docker image is missing; rebuilding it"; \
		docker build --tag "$(DOCKER_IMAGE)" .; \
		mkdir -p "$(dir $(DECKTAPE_STAMP))"; \
		touch "$(DECKTAPE_STAMP)"; \
	fi

decktape-image:
	@echo "Rebuilding DeckTape Docker image: $(DOCKER_IMAGE)"
	docker build --tag "$(DOCKER_IMAGE)" .
	@mkdir -p "$(dir $(DECKTAPE_STAMP))"
	@touch "$(DECKTAPE_STAMP)"

notes: $(NOTES_PDF)

cheat-sheet:
	$(QUARTO) render cheatsheet/excel-cheat-sheet.qmd --output-dir $(abspath materials)
	@mkdir -p $(OUT_DIR)/materials
	@cp $(CHEAT_SHEET_PDF) $(OUT_DIR)/materials/

$(NOTES_PDF): course.yml $(GROUP_SCHEDULE) $(TEACHING_CHECKLIST) $(NOTES_QMD) assets/fs_logo_blue.pdf assets/mermaid-init.json assets/notes-callouts.tex assets/icons/lightbulb.svg assets/icons/lightbulb.pdf assets/icons/message-circle-question.svg assets/icons/message-circle-question.pdf assets/icons/triangle-alert.svg assets/icons/triangle-alert.pdf assets/icons/clock.svg assets/icons/clock.pdf assets/icons/settings.svg assets/icons/settings.pdf scripts/combine_notes.py scripts/teaching_progress.py scripts/html_br_to_linebreak.lua scripts/teaching_break.lua scripts/teaching_callouts.lua scripts/center_captionless_images.lua _extensions/needspace/needspace.lua _extensions/needspace/_extension.yml _extensions/teaching-file/teaching-file.lua _extensions/teaching-file/_extension.yml _extensions/jmbuhr/qrcode/qrcode.lua _extensions/jmbuhr/qrcode/_extension.yml
	@mkdir -p $(OUT_DIR) _pdf-tmp
	@$(PYTHON) scripts/combine_notes.py --groups $(GROUP_SCHEDULE) --checklist $(TEACHING_CHECKLIST) $(NOTES_COMBINED) $(NOTES_QMD)
	@$(QUARTO) render $(NOTES_COMBINED) --to pdf --output notes.pdf
	@mv notes.pdf $(NOTES_PDF)
	@rm -f $(NOTES_COMBINED)
$(SLIDES_DIR)/%.pdf: \
	$(SRC_SLIDES_DIR)/%.qmd \
	_quarto.yml \
	slides/_metadata.yml \
	assets/mermaid.css \
	assets/mermaid-init.json \
	scripts/mermaid_style.lua \
	scripts/decktape.sh \
	| decktape-image-check
	@set -eu; \
		tmp_dir="$(abspath _pdf-tmp)/$*"; \
		cleanup() { \
			status=$$?; \
			rm -rf "$$tmp_dir"; \
			exit $$status; \
		}; \
		trap cleanup EXIT INT TERM; \
		mkdir -p "$(SLIDES_DIR)" "$$tmp_dir"; \
		$(QUARTO) render "$<" --profile pdf --output-dir "$$tmp_dir"; \
		docker run --rm \
			--env HOST_UID="$$(id -u)" \
			--env HOST_GID="$$(id -g)" \
			--volume "$(CURDIR):/work" \
			--workdir /work \
			"$(DOCKER_IMAGE)" \
			./scripts/decktape.sh \
			"_pdf-tmp/$*/slides/$*.html" \
			"$@"
sync-events:
	$(PYTHON) scripts/sync_events.py
clean:
	rm -rf _site _freeze _pdf-tmp .quarto .build $(NOTES_COMBINED) $(CHEAT_SHEET_PDF)
