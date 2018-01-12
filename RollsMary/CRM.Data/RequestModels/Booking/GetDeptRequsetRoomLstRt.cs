using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRequsetRoomLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pRequestNo { get; set; }
        [DataMember]
        public DateTime? pDate { get; set; }
        [DataMember]
        public string pRepStatus { get; set; }
        [DataMember]
        public string pRoomType { get; set; }
        [DataMember]
        public DateTime? pCheckOutDate { get; set; }
        [DataMember]
        public string pStaffFollowedName { get; set; }
        [DataMember]
        public string pUpdByName { get; set; }
        [DataMember]
        public string pSort { get; set; }
    }
}
