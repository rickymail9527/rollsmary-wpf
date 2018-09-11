using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOpFollowStaffLstForChooseRp : BaseListRp {
        [DataMember]
        public List<GetOpFollowStaffLstForChooseResult> wLst { get; set; }
    }
}