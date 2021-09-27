using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomAllotmentNoServiceCounterRt : BaseListRt {

        [DataMember]
        public long? pHotelRid { get; set; }

        [DataMember]
        public long? pServiceCounterRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}