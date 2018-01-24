using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingRt : BaseListRt {
        [DataMember]
        public long pBookingId { get; set; }
    }
}

