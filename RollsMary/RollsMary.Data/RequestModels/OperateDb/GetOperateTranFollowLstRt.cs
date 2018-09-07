using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranFollowLstRt : BaseListRt {
        [DataMember]
        public string pFilterStr { get; set; }
    }
}