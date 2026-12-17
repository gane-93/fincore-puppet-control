class profile::base (
  String                $motd_banner,
  Array[String[1]]      $ntp_servers,
  String[1]             $ntp_service,
  String[1]             $sudo_group,
  Hash[String[1], Hash] $admin_users = {},
  Integer[1, 65535]     $ssh_port    = 22,
) {
  $os_family = $facts['os']['family']
  $ip_addr   = $facts['networking']['ip']
  $cpu_cnt   = $facts['processors']['count']

  file { '/etc/motd':
    ensure  => file,
    mode    => '0644',
    content => epp('profile/motd.epp', {
      'banner'    => $motd_banner,
      'env'       => $facts['environment'],
      'fqdn'      => $facts['networking']['fqdn'],
      'ip'        => $ip_addr,
      'cpu_count' => $cpu_cnt,
      'os_family' => $os_family,
    }),
  }

  $sshd_service = $os_family ? {
    'RedHat' => 'sshd',
    'Debian' => 'ssh',
    default  => 'sshd',
  }

  file_line { 'sshd_permit_root_login':
    path  => '/etc/ssh/sshd_config',
    line  => 'PermitRootLogin no',
    match => '^#?PermitRootLogin\s+',
  }
  ~> service { $sshd_service:
    ensure => running,
    enable => true,
  }
}
