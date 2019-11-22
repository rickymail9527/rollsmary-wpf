using RollsMary.QueryNotification;
using RollsMary.SignalR.Helper;
using RollsMary.SignalR.Process;
using System.Diagnostics;
using System.ServiceProcess;

namespace RollsMary.SignalR {
    partial class RollsMarySignalRService : ServiceBase {
        public static Core QueryNotificationCore = null;
		public static ErrorHandleProcess ErrorHandleProcess = null;
		public RollsMarySignalRService() {
            InitializeComponent();
            QueryNotificationCore = new Core();

            if (!EventLog.SourceExists("RollsMarySignalRService")) {
                EventLog.CreateEventSource("RollsMarySignalRService", "Application");
            }

            EventLog.WriteEntry("RollsMarySignalRService", "SignalR Start", EventLogEntryType.Information);

            ServiceName = "RollsMarySignalRService";
            EventLog.Log = "Application";

            CanHandlePowerEvent = true;
            CanHandleSessionChangeEvent = true;
            CanPauseAndContinue = true;
            CanShutdown = true;
            CanStop = true;
		}

        ~RollsMarySignalRService() {
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }

        protected override void OnStart(string[] args) {
            // TODO: Add code here to start your service.
            StartSelfSignalRServer();
			base.OnStart(args);
        }

        protected override void OnStop() {
            // TODO: Add code here to perform any tear-down necessary to stop your service.
            StopSelfSignalRServer();
            base.OnStop();
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }

        public void StartSelfSignalRServer() {
            SignalR.StartServer();

			ErrorHandleProcess = new ErrorHandleProcess();
		}

        public void StopSelfSignalRServer() {
            SignalR.StopServer();
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }
    }
}
