using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetDocumentByCategoryType_MarketingRt : BaseListRt {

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