using RollsMary.Share.Models;
using System;
using System.Collections.Generic;

namespace RollsMary.Base.Model {
    public class RollingTranModel : ModelBase {
        public string wAgentCodeIn { get; set; }

        public string wTranNo { get; set; }

        public string wAgentCardCodeDisplay { get; set; }

        public string wOperateRefNo { get; set; }

        public string wForeignRefNo { get; set; }

        public string wBPlayRefNo { get; set; }

        public string wAgentCode { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wCardCode { get; set; }

        public decimal wRollingKey { get; set; }

        public decimal wRolling { get; set; }

        public string wShowType { get; set; }

        public string wCurrCode { get; set; }

        public string wChipCode { get; set; }

        public string wCName { get; set; }


        public string wBatchGuid { get; set; }

        public string wGuid { get; set; }

        public char? wRateType { get; set; }

        public string[] wUsedIOU { get; set; }


        public bool wCanEditTableCheckOut { get; set; }

        public decimal wTableCheckOutAmt { get; set; }
        public decimal wTips { get; set; }
        public decimal wWinLoss { get; set; }
        public char wSuspend { get; set; }
        public string wAPlayRefNo { get; set; }

        /// <summary>
        /// CHECKOUT
        /// RTNCHIP
        /// RTNIOU
        /// </summary>
        public string wExchangeType { get; set; }

        public string wCardStatus { get; set; }

        public long wPitTranRequestRefRID { get; set; }

        public long wPitTranRequestRID { get; set; }


    }

 }
