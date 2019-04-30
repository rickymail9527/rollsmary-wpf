using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgent_UpLvl_AgentLevelRt : BaseListRt {
    
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIsUpAgent { get; set; }

      
    }
}