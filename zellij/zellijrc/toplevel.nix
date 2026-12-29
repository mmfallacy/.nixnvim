{
  settings = {
    simplified_ui = true;
    default_layout = "compact";
    default_mode = "locked";
    show_startup_tips = false;
    pane_frames = false;
    on_force_close = "quit";

    plugins.compact-bar = {
      _props.location = "zellij:bars";
      role = "compact-bar";
      tooltip = "F1";
    };
  };
}
