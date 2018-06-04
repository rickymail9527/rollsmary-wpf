
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetComplaintLstRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }
        [DataMember]
        public System.DateTime? pDateFrom { get; set; }
        [DataMember]
        public System.DateTime? pDateTo { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pComplainCompNo { get; set; }
        [DataMember]
        public string pComplainDeptCd { get; set; }
        [DataMember]
        public string pComplaintStatus { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
    }
}
