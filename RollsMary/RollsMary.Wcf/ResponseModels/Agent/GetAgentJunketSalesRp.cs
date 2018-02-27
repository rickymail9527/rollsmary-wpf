using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentJunketSalesRp : BaseListRp {

        [DataMember]
        public List<GetAgentJunketSalesResult> wLst { get; set; }
    }
}