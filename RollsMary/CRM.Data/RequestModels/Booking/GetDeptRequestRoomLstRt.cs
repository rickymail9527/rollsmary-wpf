using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRequestRoomLstRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public long? pEventRid { get; set; }
        [DataMember]
        public string pRequestNo { get; set; }
        [DataMember]
        public string pRequestStatus { get; set; }
        [DataMember]
        public DateTime? pCheckInDate { get; set; }
        [DataMember]
        public string pSort { get; set; }
    }
}
