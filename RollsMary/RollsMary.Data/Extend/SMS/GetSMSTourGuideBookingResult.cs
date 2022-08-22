using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSTourGuideBookingResult {
        private string _wRegionName;        

        [DataMember]
        public string wRegionName {
            get {
                return _wRegionName;
            }
            set {
                _wRegionName = value;
            }
        }        
    }
}