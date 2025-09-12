extends Node

# Voice chat integration script
# Handles voice communication for groups

signal voice_connected()
signal voice_disconnected()
signal voice_channel_joined(channel_id: String)
signal voice_channel_left(channel_id: String)
signal participant_joined(participant_id: int)
signal participant_left(participant_id: int)

@export var player_id: int = 1
@export var input_device: int = 0
@export var output_device: int = 0

var spacetimedb_client
var current_channel: String = ""
var voice_connection_state: bool = false # Renamed to avoid conflicts
var is_muted: bool = false
var is_deafened: bool = false
var participants = {}

func _ready():
	spacetimedb_client = get_node("/root/SpacetimedbClient")
	initialize_voice()

func initialize_voice():
	# Initialize voice capture and playback
	if !AudioServer.get_bus_count() > 0:
		push_error("No audio buses available for voice chat")
		return

	# Set up voice input bus
	var voice_bus = AudioServer.get_bus_index("Voice")
	if voice_bus == -1:
		AudioServer.add_bus()
		voice_bus = AudioServer.get_bus_count() - 1 # Get the index of the newly added bus
		AudioServer.set_bus_name(voice_bus, "Voice")

	# Configure input device
	var input_devices = AudioServer.get_input_device_list()
	if input_devices.size() > input_device:
		AudioServer.set_input_device(input_devices[input_device])

	# Configure output device
	var output_devices = AudioServer.get_output_device_list()
	if output_devices.size() > output_device:
		AudioServer.set_output_device(output_devices[output_device])

	voice_connection_state = true
	emit_signal("voice_connected")

func join_voice_channel(channel_id: String):
	if !spacetimedb_client or !voice_connection_state:
		return

	current_channel = channel_id

	# Notify server about joining voice channel
	var join_data = {
		"player_id": player_id,
		"channel_id": channel_id
	}

	spacetimedb_client.send_reducer("join_voice_channel", join_data)
	emit_signal("voice_channel_joined", channel_id)

func leave_voice_channel():
	if current_channel == "":
		return

	var leave_data = {
		"player_id": player_id,
		"channel_id": current_channel
	}

	spacetimedb_client.send_reducer("leave_voice_channel", leave_data)
	emit_signal("voice_channel_left", current_channel)
	current_channel = ""

func send_voice_data(audio_data: PackedByteArray):
	if !spacetimedb_client or current_channel == "" or is_muted:
		return

	var voice_data = {
		"player_id": player_id,
		"channel_id": current_channel,
		"audio_data": audio_data,
		"timestamp": Time.get_unix_time_from_system()
	}

	spacetimedb_client.send_voice_data(voice_data)

func receive_voice_data(voice_packet: Dictionary):
	if is_deafened:
		return

	var sender_id = voice_packet.get("player_id", 0)
	var audio_data = voice_packet.get("audio_data", PackedByteArray())

	if sender_id != player_id: # Don't play our own voice
		play_voice_data(audio_data)

func play_voice_data(audio_data: PackedByteArray):
	# Create audio stream from received data
	var stream = AudioStreamWAV.new()
	stream.data = audio_data
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 44100
	stream.stereo = false

	# Play the audio
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "Voice"
	add_child(player)
	player.play()

	# Clean up after playback
	await player.finished
	player.queue_free()

func mute(muted: bool):
	is_muted = muted
	if spacetimedb_client:
		var mute_data = {
			"player_id": player_id,
			"muted": muted
		}
		spacetimedb_client.send_reducer("set_voice_mute", mute_data)

func deafen(deafened: bool):
	is_deafened = deafened
	if spacetimedb_client:
		var deafen_data = {
			"player_id": player_id,
			"deafened": deafened
		}
		spacetimedb_client.send_reducer("set_voice_deafen", deafen_data)

func add_participant(participant_id: int):
	if !participants.has(participant_id):
		participants[participant_id] = true
		emit_signal("participant_joined", participant_id)

func remove_participant(participant_id: int):
	if participants.has(participant_id):
		participants.erase(participant_id)
		emit_signal("participant_left", participant_id)

func get_participants() -> Array:
	return participants.keys()

func is_in_channel() -> bool:
	return current_channel != ""

func get_current_channel() -> String:
	return current_channel

func set_input_device(device_index: int):
	input_device = device_index
	var input_devices = AudioServer.get_input_device_list()
	if input_devices.size() > device_index:
		AudioServer.set_input_device(input_devices[device_index])

func set_output_device(device_index: int):
	output_device = device_index
	var output_devices = AudioServer.get_output_device_list()
	if output_devices.size() > device_index:
		AudioServer.set_output_device(output_devices[device_index])

func _exit_tree():
	leave_voice_channel()
	if voice_connection_state:
		emit_signal("voice_disconnected")
