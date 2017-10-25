using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetAirTicketPassengerLstResult {
        private string _wDepartureAirportAndCity;
        private string _wArrivalAirportAndCity;
        private string _wFirstDepartureAirportAndCity;
        private string _wLastAirportAndCity;
        private string _wRefNoAndSeqNo;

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

        [DataMember]
        public string wFirstDepartureAirportAndCity {
            get { return _wFirstDepartureAirportAndCity; }
            set { _wFirstDepartureAirportAndCity = value; }
        }

        [DataMember]
        public string wLastAirportAndCity {
            get { return _wLastAirportAndCity; }
            set { _wLastAirportAndCity = value; }
        }

        [DataMember]
        public string wRefNoAndSeqNo {
            get { return _wRefNoAndSeqNo; }
            set { _wRefNoAndSeqNo = value; }
        }
    }
}
