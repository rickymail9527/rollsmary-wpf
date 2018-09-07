using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPAPI_SetOperateTranFollowDtlStatusRt : BaseRt {

        [DataMember]
        public long? pOperateTranFollowDtlRid { get; set; }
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