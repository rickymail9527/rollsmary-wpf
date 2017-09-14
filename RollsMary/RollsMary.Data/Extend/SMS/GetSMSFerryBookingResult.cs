using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSFerryBookingResult {
        private string _wRouteAndClass;
        private string _wDepartDtStr;

        [DataMember]
        public string wRouteAndClass {
            get {
                return _wRouteAndClass;
            }
            set {
                _wRouteAndClass = value;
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