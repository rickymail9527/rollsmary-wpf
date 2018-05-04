using System;
using System.Runtime.Serialization;
//9.9 Agent Commission by Company(下線帳戶)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentCommByCompRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
        [DataMember]
        public string dnagent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string locationgrp { get; set; }        
    }
}
