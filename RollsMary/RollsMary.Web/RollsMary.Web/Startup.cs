using Microsoft.Owin;
using Owin;
//using System;


[assembly: OwinStartup(typeof(RollsMary.Web.Startup))]

namespace RollsMary.Web {
    public class Startup {
        public void Configuration(IAppBuilder app) {
            //HttpConfiguration config = new HttpConfiguration();
            //config.MessageHandlers.Add(new MessageLoggingHandler());
            //app.UseWebApi(config);

            // testing
            //app.Run(context => {
            //    string t = DateTime.Now.Millisecond.ToString();
            //    return context.Response.WriteAsync(t + " Production OWIN App");
            //});
        }
    }
}
