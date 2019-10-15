using Microsoft.AspNet.SignalR;
using Microsoft.Owin;
using Microsoft.Owin.Cors;
using Microsoft.Owin.Host.HttpListener;
using Microsoft.Owin.Hosting;
using Owin;
using RollsMary.SignalR;
using System;
using System.Threading;
using System.Threading.Tasks;

[assembly: OwinStartup(typeof(SignalR))]

namespace RollsMary.SignalR {

    public class SignalR {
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

            app.Map("/signalr", map => {
                // Setup the CORS middleware to run before SignalR.
                // By default this will allow all origins. You can 
                // configure the set of origins and/or http verbs by
                // providing a cors options with a different policy.
                map.UseCors(CorsOptions.AllowAll);
                var hubConfiguration = new HubConfiguration {
                    // You can enable JSONP by uncommenting line below.
                    // JSONP requests are insecure but some older browsers (and some
                    // versions of IE) require JSONP to work cross domain
                    // EnableJSONP = true
                };
                // Run the SignalR pipeline. We're not using MapSignalR
                // since this branch already runs under the "/signalr"
                // path.
                map.RunSignalR(hubConfiguration);
            });
            //app.UseCors(CorsOptions.AllowAll);
            //app.MapSignalR();
        }
    }
}