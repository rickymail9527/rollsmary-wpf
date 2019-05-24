using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    public class GetDocumentByCategoryDocTypeRt : BaseListRt {
        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public string pDocType { get; set; }

        [DataMember]
        public string pSizeType { get; set; }
    }
}
