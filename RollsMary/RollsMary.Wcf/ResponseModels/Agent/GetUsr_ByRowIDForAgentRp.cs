using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetUsr_ByRowIDForAgentRp : BaseListRp {

        [DataMember]
        public GetUsr_ByRowIDForAgentResult wLst { get; set; }
    }
}