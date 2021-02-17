using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class GetOperateTranStaffStatus_ByKeyListRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranStaffStatus_ByKeyListResult> wLst { get; set; }
    }
}