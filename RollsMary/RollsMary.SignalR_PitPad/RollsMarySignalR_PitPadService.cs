using RollsMary.QueryNotification;
using RollsMary.SignalR_PitPad.Helper;
using RollsMary.SignalR_PitPad.Process;
using System.Diagnostics;
using System.ServiceProcess;

namespace RollsMary.SignalR_PitPad {
    partial class RollsMarySignalR_PitPadService : ServiceBase {
        public static Core QueryNotificationCore = null;
		public static ErrorHandleProcess ErrorHandleProcess = null;
		public RollsMarySignalR_PitPadService() {
            InitializeComponent();
            QueryNotificationCore = new Core();

            if (!EventLog.SourceExists("RollsMarySignalR_PitPadService")) {
                EventLog.CreateEventSource("RollsMarySignalR_PitPadService", "Application");
            }

            EventLog.WriteEntry("RollsMarySignalR_PitPadService", "SignalR Start", EventLogEntryType.Information);

            ServiceName = "RollsMarySignalR_PitPadService";
            EventLog.Log = "Application";

            CanHandlePowerEvent = true;
            CanHandleSessionChangeEvent = true;
            CanPauseAndContinue = true;
            CanShutdown = true;
            CanStop = true;
		}

        ~RollsMarySignalR_PitPadService() {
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
            SignalR_PitPad.StartServer();

			ErrorHandleProcess = new ErrorHandleProcess();
		}

        public void StopSelfSignalRServer() {
            SignalR_PitPad.StopServer();
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }
    }
}
