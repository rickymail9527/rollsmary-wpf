using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentAuthList_AgentCodeRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByAgentCodeResult> wLst { get; set; }
    }
}