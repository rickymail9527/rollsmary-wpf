using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.TG.Models
{
    public class ApiTGRtModels
    {
    }

    [DataContract]
    public class TG_GetAgentBalRt
    {
        [DataMember]
        public string AgentId { get; set; }
    }

    [DataContract]
    public class TG_GetRequestIDRemainTimeRt
    {
        [DataMember]
        public string RequestId { get; set; }

    }



}