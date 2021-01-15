using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.RoliPad {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "ApiIPAD",
                routeTemplate: "{namespace}/{action}/",
                defaults: new { controller = "ApiIPAD", action = RouteParameter.Optional }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
            // http://localhost/RollsMary.WebAPI.RoliPad/ApiIPAD/v1/
        }
    }
}
