using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl { 

    [DataContract]
    public class GetMonthlyInterestRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}