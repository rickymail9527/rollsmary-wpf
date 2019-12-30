using System;
using System.ComponentModel;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pPaidCompNo { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public DateTime? pPaidDtFrom { get; set; }

        [DataMember]
        public DateTime? pPaidDtTo { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pShowType { get; set; }

        [DataMember]
        [DefaultValue(false)]
        public bool pIsTryRun { get; set; }
    }
}