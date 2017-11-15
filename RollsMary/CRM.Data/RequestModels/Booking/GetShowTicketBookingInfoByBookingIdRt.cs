using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetShowTicketBookingInfoByBookingIdRt : BaseListRt
    {
        [DataMember]
        public Int64 pBookingId { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }
}
