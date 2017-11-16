using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSFerryBookingResult {
        private string _wRouteAndClass;
        private string _wDepartDtStr;
        private string _wTicketTypeInfo;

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
        public string wTicketTypeInfo {
            get {
                return _wTicketTypeInfo;
            }
            set {
                _wTicketTypeInfo = value;
            }
        }

    }
}