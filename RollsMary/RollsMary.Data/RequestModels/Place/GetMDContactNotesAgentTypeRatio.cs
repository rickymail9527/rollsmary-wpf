using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesAgentTypeRatioRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
