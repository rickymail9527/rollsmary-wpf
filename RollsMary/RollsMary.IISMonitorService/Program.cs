using Topshelf;
using Topshelf.Hosts;

namespace RollsMary.IISMonitorService {

    internal class Program {
        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        private static void Main() {
            //ServiceBase[] ServicesToRun;
            //ServicesToRun = new ServiceBase[]
            //{
            //    new Service1()
            //};
            //ServiceBase.Run(ServicesToRun);

            Program _iisMonitorProgram = new Program();

            _iisMonitorProgram.Run();
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
            }
            return _rtn;
        }

        public void Run() {
            Host _host = HostFactory.New(x => {
                x.Service<IISMonitorService>(s => {
                    s.ConstructUsing(_ => IISMonitorService.GetInstance());
                    s.WhenStarted(svc => svc.Start());
                    s.WhenStopped(svc => svc.Stop());
                });
                x.RunAsLocalSystem();
                x.Disabled();
                x.SetDescription("IIS Monitor Service");
                x.SetDisplayName("IISMonitorService");
                x.SetServiceName("IISMonitorService");
            });

            IISMonitorService.GetInstance().IsRunningAsService = !(_host is ConsoleRunHost);
            _host.Run();
        }
    }
}