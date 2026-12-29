{
  settings = {
    simplified_ui = true;
    default_layout = "compact";
    default_mode = "locked";
    show_setup_screen = false;
    show_release_notes = false;
    show_startup_tips = false;
    attention.startup_card = "never";
    pane_frames = false;
    on_force_close = "quit";

    plugins.compact-bar = {
      _props.location = "zellij:bars";
      role = "compact-bar";
      tooltip = "F1";
    };
  };
}
