using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranSectionTempForCheckRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranSectionTempForCheckResult> wLst { get; set; }
    }
}
