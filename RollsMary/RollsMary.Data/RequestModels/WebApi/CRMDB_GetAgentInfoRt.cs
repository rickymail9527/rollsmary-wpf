using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRMDB_GetAgentInfoRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }
}
