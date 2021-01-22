using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentAuthList_ByCNameRt : BaseListRt {

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}