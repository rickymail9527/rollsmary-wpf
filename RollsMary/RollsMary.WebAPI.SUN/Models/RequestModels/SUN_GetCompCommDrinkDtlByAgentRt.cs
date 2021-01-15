using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_GetCompCommDrinkDtlByAgentRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string dnagent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
        [DataMember]
        public int? company_no { get; set; }
        [DataMember]
        public string select_type { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string locationgrp { get; set; }
    }
}