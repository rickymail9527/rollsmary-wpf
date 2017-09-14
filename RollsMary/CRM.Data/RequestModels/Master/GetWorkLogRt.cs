using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetWorkLogRt : BaseListRt {
        [DataMember]
        public int? CompanyNo { get; set; }
        [DataMember]
        public string DepartmentCode { get; set; }
        [DataMember]
        public string RelatedAgentCodeIn { get; set; }
        [DataMember]
        public DateTime? DateFrom { get; set; }
        [DataMember]
        public DateTime? DateTo { get; set; }
        [DataMember]
        public string TaskType { get; set; }
        [DataMember]
        public char? Status { get; set; }
    }
}
