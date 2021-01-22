using System;
using System.ServiceModel.Activation;
using System.Web.Routing;
using RollsMary.Wcf.Services;
using SwaggerWcf;


namespace RollsMary.Wcf {
    public class Global : System.Web.HttpApplication {

        protected void Application_Start(object sender, EventArgs e) {
            // Set Swagger UI Info
            var info = new SwaggerWcf.Models.Info {
                Version = "1.0.0",
                Title = "Rollsmary",
                Description = "Service to test Rollsmary WCF",
                TermsOfService = "Terms of Service",
                //Contact = new SwaggerWcf.Models.InfoContact() {
                //    Name = "acs",
                //    Email = "info@alliance.hk",
                //    Url = "http://www.alliance.hk/"
                //},
                //License = new SwaggerWcf.Models.InfoLicense() {
                //    Name = "-",
                //    Url = "http://www.alliance.hk/"

                //}
            };
            SwaggerWcfEndpoint.Configure(info, null);

            // Set Swagger Routes 
            RouteTable.Routes.Add(new ServiceRoute("AgentService", new WebServiceHostFactory(), typeof(AgentService)));
            RouteTable.Routes.Add(new ServiceRoute("MarkerService", new WebServiceHostFactory(), typeof(MarkerService)));
            RouteTable.Routes.Add(new ServiceRoute("api-docs", new WebServiceHostFactory(), typeof(SwaggerWcfEndpoint)));

        }

        protected void Session_Start(object sender, EventArgs e) {

        }

        protected void Application_BeginRequest(object sender, EventArgs e) {

        }

        protected void Application_AuthenticateRequest(object sender, EventArgs e) {

        }

        protected void Application_Error(object sender, EventArgs e) {

        }

        protected void Session_End(object sender, EventArgs e) {

        }

        protected void Application_End(object sender, EventArgs e) {

        }
    }
}