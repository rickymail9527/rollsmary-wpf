using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_GetAgentRt
    {
        [DataMember]
        public string agentcodein { get; set; }

        [DataMember]
        public string agentcode { get; set; }

        [DataMember]
        public DateTime? StartDatetime { get; set; }
    }
}