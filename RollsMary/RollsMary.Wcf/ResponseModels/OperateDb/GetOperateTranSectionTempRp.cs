using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranSectionTempRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranSectionTempResult> wLst { get; set; }
    }
}
