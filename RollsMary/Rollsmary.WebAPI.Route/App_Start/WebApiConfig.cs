using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using RollsMary.Share.WebAPI.DelegatingHandlers;
using System.Linq;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace Rollsmary.WebAPI.Route {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));
            var currentNamespace = typeof(WebApiConfig).Namespace.Split('.').Last();
            config.MessageHandlers.Add(new LoggingMessageHandler(currentNamespace.ToUpper(),
                                       string.Format(RollsMary.Share.WebAPI.Global.Constants.ConstantString.INDEX_NAME, currentNamespace.ToLower())));

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "ApiRoute",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiRoute", action = RouteParameter.Optional }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
