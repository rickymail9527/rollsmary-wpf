using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetRecentAgentBenefitsListV2Rt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
