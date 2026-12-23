# Just for production servers
class metacpan::web::production(
    $user = hiera('metacpan::user', 'metacpan'),
    $group = hiera('metacpan::group', 'metacpan'),
) {

  file { "/home/${user}/metacpan-api/metacpan_server_local.conf":
      ensure => absent,
  }

  file { "/home/${user}/metacpan-api/metacpan_server_local.yaml":
      ensure => file,
      owner => $user,
      group => $group,
      source => "puppet:///private/metacpan-api/metacpan_server_local.yaml",
      require => Metacpan::Gitrepo['gitrepo_metacpan-api'], # after repo created
      notify => Starman::Service['metacpan-api'],
  }

}
