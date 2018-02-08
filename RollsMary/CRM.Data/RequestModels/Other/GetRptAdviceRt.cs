using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetRptAdviceRt : BaseRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public DateTime? pFromDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pAdviceStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
