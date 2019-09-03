using System;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.UE.Models.RequestModels {
    [DataContract]
    public class SUN_GetAgentRt {
        [DataMember]
        public string agentcodein { get; set; }

        [DataMember]
        public string agentcode { get; set; }

        [DataMember]
        public DateTime? StartDatetime { get; set; }
    }
}