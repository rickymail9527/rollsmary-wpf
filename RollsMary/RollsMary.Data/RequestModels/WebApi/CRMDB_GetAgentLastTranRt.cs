using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRMDB_GetAgentLastTranRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }
}
