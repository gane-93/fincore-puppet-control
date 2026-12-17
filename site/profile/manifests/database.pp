class profile::database (
  String[1]         $db_name,
  String[1]         $db_user,
  Sensitive[String] $db_password,
  String[1]         $backup_dir = '/var/backups/postgres',
) {
  class { 'postgresql::server':
    listen_addresses => 'localhost',
  }

  postgresql::server::db { $db_name:
    user     => $db_user,
    password => postgresql::postgresql_password($db_user, $db_password.unwrap),
  }

  file { $backup_dir:
    ensure => directory,
    owner  => 'postgres',
    group  => 'postgres',
    mode   => '0700',
  }
}
