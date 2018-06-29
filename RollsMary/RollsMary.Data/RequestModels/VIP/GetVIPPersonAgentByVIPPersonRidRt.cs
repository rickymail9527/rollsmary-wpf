using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetVIPPersonAgentByVIPPersonRidRt : BaseRt {
        [DataMember]
        public long pVIPPersonRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
