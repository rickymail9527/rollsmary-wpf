using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSLangByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }

}
