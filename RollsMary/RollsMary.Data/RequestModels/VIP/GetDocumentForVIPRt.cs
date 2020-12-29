using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetDocumentForVIPRt : BaseRt {
        [DataMember]
        public long pRefRid { get; set; }

        [DataMember]
        public string pRefTable { get; set; }
    }
}
