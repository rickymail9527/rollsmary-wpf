using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetAgentAuthList_AgentCodeRt : BaseRt {
        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}