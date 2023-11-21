using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class RollingBatchModel {
        public List<RollingHeaderModel> RollingHdr { get; set; }
        public List<RollingDetailModel> RollingDtl { get; set; }
        public List<PitRequestModel> PitRequest { get; set; }
    }

    public class RollingHeaderModel {
        public long wTmpRowID { get; set; }
        public string wAgentCodeIn { get; set; }
        public int wCompNo { get; set; }
        public string wCageCodeIn { get; set; }
        public string wCounter { get; set; }
        public DateTime wDate { get; set; }
        public char wShift { get; set; }
        public DateTime wRollDateTime { get; set; }
        public string wChipCode { get; set; }
        public string wCurrCode { get; set; }
        public char wStatus { get; set; }
        public char wCustType { get; set; }
        public string wPlayType { get; set; }
        public char wRateType { get; set; }
        public string wSettleCurrCode { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public string wBatchGuid { get; set; }
        public char wIsMthInterestRoll { get; set; }
        public char wIsLocalCapital { get; set; }
        public char wIsSkipNation { get; set; }
        public string wPeriodCodeIn { get; set; }
        public string wYear { get; set; }
        public string wMonth { get; set; }
        public decimal wFxRate { get; set; }
        public decimal wFxRateChip { get; set; }
        public string wIsRealCash { get; set; }
        /// <summary>
        /// 現金
        /// </summary>
        public decimal wRealCashAmt { get; set; }
        /// <summary>
        /// 現金碼
        /// </summary>
        public decimal wRealChipAmt { get; set; }
        /// <summary>
        /// 泥碼
        /// </summary>
        public decimal wNNChipAmt { get; set; }
        public decimal wCashAmt { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wIOUAmt { get; set; }
        public decimal wCIOUAmt { get; set; }
        public decimal wMIOUAmt { get; set; }
        public string wSetType { get; set; }
        public decimal wPokerChipAmt { get; set; }
        public string wRemark { get; set; }        
        public long wCustomerRid { get; set; }
        public string wDepositor { get; set; }
        public string wIDNo { get; set; }
        public char wIsHiddenPlay { get; set; }
    }

    public class RollingDetailModel {
        public long wTmpHdrRowID { get; set; }
        public string wAgentCodeIn { get; set; }
        public long wTranRowID { get; set; }
        public string wTranNo { get; set; }
        public string wCardCode { get; set; }
        public decimal wCashAmt { get; set; }
        public decimal wCapitalAmt { get; set; }
        public decimal wIOUAmt { get; set; }
        public decimal wCIOUAmt { get; set; }
        public decimal wMIOUAmt { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public string wRefNoOperate { get; set; }
        public string wRefNoOperateRid { get; set; }
        public string wRefNoForeign { get; set; }
        public string wRefNoBPlay { get; set; }
        public string wIOURefNo { get; set; }
        public string wShowType { get; set; }
        public long wTelbSessionID { get; set; }
        public string wRemark { get; set; }
        public string wSetType { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
        public string wGuid { get; set; }
        public decimal wRolling { get; set; }
        public decimal wTotalRolling { get; set; }
        public decimal wTotalRollingKey { get; set; }
        public char wIsOperateTran { get; set; }
        public string wRollSource { get; set; }
        public char wPassShowTypeCheck { get; set; }
        public string wChipType { get; set; }
        public long? wProgramCentreRID { get; set; }
        public char wRecordStage { get; set; }


    }

    public class PitRequestModel {
        public long RowID { get; set; }

        public long PitTranRequestRID { get; set; }
    }

    public class RollingCentreGuidModel {
        public string wGuid { get; set; }

    }
}