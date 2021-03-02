using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetShiftUser_SameOperateRp : BaseListRp {
        [DataMember]
        public List<GetShiftUser_SameOperateResult> wLst { get; set; }
    }
}
