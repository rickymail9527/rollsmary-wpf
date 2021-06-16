using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetMDAgentTransferList_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentTransferList_MDDResult> wLst { get; set; }
    }
}