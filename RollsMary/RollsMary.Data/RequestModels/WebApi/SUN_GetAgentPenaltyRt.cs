using System;
using System.Runtime.Serialization;
//8.7   Get Sub Agent Penalty List (下線管理 –下線罰息)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentPenaltyRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public DateTime? date { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string locationgrp { get; set; }
        
    }
}
