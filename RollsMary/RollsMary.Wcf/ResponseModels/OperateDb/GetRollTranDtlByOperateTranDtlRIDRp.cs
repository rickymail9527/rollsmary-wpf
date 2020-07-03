using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetRollTranDtlByOperateTranDtlRIDRp : BaseListRp {
        [DataMember]
        public List<Data.WS_OP.OP_GetRollTranDtlByOperateTranDtlRIDResult> wLst { get; set; }

    }
}