using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSHotelChangeResult {
        private string _wCheckInOutType;
        private string _wCollectKeyLocation;
        private int _wQuantity;

        [DataMember]
        public string wCheckInOutType {
            get {
                return _wCheckInOutType;
            }
            set {
                _wCheckInOutType = value;
            }
        }

        [DataMember]
        public string wCollectKeyLocation {
            get {
                return _wCollectKeyLocation;
            }
            set {
                _wCollectKeyLocation = value;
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