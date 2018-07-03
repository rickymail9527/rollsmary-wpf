using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerByBookingRidRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}
