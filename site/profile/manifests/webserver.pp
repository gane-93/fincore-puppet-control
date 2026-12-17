define profile::webserver::vhost (
  Integer[1024, 65535] $port,
  String[1]            $docroot       = "/var/www/${title}",
  String[1]            $runtime       = 'python3',
  Boolean              $enable_export = true,
) {
  $conf_path = $facts['os']['family'] ? {
    'Debian' => "/etc/apache2/sites-available/${title}.conf",
    default  => "/etc/httpd/conf.d/${title}.conf",
  }

  file { $docroot:
    ensure => directory,
    mode   => '0755',
  }
  -> file { $conf_path:
    ensure  => file,
    mode    => '0644',
    content => epp('profile/vhost.conf.epp', {
      'server_name' => $title,
      'port'        => $port,
      'docroot'     => $docroot,
      'runtime'     => $runtime,
    }),
  }

  if $enable_export {
    @@haproxy::balancermember { "${facts['networking']['certname']}${title}${port}":
      listening_service => 'fincore_web_pool',
      ports             => $port,
      ipaddress         => $facts['networking']['ip'],
      server_names      => $facts['networking']['hostname'],
      options           => 'check',
    }
  }
}
class profile::webserver (
  Hash[String[1], Hash] $vhosts = {},
) {
  $web_pkg = $facts['os']['family'] ? {
    'Debian' => 'apache2',
    default  => 'httpd',
  }

  package { $web_pkg:
    ensure => installed,
  }
  -> service { $web_pkg:
    ensure => running,
    enable => true,
  }

  $vhosts.each |$vhost_name, $cfg| {
    profile::webserver::vhost { $vhost_name:
      port    => Integer($cfg['port']),
      docroot => pick($cfg['docroot'], "/var/www/${vhost_name}"),
      runtime => pick($cfg['runtime'], 'python3'),
    }
    ~> Service[$web_pkg]
  }
}
