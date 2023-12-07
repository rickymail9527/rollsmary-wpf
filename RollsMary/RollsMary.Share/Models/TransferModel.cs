using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class TransferModel {

        /// <summary>
        /// Create Record Comp No
        /// <para>Sys Fill</para>
        /// </summary>
        public int wMainCompNo { get; set; }

        /// <summary>
        /// Create Record CageCodeIn
        /// <para>Sys Fill</para>
        /// </summary>
        public string wMainCageCodeIn { get; set; }

        /// <summary>
        /// Create Record Counter
        /// <para>Sys Fill</para>
        /// </summary>
        public string wMainCounter { get; set; }

        /// <summary>
        /// Location Comp No
        /// <para>Sys Fill</para>
        /// </summary>
        public int wCompNo { get; set; }

        /// <summary>
        /// Location CageCodeIn
        /// <para>Sys Fill</para>
        /// </summary>
        public string wCageCodeIn { get; set; }

        /// <summary>
        /// Location wCounter
        /// <para>Sys Fill</para>
        /// </summary>
        public string wCounter { get; set; }

        /// <summary>
        /// Update By
        /// <para>Sys Fill</para>
        /// </summary>
        public long? wUpdBy { get; set; }

        /// <summary>
        /// Auth By
        /// <para>Sys Fill</para>
        /// </summary>
        public long? wAuthBy { get; set; }

        /// <summary>
        /// Customer Name
        /// </summary>
        public string wDepositor { get; set; }

        /// <summary>
        /// Customer ID
        /// </summary>
        public long? wCustomerRid { get; set; }

        /// <summary>
        /// Customer IDNo
        /// </summary>
        public string wIDNo { get; set; }

        /// <summary>
        /// For Keep log
        /// </summary>
        public string wFuncCd { get; set; }

        /// <summary>
        /// Main Agent Code
        /// Relat to PageAgentCodeIn
        /// </summary>
        public string wAgentCodeIn { get; set; }

        /// <summary>
        /// Special for CompNo 0 Search OverSea or not **default Not
        /// </summary>

        private char _wSearchOverSea = 'N';
        public char wSearchOverSea { get { return _wSearchOverSea; } set { _wSearchOverSea = value; } }

        public string wRemark { get; set; }
        public string wSMSRemark { get; set; }

        /// <summary>
        /// Pass by Client If Y check duplicate GUID
        /// </summary>
        public char wCheckGuid { get; set; }

        private char _wCanVoid = 'Y';
        public char wCanVoid { get { return _wCanVoid; } set { _wCanVoid = value; } }

        /// <summary>
        /// Date Rate | Month Rate
        /// </summary>
        private char _wRateBase = 'D';
        public char wRateBase { get { return _wRateBase; } set { _wRateBase = value; } }

        /// <summary>
        /// C_TO_W 存C 轉換成 WIN
        /// W_TO_C WIN 轉換成 存C
        /// </summary>
        private string _wType = "";
        public string wType { get { return _wType; } set { _wType = value; } }

        /// <summary>
        /// Set for skip sms
        /// </summary>
        private bool _pSendSMS = true;
        public bool pSendSMS { get { return _pSendSMS; } set { _pSendSMS = value; } }

        /// <summary>
        /// 連本金, 開放存C 等同 贏錢
        /// </summary>
        private char _wWithStore = 'N';
        public char wWithStore { get { return _wWithStore; } set { _wWithStore = value; } }

        /// <summary>
        /// 先用 贏錢 再用 存C
        /// </summary>
        private char _wWinFirst = 'N';
        public char wWinFirst { get { return _wWinFirst; } set { _wWinFirst = value; } }

        /// <summary>
        /// 自己轉自己
        /// </summary>
        private char _wSelfTransfer = 'N';
        public char wSelfTransfer { get { return _wSelfTransfer; } set { _wSelfTransfer = value; } }

        /// <summary>
        /// HKD / MARKER 貨幣 以外回月RATE MARKER 單
        /// </summary>
        private char _wDiffCurrRtnMRate = 'N';
        public char wDiffCurrRtnMRate { get { return _wDiffCurrRtnMRate; } set { _wDiffCurrRtnMRate = value; } }

        /// <summary>
        /// OP#985 海外廳內部交易加入以公司匯率轉換之步驟
        /// 如果所在地為澳洲/韓國
        /// 回M Tran 需要為TRANID 3
        /// </summary>
        private char _wHardCodeFlow1 = 'N';
        public char wHardCodeFlow1 { get { return _wHardCodeFlow1; } set { _wHardCodeFlow1 = value; } }

        /// <summary>
        /// Skip Special IOU for 營運
        /// </summary>
        private char _wSkipSpecialIOU = 'N';
        public char wSkipSpecialIOU { get { return _wSkipSpecialIOU; } set { _wSkipSpecialIOU = value; } }

        /// <summary>
        /// Skip IVR with CRM Call
        /// </summary>
        private char _wCRMSkipIVR = 'N';
        public char wCRMSkipIVR { get { return _wCRMSkipIVR; } set { _wCRMSkipIVR = value; } }

        /// <summary>
        /// Skip AUTH with CRM Call
        /// </summary>
        private char _wCRMSkipAuth = 'N';
        public char wCRMSkipAuth { get { return _wCRMSkipAuth; } set { _wCRMSkipAuth = value; } }

        /// <summary>
        /// RollingCentre AgentCodeIn
        /// </summary>
        private string _wRollingAgentCodeIn = "";
        public string wRollingAgentCodeIn { get { return _wRollingAgentCodeIn; } set { _wRollingAgentCodeIn = value; } }

        /// <summary>
        /// RollingCentre BatchGuid
        /// </summary>
        private string _wRollingBatchGuid = "";
        public string wRollingBatchGuid { get { return _wRollingBatchGuid; } set { _wRollingBatchGuid = value; } }

        /// <summary>
        /// RollingCentre RefNo
        /// </summary>
        private string _wRollingCentreRefNo = "";
        public string wRollingCentreRefNo { get { return _wRollingCentreRefNo; } set { _wRollingCentreRefNo = value; } }

        /// <summary>
        /// RollingCentre PlayType
        /// </summary>
        private string _wRollingCentrePlayType = "";
        public string wRollingCentrePlayType { get { return _wRollingCentrePlayType; } set { _wRollingCentrePlayType = value; } }

        /// <summary>
        /// ProgramCentre RID
        /// </summary>
        private long? _wProgramCentreRID = null;
        public long? wProgramCentreRID { get { return _wProgramCentreRID; } set { _wProgramCentreRID = value; } }

        /// <summary>
        /// SUNERP, 場面V3 PitTranRequest RID
        /// </summary>
        private long _wRequestRID = 0;
        public long wRequestRID { get { return _wRequestRID; } set { _wRequestRID = value; } }

        /// <summary>
        /// Skip IVR with CRM Call
        /// </summary>
        private char _wRequestSkipIVR = 'N';
        public char wRequestSkipIVR { get { return _wRequestSkipIVR; } set { _wRequestSkipIVR = value; } }

        private bool _wIsBlackListTran = false;
        /// <summary>
        /// 戶口或客人中了黑名單的, 要Log下來, 這個是用於記錄Client是有中了,並提示過
        /// </summary>
        public bool wIsBlackListTran { get { return _wIsBlackListTran; } set { _wIsBlackListTran = value; } }

        private char _wIsRecalStoreType = 'N';
        /// <summary>
        /// StoreType 如果轉帳需要修改重計
        /// </summary>
        public char wIsRecalStoreType { get { return _wIsRecalStoreType; } set { _wIsRecalStoreType = value; } }


        private char _wIsFreeHandlingFee = 'N';
        /// <summary>
        /// 存款手續費
        /// </summary>
        public char wIsFreeHandlingFee { get { return _wIsFreeHandlingFee; } set { _wIsFreeHandlingFee = value; } }

        private long _wAppRID;
        /// <summary>
        /// 核准ID
        /// </summary>
        public long wAppRID { get { return _wAppRID; } set { _wAppRID = value; } }


        private char _wBypassInactive = 'N';
        /// <summary>
        /// 不活躍戶口可以做某D 動作
        /// FinancialCentreViewModel_Inactive
        /// 凍結 解凍 存款 消費
        /// </summary>
        public char wBypassInactive { get { return _wBypassInactive; } set { _wBypassInactive = value; } }


        private char _wIsBuyDiscountChip = 'N';
        /// <summary>
        /// 買交易碼時不能勾取交易碼
        /// </summary>
        public char wIsBuyDiscountChip { get { return _wIsBuyDiscountChip; } set { _wIsBuyDiscountChip = value; } }

        private char _wIsHiddenPlay = 'N';
        /// <summary>
        /// 一條龍入場保密玩
        /// </summary>
        public char wIsHiddenPlay { get { return _wIsHiddenPlay; } set { _wIsHiddenPlay = value; } }
        
        /// <summary>
        /// eChipTranMTBFundInSource BatchGuid
        /// </summary>
        private string _wMTBBatchGuid = "";
        public string wMTBBatchGuid { get { return _wMTBBatchGuid; } set { _wMTBBatchGuid = value; } }

        /// <summary>
        /// eChipTranMTBFundInSource wRatio
        /// </summary>
        private decimal _wMTBRatio = 0;
        public decimal wMTBRatio { get { return _wMTBRatio; } set { _wMTBRatio = value; } }


        /// <summary>
        /// Transfer Detail
        /// </summary>
        public List<TransferModelDtl> TransferDtl { get; set; }
        public TransferRollingModel RollingDtl { get; set; }

    }

    public class TransferModelDtl {

        //Data testing use
        private char _RunData = 'Y';

        public char RunData { get { return _RunData; } set { _RunData = value; } }

        /// <summary>
        /// Transaction ID 用於區分不同Transaction,一個提取動作為一個TranID
        /// <para>1. 提10萬回M FROM TO 同時為相同TranID (2條數據)</para>
        /// <para>2. 提10萬回2張M FROM TO 同時為相同TranID (3條數據)</para>
        /// <para>3. 兩個CAMPNO 分別提10萬回同一張M FROM TO 同時為相同TranID (3條數據)</para>
        /// <para>4. 兩個CAMPNO 分別提10萬回不同M FROM TO 分別對應各自的M (4條數據)</para>
        /// </summary>
        public int TranID { get; set; }

        /// <summary>
        /// Same as Detail Model
        /// </summary>
        public int DtlID { get; set; }

        /// <summary>
        /// Transaction Seq
        /// </summary>
        public int wTranSeq { get; set; }

        /// <summary>
        /// RowID for Update
        /// </summary>
        public long RowID { get; set; }

        /// <summary>
        /// Agent Code In who Create tran
        /// </summary>
        public string wAgentCodeIn { get; set; }

        ///// <summary>
        ///// Agent Code In who receive Tran
        ///// <para>Same as wFmAgentCodeIn mean same acount transfer</para>
        ///// <para>Diff as wFmAgentCodeIn mean transfer to other acount</para>
        ///// </summary>
        //public string wToAgentCodeIn { get; set; }
        /// <summary>
        /// Type for Transfer
        /// <para>it should be one from or less than one from</para>
        /// <para>but can be one or more than one to</para>
        /// <para>---</para>
        /// <para>中文解釋</para>
        /// <para>只有1個 [FROM] 冇 [TO] 只可能為CASH OUT</para>
        /// <para>只有1個 [TO] 冇 [FROM] 只可能為CASH IN</para>
        /// <para></para>
        /// <para>可以由一個 [FROM] 對應多個 [TO] (轉帳及回M 等同時進行)</para>
        /// <para>****但不可能多過一個FROM****</para>
        /// </summary>
        public TransferTranType wTransferTranType { get; set; }

        /// <summary>
        /// Transfer Type eg.Chip,Iou,Capital...etc
        /// </summary>
        public TransferType wTransferType { get; set; }

        /// <summary>
        /// pair with wMovementType
        /// <para>Chip - B / I</para>
        /// <para>IOU - CI / I / S</para>
        /// <para>CUSTChip - TB</para>
        /// </summary>
        public string wType { get; set; }

        /// <summary>
        /// Transfer compno
        /// <para>if transfer from 10 compno HKD100 to 20 compno</para>
        /// <para>input 10 in [From] record and 20 in [To] record</para>
        /// </summary>
        public int wCompNo { get; set; }

        /// <summary>
        /// Transfer Cage
        /// </summary>
        public string wCageCodeIn { get; set; }

        /// <summary>
        /// Transfer Counter
        /// </summary>
        public string wCounter { get; set; }

        /// <summary>
        /// Transfer Amount
        /// </summary>
        public decimal wAmount { get; set; }

        private decimal _wPenalty = 0;

        /// <summary>
        /// Transfer Penalty
        /// </summary>
        public decimal wPenalty { get { return _wPenalty; } set { _wPenalty = value; } }

        /// <summary>
        /// Transfer Currency
        /// </summary>
        public string wCurrCode { get; set; }

        /// <summary>
        /// Transger Currency Rate
        /// </summary>
        public decimal wFxRate { get; set; }

        /// <summary>
        /// Transger Currency Rate To HKD
        /// if null use wFxRate
        /// </summary>
        public decimal wFxRateToHKD { get; set; }

        /// <summary>
        /// RefNo for MovementType
        /// </summary>
        public string wRefNo { get; set; }

        /// <summary>
        /// External Remark for customer
        /// </summary>
        public string wRemark { get; set; }

        /// <summary>
        /// External Remark for customer
        /// </summary>
        public string wSysRemark { get; set; }

        //Record Detail----------------------------------------------------------------

        /// <summary>
        /// Chip Tran dtl record
        /// </summary>
        public ChipTranDtl ChipDtl { get; set; }

        public IOUTranDtl IOUDtl { get; set; }

        public CapitalTranDtl CapitalDtl { get; set; }

        public List<IOUTranSourceDtl> IOUSourceDtl { get; set; }

        public List<ChipTranMappingDtl> ChipMapping { get; set; }
    }

    public class TransferRollingModel {
        public string wChipCode { get; set; }
        public string wCurrCode { get; set; }
        public Char wRateType { get; set; }
        public Char wIsSkipNation { get; set; }
        public string wSettleCurrCode { get; set; }
        public decimal wMthRate { get; set; }
        public string wRemark { get; set; }
    }

    public class RequestModel {
        public string TranType { get; set; }
        public string CashFlow { get; set; }
        public string Action { get; set; }
        public string ToAgentCodeIn { get; set; }
        public string CurrCode { get; set; }
        public Char HaveIVR { get; set; }
        public List<TransferTypeModel> TransferList { get; set; }
    }

    public class TransferTypeModel {
        public string ToAgentCodeIn { get; set; }
        public string ToAgentCodeInDisplay { get; set; }
        public string ToAgentCode { get; set; }
        public string ToAgentCName { get; set; }
        public decimal Amt { get; set; }
        public string CurrCode { get; set; }
    }

    public class TranDtl {

        /// <summary>
        /// Same as Detail Model
        /// </summary>
        public int DtlID { get; set; }
    }

    public class ChipTranDtl : TranDtl {
        public string wStoreType { get; set; }

        public string wIOURefNo { get; set; }

        public decimal wTtlAmt { get; set; }
    }

    public class IOUTranDtl : TranDtl {
        public string wReturnType { get; set; }

        public string wTranType { get; set; }

        public string wAgentCodeInRoll { get; set; }
        public string wBadDebt { get; set; }
        public string wBPlayRefNo { get; set; }
        public string wConditionType { get; set; }

        public int wCreditDay { get; set; }
        public decimal? wPenaltyRate { get; set; }
        public string wOperateRefNo { get; set; }
        public string wForeignTourNo { get; set; }
        public DateTime? wOrgDate { get; set; }
        public string wSettleCurrCode { get; set; }
        public decimal wFxRateHKD { get; set; }
        public decimal wAmountForeign { get; set; }
        public string wForeignRefNo { get; set; }
        public string wSite { get; set; }
        public string wBetLocation { get; set; }
        public DateTime? wCheckOutDateTime { get; set; }
        public string wTelbSessionID { get; set; }
        public long? wTelebetRid { get; set; }
        public long? wTelebetSessionID { get; set; }
        public string wRollSource { get; set; }
        public string wIOUContractNo { get; set; }
        public string wCashIOUContractNo { get; set; }
        /// <summary>
        ///D/M,日Rate / 月Rate
        /// </summary>
        private char _wRateType = 'D';
        public char wRateType { get { return _wRateType; } set { _wRateType = value; } }

        private decimal _wHoldStoreRate = 0;
        public decimal wHoldStoreRate { get { return _wHoldStoreRate; } set { _wHoldStoreRate = value; } }

        private decimal _wMaxIOUHoldAmt = 0;
        public decimal wMaxIOUHoldAmt { get { return _wMaxIOUHoldAmt; } set { _wMaxIOUHoldAmt = value; } }

        private string _wCreditAgentCodeIn = "";
        public string wCreditAgentCodeIn { get { return _wCreditAgentCodeIn; } set { _wCreditAgentCodeIn = value; } }

        private string _wSourceCurrCode = "";
        public string wSourceCurrCode { get { return _wSourceCurrCode; } set { _wSourceCurrCode = value; } }

        private decimal _wSourceFxRate = 0;
        public decimal wSourceFxRate { get { return _wSourceFxRate; } set { _wSourceFxRate = value; } }

        private decimal _wIOUDialRID = 0;
        public decimal wIOUDialRID { get { return _wIOUDialRID; } set { _wIOUDialRID = value; } }

        private string _wHoldYearMth = "";
        public string wHoldYearMth { get { return _wHoldYearMth; } set { _wHoldYearMth = value; } }

    }

    public class CapitalTranDtl : TranDtl {

        [DefaultValue("")]
        public string wOperateRefNo { get; set; }

        [DefaultValue("")]
        public string wForeignRefNo { get; set; }

        [DefaultValue("")]
        public string wBPlayRefNo { get; set; }

        public string wForeignTourNo { get; set; }

        public DateTime? wInsertDate { get; set; }

        public short wDayIssueInterest { get; set; }
        /// <summary>
        /// Rate for Interest
        /// </summary>
        public decimal wRate { get; set; }


        public string wIOURefNo { get; set; }

        public long wIOURid { get; set; }

        public string wIOUType { get; set; }
        public string wMType { get; set; }


        public decimal wTtlAmt { get; set; }

        public string wTelbSessionID { get; set; }
        public long? wTelebetRid { get; set; }
        public long? wTelebetSessionID { get; set; }

        public long? wCustExternalRollDtlRowID { get; set; }

        public string wMIType { get; set; }

        private char _wIsInterest = 'N';
        public char wIsInterest { get { return _wIsInterest; } set { _wIsInterest = value; } }

        public DateTime? wEstUnHoldDate { get; set; }
    }

    public class IOUTranSourceDtl : TranDtl {

        public long wRefRID { get; set; }

        public decimal wAmount { get; set; }
        public string wIOUSource { get; set; }
        public string wIOUContractNo { get; set; }
        public string wCashIOUContractNo { get; set; }

        private decimal _wMaxIOUHoldAmt = 0;
        public decimal wMaxIOUHoldAmt { get { return _wMaxIOUHoldAmt; } set { _wMaxIOUHoldAmt = value; } }

        private string _wCreditAgentCodeIn = "";
        public string wCreditAgentCodeIn { get { return _wCreditAgentCodeIn; } set { _wCreditAgentCodeIn = value; } }
    }

    public class ChipTranMappingDtl : TranDtl {
        public long RowID { get; set; }

        public long wChipTranRid { get; set; }

        public string wType { get; set; }

        public long wRefRid { get; set; }

        public string wRefNo { get; set; }

        public string RecordState { get; set; }
    }
}
