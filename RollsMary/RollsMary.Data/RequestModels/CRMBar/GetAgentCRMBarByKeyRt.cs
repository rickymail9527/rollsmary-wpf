using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CRMBar {

    [DataContract]
    public class GetAgentCRMBarByKeyRt : BaseRt {

        [DataMember]
        public string AgentCode { get; set; }

        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string AgentTypeAP { get; set; }

        [DataMember]
        public string CommentType { get; set; }

        [DataMember]
        public string ShowLang { get; set; }
        [DataMember]
        public string Type { get; set; }
    }
}