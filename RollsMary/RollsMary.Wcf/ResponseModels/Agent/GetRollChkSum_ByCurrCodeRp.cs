using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRollChkSum_ByCurrCodeRp : BaseListRp {

        [DataMember]
        public List<GetRollChkSum_ByCurrCodeResult> wLst { get; set; }
    }
}