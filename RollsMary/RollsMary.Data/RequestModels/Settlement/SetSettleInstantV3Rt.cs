using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetSettleInstantV3Rt : BaseRt {

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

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
        public string pLocationGrp { get; set; }

        [DataMember]
        public decimal? pGlobalPointFxRate { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }

        [DataMember]
        public long? pAuthBy { get; set; }

        [DataMember]
        public string pCounter { get; set; }

        [DataMember]
        public string pRemark { get; set; }

        [DataMember]
        public string pSettleType { get; set; }

        [DataMember]
        public string pHavePoint { get; set; }

        [DataMember]
        public List<eCurrLst> pCurrLst { get; set; }

        [DataMember]
        public List<eCommRateLstV3> pCommLst { get; set; }

        [DataMember]
        public string pGuid { get; set; }
    }

    [DataContract]
    public class eCommRateLstV3 {

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public string wPlayType { get; set; }

        [DataMember]
        public string wChipCode { get; set; }

        [DataMember]
        public string wCurrCode { get; set; }

        [DataMember]
        public string wShowType { get; set; }

        [DataMember]
        public decimal? wCommRate_C { get; set; }

        [DataMember]
        public decimal? wCommRate_S { get; set; }

        [DataMember]
        public decimal? wCommRate_I { get; set; }

        [DataMember]
        public decimal? wCommRate_CI { get; set; }

        [DataMember]
        public decimal? wCommRate_MI { get; set; }

        [DataMember]
        public decimal? wDrinkRate_C { get; set; }

        [DataMember]
        public decimal? wDrinkRate_S { get; set; }

        [DataMember]
        public decimal? wDrinkRate_I { get; set; }

        [DataMember]
        public decimal? wDrinkRate_CI { get; set; }

        [DataMember]
        public decimal? wDrinkRate_MI { get; set; }
        [DataMember]
        public string wSettleCurrCode { get; set; }

    }
}
