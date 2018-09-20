using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranFollowAllMovementsByRefNoRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranFollowAllMovementsByRefNoResult> wLst { get; set; }
        [DataMember]
        public string wLastUpdateStr { get; set; }
    }
}