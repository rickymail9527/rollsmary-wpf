using FluentValidation.WebApi;
using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using RollsMary.WebAPI.SUN.App_Start;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.SUN {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));
            // Web API routes
            config.MapHttpAttributeRoutes();
            FluentValidationModelValidatorProvider.Configure(config, cfg => {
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

            config.Routes.MapHttpRoute(
                      name: "ApiSUNHR",
                      routeTemplate: "{controller}/{namespace}/{action}/",
                      defaults: new { action = RouteParameter.Optional }
           );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
