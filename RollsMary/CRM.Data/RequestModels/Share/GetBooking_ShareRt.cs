using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetBooking_ShareRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
    }
}

