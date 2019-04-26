using System;

namespace RollsMary.Share.Models {

    public class CustWinLossModel {
        public long RowID { get; set; }

        public string wCompLocation { get; set; }

        public string wCompLocationGrp { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wRollTranNo { get; set; }

        public System.DateTime wDate { get; set; }

        public string wCustName { get; set; }
        public string wIDNo { get; set; }
        public string wIDType { get; set; }
        public char wIsCertification { get; set; }
        public System.Nullable<decimal> wCapitalAmt { get; set; }

        public string wCapitalRemark { get; set; }

        public string wLeaveRemark { get; set; }

        public string wCustRemark { get; set; }

        public string wLikeRemark { get; set; }

        public System.Nullable<System.DateTime> wStartTime { get; set; }

        public System.Nullable<System.DateTime> wEndTime { get; set; }

        public System.Nullable<decimal> wWinLoss { get; set; }

        public System.Nullable<decimal> wWinLossHKD { get; set; }

        public string wTableCodeIn { get; set; }

        public System.Nullable<System.DateTime> wRealStartTime { get; set; }

        public string wCurrCode { get; set; }

        public System.Nullable<decimal> wFxRate { get; set; }

        public string wOperateType { get; set; }

        public string wPlayType { get; set; }

        public System.Nullable<System.DateTime> wRealEndTime { get; set; }

        public System.Nullable<char> wStatus { get; set; }

        public string wRemark { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wCardCode { get; set; }

        public string wLineGrp { get; set; }

        public string wViewGrp { get; set; }

        public string wAgentCName { get; set; }

        public string wAgentEName { get; set; }

        public string wAgentNickName { get; set; }

        public System.Nullable<System.DateTime> wCreateDate { get; set; }

        public string wAccountType { get; set; }

        public string wSort1 { get; set; }

        public string wSort2 { get; set; }

        public string wSort3 { get; set; }

        public decimal wMthInterestAmt { get; set; }

        public decimal wShareAmt { get; set; }

        public decimal wStoreCashChip { get; set; }

        public System.Nullable<long> wCustomerRid { get; set; }

        public string wAgentStaffName { get; set; }

        public string wUpdByCName { get; set; }

        public string wCompCName { get; set; }

        public System.Nullable<decimal> wRollingAmt { get; set; }

        public string wBatchNo { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wTableName { get; set; }

        public string wRoomCName { get; set; }

        public string wEliteCodeIn { get; set; }

        public System.Nullable<char> wIsOperateTran { get; set; }

        public System.Nullable<long> wOperateTranDtlRID { get; set; }

        public string wOpStatusOperate { get; set; }

        public string wOpStatusPlace { get; set; }

        public System.Nullable<decimal> wOpAmount { get; set; }

        public System.Nullable<decimal> wOpRolling { get; set; }

        public System.Nullable<decimal> wOpWinLoss { get; set; }

        public string wRouteUsrID { get; set; }

        public string wRouteSessionID { get; set; }

        public string wRefNoBPlay { get; set; }

        public System.Nullable<int> wBPlaySeqNo { get; set; }

        public string wAgentType { get; set; }

        public string wChipCode { get; set; }

        public int wSeatID { get; set; }

        public long wRelateCustWLTranRID { get; set; }

        public char wIsShareGame { get; set; }

        public char wIsGambleTableUp { get; set; }

        public System.Nullable<decimal> wGambleTableUpAmt { get; set; }

        public char wPotentialSMS { get; set; }

        public string wSeatType { get; set; }

        public char wOccupiedTable { get; set; }

        public char wShowSMSRemark { get; set; }

        public string wSMSRemark { get; set; }

        public System.Nullable<decimal> wIpadWinLoss { get; set; }
        public System.Nullable<char> wIpadStatus { get; set; }
        public System.Nullable<DateTime> wIpadEndTime { get; set; }
        public string wIpadRemark { get; set; }

        public string wIpadCapitalRemark { get; set; }
        public string wIpadLeaveRemark { get; set; }
        public string wMDAgentType { get; set; }
        public char wOpenSMSStatus { get; set; }
        public string wGuid { get; set; }
        public System.Nullable<long> wAdmissionID { get; set; }
    }
}