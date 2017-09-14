using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRoomRt : BaseListRt {

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}