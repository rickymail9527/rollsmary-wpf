using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetRptTaskSheetRt : BaseRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public string pCounterRid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public DateTime? pFromDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pTaskSheetStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
