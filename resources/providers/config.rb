# Cookbook:: n2klocd
# Provider:: config

action :add do
  begin
    config_dir = new_resource.config_dir
    memory = new_resource.memory
    logdir = new_resource.logdir
    user = new_resource.user
    group = new_resource.group
    mse_nodes = new_resource.mse_nodes
    meraki_nodes = new_resource.meraki_nodes
    port_meraki = new_resource.port_meraki
    port_HTTP = new_resource.port_HTTP
    port_n2klocd = new_resource.port_n2klocd
    n2klocd_managers = new_resource.n2klocd_managers

    # install package
    dnf_package 'redborder-n2klocd' do
      action :upgrade
    end

    execute 'create_user' do
      command "/usr/sbin/useradd #{user} -s /sbin/nologin"
      ignore_failure true
      not_if "getent passwd #{user}"
    end

    directory logdir do
      owner user
      group group
      mode '0770'
      action :create
    end

    directory config_dir do # /etc/n2klocd
      owner user
      group group
      mode '0755'
      action :create
    end

    template '/etc/n2klocd/config.json' do
      source 'config.json.erb'
      cookbook 'n2klocd'
      owner 'root'
      group 'root'
      mode '0644'
      retries 2
      variables(port_meraki: port_meraki, port_HTTP: port_HTTP,
                port_n2klocd: port_n2klocd, n2klocd_managers: n2klocd_managers,
                mse_nodes: mse_nodes, meraki_nodes: meraki_nodes, memory: memory)
      notifies :restart, 'service[n2klocd]', :delayed
    end

    # end of templates

    service 'n2klocd' do
      service_name 'n2klocd'
      ignore_failure true
      supports status: true, reload: true, restart: true
      action [:enable, :start]
    end

    Chef::Log.info('cookbook n2klocd has been processed.')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    service 'n2klocd' do
      service_name 'n2klocd'
      supports status: true, restart: true, start: true, enable: true, disable: true
      action [:disable, :stop]
    end
    Chef::Log.info('cookbook n2klocd has been processed.')
  rescue => e
    Chef::Log.error(e.message)
  end
end
