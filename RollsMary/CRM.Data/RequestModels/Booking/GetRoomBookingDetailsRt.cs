using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomBookingDetailsRt : BaseListRt {
        [DataMember]
        public long? pBookingRid { get; set; }
        [DataMember]
        public long? pRoomBookingRID { get; set; }
        [DataMember]
        public long? pCounterRid { get; set; }

    }
}