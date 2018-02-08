using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketCollectionRt : BaseListRt {
        [DataMember]
        public long pwBookingRid { get; set; }

    }
}

