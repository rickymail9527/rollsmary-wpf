using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRoomBookingRefNoByRidRt : BaseListRt {
        [DataMember]
        public long? pBookingRoomRid { get; set; }
        [DataMember]
        public long? pBookingRid { get; set; }
    }
}