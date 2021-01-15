using System.Net.Http.Formatting;
using RollsMary.WebAPI.Finance.Models.Attributes;
using System.Web.Http;

namespace RollsMary.WebAPI.Finance {
    public static class WebApiConfig {
        public static void Register(HttpConfiguration config) {
            // Web API configuration and services
            config.Formatters.Add(new CryptMediaTypeFormatter());
            config.Services.Replace(typeof(IContentNegotiator), new CryptContentNegotiator());

            // Web API routes
            config.MapHttpAttributeRoutes();

            config.Routes.MapHttpRoute(
                name: "FinanceApi",
                routeTemplate: "api/{controller}/{action}",
                defaults: new { action = RouteParameter.Optional }
            );

            config.Filters.Add(new ExceptionHandlingAttribute());
        }
    }
}
