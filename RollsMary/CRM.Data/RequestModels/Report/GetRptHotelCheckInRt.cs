using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public sealed class GetRptHotelCheckInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pDebitCounter { get; set; }
        [DataMember]
        public string pDebitCounterRegion { get; set; }
        [DataMember]
        public string pHotelName { get; set; }
        [DataMember]
        public string pAgencyRoom { get; set; }
        [DataMember]
        public string pCheckInStatus { get; set; }
        [DataMember]
        public DateTime? pFDate { get; set; }
        [DataMember]
        public DateTime? pTDate { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
    }
}
