using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetMOpFollowShiftLstRp : BaseListRp {

        [DataMember]
        public List<GetMOpFollowShiftLstResult> wLst { get; set; }

    }
}