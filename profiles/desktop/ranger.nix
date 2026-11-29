{ self, ... }:
{
  # Keep actual customization; use Ranger's maintained commands/previews/bindings.
  systemd.user.tmpfiles.users.w47nut.rules = [
    "d %h/.config/ranger 0700 - - -"
    "L+ %h/.config/ranger/rc.conf - - - - ${self + "/dotfiles/ranger/rc.conf"}"
    "L+ %h/.config/ranger/colorschemes - - - - ${self + "/dotfiles/ranger/colorschemes"}"
  ];
}
