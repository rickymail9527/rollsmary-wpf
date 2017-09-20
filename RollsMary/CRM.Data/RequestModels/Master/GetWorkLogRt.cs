using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetWorkLogRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; }

        [DataMember]
        public List<MultipleSelection<long>> pCounterRidXML { get; set; }

        [DataMember]
        public string pRelatedAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public List<MultipleSelection<string>> pTaskSheetStatusXML { get; set; }

        [DataMember]
        public string pSort { get; set; }
    }
}
