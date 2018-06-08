using RollsMary.SiteSignalR.QueryNotification;
using System.Diagnostics;
using System.ServiceProcess;

namespace RollsMary.SiteSignalR {
    public partial class SiteSignalRService : ServiceBase {
        public static Core QueryNotificationCore = null;
        public SiteSignalRService() {
            InitializeComponent();
            QueryNotificationCore = new Core();

            if (!EventLog.SourceExists("RollsMarySiteSignalRService")) {
                EventLog.CreateEventSource("RollsMarySiteSignalRService", "Application");
            }

            EventLog.WriteEntry("RollsMarySiteSignalRService", "Site SignalR Start", EventLogEntryType.Information);

            ServiceName = "RollsMarySiteSignalRService";
            EventLog.Log = "Application";

            CanHandlePowerEvent = true;
            CanHandleSessionChangeEvent = true;
            CanPauseAndContinue = true;
            CanShutdown = true;
            CanStop = true;
        }

        ~SiteSignalRService() {
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }

        protected override void OnStart(string[] args) {
            StartServer();
            base.OnStart(args);
        }

        public void StartServer() {
            SiteSignalR.StartServer();
        }

        public void StopServer() {
            SiteSignalR.StopServer();
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }

        protected override void OnStop() {
            StopServer();
            base.OnStop();
            if (QueryNotificationCore != null) {
                QueryNotificationCore.Dispose();
                QueryNotificationCore = null;
            }
        }
    }
}
