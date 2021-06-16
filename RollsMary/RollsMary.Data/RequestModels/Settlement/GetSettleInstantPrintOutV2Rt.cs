using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstantPrintOutV2Rt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pShowType { get; set; }

        [DataMember]
        public string pSettleTranNo { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }        
    }
}