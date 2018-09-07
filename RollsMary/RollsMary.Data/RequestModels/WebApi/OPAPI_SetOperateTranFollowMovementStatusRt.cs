using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOperateTranFollowMovementStatusRt : BaseRt {

        [DataMember]
        public long? operate_tran_follow_movement_rid { get; set; }
        [DataMember]
        public long? follow_staff_rid { get; set; }
        [DataMember]
        public string status { get; set; }
        [DataMember]
        public string reject_reason { get; set; }
        [DataMember]
        public string remark { get; set; }
    }
}

