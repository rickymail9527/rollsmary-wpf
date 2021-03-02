
using System;

namespace CRM.Share.Model {
    public class RouteModel {
        public long RowID { set; get; }

        public string wRouteFromCode { set; get; }

        public string wRouteFrom { set; get; }

        public string wRouteToCode { set; get; }

        public string wRouteTitle { set; get; }

        public string wRouteTo { set; get; }

        public char wIsTwoWay { set; get; }

        public string wVehicle { set; get; }

        public int wSeqNo { set; get; }

        public char wStatus { set; get; }

        public DateTime wCrtDt { set; get; }

        public long wCrtBy { set; get; }

        public DateTime wUpdDt { set; get; }

        public long wUpdBy { set; get; }

        public string wUpdByCName { set; get; }

        public string wCreatedByCName { set; get; }

        public int wRecordCount { set; get; }
    }
}
