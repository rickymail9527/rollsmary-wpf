using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetDocumentByRefTableRt : BaseListRt {
        [DataMember]
        public long pRefRID { get; set; }
        [DataMember]
        public string pRefTable { get; set; }
        [DataMember]
        public string pType { get; set; }
    }
}
