using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRMDB_GetAgentHSCheckInRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string Period { get; set; }
        [DataMember]
        public int NumberOfMonths { get; set; }
        [DataMember]
        public int? CompNo { get; set; }
    }
}
