using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstantRollingRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public char pShift { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        
        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pSettleType { get; set; }
    }
}