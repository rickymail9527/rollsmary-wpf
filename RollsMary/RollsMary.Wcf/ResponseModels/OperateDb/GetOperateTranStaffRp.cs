using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class GetOperateTranStaffRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranStaffResult> wLst { get; set; }

        [DataMember]
        public bool wIsInGrp { get; set; }
    }
}