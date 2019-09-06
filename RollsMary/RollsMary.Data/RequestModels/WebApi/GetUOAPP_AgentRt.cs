using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUOAPP_AgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public DateTime? pUpdDt { get; set; }
    }
}