using System;

namespace RollsMary.Share.Models.SMS {

    public class CustWinLossModel {
        public long RowID { get; set; }

        public string wAccountType { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wAgentCodeIn { get; set; }




        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wAgentStaffName { get; set; }

        public string wAgentType { get; set; }

        public string wBatchNo { get; set; }

        public Nullable<decimal> wBPlayCapLimitAmt { get; set; }

        public Nullable<decimal> wBPlayRatio { get; set; }

        public Nullable<int> wBPlaySeqNo { get; set; }

        public string wCageCodeIn { get; set; }

        public Nullable<decimal> wCapitalAmt { get; set; }

        public string wCapitalRemark { get; set; }

        public string wCardCode { get; set; }

        public string wChipCode { get; set; }

        public string wCompCName { get; set; }

        public string wCompLocation { get; set; }

        public string wCompLocationGrp { get; set; }

        public long wCompNo { get; set; }

        public Nullable<DateTime> wCreateDate { get; set; }

        public string wCurrCode { get; set; }


        private string __wCustName;
        public string wCustName {
            get {
                return Utils.GetSMSMaskClientName(__wCustName, true);
            }
            set {
                __wCustName = value;
            }
        }

        public Nullable<long> wCustomerRid { get; set; }

        public string wCustRemark { get; set; }

        public DateTime wDate { get; set; }

        public string wEliteCodeIn { get; set; }

        public Nullable<DateTime> wEndTime { get; set; }

        public Nullable<decimal> wFxRate { get; set; }

        public string wIsOperateTran { get; set; }

        public string wLeaveRemark { get; set; }

        public string wLikeRemark { get; set; }

        public string wLineGrp { get; set; }

        public decimal wMthInterestAmt { get; set; }

        public Nullable<decimal> wOpAmount { get; set; }

        public Nullable<long> wOperateTranDtlRID { get; set; }

        public string wOperateType { get; set; }

        public Nullable<decimal> wOpRolling { get; set; }

        public string wOpStatusOperate { get; set; }

        public string wOpStatusPlace { get; set; }

        public Nullable<decimal> wOpWinLoss { get; set; }

        public string wPlayType { get; set; }

        public Nullable<DateTime> wRealEndTime { get; set; }

        public Nullable<DateTime> wRealStartTime { get; set; }

        public string wRefNoBPlay { get; set; }

        public string wRemark { get; set; }

        public Nullable<decimal> wRollingAmt { get; set; }

        public string wRollTranNo { get; set; }

        public string wRoomCName { get; set; }

        public string wRouteSessionID { get; set; }

        public string wRouteUsrID { get; set; }

        public decimal wShareAmt { get; set; }

        public string wSort1 { get; set; }

        public string wSort2 { get; set; }

        public string wSort3 { get; set; }

        public Nullable<DateTime> wStartTime { get; set; }

        public string wStatus { get; set; }

        public decimal wStoreCashChip { get; set; }

        public string wTableCodeIn { get; set; }

        public string wTableName { get; set; }

        public Nullable<long> wUpdBy { get; set; }

        public string wUpdByCName { get; set; }

        public Nullable<DateTime> wUpdDt { get; set; }

        public string wViewGrp { get; set; }

        public Nullable<decimal> wWinLoss { get; set; }

        public Nullable<decimal> wWinLossHKD { get; set; }

        public string wIsEnableOperateType {
            get { return wIsOperateTran == "Y" && wOperateType == "OP" ? "N" : "Y"; }
        }

        public int wDaysCreated {
            get { return DateTime.UtcNow.AddHours(8).Subtract(wCreateDate.Value).Days; }
        }

        public string wSort1Sort2Sort3 {
            get {
                return string.Format("{0}{1}{2}", wSort1, wSort2, wSort3);
            }
        }

        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
        }

        public string wEliteUpLvAgentCodeIn { get; set; }

        public string wEliteCardNum { get; set; }
    }
}