using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class TG_GetAgentBalRt {
        [DataMember]
        public string AgentId { get; set; }        
    }
}
