using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetDocumentByRowIDRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
