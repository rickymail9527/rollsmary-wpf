using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetDocumentLstRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }
    }
}
