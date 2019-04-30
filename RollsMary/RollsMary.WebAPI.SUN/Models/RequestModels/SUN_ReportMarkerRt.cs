using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_ReportMarkerRt
    {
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
        public SUN_ReportMarkerRt()
        {
            this.date = DateTime.MinValue;
        }
    }
}