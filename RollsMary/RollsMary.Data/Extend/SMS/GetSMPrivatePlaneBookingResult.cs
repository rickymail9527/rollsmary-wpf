using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSPrivatePlaneBookingResult {        
        private string _wTripInfoDtl;        
        
        [DataMember]
        public string wTripInfoDtl {
            get {
                return _wTripInfoDtl;
            }
            set {
                _wTripInfoDtl = value;
            }
        }        

    }
}