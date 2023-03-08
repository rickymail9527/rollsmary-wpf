using FirebaseAdmin;
using Google.Apis.Auth.OAuth2;
using RollsMary.Queue.Helper;
using System;
using System.ServiceProcess;

namespace RollsMary.Queue {
    public partial class QueueService : ServiceBase {

        RollsMary.Queue.Queue _queue = new Queue();

        public QueueService() {
            InitializeComponent();

            string path = Environment.CurrentDirectory + "\\Key\\firebase-adminsdk.json";
            FirebaseApp.Create(new AppOptions() {
                Credential = GoogleCredential.FromFile(path),
                ServiceAccountId = QueueUtil.GetAppConfigValue("FCMServiceAccountId"),
            });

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
