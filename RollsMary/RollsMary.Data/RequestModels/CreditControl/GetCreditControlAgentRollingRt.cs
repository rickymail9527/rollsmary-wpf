using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAgentRollingRt : BaseListRt {
     

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public char pIncludeDownLine { get; set; }
        
    }
}