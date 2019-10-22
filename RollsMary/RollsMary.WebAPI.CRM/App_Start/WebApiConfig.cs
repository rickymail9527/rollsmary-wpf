using RollsMary.Share.WebAPI.DelegatingHandlers;
using RollsMary.Share.WebAPI.Global.Constants;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.CRM {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services
            var currentNamespace = typeof(WebApiConfig).Namespace.Split('.').Last();
            config.MessageHandlers.Add(new LoggingMessageHandler(currentNamespace.ToUpper(),
                                       string.Format(ConstantString.INDEX_NAME, currentNamespace.ToLower())));

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "ApiCRM",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiCRM", action = "GetVersion" }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
