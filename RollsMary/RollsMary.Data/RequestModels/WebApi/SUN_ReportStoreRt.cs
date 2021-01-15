using System;
using System.Runtime.Serialization;
// 6.3   Get Store Report (報表- 存碼細數表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportStoreRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
        [DataMember]
        public string return_type { get; set; }
        [DataMember]
        public DateTime? date_from { get; set; }
        [DataMember]
        public DateTime? date_to { get; set; }
        [DataMember]
        public string language { get; set; }
        public SUN_ReportStoreRt() {
            this.date_from = DateTime.MinValue;
            this.date_to = DateTime.MinValue;
            this.company_no = "";
        }
    }
}