using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    [DataContract]
    public sealed class GetRptVoucherRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pDebitCounter { get; set; }
        [DataMember]
        public string pVoucherType { get; set; }
        [DataMember]
        public string pVoucherStatus { get; set; }
        [DataMember]
        public string pVoucherNo { get; set; }
        [DataMember]
        public DateTime? pFDate { get; set; }
        [DataMember]
        public DateTime? pTDate { get; set; }
        [DataMember]
        public string pLangCode { get; set; }
    }
}
