using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_SetOperateTranFollowMovementStatusRt : BaseRt {

        [DataMember]
        public long? pOperateTranFollowMovementRid { get; set; }
        [DataMember]
        public long? pOpFollowStaffRID { get; set; }
        [DataMember]
        public string pStatus { get; set; }
        [DataMember]
        public string pRejectReason { get; set; }
        [DataMember]
        public string pRemark { get; set; }
    }
}
