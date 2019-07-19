using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class GetAgentQRCodeRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string device_id { get; set; }
        [DataMember]
        public string sys_source { get; set; }

    }
}