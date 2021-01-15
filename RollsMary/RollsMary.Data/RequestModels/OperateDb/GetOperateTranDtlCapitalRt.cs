using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtlCapitalRt : BaseListRt {

        [DataMember]
        public long pOperateTranDtlRID { get; set; }
        [DataMember]
        public string pRefNo { get; set; }
    }
}
