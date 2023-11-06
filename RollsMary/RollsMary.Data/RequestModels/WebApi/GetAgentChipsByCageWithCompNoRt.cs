using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentChipsByCageWithCompNoRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}