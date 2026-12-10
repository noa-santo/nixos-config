{
  mainUser = "owo";
  tags = {
    hardware = [
      "laptop"
      "uefi"
    ];
    session = [
      "gui"
      "niri"
    ];
    features = [
      "dev"
      "kde-connect"
      "waypipe"
      "obsidian"
      "ssh"
      "social"
      "localsend"
    ];
  };
  theme = "blackout";

  specialisations = {
      uni = {
          add = ["uni"];
          remove = ["ssh" "waypipe"];
      };
      exam = {
          remove = ["ssh" "waypipe" "social" "localsend"];
      };
  };
}
