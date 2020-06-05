using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetDocumentByCategoryTypeRt : BaseListRt {

        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}