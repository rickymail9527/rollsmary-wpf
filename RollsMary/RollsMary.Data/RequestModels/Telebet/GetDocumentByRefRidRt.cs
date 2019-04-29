using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetDocumentByRefRidRt : BaseRt {
        [DataMember]
        public long pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }

        [DataMember]
        public string pSizeType { get; set; }

    }
}
