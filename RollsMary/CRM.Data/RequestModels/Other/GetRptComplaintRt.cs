using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetRptComplaintRt : BaseRt {
        [DataMember]
        public string pRefNo { get; set; }
        [DataMember]
        public DateTime? pFromDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pComplaintStatus { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
