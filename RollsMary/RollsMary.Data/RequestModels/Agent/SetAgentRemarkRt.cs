using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetAgentRemarkRt : BaseRt {

        [DataMember]
        public List<GetAgentRemarkHis_ByRowIDResult> pAgentRemarkData { get; set; }
    }
}