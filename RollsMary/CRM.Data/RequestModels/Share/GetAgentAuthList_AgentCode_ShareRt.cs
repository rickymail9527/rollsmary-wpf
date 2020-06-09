using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetAgentAuthList_AgentCode_ShareRt : BaseRt {
        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}