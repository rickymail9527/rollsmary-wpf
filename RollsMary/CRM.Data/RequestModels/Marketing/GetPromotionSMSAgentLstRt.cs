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
    }
}
