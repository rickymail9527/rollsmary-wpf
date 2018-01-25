using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentDocumentRt : BaseListRt {

        [DataMember]
        public char pIncludeSubsidiary { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}