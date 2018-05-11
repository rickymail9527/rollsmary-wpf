using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetRoomBookingRefNoForShareRt : BaseListRt {
        [DataMember]
        public long? pBookingRoomRid { get; set; }
        [DataMember]
        public long? pBookingRid { get; set; }

    }
}