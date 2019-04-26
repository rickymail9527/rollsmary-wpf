using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTableHisListRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}
