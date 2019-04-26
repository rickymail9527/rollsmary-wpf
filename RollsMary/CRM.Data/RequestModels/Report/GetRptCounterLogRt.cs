using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Report {
    public class GetRptCounterLogRt : BaseListRt {
        [DataMember]
        public string pCounterRid { get; set; }

        [DataMember]
        public DateTime? pFromDt { get; set; }
        [DataMember]
        public DateTime? pToDt { get; set; }
        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLangCode { get; set; }
    }
}
