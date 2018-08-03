using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTableHisListRp : BaseListRp {
        [DataMember]
        public List<GetOperateTableHisListResult> wLst { get; set; }
    }
}