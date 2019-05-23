
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetPointsTradingLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pTradingStatus { get; set; }
        [DataMember]
        public string pTradingType { get; set; }
        [DataMember]
        public System.DateTime? pFromDateTime { get; set; }
        [DataMember]
        public System.DateTime? pToDateTime { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
    }
}
