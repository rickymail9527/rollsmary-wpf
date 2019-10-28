using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class SetUserReadMessageByRoomIdRt : BaseRt {
        //[DataMember]
        //public List<GetUserReadMessageResult> pLst { get; set; }
        [DataMember]
        public string pRoomId { get; set; }
        [DataMember]
        public long pUserRid { get; set; }
        [DataMember]
        public long pRequestRid { get; set; }
        [DataMember]
        public string pUserId { get; set; }
        [DataMember]
        public string pDept { get; set; }
    }
}
