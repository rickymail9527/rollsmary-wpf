using System;
using System.Runtime.Serialization;
namespace RollsMary.Data.DataContext.WebApiContext {
    [DataContract]
    public partial class OP_SetExt_EOPTranDtlSectionResult {
        [DataMember]
        public string wRefNo { get; set; }

        [DataMember]
        public int wSeqNo { get; set; }

        [DataMember]
        public int? wSectionNo { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wCageCodeIn { get; set; }

        [DataMember]
        public DateTime wDate { get; set; }

        [DataMember]
        public char wShift { get; set; }

        [DataMember]
        public string wPeriodCodeIn { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wIntroducer { get; set; }

        [DataMember]
        public string wRollTranNo { get; set; }

        [DataMember]
        public decimal wMutiplyPercentage { get; set; }

        [DataMember]
        public string wCommType { get; set; }

        [DataMember]
        public string wStatusPlace { get; set; }

        [DataMember]
        public string wStatusOperate { get; set; }

        [DataMember]
        public decimal wCapital { get; set; }

        [DataMember]
        public string wCapitalCurrCode { get; set; }

        [DataMember]
        public decimal wCapitalFxRate { get; set; }

        [DataMember]
        public decimal? wCapitalFxRateDiv { get; set; }

        [DataMember]
        public decimal? wCustAmount { get; set; }

        [DataMember]
        public string wCustCurrCode { get; set; }

        [DataMember]
        public decimal wCustFxRate { get; set; }

        [DataMember]
        public decimal? wCustFxRateDiv { get; set; }

        [DataMember]
        public decimal wAmount { get; set; }

        [DataMember]
        public decimal wRolling { get; set; }

        [DataMember]
        public decimal wWinLoss { get; set; }

        [DataMember]
        public long wImportRid { get; set; }

        [DataMember]
        public string wSettleCurrCode { get; set; }

        [DataMember]
        public decimal wSettleAmount { get; set; }

        [DataMember]
        public string wGameSite { get; set; }
    }
}
