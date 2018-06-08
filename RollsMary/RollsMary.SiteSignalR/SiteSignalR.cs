using Microsoft.Owin;
using Microsoft.Owin.Host.HttpListener;
using Microsoft.Owin.Hosting;
using Owin;
using RollsMary.SiteSignalR;
using System;
using System.Threading;
using System.Threading.Tasks;

[assembly: OwinStartup(typeof(SiteSignalR))]

namespace RollsMary.SiteSignalR {
    public class SiteSignalR {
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
            Task.Factory.StartNew(RunSiteSignalRServer, TaskCreationOptions.LongRunning, __cancellationTokenSource.Token);
        }

        public static void RunSiteSignalRServer(object task) {
            string _url = Properties.Settings.Default.HostUrl;
            __runningInstance = WebApp.Start(_url);

            Console.WriteLine("Start Site Signalr WebApp...");
        }

        public static void StopServer() {
            __cancellationTokenSource.Cancel();
            __cancellationTokenSource.Dispose();

            if (__runningInstance != null) __runningInstance.Dispose();
            Console.WriteLine("Stop Site Signalr WebApp...");
        }

        public void Configuration(IAppBuilder app) {
            OwinHttpListener _listener = (OwinHttpListener)app.Properties[typeof(OwinHttpListener).FullName];
            _listener.SetRequestProcessingLimits(__maxAccept, __maxRequest);
            app.MapSignalR();

        }
    }
}
