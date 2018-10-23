using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Cors;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.TG {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
#if DEBUG
            var cors = new EnableCorsAttribute(
                            origins: "*",
                            headers: "*",
                            methods: "*");
            config.EnableCors(cors);
#endif

            // Web API configuration and services
            // #1, gzip
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "apiTG",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "apiTG", action = RouteParameter.Optional }
            );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));


        }
    }
}
