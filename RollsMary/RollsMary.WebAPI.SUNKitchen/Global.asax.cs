using System.Web.Http;

namespace RollsMary.WebAPI.SUNKitchen {
    public class WebApiApplication : System.Web.HttpApplication {
        protected void Application_Start() {
            GlobalConfiguration.Configure(WebApiConfig.Register);
        }
    }
}
