using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetDocumentByRefRidRt : BaseListRt {

        [DataMember]
        public long? pRefRID { get; set; }

        [DataMember]
        public string pCategory { get; set; }
    }
}