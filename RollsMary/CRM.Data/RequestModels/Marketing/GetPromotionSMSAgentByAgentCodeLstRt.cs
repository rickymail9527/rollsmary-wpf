using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetPromotionSMSAgentByAgentCodeLstRt {
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public int? pRollingMthCnt { get; set; }
        [DataMember]
        public decimal? pRollingAmountOver { get; set; }
        [DataMember]
        public string pAgentType { get; set; }
        [DataMember]
        public string pAccountType { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
