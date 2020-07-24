using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.SMS {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "ApiSMS",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { name = "ApiSMS", action = RouteParameter.Optional }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
