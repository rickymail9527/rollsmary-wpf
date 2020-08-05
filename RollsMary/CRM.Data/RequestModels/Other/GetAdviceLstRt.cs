
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAdviceLstRt : BaseListRt {
        [DataMember]
        public string pAdviceStatus { get; set; }
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public System.DateTime? pFromDate { get; set; }
        [DataMember]
        public System.DateTime? pToDate { get; set; }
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
