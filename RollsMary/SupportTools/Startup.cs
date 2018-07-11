using Microsoft.Owin;
using Owin;

[assembly: OwinStartupAttribute(typeof(RollexSupportTools.Startup))]
namespace RollexSupportTools
{
    public partial class Startup
    {
        public void Configuration(IAppBuilder app)
        {
            ConfigureAuth(app);
        }
    }
}
