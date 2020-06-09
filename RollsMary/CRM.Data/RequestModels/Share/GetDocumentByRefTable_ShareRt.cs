using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetDocumentByRefTable_ShareRt : BaseListRt {
        [DataMember]
        public long pRefRID { get; set; }

        [DataMember]
        public string pRefTable { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}
