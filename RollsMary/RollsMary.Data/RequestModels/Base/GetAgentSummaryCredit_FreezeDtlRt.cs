using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentSummaryCredit_FreezeDtlRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsUpAgent { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

    }
}