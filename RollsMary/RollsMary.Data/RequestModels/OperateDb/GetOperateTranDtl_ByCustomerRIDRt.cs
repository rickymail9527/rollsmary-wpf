using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtl_ByCustomerRIDRt : BaseListRt {
        [DataMember]
        public long pCustomerRID { get; set; }
    }
}
