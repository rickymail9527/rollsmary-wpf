using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetAgentAuthListDtl_ByAgentCodeIn_ShareRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}