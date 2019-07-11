using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRMDB_GetAgentHSCreditRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }
}
