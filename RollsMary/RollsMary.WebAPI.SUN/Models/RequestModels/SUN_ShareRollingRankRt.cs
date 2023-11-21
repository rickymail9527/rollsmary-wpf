using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_ShareRollingRankRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public int recordNo { get; set; }
    }
}