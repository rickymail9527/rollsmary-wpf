using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRoomRt : BaseListRt {
        [DataMember]
        public string pHotelName { get; set; }

        [DataMember]
        public string pHotelEName { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}