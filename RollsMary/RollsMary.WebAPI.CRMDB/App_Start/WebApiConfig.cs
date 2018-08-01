using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.CRMDB {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                //api_for_CRMBar
                name: "api_for_CRMBar",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiCRMDB", action = RouteParameter.Optional }
            );
            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
