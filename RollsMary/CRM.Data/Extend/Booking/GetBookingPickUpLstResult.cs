using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetBookingPickUpLstResult {
        private string _wDepartAirportByCodeAndNameAndCity;
        private string _wDestinationByCodeAndNameAndCity;

        [DataMember]
        public string wDepartAirportByCodeAndNameAndCity {
            get { return _wDepartAirportByCodeAndNameAndCity; }
            set { _wDepartAirportByCodeAndNameAndCity = value; }
        }

        [DataMember]
        public string wDestinationByCodeAndNameAndCity {
            get { return _wDestinationByCodeAndNameAndCity; }
            set { _wDestinationByCodeAndNameAndCity = value; }
        }
    }
}
