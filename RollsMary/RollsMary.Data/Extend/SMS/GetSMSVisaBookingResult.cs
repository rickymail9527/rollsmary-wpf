using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSVisaBookingResult {        
        private string _wPlaceOfIssueName;
        private int _wQuantity=0;

        [DataMember]
        public string wPlaceOfIssueName {
            get {
                return _wPlaceOfIssueName;
            }
            set {
                _wPlaceOfIssueName = value;
            }
        }

        [DataMember]
        public int wQuantity {
            get {
                return _wQuantity;
            }
            set {
                _wQuantity = value;
            }
        }
    }
}