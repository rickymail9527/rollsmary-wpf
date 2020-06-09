using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetDocumentByRowIDRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}