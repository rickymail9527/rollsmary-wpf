using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class GetDocumentByCategoryTypeRt : BaseListRt
    {

        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSizeType { get; set; }

    }
}