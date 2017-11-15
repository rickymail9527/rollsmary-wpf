using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;

namespace FaceProcess.WebAPI {

    public static class WebApiConfig {

        public static void Register(HttpConfiguration config) {
            config.EnableCors();
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "FaceProcessApi",
                routeTemplate: "{namespace}/{action}/",
                defaults: new { controller = "Main", action = RouteParameter.Optional }
            );
        }
    }
}