using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking { 
    [DataContract]
    public class GetAllotmentTicketRt : BaseListRt {
        [DataMember]
        public long pwBookingRid { get; set; }

        [DataMember]
        public string @pwLangCd { get; set; }
    }
}
