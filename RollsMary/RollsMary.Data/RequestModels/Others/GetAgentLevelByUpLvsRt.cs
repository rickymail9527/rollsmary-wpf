using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetAgentLevelByUpLvsRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIns { get; set; }
    }
}