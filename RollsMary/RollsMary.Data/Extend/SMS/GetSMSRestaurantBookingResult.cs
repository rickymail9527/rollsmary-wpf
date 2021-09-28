using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSRestaurantBookingResult {        
        private string _wDiningAreaName;        
        
        [DataMember]
        public string wDiningAreaName {
            get {
                return _wDiningAreaName;
            }
            set {
                _wDiningAreaName = value;
            }
        }
    }
}