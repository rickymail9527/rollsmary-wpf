using System.ServiceProcess;

namespace RollsMary.SysRetryProcess {
    public partial class SysRetryProcessService : ServiceBase {

        RollsMary.SysRetryProcess.SysRetryProcess _sysProcess = new SysRetryProcess();

        public SysRetryProcessService() {
            InitializeComponent();
        }


        protected override void OnStart(string[] args) {
            _sysProcess.StartService();
        }

        public void StartServer() {
            _sysProcess.StartService();
        }
        public void StopServer() {
            _sysProcess.StopServer();
        }

        protected override void OnStop() {
            _sysProcess.StopServer();
        }




    }
}
