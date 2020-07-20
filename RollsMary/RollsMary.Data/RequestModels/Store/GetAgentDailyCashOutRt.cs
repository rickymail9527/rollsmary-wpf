using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetAgentDailyCashOutRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public decimal pCashOut { get; set; }
        [DataMember]
        public string pCustCName { get; set; }
        [DataMember]
        public char pIsTransfer { get; set; }

    }
}