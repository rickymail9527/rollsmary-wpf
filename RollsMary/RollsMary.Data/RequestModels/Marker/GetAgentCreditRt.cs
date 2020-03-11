using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetAgentCreditRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public bool pIsShowHistory { get; set; }

        [DataMember]
        public bool pIsShowOne { get; set; }

        [DataMember]
        public bool pIsDirectCreditAcc { get; set; }

        [DataMember]
        public DateTime? pCurDateTimeFrom { get; set; }

        [DataMember]
        public DateTime? pCurDateTimeTo { get; set; }

        [DataMember]
        public bool pIsShowAllCredit { get; set; }

        [DataMember]
        public bool pIsShowUCredit { get; set; }

        [DataMember]
        public bool pIsShowUCredit_Share { get; set; }

        [DataMember]
        public bool pIsShowShareCredit { get; set; }

        [DataMember]
        public bool pIsShowForeignCapital { get; set; }

        [DataMember]
        public bool pIsShowMthInt { get; set; }

        [DataMember]
        public bool pIsShowCashLoan { get; set; }

        [DataMember]
        public bool pIsShowYellowCredit { get; set; }

        [DataMember]
        public bool pIsShowForeignCredit { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}