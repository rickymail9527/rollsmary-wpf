using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranSettleDtlByOperateTranRIDRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}
