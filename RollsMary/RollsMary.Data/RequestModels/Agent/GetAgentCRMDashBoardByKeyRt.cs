using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentCRMDashboardByKeyRt : BaseRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentTypeAP { get; set; }

        [DataMember]
        public string pCommentType { get; set; }
    }
}