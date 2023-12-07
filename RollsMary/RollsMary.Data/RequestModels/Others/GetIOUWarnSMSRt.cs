using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetIOUWarnSMSRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pShowSubLevel { get; set; }

        [DataMember]
        public string pShowOverDue { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pShowLineGrp { get; set; }

        [DataMember]
        public string pShowShareGrp { get; set; }

        [DataMember]
        public int? pOverDueDays { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pMType { get; set; }
    }
}