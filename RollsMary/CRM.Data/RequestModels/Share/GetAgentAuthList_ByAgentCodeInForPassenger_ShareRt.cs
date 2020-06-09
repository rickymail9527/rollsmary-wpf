using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
