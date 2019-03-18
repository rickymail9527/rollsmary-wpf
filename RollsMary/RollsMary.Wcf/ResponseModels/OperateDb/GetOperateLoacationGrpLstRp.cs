using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateLoacationGrpLstRp : BaseListRp {
        [DataMember]
        public List<Data.WS_OP.OP_GetValue_GetOperateLocationGrpLstResult> wLst { get; set; }
    }
}