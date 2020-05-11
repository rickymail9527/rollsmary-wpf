using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    public class GetAgentRelationRt
    {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pOtherAgent { get; set; }
    }
}