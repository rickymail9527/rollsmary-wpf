using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentMDDataRt {
        [DataMember]
        public string agent_codein { get; set; }        
    }
}
