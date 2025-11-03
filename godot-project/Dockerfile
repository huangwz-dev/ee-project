# Godot Export Docker - Build Windows executable from Linux
FROM barichello/godot-ci:4.3

# Copy project files
WORKDIR /workspace
COPY . .

# Create export directory
RUN mkdir -p /workspace/builds/windows

# Export for Windows
RUN godot --headless --export-release "Windows Desktop" /workspace/builds/windows/EmpireEarthRTS.exe

CMD ["echo", "Build complete! Check builds/windows/ folder"]
