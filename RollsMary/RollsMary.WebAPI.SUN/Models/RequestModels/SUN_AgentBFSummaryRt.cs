using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentBFSummaryRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string item_type { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string expiry_type { get; set; }
        [DataMember]
        public int points_type { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}