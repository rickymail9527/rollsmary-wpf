using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetFollowStaffLstRt : BaseListRt {
        [DataMember]
        public string pFilterStr { get; set; }
    }
}
