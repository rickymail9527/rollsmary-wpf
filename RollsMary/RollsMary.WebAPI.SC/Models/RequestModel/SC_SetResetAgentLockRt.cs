using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_SetResetAgentLockRt : BaseRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string agent_codein_auth { get; set; }
    }
}