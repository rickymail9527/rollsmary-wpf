using System;
using System.Runtime.Serialization;
// 6.1   Get Marker Report (報表- 借貸現況表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_ReportMarkerRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
        [DataMember]
        public string marker_type { get; set; }
        [DataMember]
        public string return_type { get; set; }
        [DataMember]
        public string include_under { get; set; }
        [DataMember]
        public string show_overdue_only { get; set; }
        [DataMember]
        public DateTime? date { get; set; }
        [DataMember]
        public string language { get; set; }    
        public UO_ReportMarkerRt() {
            this.date = DateTime.MinValue;
        }
    }
}