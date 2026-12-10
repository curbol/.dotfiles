-- Makes a Bluetooth output the configured default sink as soon as it appears,
-- the same as selecting it by hand, so it wins over any previously chosen sink.

log = Log.open_topic ("s-bluetooth-sink-takes-default")

SimpleEventHook {
  name = "custom/bluetooth-sink-takes-default",
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "node-added" },
      Constraint { "media.class", "=", "Audio/Sink", type = "pw-global" },
      Constraint { "node.name", "#", "bluez_output.*", type = "pw" },
    },
  },
  execute = function (event)
    local bluetooth_sink = event:get_subject ()
    local sink_name = bluetooth_sink.properties ["node.name"]

    local metadata_om = event:get_source ():call ("get-object-manager", "metadata")
    local default_metadata = metadata_om:lookup { Constraint { "metadata.name", "=", "default" } }
    if default_metadata == nil then
      return
    end

    log:info ("making " .. sink_name .. " the configured default sink")
    default_metadata:set (0, "default.configured.audio.sink", "Spa:String:JSON",
        Json.Object { ["name"] = sink_name }:to_string ())
  end
}:register ()
