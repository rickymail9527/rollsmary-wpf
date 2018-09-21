using System;
using System.Runtime.Serialization;
// 6.7/6.8   Get Special Marker Report (報表- 借貸現況表(海外/營運))
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportSpecialMarkerRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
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
        [DataMember]
        public string ref_no { get; set; }
        [DataMember]
        public DateTime? fdate { get; set; }
        [DataMember]
        public DateTime? tdate { get; set; }
        [DataMember]
        public string show_non_settle { get; set; }
        [DataMember]
        public string operate_ref_no { get; set; }
        [DataMember]
        public string foreign_tour_no { get; set; }
        [DataMember]
        public string include_oth_line_grp { get; set; }
        [DataMember]
        public int overdue_days { get; set; }

        public SUN_ReportSpecialMarkerRt() {
            this.date = DateTime.MinValue;
            this.fdate = DateTime.MinValue;
            this.tdate = DateTime.MinValue;
        }
    }
}