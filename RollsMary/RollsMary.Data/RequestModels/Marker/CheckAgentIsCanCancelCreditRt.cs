using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class CheckAgentIsCanCancelCreditRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
