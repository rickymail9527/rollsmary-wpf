using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentInHouseSummaryRt
    {
        [DataMember]
        public DateTime? date { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string cage_codein { get; set; }
        [DataMember]
        public string type { get; set; }

        public SUN_AgentInHouseSummaryRt()
        {
            this.company_no = 0;
            this.cage_codein = "";
        }
    }
}