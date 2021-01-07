using CRM.Data.Infos.Booking;
using System;

namespace CRM.Wcf {
    public partial class HealthCheck : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {
            var _info = new BookingInfo();
            Response.Write(_info.HealthCheck());
        }
    }
}