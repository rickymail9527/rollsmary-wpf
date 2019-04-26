using Microsoft.Owin;
using Microsoft.Owin.Host.HttpListener;
using Microsoft.Owin.Hosting;
using Owin;
using RollsMary.SignalR_PitPad;
using System;
using System.Threading;
using System.Threading.Tasks;

[assembly: OwinStartup(typeof(SignalR_PitPad))]

namespace RollsMary.SignalR_PitPad {

    public class SignalR_PitPad {
        private static CancellationTokenSource __cancellationTokenSource = new CancellationTokenSource();
        private static IDisposable __runningInstance;
        private int __maxAccept = 10000;
        private int __maxRequest = 10000;

        public static void StartServer() {
            if (__cancellationTokenSource.Token.CanBeCanceled) {
                __cancellationTokenSource.Cancel();
                __cancellationTokenSource.Dispose();
            }
            __cancellationTokenSource = new CancellationTokenSource();
            Task.Factory.StartNew(RunSignalRServer, TaskCreationOptions.LongRunning, __cancellationTokenSource.Token);
        }

        private static void RunSignalRServer(object task) {
            string _url = Properties.Settings.Default.HostUrl;
            __runningInstance = WebApp.Start(_url);

            Console.WriteLine("Start Signalr WebApp...");
            //SelfHub.MonitorCheckInState();
        }

        public static void StopServer() {
            __cancellationTokenSource.Cancel();
            __cancellationTokenSource.Dispose();

            if (__runningInstance != null) __runningInstance.Dispose();
            //SqlDependency.Stop(DoveHub.ConnectionString);
        }

        public void Configuration(IAppBuilder app) {
            OwinHttpListener _listener = (OwinHttpListener)app.Properties[typeof(OwinHttpListener).FullName];
            _listener.SetRequestProcessingLimits(__maxAccept, __maxRequest);
            app.MapSignalR();
        }
    }
}