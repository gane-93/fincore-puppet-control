Facter.add(:compliance_status) do
  setcode do
    ssh_ok  = File.exist?('/etc/ssh/sshd_config') && File.read('/etc/ssh/sshd_config').match?(/^PermitRootLogin\s+no/m)
    motd_ok = File.exist?('/etc/motd')
    {
      'ssh_hardened' => ssh_ok,
      'motd_present' => motd_ok,
      'overall'      => (ssh_ok && motd_ok) ? 'compliant' : 'drift_detected',
    }
  end
end
