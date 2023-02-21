using System;
using System.Runtime.Serialization;
// 3.1   Get Agent In House Summary (戶口動態)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInHouseSummaryRt {
        [DataMember]
        public DateTime? date { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string cage_codein { get; set; }

        public SUN_AgentInHouseSummaryRt() {
            this.company_no = 0;
            this.cage_codein = "";
        }
    }
}