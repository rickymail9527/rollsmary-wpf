using System.Runtime.Serialization;
using RollsMary.Share.Models;
using System;
namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerSummaryDtlRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pReturnType { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}