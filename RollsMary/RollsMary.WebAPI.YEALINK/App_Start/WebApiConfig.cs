using System.Web.Http;

namespace RollsMary.WebAPI.YEALINK {

    public static class WebApiConfig {

        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "YEALINKApi",
                routeTemplate: "{namespace}/{action}",
                defaults: new { controller = "Main", action = RouteParameter.Optional }
            );
        }
    }
}