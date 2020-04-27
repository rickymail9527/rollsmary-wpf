using AutoMapper;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using Microsoft.AspNet.WebApi.Extensions.Compression.Server;

using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using System.Net.Http.Extensions.Compression.Core.Compressors;
using System.Web.Http;
using System.Web.Http.Dispatcher;
using Ninject;
using System;
using Ninject.Web.Common;
using System.Web;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.AutoMapper;

using System.Linq;
using System.Web.Http.Validation;
using FluentValidation.WebApi;
using RollsMary.WebAPI.SUN.App_Start;

namespace RollsMary.WebAPI.SUN {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services
            GlobalConfiguration.Configuration.MessageHandlers.Insert(0, new ServerCompressionHandler(new GZipCompressor(), new DeflateCompressor()));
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

            config.Routes.MapHttpRoute(
                      name: "ApiSUNHR",
                      routeTemplate: "{controller}/{namespace}/{action}/",
                      defaults: new { action = RouteParameter.Optional }
           );

            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
        }
    }
}
