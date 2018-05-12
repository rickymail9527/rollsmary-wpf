using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetCreditTranCapitalAmtRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}