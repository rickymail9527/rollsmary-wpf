using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranCustHisLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranCustHisLstResult> wLst { get; set; }
    }
}