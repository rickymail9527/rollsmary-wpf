using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    public class GetOperateTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtlResult> wLst { get; set; }
    }
}