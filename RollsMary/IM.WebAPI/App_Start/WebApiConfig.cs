using Microsoft.AspNet.WebApi.Extensions.Compression.Server;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace IM.WebAPI {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));
            // Web API routes
            config.MapHttpAttributeRoutes();
            //FluentValidationModelValidatorProvider.Configure(config, cfg => {
            //    cfg.ValidatorFactory = new WebApiValidatorFactory(config);
            //});

            config.Routes.MapHttpRoute(
                name: "ApiIM",
                routeTemplate: "{controller}/{namespace}/{action}/",
                defaults: new { controller = "ApiIM", action = RouteParameter.Optional }
            );


            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}