using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;

namespace Rollsmary.WebAPI.Lyncson {
    public static class WebApiConfig {

        public static void Register(HttpConfiguration config) {
            // Web API configuration and services
            // #1, gzip
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));

            // Web API configuration and services
            //System.Net.Http.DelegatingHandler delegatingHandler = new ServerCompressionHandler( new GZipCompressor(), new DeflateCompressor());
            //GlobalConfiguration.Configuration.MessageHandlers.Insert(0, delegatingHandler);
            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "DefaultApi",
                //{controller}/{namespace}/{action}/
                routeTemplate: "{controller}/{namespace}/{action}",
                defaults: new { id = RouteParameter.Optional }
            );
        }
    }
}
