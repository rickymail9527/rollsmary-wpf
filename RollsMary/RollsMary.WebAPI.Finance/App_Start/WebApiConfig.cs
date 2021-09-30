using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Net.Http.Formatting;
using RollsMary.WebAPI.Finance.Models.Attributes;
using System.Web.Http;
using System.Web.Http.Dispatcher;

namespace RollsMary.WebAPI.Finance {
    public static class WebApiConfig {
        private static readonly List<MediaTypeFormatter> _defaultMediaTypeFormatters = new List<MediaTypeFormatter>();
        private static readonly CryptMediaTypeFormatter _cryptMediaTypeFormatter = new CryptMediaTypeFormatter();

        // ***************************************************************************** //

        public static void Register(HttpConfiguration config) {
            // Config media formatters.
            {
                // Remove default formatters.
                _defaultMediaTypeFormatters.AddRange(config.Formatters);
                config.Formatters.Clear();

                // Add crypt formatter.
                config.Formatters.Add(_cryptMediaTypeFormatter);

                // Add default formatters if configured in app settings.
                if (ConfigurationManager.AppSettings["IsRejectNonCryptHttpRequest"] == "0") {
                    AddDefaultMediaTypeFormatters(config.Formatters);
                }
            }

            // Web API configuration and services
            config.Services.Replace(typeof(IContentNegotiator), new CryptContentNegotiator());
            config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "FinanceApi",
                routeTemplate: "api/{controller}/{action}",
                defaults: new { action = RouteParameter.Optional }
            );

            config.Routes.MapHttpRoute(
                name: "SunSupremeApi",
                routeTemplate: "api/SunSupreme/{namespace}/{action}",
                defaults: new { controller = "SunSupreme", action = RouteParameter.Optional }
            );

            config.Routes.MapHttpRoute(
                name: "SunSupremeInternalApi",
                routeTemplate: "api/SunSupremeInternal/{namespace}/{action}",
                defaults: new { controller = "SunSupremeInternal", action = RouteParameter.Optional }
            );

            config.Filters.Add(new ExceptionHandlingAttribute());
        }

        public static void AddDefaultMediaTypeFormatters(MediaTypeFormatterCollection formatters) {
            if (formatters == null) throw new ArgumentNullException(nameof(formatters));

            foreach (var formatter in Enumerable.Reverse(_defaultMediaTypeFormatters)) {
                if (!formatters.Contains(formatter)) {
                    formatters.Insert(0, formatter);
                }
            }
        }
    }
}
