using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.SUNKitchen {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));
            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "ApiSunKitchen",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiSunKitchen", action = RouteParameter.Optional }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
