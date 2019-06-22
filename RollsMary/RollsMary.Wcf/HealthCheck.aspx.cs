using RollsMary.Data.Infos.Core;
using System;

namespace RollsMary.Wcf {
    public partial class HealthCheck : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {
            CoreInfo _info = new CoreInfo();
            Response.Write(_info.HealthCheck());
        }
    }
}