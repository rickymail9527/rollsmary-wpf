using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetDocumentByRowId_ShareRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
