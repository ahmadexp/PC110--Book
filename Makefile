BOOK_TITLE := The Journey of Reservse Engineering the IBM PC110
BOOK_SUBTITLE := The missing Documentation
BOOK_AUTHOR := Ahmad Byagowi
BUILD_DIR := build
BUILD_IMAGES_DIR := $(BUILD_DIR)/images
CHAPTERS_DIR := manuscript/chapters
IMAGES_DIR := manuscript/images
CHAPTERS := $(sort $(wildcard $(CHAPTERS_DIR)/*.md))
IMAGES := $(shell find $(IMAGES_DIR) -type f 2>/dev/null)
MERGED_MD := $(BUILD_DIR)/pc110-book.md
OUTPUT_PDF := $(BUILD_DIR)/pc110-book.pdf
PANDOC ?= pandoc
PDF_ENGINE ?= xelatex

.PHONY: all pdf markdown clean list

all: pdf

list:
	@printf "Chapters:\n"
	@for file in $(CHAPTERS); do printf " - %s\n" "$$file"; done

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

$(BUILD_IMAGES_DIR): $(IMAGES) | $(BUILD_DIR)
	@mkdir -p "$(BUILD_IMAGES_DIR)"
	@if [ -d "$(IMAGES_DIR)" ]; then \
		cp -R "$(IMAGES_DIR)"/. "$(BUILD_IMAGES_DIR)"/; \
	fi
	@printf "Synced images to %s\n" "$(BUILD_IMAGES_DIR)"

$(MERGED_MD): $(CHAPTERS) $(BUILD_IMAGES_DIR) | $(BUILD_DIR)
	@printf "# %s\n\n" "$(BOOK_TITLE)" > "$(MERGED_MD)"
	@printf "%s\n\n" "$(BOOK_SUBTITLE)" >> "$(MERGED_MD)"
	@printf "Author: %s\n\n" "$(BOOK_AUTHOR)" >> "$(MERGED_MD)"
	@for file in $(CHAPTERS); do \
		cat "$$file" >> "$(MERGED_MD)"; \
		printf "\n\n" >> "$(MERGED_MD)"; \
	done
	@printf "Wrote %s\n" "$(MERGED_MD)"

markdown: $(MERGED_MD)

$(OUTPUT_PDF): $(MERGED_MD)
	@command -v $(PANDOC) >/dev/null 2>&1 || { \
		printf "Error: '%s' is not installed.\n" "$(PANDOC)"; \
		printf "Install pandoc and a LaTeX engine (for example xelatex), then retry.\n"; \
		exit 1; \
	}
	@$(PANDOC) "$(MERGED_MD)" \
		--from=gfm \
		--to=pdf \
		--metadata title="$(BOOK_TITLE)" \
		--metadata subtitle="$(BOOK_SUBTITLE)" \
		--metadata author="$(BOOK_AUTHOR)" \
		--toc \
		--number-sections \
		--resource-path="$(BUILD_DIR):$(BUILD_IMAGES_DIR):$(IMAGES_DIR):." \
		--pdf-engine="$(PDF_ENGINE)" \
		-o "$(OUTPUT_PDF)"
	@printf "Wrote %s\n" "$(OUTPUT_PDF)"

pdf: $(OUTPUT_PDF)

clean:
	@rm -rf "$(BUILD_DIR)"
	@printf "Removed %s\n" "$(BUILD_DIR)"
