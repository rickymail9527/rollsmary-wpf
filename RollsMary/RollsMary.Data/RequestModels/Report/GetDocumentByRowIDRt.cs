using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetDocumentByRowIDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}