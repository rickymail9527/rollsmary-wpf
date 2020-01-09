using RollsMary.WebAPI.SCM.Models.Attributes;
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

            config.Routes.MapHttpRoute(
                name: "SCMv3Api",
                routeTemplate: "api/{controller}/{action}",
                defaults: new { action = RouteParameter.Optional }
            );

            config.Filters.Add(new ExceptionHandlingAttribute());
        }
    }
}
