using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetSpecialIOUByCageByAgentRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public DateTime? date { get; set; }        
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string locationgrp { get; set; }
    }  
}
