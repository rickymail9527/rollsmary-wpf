using RollsMary.Share.WebAPI.DelegatingHandlers;
using RollsMary.Share.WebAPI.Global.Constants;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.CER {
    public static class WebApiConfig
    {
        public static void Register(HttpConfiguration config)
        {
            // Web API configuration and services
            var currentNamespace = typeof(WebApiConfig).Namespace.Split('.').Last();
            config.MessageHandlers.Add(new LoggingMessageHandler(currentNamespace.ToUpper(),
                                       string.Format(ConstantString.INDEX_NAME, currentNamespace.ToLower())));

            // Web API routes
            config.MapHttpAttributeRoutes();

			//config.Routes.MapHttpRoute(
			//	name: "GetVersion",
			//	routeTemplate: "{controller}/{namespace}/{action}/",
			//	defaults: new { action = "GetVersion" }
			//);

			//config.Routes.MapHttpRoute(
			//	name: "CustBuyChip",
			//	routeTemplate: "{controller}/{namespace}/{action}/",
			//	defaults: new { action = "CustBuyChip" }
			//);

			config.Routes.MapHttpRoute(
				name: "CERApi",
				routeTemplate: "{namespace}/{action}",
				defaults: new { controller = "CER", action = RouteParameter.Optional }
			);
		}
    }
}
