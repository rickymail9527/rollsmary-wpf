using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetMDTeamTargetInfoRp : BaseListRp {
        [DataMember]
        public List<GetMDTeamTargetInfoResult> wLst { get; set; }
    }
}