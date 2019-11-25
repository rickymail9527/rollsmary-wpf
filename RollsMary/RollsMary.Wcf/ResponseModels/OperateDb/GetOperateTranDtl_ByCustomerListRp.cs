using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtl_ByCustomerListRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtl_ByCustomerListResult> wLst { get; set; }
    }
}