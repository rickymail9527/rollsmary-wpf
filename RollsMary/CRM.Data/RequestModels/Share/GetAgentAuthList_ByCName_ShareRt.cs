using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetAgentAuthList_ByCName_ShareRt : BaseListRt {

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}