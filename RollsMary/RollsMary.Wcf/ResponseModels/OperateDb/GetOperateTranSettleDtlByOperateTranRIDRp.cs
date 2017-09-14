using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranSettleDtlByOperateTranRIDRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranSettleDtlByOperateTranRIDResult> wLst { get; set; }
    }
}