using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetInstantCardRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}