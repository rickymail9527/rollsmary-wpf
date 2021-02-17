using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRollChkSum_ByCurrCode_InstantRp : BaseListRp {

        [DataMember]
        public List<GetRollChkSum_ByCurrCode_InstantResult> wLst { get; set; }
    }
}