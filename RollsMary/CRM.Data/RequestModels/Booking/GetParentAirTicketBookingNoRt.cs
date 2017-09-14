using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetParentAirTicketBookingNoRt : BaseListRt {
        [DataMember]
        public string pReqAgentCodeIn { get; set; }
        [DataMember]
        public string pwLangCd { get; set; }
    }
}