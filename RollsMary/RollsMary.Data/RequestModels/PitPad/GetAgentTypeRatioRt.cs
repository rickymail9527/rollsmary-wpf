using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetAgentTypeRatioRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
