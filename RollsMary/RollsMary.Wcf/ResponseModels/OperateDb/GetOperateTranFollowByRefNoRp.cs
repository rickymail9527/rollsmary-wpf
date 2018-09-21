using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranFollowByRefNoRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranFollowByRefNoResult> wLst { get; set; }

    }
}