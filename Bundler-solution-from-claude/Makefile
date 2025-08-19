.PHONY: build clean

DIST_DIR := dist
SRC_DIR := src
SCRIPTS := deploy backup

build: $(addprefix $(DIST_DIR)/, $(SCRIPTS))

$(DIST_DIR)/%: $(SRC_DIR)/%.sh
	@mkdir -p $(DIST_DIR)
	./build/bundle.sh "$<" "$@"

clean:
	rm -rf $(DIST_DIR)

release: build
	tar -czf release.tar.gz $(DIST_DIR)/