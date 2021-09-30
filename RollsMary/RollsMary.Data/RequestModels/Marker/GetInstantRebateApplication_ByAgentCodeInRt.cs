using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetInstantRebateApplication_ByAgentCodeInRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pMainType{ get; set; }
    }
}