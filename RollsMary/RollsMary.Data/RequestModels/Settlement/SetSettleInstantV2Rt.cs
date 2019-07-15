using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleInstantV2Rt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pShift { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCompLst { get; set; }

        [DataMember]
        public string pCommRateLst { get; set; }

        [DataMember]
        public string pShowType { get; set; }

        [DataMember]
        public string pCreateRec { get; set; }

        [DataMember]
        public string pMode { get; set; }

        [DataMember]
        public string pSettleTranNo { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public int? pDeductExpOpt { get; set; }

        [DataMember]
        public string pInstantCardCodeIn { get; set; }

        [DataMember]
        public string pPaidAtMacau { get; set; }

        [DataMember]
        public decimal? pCommToHKDFxRate { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public decimal? pGlobalPointFxRate { get; set; }

        [DataMember]
        public List<eCurrLst> pCurrLst { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pSettleType { get; set; }

        [DataMember]
        public string pDrinkRateLst { get; set; }

        [DataMember]
        public string pInstantCardCodeInBPlay { get; set; }

        [DataMember]
        public List<eCommRateLstV2> pPlayTypeCardLst { get; set; }
        [DataMember]
        public List<CompCurrencyLstV2> pCompCurrencyLst { get; set; }
        [DataMember]
        public string pCommRateMILst { get; set; }
        [DataMember]
        public long? pAuthBy { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCounter { get; set; }
    }

    [DataContract]
    public class eCommRateLstV2 {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string wLocationGrp { get; set; }

        [DataMember]
        public string wPlayType { get; set; }

        [DataMember]
        public string wPlayTypeDesc { get; set; }

        [DataMember]
        public string wChipCode { get; set; }

        [DataMember]
        public string wCurrCode { get; set; }

        [DataMember]
        public decimal? wCommRate { get; set; }
        [DataMember]
        public decimal? wCommRate_MI { get; set; }

    }
    [DataContract]
    public class CompCurrencyLstV2 {
        [DataMember]
        public string wShowType_Display { get; set; }
        [DataMember]
        public int wCompNo { get; set; }
        [DataMember]
        public string wCageCodeIn { get; set; }
        [DataMember]
        public string wChipCode { get; set; }
        [DataMember]
        public string wPlayType { get; set; }
        [DataMember]
        public string wCurrCode { get; set; }
        [DataMember]
        public decimal wCommRate { get; set; }
        [DataMember]
        public decimal wCommRate_MI { get; set; }
        [DataMember]
        public decimal wDrinkRate { get; set; }
        [DataMember]
        public string wSettleCurrCode { get; set; }
        [DataMember]
        public string wRefNo { get; set; }
    }
}