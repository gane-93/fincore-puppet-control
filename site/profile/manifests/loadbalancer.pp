class profile::loadbalancer (
  Integer[1, 65535] $listen_port = 80,
) {
  class { 'haproxy': }

  haproxy::listen { 'fincore_web_pool':
    ipaddress => $facts['networking']['ip'],
    ports     => $listen_port,
  }

  Haproxy::Balancermember <<| listening_service == 'fincore_web_pool' |>>
}
