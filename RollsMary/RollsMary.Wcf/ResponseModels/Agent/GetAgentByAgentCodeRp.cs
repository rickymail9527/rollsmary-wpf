using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentByAgentCodeRp : BaseListRp {

        [DataMember]
        public GetAgentByAgentCodeResult wData { get; set; }
    }
}