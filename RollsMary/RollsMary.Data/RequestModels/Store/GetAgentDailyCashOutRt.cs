using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetAgentDailyCashOutRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public List<GetAgentDailyCashOut_AgentListRt> pTranAgentList { get; set; }
        [DataMember]
        public decimal pCashOut { get; set; }
        [DataMember]
        public decimal pCashOutHKD { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pCustCName { get; set; }
        [DataMember]
        public string pCustIDNo { get; set; }
        [DataMember]
        public char pIsTransfer { get; set; }

    }

    public class GetAgentDailyCashOut_AgentListRt {
        public string wAgentCodeIn { get; set; }
    }
}