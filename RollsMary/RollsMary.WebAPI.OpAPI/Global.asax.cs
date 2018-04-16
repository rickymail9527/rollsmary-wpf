using System.Web.Http;

namespace RollsMary.WebAPI.OpAPI {
    public class WebApiApplication : System.Web.HttpApplication {
        protected void Application_Start() {
            //Pending, some api call are not able to write log
            GlobalConfiguration.Configuration.MessageHandlers.Add(new MessageLoggingHandler());
            GlobalConfiguration.Configure(WebApiConfig.Register);
        }
    }
}
