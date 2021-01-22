using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetShiftUser_SameOperateRt : BaseListRt {

        [DataMember]
        public string pOperateRefNo { get; set; }
    }
}
