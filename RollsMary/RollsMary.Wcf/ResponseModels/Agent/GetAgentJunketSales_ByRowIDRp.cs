using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentJunketSales_ByRowIDRp : BaseRp {
        [DataMember]
        public GetAgentJunketSales_ByRowIDResult wResult { get; set; }
    }
}