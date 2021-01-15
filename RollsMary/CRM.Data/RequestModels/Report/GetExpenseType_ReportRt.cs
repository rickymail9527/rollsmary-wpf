using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public class GetExpenseType_ReportRt : BaseListRt {
        [DataMember]
        public string pwExpenseCategory { get; set; }

        [DataMember]
        public string pwCode { get; set; }

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pwLangCd { get; set; }
    }

}
