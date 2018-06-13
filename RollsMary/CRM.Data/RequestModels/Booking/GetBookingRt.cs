using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking { 
    [DataContract]
    public class GetBookingRt : BaseListRt {
        [DataMember]
        public long pBookingId { get; set; }
    }
}

