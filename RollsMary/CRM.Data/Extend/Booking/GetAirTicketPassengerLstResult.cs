using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {
    public partial class GetAirTicketPassengerLstResult {
        [DataMember]
        public string wDepartureAirportAndCity { get; set; }

        [DataMember]
        public string wArrivalAirportAndCity { get; set; }

        [DataMember]
        public string wFirstDepartureAirportAndCity { get; set; }

        [DataMember]
        public string wLastAirportAndCity { get; set; }

        [DataMember]
        public string wRefNoAndSeqNo { get; set; }
    }
}
