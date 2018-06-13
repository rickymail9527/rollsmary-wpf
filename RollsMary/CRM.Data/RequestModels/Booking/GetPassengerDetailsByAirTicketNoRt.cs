using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerDetailsByAirTicketNoRt : BaseListRt {

        [DataMember]
        public char pwStatus { get; set; }

        [DataMember]
        public string TicketNo { get; set; }
    }
}
