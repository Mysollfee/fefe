# Makefile for Erafox Minecraft Hitbox Modifier
# For use with MinGW/GCC on Windows

CC = g++
CFLAGS = -O2 -Wall -static
TARGET = Loader.exe

all: $(TARGET)

$(TARGET): Loader.cpp Communication.h
	@echo Building Loader...
	$(CC) $(CFLAGS) Loader.cpp -o $(TARGET)
	@echo Build complete!

clean:
	@echo Cleaning...
	del /Q $(TARGET) 2>nul || true
	del /Q *.obj 2>nul || true
	del /Q *.pdb 2>nul || true
	@echo Clean complete!

run: $(TARGET)
	@echo Running Loader...
	./$(TARGET)

.PHONY: all clean run
