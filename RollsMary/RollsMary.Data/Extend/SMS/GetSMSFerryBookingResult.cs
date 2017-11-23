using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSFerryBookingResult {       
        private string _wClass;
       // private string _wDepartDtStr;
        private string _wTicketTypeInfo;
        
        [DataMember]
        public string wClass {
            get {
                return _wClass;
            }
            set {
                _wClass = value;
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