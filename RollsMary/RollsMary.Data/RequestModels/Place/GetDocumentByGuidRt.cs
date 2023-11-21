using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetDocumentByGuidRt : BaseRt {
        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public char pSizeType { get; set; }
    }
}
