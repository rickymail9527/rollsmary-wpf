using FluentValidation.WebApi;
using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using RollsMary.Share.WebAPI.DelegatingHandlers;
using RollsMary.Share.WebAPI.Global.Constants;
using RollsMary.WebAPI.SUN.App_Start;
using System.Linq;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.SUN {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));

            var currentNamespace = typeof(WebApiConfig).Namespace.Split('.').Last();
            config.MessageHandlers.Add(new LoggingMessageHandler(currentNamespace.ToUpper(),
                                       string.Format(ConstantString.INDEX_NAME, currentNamespace.ToLower())));

            // Web API routes
            config.MapHttpAttributeRoutes();
            FluentValidationModelValidatorProvider.Configure(config, cfg =>
            {
                cfg.ValidatorFactory = new WebApiValidatorFactory(config);
            });

            config.Routes.MapHttpRoute(
                name: "ApiSUN",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiSUN", action = RouteParameter.Optional }
            );

            config.Routes.MapHttpRoute(
              name: "ApiSUNv2",
              routeTemplate: "api/{controller}/{action}",
              defaults: new { action = RouteParameter.Optional }
          );

           config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
