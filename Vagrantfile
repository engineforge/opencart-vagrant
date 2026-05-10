Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-24.04"

  config.vm.network "private_network", ip: "192.168.33.10", libvirt__forward_mode: "none"

  config.vm.synced_folder ".", "/home/vagrant/project"

  config.vm.provider :libvirt do |lv, override|
    override.vm.synced_folder ".", "/home/vagrant/project", type: "nfs", nfs_version: "4", nfs_udp: false

    lv.memory = 4096
    lv.cpus = 2
    lv.driver = "kvm"
    lv.nic_model_type = "virtio"
  end

  config.vm.provider "virtualbox" do |vb|
    vb.memory = "4096"
    vb.cpus = 2
    vb.name = "opencart_dev"
  end

  config.vm.provision "shell", path: "setup.sh"
end
