using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstantRollingDtlRt : BaseRt {

        [DataMember]
        public string pLineGrp { get; set; }

        
        [DataMember]
        public string pSettleTranNo { get; set; }
        
    }
}