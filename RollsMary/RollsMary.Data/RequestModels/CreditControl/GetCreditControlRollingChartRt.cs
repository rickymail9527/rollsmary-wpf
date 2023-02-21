using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlRollingChartRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}