using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetAgentSummary_UpLvInfoRt : BaseRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pShow2ndShareIOU { get; set; }
    }
}