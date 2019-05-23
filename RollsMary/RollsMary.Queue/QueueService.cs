using System.ServiceProcess;

namespace RollsMary.Queue {
    public partial class QueueService : ServiceBase {

        RollsMary.Queue.Queue _queue = new Queue();

        public QueueService() {
            InitializeComponent();
        }


        protected override void OnStart(string[] args) {
            _queue.StartService();
        }

        public void StartServer() {
            _queue.StartService();
        }
        public void StopServer() {
            _queue.StopServer();
        }

        protected override void OnStop() {
            _queue.StopServer();
        }




    }
}
