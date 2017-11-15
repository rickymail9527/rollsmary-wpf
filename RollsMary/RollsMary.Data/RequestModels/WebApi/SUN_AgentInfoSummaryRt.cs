using System;
using System.Runtime.Serialization;
//8.2.1  Get Sub Agent Detail Latest (下線管理列表-各種類型)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInfoSummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string include_under { get; set; }
    }
}
