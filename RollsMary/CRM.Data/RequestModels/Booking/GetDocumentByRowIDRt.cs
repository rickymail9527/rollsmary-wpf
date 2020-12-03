using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDocumentByRowIdRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
