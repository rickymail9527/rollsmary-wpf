using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtlCapitalRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranDtlCapitalResult> wLst { get; set; }

    }
}