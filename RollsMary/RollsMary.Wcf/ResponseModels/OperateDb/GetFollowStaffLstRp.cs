using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetFollowStaffLstRp : BaseListRp {
        [DataMember]
        public List<GetFollowStaffLstResult> wLst { get; set; }
    }
}