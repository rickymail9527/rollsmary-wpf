using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventLstRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pEventName { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }

        [DataMember]
        public DateTime? pDateTo { get; set; }

        [DataMember]
        public string pEventType { get; set; }

        [DataMember]
        public string pEventSubType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }
    }

}
