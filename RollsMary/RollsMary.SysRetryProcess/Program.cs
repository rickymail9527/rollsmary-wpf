using Acs.Utils.WinServiceManager;
using RollsMary.SysRetryProcess.Helper;
//using RollsMary.SysRetryProcess.Helper;
using System;
using System.Runtime.ConstrainedExecution;
using System.ServiceProcess;

namespace RollsMary.SysRetryProcess {
    class Program : CriticalFinalizerObject {
        static void Main(string[] args) {
            var _arg1 = string.Empty;
            if (args.Length > 0)
                _arg1 = (args[0] ?? string.Empty).ToLower();

            if (_arg1.ToLower() == "-service") {
                RunService();
                return;
            }

            if (string.IsNullOrEmpty(_arg1) || _arg1.ToLower() == "-debug") {
                ApiUtil.IsDebug = true;
                DebugService();
                return;
            }

            if (_arg1.ToLower() == "-install" || _arg1.ToLower() == "-i") {
                var _sm = new WinServiceManager();
                if (!_sm.InstallService(Environment.CurrentDirectory + "\\RollsMary.SysRetryProcess.exe -service",
                        "RollsMary.SysRetryProcessService", "RollsMary SysRetryProcess Service")) {
                    Console.WriteLine("Failed to Install Service");
                    Console.ReadKey();
                }

                return;
            }

            if (_arg1.ToLower() == "-uninstall" || _arg1.ToLower() == "-u") {
                var _sm = new WinServiceManager();
                if (!_sm.UnInstallService("RollsMary.SysRetryProcessService")) {
                    Console.WriteLine("Failed to Uninstall Service");
                    Console.ReadKey();
                }
            }
        }

        ~Program() {

        }


        static void RunService() {
            var _servicesToRun = new ServiceBase[] { new SysRetryProcessService() };
            ServiceBase.Run(_servicesToRun);
        }

        static void DebugService() {
            var _service = new SysRetryProcessService();
            try {
                Console.WriteLine("Starting RollsMary.SysRetryProcess Server...");
                _service.StartServer();
                Console.ReadKey();
            } finally {
                Console.WriteLine("Stopping RollsMary.SysRetryProcess Server...");
                _service.StopServer();
                Console.ReadKey();
            }
        }
    }
}
