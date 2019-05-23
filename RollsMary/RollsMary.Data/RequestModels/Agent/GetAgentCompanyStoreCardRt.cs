using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetAgentCompanyStoreCardRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
