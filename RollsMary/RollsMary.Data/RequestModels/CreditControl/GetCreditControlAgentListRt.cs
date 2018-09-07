using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentListRt : BaseRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pTeam { get; set; }

        [DataMember]
        public char pShowSubsidiary { get; set; }

        [DataMember]
        public string pLabel { get; set; }

        [DataMember]
        public char pOnlyOverdue { get; set; }

        [DataMember]
        public char pIsBookmark { get; set; }

        [DataMember]
        public char pNotShowHoldComm { get; set; }

        [DataMember]
        public int pFailFm { get; set; }

        [DataMember]
        public int pFailTo { get; set; }

        [DataMember]
        public int pDisConnectFm { get; set; }

        [DataMember]
        public int pDisConnectTo { get; set; }

        [DataMember]
        public int pAppointmentFm { get; set; }

        [DataMember]
        public int pAppointmentTo { get; set; }

        [DataMember]
        public int pDayPassedFm { get; set; }

        [DataMember]
        public int pDayPassedTo { get; set; }

        [DataMember]
        public int pNoReturnFm { get; set; }

        [DataMember]
        public int pNoReturnTo { get; set; }

        [DataMember]
        public int pOutStandingPenaltyFm { get; set; }

        [DataMember]
        public int pOutStandingPenaltyTo { get; set; }

        [DataMember]
        public decimal pOverdueFm { get; set; }

        [DataMember]
        public decimal pOverdueTo { get; set; }

        [DataMember]
        public decimal pOverdueOrderPc { get; set; }

        [DataMember]
        public decimal pOverdueAmtPc { get; set; }

        [DataMember]
        public int pCreditExpDay { get; set; }

        [DataMember]
        public DateTime? pAppointmentDateFm { get; set; }

        [DataMember]
        public DateTime? pAppointmentDateTo { get; set; }

        [DataMember]
        public DateTime? pFollowDateFm { get; set; }

        [DataMember]
        public DateTime? pFollowDateTo { get; set; }

        [DataMember]
        public DateTime? pSolutionExpDateFm { get; set; }

        [DataMember]
        public DateTime? pSolutionExpDateTo { get; set; }

        [DataMember]
        public char pBadDebtOnly { get; set; }

        [DataMember]
        public char pFreezeOnly { get; set; }

        [DataMember]
        public char pShowALL { get; set; }

        [DataMember]
        public char pCheckPlan { get; set; }

        [DataMember]
        public string pAppointmentStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}