using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetVIPPersonLstByAgentCodeRt : BaseRt {
        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
