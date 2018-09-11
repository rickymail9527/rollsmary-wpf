using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl { 

    [DataContract]
    public class GetCreditControlMarkerAnalysisChartRt : BaseListRt {
      

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }
    }
}