BUILD_DIR ?= build
RHI ?= opengl
MODEL ?=

.PHONY: config build run clean

config:
	cmake -S . -B $(BUILD_DIR) \
		-DCMAKE_BUILD_TYPE=RelWithDebInfo \
		-DCMAKE_EXPORT_COMPILE_COMMANDS=ON

build: $(BUILD_DIR)/CMakeCache.txt
	cmake --build $(BUILD_DIR)

run: build
	QSG_RHI_BACKEND=$(RHI) ./$(BUILD_DIR)/scene3d $(MODEL)

clean:
	rm -rf $(BUILD_DIR)

$(BUILD_DIR)/CMakeCache.txt:
	$(MAKE) config
