using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetMthEndInfoRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pIsSummary { get; set; }

        [DataMember]
        public string pCreateRec { get; set; }

        [DataMember]
        public string pTryRunMode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public decimal? pGlobalPointFxRate { get; set; }

        [DataMember]
        public decimal? pFxRate_ForeignToHKD { get; set; }

        [DataMember]
        public List<eCurrFxRate> pCurrFxRateLst { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }

    [DataContract]
    public class eCurrFxRate {

        [DataMember]
        public string wTableType { get; set; }

        [DataMember]
        public string wCurr { get; set; }

        [DataMember]
        public decimal? wFxRate { get; set; }

        [DataMember]
        public decimal? wFxRateDivide { get; set; }

        [DataMember]
        public decimal? wFxRateDaily { get; set; }

        [DataMember]
        public decimal? wFxRateDivideDaily { get; set; }

        [DataMember]
        public string wToCurr { get; set; }
    }
}