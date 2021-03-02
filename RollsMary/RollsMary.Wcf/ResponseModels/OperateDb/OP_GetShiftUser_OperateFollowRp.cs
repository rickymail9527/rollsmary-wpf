using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class OP_GetShiftUser_OperateFollowRp : BaseListRp {

        [DataMember]
        public List<Data.WS_OP.OP_GetShiftUser_OperateFollowResult> wLst { get; set; }
    }
}