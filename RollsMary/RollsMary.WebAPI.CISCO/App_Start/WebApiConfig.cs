using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.CISCO {

    public static class WebApiConfig {

        public static void Register(HttpConfiguration config) {
            // Web API configuration and services

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "CiscoApi",
                routeTemplate: "{namespace}/{action}",
                defaults: new { controller = "Main", action = RouteParameter.Optional }
            );
        }
    }
}