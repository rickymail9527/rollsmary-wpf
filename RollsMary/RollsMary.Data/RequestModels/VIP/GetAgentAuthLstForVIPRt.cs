using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetAgentAuthLstForVIPRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
