using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOpFollowShiftLstRp : BaseListRp {

        [DataMember]
        public List<GetOpFollowShiftLstResult> wLst { get; set; }

    }
}