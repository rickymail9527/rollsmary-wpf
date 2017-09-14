using System.Runtime.Serialization;
namespace RollsMary.Data.DataContext {
    public partial class GetSMSPickupDropOffBookingResult {
        private string _wRegionName;
        private int _wNoOfPeople;

        [DataMember]
        public string wRegionName {
            get {
                return _wRegionName;
            }
            set {
                _wRegionName = value;
            }
        }

        [DataMember]
        public int wNoOfPeople {
            get {
                return _wNoOfPeople;
            }
            set {
                _wNoOfPeople = value;
            }
        }


    }
}