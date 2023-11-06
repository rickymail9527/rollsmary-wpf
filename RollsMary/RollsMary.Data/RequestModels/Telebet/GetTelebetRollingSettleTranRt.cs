using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetRollingSettleTranRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pSysStatus { get; set; }

        //過濾器要加: 1. 時間段;
        [DataMember]
        public DateTime? pBeginDt { get; set; }
        [DataMember]
        public DateTime? pEndDt { get; set; }
    }
}
