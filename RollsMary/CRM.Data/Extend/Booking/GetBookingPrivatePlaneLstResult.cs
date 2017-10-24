using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingPrivatePlaneLstResult {
        private string _wDepartureAirportAndCity;
        private string _wArrivalAirportAndCity;

        [DataMember]
        public string wDepartureAirportAndCity {
            get { return _wDepartureAirportAndCity; }
            set { _wDepartureAirportAndCity = value; }
        }

        [DataMember]
        public string wArrivalAirportAndCity {
            get { return _wArrivalAirportAndCity; }
            set { _wArrivalAirportAndCity = value; }
        }
    }
}
