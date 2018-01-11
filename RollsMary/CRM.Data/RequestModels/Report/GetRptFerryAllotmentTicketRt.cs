using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public sealed class GetRptFerryAllotmentTicketRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pTicketType { get; set; }
        [DataMember]
        public string pTicketNo { get; set; }
        [DataMember]
        public string pTicketClass { get; set; }
        [DataMember]
        public string pTicketStaus { get; set; }
        [DataMember]
        public DateTime? pFDate { get; set; }
        [DataMember]
        public DateTime? pTDate { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
    }
}
