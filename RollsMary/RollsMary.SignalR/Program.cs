using Acs.Utils.WinServiceManager;
using System;
using System.Runtime.ConstrainedExecution;
using System.ServiceProcess;

namespace RollsMary.SignalR {

    internal class Program : CriticalFinalizerObject {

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
                if (!_sm.InstallService(Environment.CurrentDirectory + "\\RollsMary.SignalR.exe -service",
                        "RollsMary.SignalRService", "RollsMary SignalR Service")) {
                    Console.WriteLine("Failed to Install Service");
                    Console.ReadKey();
                }

                return;
            }

            if (_arg1.ToLower() == "-uninstall" || _arg1.ToLower() == "-u") {
                var _sm = new WinServiceManager();
                if (!_sm.UnInstallService("RollsMary.SignalRService")) {
                    Console.WriteLine("Failed to Uninstall Service");
                    Console.ReadKey();
                }
            }
        }

        ~Program() {
            if (RollsMarySignalRService.QueryNotificationCore != null) {
                RollsMarySignalRService.QueryNotificationCore.Dispose();
            }
        }

        private static void RunService() {
            var _servicesToRun = new ServiceBase[] { new RollsMarySignalRService() };
            ServiceBase.Run(_servicesToRun);
        }

        private static void DebugService() {
            var _service = new RollsMarySignalRService();
            try {
                Console.WriteLine("Starting RollsMary.SignalR Server...");
                _service.StartSelfSignalRServer();
                Console.ReadKey();
            } finally {
                Console.WriteLine("Stopping RollsMary.SignalR Server...");
                _service.StopSelfSignalRServer();
                Console.ReadKey();
            }
        }
    }
}