using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlaySettleItemSetRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pCapitalType { get; set; }

        [DataMember]
        public char pCustType { get; set; }

        [DataMember]
        public string pPlayTypeCode { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentSrcMode { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pAgentEName { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pLang { get; set; }

        [DataMember]
        public DateTime? pOpenFrDate { get; set; }

        [DataMember]
        public DateTime? pOpenToDate { get; set; }

        [DataMember]
        public decimal? pCommRate { get; set; }

        [DataMember]
        public decimal? pDrinkRate { get; set; }

        [DataMember]
        public string pRollingOnly { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
