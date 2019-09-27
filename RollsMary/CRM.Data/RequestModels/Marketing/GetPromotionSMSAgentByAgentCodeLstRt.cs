using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetPromotionSMSAgentByAgentCodeLstRt : BaseListRt {
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
