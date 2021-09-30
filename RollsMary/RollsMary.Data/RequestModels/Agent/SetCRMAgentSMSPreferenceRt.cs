using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetCRMAgentSMSPreferenceRt : BaseRt {

        [DataMember]
        public List<GetCRMAgentSMSPreferenceResult> pData { get; set; }
    }
}