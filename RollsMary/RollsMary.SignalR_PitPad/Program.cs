using Acs.Utils.WinServiceManager;
using System;
using System.Runtime.ConstrainedExecution;
using System.ServiceProcess;

namespace RollsMary.SignalR_PitPad {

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
                if (!_sm.InstallService(Environment.CurrentDirectory + "\\RollsMary.SignalR_PitPad.exe -service",
                        "RollsMary.SignalR_PitPadService", "RollsMary SignalR_PitPad Service")) {
                    Console.WriteLine("Failed to Install Service");
                    Console.ReadKey();
                }

                return;
            }

            if (_arg1.ToLower() == "-uninstall" || _arg1.ToLower() == "-u") {
                var _sm = new WinServiceManager();
                if (!_sm.UnInstallService("RollsMary.SignalR_PitPadService")) {
                    Console.WriteLine("Failed to Uninstall Service");
                    Console.ReadKey();
                }
            }
        }

        ~Program() {
            if (RollsMarySignalR_PitPadService.QueryNotificationCore != null) {
                RollsMarySignalR_PitPadService.QueryNotificationCore.Dispose();
            }
        }

        private static void RunService() {
            var _servicesToRun = new ServiceBase[] { new RollsMarySignalR_PitPadService() };
            ServiceBase.Run(_servicesToRun);
        }

        private static void DebugService() {
            var _service = new RollsMarySignalR_PitPadService();
            try {
                Console.WriteLine("Starting RollsMary.SignalR_PitPad Server...");
                _service.StartSelfSignalRServer();
                Console.ReadKey();
            } finally {
                Console.WriteLine("Stopping RollsMary.SignalR_PitPad Server...");
                _service.StopSelfSignalRServer();
                Console.ReadKey();
            }
        }
    }
}