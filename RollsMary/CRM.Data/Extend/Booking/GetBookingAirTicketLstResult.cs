using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingAirTicketLstResult {
        private string _wFirstDepartureAirportAndCity;
        private string _wSecondArrivalAirportAndCity;

        [DataMember]
        public string wFirstDepartureAirportAndCity {
            get { return _wFirstDepartureAirportAndCity; }
            set { _wFirstDepartureAirportAndCity = value; }
        }

        [DataMember]
        public string wSecondArrivalAirportAndCity {
            get { return _wSecondArrivalAirportAndCity; }
            set { _wSecondArrivalAirportAndCity = value; }
        }
    }
}
