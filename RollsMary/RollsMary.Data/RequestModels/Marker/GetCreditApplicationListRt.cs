using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCreditApplicationListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pSubRecType { get; set; }

        [DataMember]
        public List<AgentApplicationStatus> pRecStatusKeys { get; set; }

        [DataMember]
        public bool pIsCompleted { get; set; }
    }
}