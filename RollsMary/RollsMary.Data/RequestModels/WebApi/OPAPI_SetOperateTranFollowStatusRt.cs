using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_SetOperateTranFollowStatusRt : BaseRt {
        [DataMember]
        public string follow_type { get; set; }
        [DataMember]
        public long? follow_group_id { get; set; }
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
