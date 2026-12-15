# Offline save data

`Scripts/SaveSystem.gd` is registered as the `SaveSystem` autoload. It stores versioned best-score and sound-setting data in Godot's platform-local `user://neon_ronin.save`; save data is device-local and works without network access.