Vagrant.configure("2") do |config|
  config.vm.box = "debian/bullseye64"
  
  config.vm.define "srv" do |srv|
    srv.vm.hostname = "srv.alvaromateos.test"
    srv.vm.network "private_network", ip: "192.168.56.10"
    
    srv.vm.provision "shell", path: "provision.sh"
  end
end