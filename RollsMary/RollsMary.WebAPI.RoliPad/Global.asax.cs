using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Http;
using System.Web.Routing;

namespace RollsMary.WebAPI.RoliPad {
    public class WebApiApplication : System.Web.HttpApplication {
        protected void Application_Start() {
            GlobalConfiguration.Configuration.MessageHandlers.Add(new MessageLoggingHandler());
            GlobalConfiguration.Configure(WebApiConfig.Register);
        }
    }
}
