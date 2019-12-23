using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSHeliBookingResult {
        private string _wRoute;
        private string _wDepartDtStr;

        [DataMember]
        public string wRoute {
            get {
                return _wRoute;
            }
            set {
                _wRoute = value;
            }
        }
        [DataMember]
        public string wDepartDtStr {
            get {
                return ((DateTime)wDepartDt).ToString("yyyy-MM-dd HH:mm");
            }
            set {
                _wDepartDtStr = value;
            }
        }
     
    }
}