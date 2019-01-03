using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class SetProcessOperatingApprovalRp : BaseRp {
        [DataMember]
        public List<SetProcessOperatingApprovalResult> wLst { get; set; }
    }
}