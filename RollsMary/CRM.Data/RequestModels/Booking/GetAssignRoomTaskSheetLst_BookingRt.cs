using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAssignRoomTaskSheetLst_BookingRt : BaseListRt {
        [DataMember]
        public string pRelatedType { get; set; } = "";
        [DataMember]
        public long pRelatedRid { get; set; } = -1;
        [DataMember]
        public char pStatus { get; set; } = ' ';
        [DataMember]
        public string pRelateAgentCodeIn { get; set; } = "";
    }
}
