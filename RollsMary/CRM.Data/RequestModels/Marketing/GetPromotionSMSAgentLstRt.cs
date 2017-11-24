using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetPromotionSMSAgentLstRt : BaseListRt {
        [DataMember]
        public string pManaualAgentCodeIn { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public int? pRollingMthCnt { get; set; }
        [DataMember]
        public decimal? pRollingAmountOver { get; set; }
        [DataMember]
        public string pAgentType { get; set; }
        [DataMember]
        public string pAccountType { get; set; }
        [DataMember]
        public string pDateType { get; set; }
        [DataMember]
        public DateTime? pFmDatePeriod { get; set; }
        [DataMember]
        public DateTime? pToDatePeriod { get; set; }
        [DataMember]
        public DateTime? pDateCycle { get; set; }
        [DataMember]
        public char? pHasRolling { get; set; }
        [DataMember]
        public string pRollingType { get; set; }
        [DataMember]
        public decimal pAvgRollingAmt { get; set; }
        [DataMember]
        public decimal pTotalRollingAmt { get; set; }
        [DataMember]
        public char? pExcludeExtGrp { get; set; }
        [DataMember]
        public string pExcludeLineGrp { get; set; }
    }
}
