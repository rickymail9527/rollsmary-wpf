using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetAccountRelationshipAnalysisRt : BaseListRt {
        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pAccount { get; set; }

        [DataMember]
        public string pAccountId { get; set; }

        [DataMember]
        public DateTime? pAccountCreatedDate { get; set; }

        [DataMember]
        public string pAgentCode_Old { get; set; }

        [DataMember]
        public int? pLevel { get; set; }

        [DataMember]
        public string pAccountType { get; set; }

        [DataMember]
        public string pAccountCategory { get; set; }

        [DataMember]
        public int? pCreatedAccountLocation { get; set; }

        [DataMember]
        public string pUplineAgent { get; set; }
    }
}
