using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetSettleTranCommSummaryRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}