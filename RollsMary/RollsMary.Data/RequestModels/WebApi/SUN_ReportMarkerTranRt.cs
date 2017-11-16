using System;
using System.Runtime.Serialization;
// 6.2   Get Marker Tran Report (報表- 借貸提存表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportMarkerTranRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
        [DataMember]
        public string marker_type { get; set; }
        [DataMember]
        public string include_under { get; set; }
        [DataMember]
        public DateTime? date_from { get; set; }
        [DataMember]
        public DateTime? date_to { get; set; }
        [DataMember]
        public string language { get; set; }        
        public SUN_ReportMarkerTranRt() {
            this.date_from = DateTime.MinValue;
            this.date_to = DateTime.MinValue;
            this.company_no = "0";
        }
    }
}