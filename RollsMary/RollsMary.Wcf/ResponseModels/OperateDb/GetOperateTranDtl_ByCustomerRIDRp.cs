using System.Runtime.Serialization;
using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtl_ByCustomerRIDRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtl_ByCustomerRIDResult> wLst { get; set; }
    }
}