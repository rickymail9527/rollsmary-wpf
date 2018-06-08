using Acs.Utils.WinServiceManager;
using System;
using System.Runtime.ConstrainedExecution;
using System.ServiceProcess;

namespace RollsMary.SiteSignalR {
    internal class Program : CriticalFinalizerObject {
        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        private static void Main(string[] args) {
            var _arg1 = string.Empty;
            if (args.Length > 0)
                _arg1 = (args[0] ?? string.Empty).ToLower();

            if (_arg1.ToLower() == "-service") {
                RunService();
                return;
            }

            if (_arg1.ToLower() == "-debug") {
                DebugService();
                return;
            }

            if (_arg1.ToLower() == "-install" || _arg1.ToLower() == "-i") {
                var _sm = new WinServiceManager();
                if (!_sm.InstallService(Environment.CurrentDirectory + "\\RollsMary.SiteSignalR.exe -service",
                        "RollsMary.SiteSignalRService", "RollsMary SiteSignalR Service")) {
                    Console.WriteLine("Failed to Install Service");
                    Console.ReadKey();
                }

                return;
            }

            if (_arg1.ToLower() == "-uninstall" || _arg1.ToLower() == "-u") {
                var _sm = new WinServiceManager();
                if (!_sm.UnInstallService("RollsMary.SiteSignalRService")) {
                    Console.WriteLine("Failed to Uninstall Service");
                    Console.ReadKey();
                }
            }
        }

        ~Program() {
            if (SiteSignalRService.QueryNotificationCore != null) {
                SiteSignalRService.QueryNotificationCore.Dispose();
            }
        }

        private static void RunService() {
            var _servicesToRun = new ServiceBase[] { new SiteSignalRService() };
            ServiceBase.Run(_servicesToRun);
        }

        private static void DebugService() {
            var _service = new SiteSignalRService();
            try {
                Console.WriteLine("Starting RollsMary.SiteSignalR Server...");
                _service.StartServer();
                Console.ReadKey();
            } finally {
                Console.WriteLine("Stopping RollsMary.SiteSignalR Server...");
                _service.StopServer();
                Console.ReadKey();
            }
        }
    }
}
