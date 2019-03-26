using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRMDB_GetAgentInHouseSummaryRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public int LastCheckInTran { get; set; }
    }
}
