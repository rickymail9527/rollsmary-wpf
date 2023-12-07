using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetAgentJunketRt : BaseRt {

        [DataMember]
        public List<GetAgentJunket_ByRowIDResult> pData { get; set; }
    }
}