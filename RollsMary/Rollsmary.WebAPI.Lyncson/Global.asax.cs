using System.Web.Http;
using System.Web.Mvc;

namespace Rollsmary.WebAPI.Lyncson {
    public class WebApiApplication : System.Web.HttpApplication {
        protected void Application_Start() {
            AreaRegistration.RegisterAllAreas();
            GlobalConfiguration.Configure(WebApiConfig.Register);

        }
    }
}
