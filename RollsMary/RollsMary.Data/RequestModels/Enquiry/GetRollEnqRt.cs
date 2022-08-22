using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetRollEnqRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCompNoLst { get; set; }

        [DataMember]
        public string pCageLst { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public decimal pRollingAmt { get; set; }

        [DataMember]
        public string pShowLevel { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pRtnCur { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pPlayType { get; set; }

        [DataMember]
        public string pCustType { get; set; }

        [DataMember]
        public string pChipType { get; set; }

        [DataMember]
        public string pAgentCodeIn_CompRelate { get; set; }

        [DataMember]
        public string pIncludeRollingInstant { get; set; }

        [DataMember]
        public string pSettleCurrCode { get; set; }

        [DataMember]
        public string pIncludeLineGrpType { get; set; }

        [DataMember]
        public string pExcludePropsChipAcct { get; set; }

        [DataMember]
        public string pIncludeDownAgent { get; set; }

        [DataMember]
        public string pIncludeProgramRolling { get; set; }

        [DataMember]
        public string pIncludeIsCheckOutSettle { get; set; }

        [DataMember]
        public string pWithHiddenPlay { get; set; }

        [DataMember]
        public string pIsNormalEnq { get; set; }
    }
}
