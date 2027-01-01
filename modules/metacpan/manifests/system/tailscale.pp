# Install Tailscale and keep its daemon running.
#
# This deliberately does NOT join the box to the tailnet: that is done by hand,
# once per box, so that we never store an auth key.
# See documentation/TAILSCALE.md
class metacpan::system::tailscale {

  apt::source { 'tailscale':
    location => 'https://pkgs.tailscale.com/stable/debian',
    repos    => 'main',
    key      => {
      'id'      => '2596A99EAAB33821893C0A79458CA832957F5868',
      'content' => file('metacpan/tailscale/archive-keyring.asc'),
    },
  }

  package { 'tailscale':
    ensure  => present,
    require => [ Apt::Source['tailscale'], Class['apt::update'] ],
  }

  service { 'tailscaled':
    ensure  => running,
    enable  => true,
    require => Package['tailscale'],
  }

  # Deliberately not enabled: allow inbound connections to tailscaled (41641/udp).
  #
  # This would help ensure peers connect directly, rather than via Tailscale's
  # relays. That's useful if we're shipping lots of data around, but not that
  # important for just SSH, and leaving it closed avoids exposing tailscaled
  # directly to the Internet. Tailscale works without it.
  #
  # If it's only needed between our own boxes, limit source to their public IPs.
  # (order is just where the rule sorts; it's not a port)
  #
  # metacpan::system::firewall { 'tailscale':
  #   order  => '130',
  #   port   => 41641,
  #   proto  => 'udp',
  #   source => '0.0.0.0/0',
  # }

}
