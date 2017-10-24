using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class EOperateSettleProcessRp : BaseRp {
        [DataMember]
        public List<eOperateSettleProcessResult> wLst { get; set; }
    }
}