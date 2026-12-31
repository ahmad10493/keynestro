
Vagrant.configure("2") do |config|

  # VM configuration
  config.vm.box = "bandit145/centos_stream9_arm"
  config.vm.hostname = "keynestro-web"

  # Private network
  config.vm.network "private_network", ip: "192.168.56.12"

  # VMware configuration
  config.vm.provider "vmware_desktop" do |vmware|
    vmware.gui = false
    vmware.memory = "2048"
    vmware.cpus = 2
  end

  # Provisioning script
  config.vm.provision "shell",
    path: "bootstrap.sh",
    privileged: true

end

