using System.Web.Http;

namespace RollsMary.WebAPI.SCM {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "SCMApi",
                routeTemplate: "{namespace}/{action}",
                defaults: new { controller = "SCM", action = RouteParameter.Optional }
            );
        }
    }
}
