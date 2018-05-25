using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetAgentPreferenceByRefTableRt : BaseListRt {
        [DataMember]
        public string pRefTable { get; set; }
        [DataMember]
        public long? pRefRid { get; set; }
    }
}
