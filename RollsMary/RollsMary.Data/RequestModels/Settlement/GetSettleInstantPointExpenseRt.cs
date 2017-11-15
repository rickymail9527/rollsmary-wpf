using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstantPointExpenseRt : BaseRt {       
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }                
        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
    }
}