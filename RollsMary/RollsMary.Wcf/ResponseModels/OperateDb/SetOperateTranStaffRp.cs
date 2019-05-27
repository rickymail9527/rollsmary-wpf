using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class SetOperateTranStaffRp : BaseListRp {

        [DataMember]
        public List<SetOperateTranStaffResult> wLst { get; set; }
    }
}