using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCreditApplicationListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCreditType { get; set; }

        [DataMember]
        public List<CreditApplicationStatus> pRecStatusKeys { get; set; }

        [DataMember]
        public bool pIsCompleted { get; set; }
    }
}