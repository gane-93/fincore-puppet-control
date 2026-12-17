node default {
  $role = pick($trusted['extensions']['pp_role'], 'role::web_server')
  include $role
}

node /^lb\d+/ {
  include role::load_balancer
}

node /^web\d+/ , 'ubuntu-agent-01.fincore.internal' {
  include role::web_server
}

node /^db\d+/ {
  include role::db_server
}
