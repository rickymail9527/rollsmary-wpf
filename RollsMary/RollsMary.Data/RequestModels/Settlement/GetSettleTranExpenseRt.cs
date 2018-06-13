using System;
using System.ComponentModel;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranExpenseRt : BaseListRt {
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
       
        [DataMember]
        public string pLineGrp { get; set; }
        
    }
}