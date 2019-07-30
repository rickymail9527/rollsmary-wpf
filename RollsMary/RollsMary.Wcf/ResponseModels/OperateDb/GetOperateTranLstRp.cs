using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    public class GetOperateTranLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranLstResult> wLst { get; set; }
    }
}