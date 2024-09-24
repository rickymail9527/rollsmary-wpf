using System;

namespace RollsMary.Share.Global.Constants {

    public enum RpRadioEnum {
        EXP_M, // 過期 M
        ALL // 全部
    }

    public enum ExpenseBFSettleType {
        BF,
        BFRTN,
        CURRENT
    }

    public enum RFOODDRINKBFType {
        DF,
        DFRTN,
        CURRENT
    }

    public enum VIPInOutType {
        ALL,
        VVIP,
        VIP
    }

    public enum SpecialMarkerType {
        SP_EXPRIED,
        SP_NOSETTLE,
        SP_ALL
    }

    public enum DateOptType {
        ID,
        UD
    }

    public enum DepCondSearchType {

        /// <summary>
        /// Lang.global_txtChipTranTypeI, 存單
        /// </summary>
        I,

        /// <summary>
        /// Lang.txtChipTranTypeB, 存卡
        /// </summary>
        B,

        /// <summary>
        /// Lang.txtMSOrder, 月息存單
        /// </summary>
        M,

        /// <summary>
        /// Lang.txtFMSCard, 凍M存卡
        /// </summary>
        F,

        /// <summary>
        /// Lang.txtFMSCard_I, 面數凍M存卡
        /// </summary>
        FI,

        /// <summary>
        /// Lang.txtFMSCard_Y, 營運凍M存卡
        /// </summary>
        FY,

        /// <summary>
        /// Lang.txtFMSCard_F, 海外凍M存卡
        /// </summary>
        FF,

        /// <summary>
        /// Lang.txtHSCard, 股本存卡
        /// </summary>
        S,

        /// <summary>
        /// Lang.txtCHSCard, 海外股本存卡
        /// </summary>
        C,

        /// <summary>
        /// Lang.txtFDeSlip, 凍結存款單
        /// </summary>
        H,

        /// <summary>
        /// Lang.txtOpCard, 運營卡
        /// </summary>
        O,

        /// <summary>
        /// Lang.txtCustChipTranTypeTB, 電投客人存卡
        /// </summary>
        TB,

        /// <summary>
        /// Lang.global_txtGROUPM, 團M存卡
        /// </summary>
        G,
    }

    public enum RemoteOpType {

        /// <summary>
        /// Lang.txtRoll 轉碼
        /// </summary>
        ROLL,

        /// <summary>
        /// Lang.txtAddCapital 加彩
        /// </summary>
        ROLL_C,

        /// <summary>
        /// Lang.txtStore_Marker 存M
        /// </summary>
        STORE_M,

        /// <summary>
        /// Lang.txtChipTranTypeB 存卡
        /// </summary>
        CHIP_B
    }

    /// <summary>
    /// CounterBalV2->
    /// </summary>
    public enum CounterBalActionType {

        /// <summary>
        /// BuyChipCurrMthRpt 操作
        /// </summary>
        BuyChipCurrMthRpt,

        /// <summary>
        /// AddNewBalanceToBe 操作
        /// </summary>
        AddNewBalanceToBe,

        /// <summary>
        /// BuyChip 存操作
        /// </summary>
        BuyChip,

        /// <summary>
        /// ShiftChipIOutAmt 操作
        /// </summary>
        ShiftChipIOutAmt,

        /// <summary>
        /// GET 操作
        /// </summary>
        GET,

        /// <summary>
        /// UPD 操作
        /// </summary>
        UPD,

        /// <summary>
        /// AgentInfoLite 操作
        /// </summary>
        AgentInfoLite,

        /// <summary>
        /// PrintAllSettle 操作
        /// </summary>
        PrintAllSettle,

        /// <summary>
        /// PrintRollDtlCommand操作,For Print 轉碼細數表
        /// </summary>
        PrintRollDtl,

        /// <summary>
        /// SaveCounterbalAudit 操作
        /// </summary>
        SaveCounterbalAudit,

        /// <summary>
        /// ChipTranBShiftCommand操作
        /// </summary>
        ChipTranBShift,

        /// <summary>
        /// CustChipTranBShiftCommand操作，For 本更電投存卡數 Popup
        /// </summary>
        CustChipTranBShift,

        /// <summary>
        /// 切換櫃數表
        /// </summary>
        SwitchCounterBal,
    }

    /// <summary>
    /// 用於Popup頁面後更新，通知Main頁面刷新，或返回上一頁
    /// Messenger.Default.Register  string (this, Action);
    /// </summary>
    public enum MessengerAction {

        /// <summary>
        /// 櫃數表或B數櫃數表刷新
        /// </summary>
        COUNTER_REFRESH,

        /// <summary>
        /// 借款還款後刷新
        /// </summary>
        RETURN_REFRESH,

        /// <summary>
        /// 返回上一個頁面(用于NotAllowToUseThisFunction）
        /// </summary>
        RETURN_LASTVIEW
    }

    public enum ExportFileType {
        PDF,
        EXCEL,
        DOC,
        DOCX,
        OTHER
    }

    public enum SysTableItemCode {

        /// <summary>
        /// 月息日
        /// </summary>
        SET_INTEREST_DATE
    }

    /// <summary>
    /// MonthlyInterestWorkList
    /// </summary>
    public enum MonthlyInterestStatus {
        I,
        A,
        S,
        T,
        P
    }

    /// <summary>
    /// 借貸，一般借貸, wIOUType = 'IOU'
    ///        個人借貸, wIOUType = 'CH'
    /// </summary>
    public enum IOUType {

        /// <summary>
        /// 一般借貸
        /// </summary>
        IOU,

        /// <summary>
        /// 個人借貸
        /// </summary>
        CH
    }

    /// <summary>
    /// MarkerLst-->
    /// </summary>
    public enum MarkerActionType {

        /// <summary>
        /// Marker
        /// </summary>
        Marker,

        /// <summary>
        /// 還款
        /// </summary>
        Return,

        /// <summary>
        /// AgentInfoLite
        /// </summary>
        AgentInfoList
    }

    public enum SpecialMarkerActionType {

        /// <summary>
        ///還款
        /// </summary>
        Return,

        /// <summary>
        /// 刪除還款記錄
        /// </summary>
        ReturnDelete,

        /// <summary>
        /// 刪除
        /// </summary>
        Delete,

        /// <summary>
        /// 保存
        /// </summary>
        Save,

        /// <summary>
        /// 保存并列印
        /// </summary>
        SaveAndPrint,
    }

    //SMS類型 停用enum,轉用Class SMSTemplateType
    //   public enum SMSTemplateType {
    //  NULL,
    //       SMS_IOU,
    //       SMS_IOURTN,
    //       SMS_IOU_OPERATE,
    //       SMS_IOURTN_OPERATE,
    //       SMS_IOU_FOREIGN,
    //       SMS_IOURTN_FOREIGN,
    //       SMS_TABLEROLL,
    //       SMS_STORE,
    //       SMS_CHIPI,
    //       SMS_MANUAL,
    //       SMS_MANUAL_OPERATE,
    //  SMS_RESEND_OPERATE,
    //       SMS_ROLLDAILY,
    //       SMS_ROLLDAILYSHARE,
    //       SMS_WELCOME,
    //       SMS_WELCOMELVL3,
    //       SMS_WELCOMEUNDER,
    //       SMS_WELCOMEUNDERXZ,
    //       SMS_WELCOME_UPAGENT_NOTICE,
    //       SMS_EXP,
    //       SMS_MONTHLYINT,
    //       SMS_IOUWARN,
    //       SMS_CAPITAL,
    //       SMS_CAPITAL_M,
    //       SMS_CAPITAL_H,
    //       SMS_CAPITAL_F,
    //       SMS_CAPITAL_O,
    //       SMS_CAPITAL_S,
    //       SMS_CAPITAL_C,
    //       SMS_CAPITAL_Y,
    //       SMS_AGENTUPD,
    //       SMS_ELITE_CHECKIN,
    //       SMS_CREDIT,
    //       SMS_SUBAGENT_INFO,
    //       SMS_ROLLING_CASH,
    //       SMS_ROLLING_CASH_RTN, //現金退碼 100%
    //       SMS_CUSTWINLOSS_OPEN,
    //       SMS_CUSTWINLOSS_EXIT,
    //       SMS_ACCOUNTTYPE,
    //       SMS_EXPDAILY,
    //       SMS_DAIROLLRPT,
    //       SMS_BECOMESHAREHOLDER,
    //       SMS_MONTH_END_SETTLE, //出糧管理 > 出佣SMS
    //       SMS_MONTH_END_SETTLE_CANCEL, //出糧管理 > 取消出佣SMS
    //       SMS_BONUSPOINTS, //贈送積分批核後出SMS
    //       SMS_BONUSGIFT, //贈送禮物
    //       SMS_BONUSPOINTS_EXPIRE, //食津累數跟進 > 未能連絡後出SMS
    //       SMS_BFEXPTRAN, // 欠前消費到期提示
    //       SMS_SETTLE_TRAN_INSTANT, //即出 > 出佣SMS
    //       SMS_SETTLE_TRAN_INSTANT_CANCEL, //即出 > 出佣SMS
    //       SMS_TRANSFER_CENTRE,

    //       SMS_OPERATE_OPEN,
    //       SMS_OPERATE_OPENCONT,
    //       SMS_OPERATE_CLOSE,
    //       SMS_OPERATE_CLOSECONT,
    //       SMS_OPERATE_ADDCAPITAL,
    //       SMS_OPERATE_SETTLE_CU,
    //       SMS_OPERATE_SETTLEPROCESS,
    //       SMS_OPERATE_DAILY,
    //  //RollsMary Operate
    //  /*因為SMS_OPERATE_xxx舊版有用到，為了舊版可以正常運行，所以RollsMary改為SMS_OPERATE_RM_xxxx
    //        舊版的SMS_OPERATE_xxx的Data要保留
    //        */
    //       SMS_OPERATE_RM_OPEN,
    //       SMS_OPERATE_RM_OPENCONT,
    //       SMS_OPERATE_RM_CLOSE,
    //       SMS_OPERATE_RM_CLOSECONT,
    //       SMS_OPERATE_RM_ADDCAPITAL,
    //       SMS_OPERATE_RM_SETTLE_CU,
    //       SMS_OPERATE_RM_SETTLEPROCESS,
    //       SMS_OPERATE_RM_DAILY,
    //  //修改佔成時候發SMS
    //       SMS_OPERATE_RM_UPRATIO,

    //  //Foreign
    //       SMS_FOREIGN_OPEN,

    //       SMS_FOREIGN_OPENCONT,
    //       SMS_FOREIGN_CLOSE,
    //       SMS_FOREIGN_CLOSECONT,
    //       SMS_FOREIGN_ADDCAPITAL,
    //       SMS_FOREIGN_SETTLE_CU,
    //       SMS_FOREIGN_SETTLEPROCESS,

    //  //BP Play
    //       SMS_BPLAY_OPEN,

    //       SMS_BPLAY_OPENCONT,
    //       SMS_BPLAY_CLOSE,
    //       SMS_BPLAY_CLOSECONT,
    //       SMS_BPLAY_ADDCAPITAL,
    //       SMS_BPLAY_SETTLE_CU,
    //       SMS_BPLAY_SETTLEPROCESS,

    //       SMS_BPLAY_IOU,
    //       SMS_BPLAY_IOURTN,
    //       SMS_BPLAY_ROLLING_CASH,
    //       SMS_BPLAY_ROLLING_CASH_RTN,
    //  //--FB Play--
    //       SMS_FBPLAY_OPEN,

    //       SMS_FBPLAY_OPENCONT,
    //       SMS_FBPLAY_CLOSE,
    //       SMS_FBPLAY_CLOSECONT,
    //       SMS_FBPLAY_ADDCAPITAL,
    //       SMS_FBPLAY_SETTLE_CU,
    //       SMS_FBPLAY_SETTLEPROCESS,

    //  //Telb
    //       SMS_TELB_NEWCUSTOMER,
    //       SMS_TELB_RESETPW,
    //       SMS_TELB_RESENDPW,
    //       SMS_TELB_OTBUYCHIP,
    //       SMS_TELB_BUYCHIP,
    //       SMS_TELB_EXIT,
    //       SMS_TELB_AGENT_WEBPW,
    //       SMS_TELB_STARTBET,
    //       SMS_TELB_RESET_SH_PW,

    //       SMS_CUSTSTORE,
    //       SMS_MONTH_END_SETTLE_COMPLEX,
    //       SMS_MONTH_END_SETTLE_CANCEL_COMPLEX,

    //       SMS_EXPDAILY_COMPLEX,

    //       SMS_IOU_HOLDCARD,
    //       SMS_IOURTN_HOLDCARD,

    //       SMS_TELB_AGENT_DAILY_SUM,

    //       SMS_PLACE_POTENTIAL,
    //       SMS_PLACE_POTENTIAL_FOREIGN,
    //       SMS_OUTSTORE_LIMIT,
    //       SMS_ONETIME_PW,
    //       SMS_AGENTTYPE,
    //       SMS_STORE_NEGATIVE,
    //       SMS_CREDIT_PRESET,
    //       SMS_PLACE_POTENTIAL_AGENT,
    //       SMS_PLACE_POTENTIAL_FOREIGN_AGENT,
    //       SMS_PLACE_POTENTIAL_GAMBLERS,
    //       SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS,

    //  // CRM
    //       SMS_CRM_RESTAURANTBOOKING,
    //       SMS_CRM_RESTAURANTBOOKING_CANCEL,
    //       SMS_CRM_FERRYBOOKING,
    //       SMS_CRM_FERRYBOOKING_CANCEL,
    //       SMS_CRM_HELIBOOKING,
    //       SMS_CRM_HELIBOOKING_UPDATE,
    //       SMS_CRM_HELIBOOKING_REFUND,
    //       SMS_CRM_CHECKINBOOKING,
    //       SMS_CRM_CHECKINBOOKING_CANCEL,
    //       SMS_CRM_SHOWBOOKING,
    //       SMS_CRM_SHOWBOOKING_REFUND,
    //       SMS_CRM_ADDITIONALEXPENSESBOOKING,
    //       SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND,
    //       SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY,
    //       SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL,
    //       SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
    //       SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL,
    //       SMS_CRM_ROOMBOOKING_COLLECTKEY,
    //       SMS_CRM_HOTELCHANGE,
    //       SMS_CRM_AIRTICKETBOOKING,
    //       SMS_CRM_AIRTICKETBOOKING_CANCEL,
    //       SMS_CRM_AIRTICKETBOOKING_UPDATE,
    //       SMS_CRM_AIRTICKETBOOKING_WAIT,
    //       SMS_CRM_PRIVATEPLANEBOOKING,
    //       SMS_CRM_PRIVATEPLANEBOOKING_CANCEL,
    //       SMS_CRM_PRIVATEPLANEBOOKING_UPDATE,
    //       SMS_CRM_LEADINGBOOKING,
    //       SMS_CRM_VISABOOKING,
    //       SMS_CRM_PICKUPDROPOFFBOOKING,
    //       SMS_CRM_PROMOTIONSMSAGENTPREVIEW,

    //       SMS_CRM_ROOMBOOKING_REMINDER,
    //       SMS_CRM_ROOMBOOKINGAGENCY_REMINDER,
    //       SMS_CRM_AIRTICKETBOOKING_REMINDER,
    //       SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER,
    //       SMS_CRM_CHECKINBOOKING_REMINDER,
    //       SMS_CRM_HELIBOOKING_REMINDER,
    //       SMS_CRM_SHOWBOOKING_REMINDER,
    //       SMS_CRM_PRIVATEPLANEBOOKING_REMINDER,
    //       SMS_CRM_FERRYBOOKING_REMINDER,
    //       SMS_CRM_LEADINGBOOKING_REMINDER,
    //       SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER,

    //  // 會計每天集團SMS
    //       SMS_DAILY_ACCOUNT,
    //       SMS_PLACE_POTENTIAL_FOREIGN_TEL,

    //  //場面玩家追蹤
    //       SMS_GAMBLERS_FOLLOW,
    //  //場面追蹤
    //       SMS_PLACE_LOCATION,
    //  //首次入場/回流客人自動分配跟進人功能
    //       SMS_FIRST_ROLL_FOLLOW
    //}

    /// <summary>
    /// SMS
    /// </summary>
    public enum SMSDb {
        DEFAULT,
        ROLLSMARY,
        OPERATE
    }

    public enum AgentCreditPopUpType {
        NONE,
        CAPITAL,
        CREDIT,
        CREDITU
    }

    /// <summary>
    /// 用於電投確定Popup @TelbApprovalDtlViewModel.cs
    /// </summary>
    public enum TelbOption {
        APlayBuyChip,
        APlayAddCap,
        APlayExit,
        BPlayBuyChip,
        BPlayAddCap,
        BPlayExit,
        Reject,
        RejectReserveRolling,
        Reserve,
        GroupMarker,
        ATELEBETPROPSCHIP
    }

    /// <summary>
    /// 客人買碼Popup
    /// </summary>
    public enum CustExtRollOption {
        BuyChip,
        Reject
    }

    public enum ENUM_ROLE_PROG_DTL_TYPE {
        ACCOUNTING_DEPT = 0
    }

    /// <summary>
    /// 會計-->票單管理
    /// </summary>
    public enum PERIOD_TYPE {
        NUMBER = 0,
        MTH,
        YEAR,
        INVALID
    }

    public enum RptEnum {

        /// <summary>
        /// 存碼現況總數表
        /// </summary>
        CHIPSTORE1RPT,

        /// <summary>
        /// 存碼細數表
        /// </summary>
        CHIPSTORE2RPT,

        /// <summary>
        /// 戶口資料表
        /// </summary>
        RAGENTINFORPT,

        /// <summary>
        /// 戶口層級樹報表
        /// </summary>
        RAGENTLEVELLSTRPT,

        /// <summary>
        /// 消費(沒有轉碼)戶口列表
        /// </summary>
        RAGEXWITHOUTROLLSTRPT,

        /// <summary>
        /// 戶口開場查詢資料報表
        /// </summary>
        RAGFIRCHECKININRPT,

        /// <summary>
        /// 上下數月結總表
        /// </summary>
        RAGWLYEARMTHRPT,

        /// <summary>
        /// 存碼出入數表
        /// </summary>
        RCHIPTRANRPT,

        /// <summary>
        /// 賬房銀頭報表
        /// </summary>
        RCOUNTERBALAUDITRPT,

        /// <summary>
        /// 信用監控列表
        /// </summary>
        RCREDITCONTROLRPT,

        /// <summary>
        /// 市場部報表
        /// </summary>
        RCRMAGENTRPT,

        /// <summary>
        /// 戶口留檯時間報表
        /// </summary>
        RCUSTSTAYINFORPT,

        /// <summary>
        /// 上下數報表
        /// </summary>
        RCUSTWINLOSSRPT,

        /// <summary>
        /// 欠前消費列表-->欠前消費列表
        /// </summary>
        REXPENSEBFRPT,

        /// <summary>
        /// 欠前消費列表-->下線欠前消費列表
        /// </summary>
        REXPENSEBFSUMRPT,

        /// <summary>
        /// 食津累數報表
        /// </summary>
        RFOODDRINKBFRPT,

        /// <summary>
        /// 海外借貸報表-->借貸現況表
        /// </summary>
        RFORSPECIALMARKERRPT,

        /// <summary>
        /// 海外借貸報表-->借貸現況列表
        /// </summary>
        RFORSPECMARKLSTRPT,

        /// <summary>
        /// 海外借貸報表-->借貸提存表
        /// </summary>
        RFORSPECMARKTRANRPT,

        /// <summary>
        /// J11及J12博彩佣金報表
        /// </summary>
        RGAMINGCOMMISRPT,

        /// <summary>
        /// M息現況報表
        /// </summary>
        RIOUPENALTYSTARPT,

        /// <summary>
        /// M息歸還報表
        /// </summary>
        RIOUPENASETTLERPT,

        /// <summary>
        /// 凍M現況報表
        /// </summary>
        RFREEZESTATUSRPT,

        /// <summary>
        /// 凍M歸還報表
        /// </summary>
        RFREEZESETTLERPT,

        /// <summary>
        /// 借貸現況表-->借貸現況列表
        /// </summary>
        RMARKERLSTRPT,

        /// <summary>
        /// 借貸現況表-->借貸還款列表
        /// </summary>
        RMARKERLSTTRANRPT,

        /// <summary>
        /// 借貸現況表-->借貸現況表
        /// </summary>
        RMARKERRPT,

        /// <summary>
        /// 借貸現況表-->借貸提存表
        /// </summary>
        RMARKERTRANRPT,

        /// <summary>
        /// 借貸現況表-->借貸歸還類別報表
        /// </summary>
        RMARKRETTYLSTRPT,

        /// <summary>
        /// 轉碼報表-->轉碼總數表
        /// </summary>
        ROLLING1RPT,

        /// <summary>
        /// 轉碼報表-->轉碼細數表
        /// </summary>
        ROLLING2RPT,
        ROLLING2RPT_DICJ,

        /// <summary>
        /// 私營報表
        /// </summary>
        ROPERATEEXTERNALRPT,

        /// <summary>
        /// 借貸批額報表
        /// </summary>
        RPTCREDITTRANRPT,

        /// <summary>
        /// 匯款報表
        /// </summary>
        RREMITTANCERPT,

        /// <summary>
        /// 遙距指令報表
        /// </summary>
        RREMOTEOPERATIONRPT,

        /// <summary>
        /// 轉碼報表-->轉碼日報表
        /// </summary>
        RROLLINGDAILYRPT,

        /// <summary>
        /// 轉碼報表-->轉碼細數列表
        /// </summary>
        RROLLINGLISTDTLRPT,

        /// <summary>
        /// 巨額報表
        /// </summary>
        RROVETRANRPT,

        /// <summary>
        /// 存碼報表-->已派月息報表
        /// </summary>
        RRPTMTHINTERESTRPT,

        /// <summary>
        /// 即出報表
        /// </summary>
        RSETTTRANINSLSTRPT,

        /// <summary>
        /// 市場部報表-->輸贏排名
        /// </summary>
        RRANKTWINLOSSRPT,

        /// <summary>
        /// 市場部報表-->有額超過1個月無用名單
        /// </summary>
        RDISPLAYOV1MRPT,

        /// <summary>
        /// 市場部報表-->批額1千不達標
        /// </summary>
        RAGCREOVER1KROLLUNRPT,

        /// <summary>
        /// 市場部報表-->業務進步約見名單
        /// </summary>
        RAGBOOKINGPRORPT,

        /// <summary>
        /// 市場部報表-->停M名單
        /// </summary>
        RNOMARKERLSTRPT,

        /// <summary>
        /// 市場部報表-->批M首月轉碼
        /// </summary>
        RLA30DFIRMARKRACCRPT,

        /// <summary>
        /// 市場部報表-->已批額玩家戶口及轉碼
        /// </summary>
        RCREDANDROLLSTRPT,

        /// <summary>
        /// 市場部報表-->ZZS/OT/OF/OK分析
        /// </summary>
        RFOLZZSACCRPT,

        /// <summary>
        /// 市場部報表-->批碼金額及戶口
        /// </summary>
        RAGECREDAMOURPT,

        /// <summary>
        /// 市場部報表-->新批玩家戶口及轉碼
        /// </summary>
        RNEWAGECREDROLRPT,

        /// <summary>
        /// 市場部報表-->每月存款大於過期Marker
        /// </summary>
        RAGECHIPBOMTHAMARKRPT,

        /// <summary>
        /// 戶口SMS類型資料表
        /// </summary>
        RSMSTYPERPT,

        /// <summary>
        /// 營運借貸報表-->借貸現況表
        /// </summary>
        RSPECIALMARKERRPT,

        /// <summary>
        /// 營運借貸報表-->借貸現況列表
        /// </summary>
        RSPECMARKLSTRPT,

        /// <summary>
        /// 營運借貸報表-->借貸提存表
        /// </summary>
        RSPECMARKTRANRPT,

        /// <summary>
        /// 客人特徵及部门备注统计报表
        /// </summary>
        RSUGTRANSTATRPT,

        /// <summary>
        /// VIP轉賬報表
        /// </summary>
        RTOPVIPROLLTREERPT,

        /// <summary>
        /// 用戶監察表
        /// </summary>
        RUSERENQUIRYLOGRPT,

        /// <summary>
        /// VIP進出時間報表
        /// </summary>
        RVIPINOUTTIMERPT,

        /// <summary>
        /// 消費(沒有轉碼)報表
        /// </summary>
        RVIPUSAGERPT,

        /// <summary>
        /// REMOTEOPERATIONRPT
        /// </summary>
        REMOTEOPERATIONRPT,

        /// <summary>
        /// 匯款管理
        /// </summary>
        REMITTANCERPT,

        /// <summary>
        /// 二次授權報表
        /// </summary>
        AGENTLOCKRPT,

        /// <summary>
        /// 跟單人報表
        /// </summary>
        RFOLLOWERRPT,

        /// <summary>
        /// 送禮報表
        /// </summary>
        RBONUSGIFTRPT
    }

    /// <summary>
    /// 系统消息
    /// </summary>
    public enum SysMsgType {
        ERROR,
        WARNING
    }

    public enum PasswordType {
        DIGITAL,
        CHAR
    }

    /// <summary>
    /// 执行 sp 后的返回的消息值
    /// </summary>
    public enum ResultMsg {
        OK,
        err_RECORD_EXIST,

        /// <summary>
        /// 傳入函數中的參數有錯誤
        /// </summary>
        err_PARAMETER_ERROR,

        err_RECORD_NOT_FOUND,
        err_SYSTEM_ERROR,
        err_AUTHENTICATION_FAILED,
        err_TOKEN_INVALID
    }

    public enum CheckStatus {
        FAIL,
        PASS
    }

    public enum BoolType {
        Y,
        N
    }

    public enum SortType {
        DEFAULT
    }

    public enum CompGroup {
        SUNCITY,
        TAIWAN,
        CENTRAL
    }

    public enum RecOperate {
        Del = 1,
        Ins = 2,
        Upd = 3
    }

    public enum FileCategory {
        AGENT,
        CUSTOMER,
        OPERATE,
        FOREIGN,
        BPLAY,
        FLOOR_PLAN,
        IOU,
        ROVE,
        AgentMD,
        POKERNEWS,
        FINANCEAPPSCAGEINFO
    }

    [Flags]
    public enum FileType {
        PHOTO = 1,
        PASSPORT = 1 << 1,
        ID = 1 << 2,
        VISA = 1 << 3,
        APPLICATION = 1 << 4,
        SIGNATURE = 1 << 5,
        DOC = 1 << 6,
        ASSET = 1 << 7,
        OTHER = 1 << 8,
        CONTRACT = 1 << 9,
        RECORD = 1 << 10,
        CC_DOC = 1 << 11,
        WeChat = 1 << 12,
        SALARY = 1 << 13,
        SALARY_COPY = 1 << 14,
        SALARY_PREVIEW = 1 << 15,
        MD_AGENT_DOC = 1 << 16,
        MD_CONTRACT = 1 << 17,
        MD_PROMISSORY = 1 << 18,
        MD_PROMISSORY_DOC = 1 << 19,
        MD_CHEQUE = 1 << 20,
        MD_CHEQUE_DOC = 1 << 21,
    }

    public enum StatusType {
        A,
        T,
        ALL
    }

    [Flags]
    public enum ActionType {

        /// <summary>
        /// No action
        /// </summary>
        NONE = 1,

        /// <summary>
        /// Insert action
        /// </summary>
        INSERT = 1 << 1,

        /// <summary>
        /// Edit action
        /// </summary>
        EDIT = 1 << 2,

        /// <summary>
        /// Delete action
        /// </summary>
        DELETE = 1 << 3,

        /// <summary>
        /// Save action
        /// </summary>
        SAVE = 1 << 4,

        /// <summary>
        /// Popup print/sms preview
        /// </summary>
        PREVIEW = 1 << 5,

        /// <summary>
        /// Printout action
        /// </summary>
        PRINT = 1 << 6,

        /// <summary>
        /// Export excel action
        /// </summary>
        EXPORT = 1 << 7,

        /// <summary>
        /// Send sms action
        /// </summary>
        SMS = 1 << 8,

        /// <summary>
        /// Load data action
        /// </summary>
        SEARCH = 1 << 9,

        /// <summary>
        /// Navigate action
        /// </summary>
        NAVIGATE = 1 << 10,

        /// <summary>
        /// Update action
        /// </summary>
        UPDATE = 1 << 11,

        /// <summary>
        /// SHIFTCUT action
        /// </summary>
        SHIFTCUT = 1 << 12,

        /// <summary>
        /// CONTINUE action
        /// </summary>
        CONTINUE = 1 << 13,

        /// <summary>
        /// HISTORY action
        /// </summary>
        HISTORY = 1 << 14,

        /// <summary>
        /// SWITCH action
        /// </summary>
        SWITCH = 1 << 15,

        /// <summary>
        /// COPY action
        /// </summary>
        COPY = 1 << 16,

        /// <summary>
        /// NOTIFICATION action
        /// </summary>
        NOTIFICATION = 1 << 17,
    }

    public enum RoleFunctionActionType {

        /// <summary>
        /// In menu or not
        /// </summary>
        MENU = 0,

        /// <summary>
        /// Role for add operation
        /// </summary>
        ADD,

        /// <summary>
        /// Role for update operation
        /// </summary>
        UPDATE,

        /// <summary>
        /// Role for delete operation
        /// </summary>
        DELETE,

        /// <summary>
        /// Role for export operation
        /// </summary>
        EXPORT,

        /// <summary>
        /// Role for print operation
        /// </summary>
        PRINT,

        /// <summary>
        /// Role for send sms operation
        /// </summary>
        SMS
    }

    [Flags]
    public enum PlaceActionType {

        /// <summary>
        /// None action
        /// </summary>
        NONE = 1,

        /// <summary>
        /// Enter action
        /// </summary>
        EDIT = 1 << 1,

        /// <summary>
        /// Enter action
        /// </summary>
        ENTER = 1 << 2,

        /// <summary>
        /// Checkout action
        /// </summary>
        CHECKOUT = 1 << 3,

        /// <summary>
        /// SMS action
        /// </summary>
        SMS = 1 << 4,

        /// <summary>
        /// FloorPlan action
        /// </summary>
        FLOORPLAN = 1 << 5,

        /// <summary>
        /// Seat Change action
        /// </summary>
        SEAT_CHANGE = 1 << 6
    }

    public enum CommandLst {
        ResetCommand,
        SearchCommand,
        AddCommand,
        SaveCommand,
        SavePrintCommand,
        DelCommand,
        PrintCommand,
        PreviewCommand,
        ExportCommand,
        ApproveCommand,
        SMSCommand,
        Ext1Command,
        Ext2Command,
        Ext3Command,
        Ext4Command,
        Ext5Command,
        CloseCommand,


        ExportExcel1Command,
        ExportExcel2Command,
        ExportExcel3Command,
        ExportExcel4Command,

        /// <summary>
        /// Special command type in Form
        /// </summary>
        SpecialCommand
    }

    public enum Action_CheckingType {

        /// <summary>
        /// 經手人
        /// </summary>
        ActionCode,

        /// <summary>
        /// 經手人員工卡
        /// </summary>
        CardActionCode,

        /// <summary>
        /// 授權人
        /// </summary>
        AuthCode,

        /// <summary>
        /// IVR
        /// </summary>
        IVR,

        /// <summary>
        /// 提取上限LIMIT
        /// </summary>
        StoreOutAuthCode,
    }

    public enum PopupResultType {

        /// <summary>
        /// 成功
        /// </summary>
        Success,

        /// <summary>
        /// 取消
        /// </summary>
        Cancel,

        /// <summary>
        /// 失敗
        /// </summary>
        Error
    }

    public enum DialogType {

        /// <summary>
        /// 資訊
        /// <para>例:沒有數據,重新登錄</para>
        /// <para>綠</para>
        /// </summary>
        Information,

        /// <summary>
        /// 注意
        /// <para>例:XXX 沒有輸入, YYY 不足,沒有權限</para>
        /// <para>黃</para>
        /// </summary>
        Caution,

        /// <summary>
        /// 問題
        /// <para>例:ERROR.....不解釋..</para>
        /// <para>紅</para>
        /// </summary>
        Error,

        Warning,

        Confirm,

        WarningConfirm,

        /// <summary>
        /// Poup信息
        /// <para>黑</para>
        /// </summary>
        PopupInfo

    }

    public enum TransferTranType {
        FROM,
        TO,
        UPDATE,
        VOID
    }

    public enum TransferType {
        CASH,
        CHIP, //  B    |  I
        IOU, //  IOU  |  CH
        SPIOU, //  F    |  Y
        IOUSTORE, // Y -- Special handle 暂存未取

        CAPITAL, //M | H
        CUSTCHIP // TB

        //SPECIALIOU,
        //MONTLYINTEREST,
        //POINTS
    }

    public enum FinancialDisplayType {
        ALL,

        CHIP_B,


        CHIP_I,
        CHIP_I_DEPOSIT,
        CHIP_I_WITHDRAWAL,

        MTHINTEREST_DEPOSIT,
        MTHINTEREST_WITHDRAWAL,

        CAPITAL_DEPOSIT,
        CAPITAL_WITHDRAWAL,

        HOLD_DEPOSIT,
        HOLD_WITHDRAWAL,

        FREEZE,

        GROUPM_DEPOSIT,
        GROUPM_WITHDRAWAL,

        ROLLING,
        REQUEST,

        CHIP_B_DEPOSIT,
        CHIP_B_WITHDRAWAL
    }

    public enum IVRType {
        FIRST_SET_PWD,
        RESET_PWD,
        CHECKING_PWD,
        CALL_AGENT,
        CALL_AGENT_IOU
    }

    public enum IVRProcessType {
        IVR_RESET,
        IVR_CHANGE,
        IVR_PARTIAL,
        IVR_PARTIAL_CHANGE
    }

    public enum IVRStatus {
        PASSED,
        BYPASS,
        NONE
    }

    public enum UserEnquiryType {
        USER,
        AGENT,
        REPORT
    }

    [Flags]
    public enum ActionCodeType {

        /// <summary>
        /// Action Code basic
        /// </summary>
        BASIC = 1,

        /// <summary>
        /// Action Code 2nd
        /// </summary>
        SECOND = 1 << 1,

        STOREOUTAUTHCODE = 1 << 2,

        PLACEUPDATE = 1 << 3,
    }

    //public enum CardReaderType {
    //    NONE = 0,
    //    AGENT,
    //    ACTIONCODE,
    //    ELITE
    //}

    public enum MarkerType {
        IOU,
        Y,
        F,
        CH
    }

    /// <summary>
    /// GetOpValue_SMSOperateCustStatus_ByKeyList用到的wTableName
    /// </summary>
    public enum OpValue_Table_SMSOpCust {

        /// <summary>
        /// mCurrency  on  eOperateTranDtl.wCapitalCurrCode = m.wCurrCode
        /// </summary>
        mCurrency,

        /// <summary>
        /// mCurrency_m2  on eOperateTranDtl.wCustCurrCode = m2.wCurrCode
        /// </summary>
        mCurrency_m2,

        /// <summary>
        /// mCurrency_m3  on eOperateTranDtl.wSettleCurrCode = m3.wCurrCode
        /// </summary>
        mCurrency_m3,

        /// <summary>
        /// mCustomer cust  on eOperateTran.wCustomerRID = cust.RowID
        /// </summary>
        mCustomer,

        /// <summary>
        /// mUsr u  on eOperateTranDtl.wUpdBy = u.RowID
        /// </summary>
        mUsr,

        /// <summary>
        /// mUsr u  on eOperateTranDtl.wFollowStaff = u.RowID
        /// </summary>
        mUsr_m2,

        /// <summary>
        /// mLookup mlup  on mlup.wType = 'PLAYTYPE' and mlup.wCode = eOperateTranDtl.wPlayType
        /// </summary>
        mLookup,

        /// <summary>
        /// mAgent mg eOperateTranDtl.wAgentCodeIn = mg.wAgentCodeIn
        /// </summary>
        mAgent,

        /// <summary>
        /// mAgent mg2  on mg2.wAgentCodeIn = eOperateTranDtl.wIntroducer
        /// </summary>
        mAgent_m2,

        /// <summary>
        /// mFollow on u.RowId = eOperateTranDtl.wFollowStaff
        /// </summary>
        mFollow
    }

    public enum MthEndFxRateType {
        MTH_END_SETTLE,
        ACCT_WL,
        INSTANT_SETTLE
    }

    public enum AgentCard_CardType {
        UO,
        BNU
    }

    public enum CreditTabItemVisType {
        All,
        Marker,
        MarkerC,
        MarkerM,
        MarkerT,
        Other
    }

    public enum IPAD3BOType {
        Post_Profile,
        Post_Rolling,
        Post_CardAction,
        Post_PasswordAction,
        SC_Post_Profile,
        SC_Post_Rolling,
        SC_Post_CardAction,
        SC_Post_PasswordAction
    }

    public enum AddressType {
        Nationality,
        BirthNationality,
        PlaceOfIssue,
        Address,
        Province,
        City,
        County,
        Street
    }

    public enum BookingType {
        NONE,
        FERRY,
        HELI,
        HOTEL,
        ROOM,
        AIRTICKET,
        TOURGUIDE,
        SHOWTICKET,
        VISA,
        CHECKINSERVICE,
        PICKUPSERVICE,
        LEADINGSERVICE,
        PASSENGER,
        RESTAURANT,
        ADDITIONALEXPENSES,
        PRIVATEPLANE,
        HOTELREQUEST,
        TRAVEL_PACKAGE,
        GOLFCOURSE
    }

    #region Converter

    /// <summary>
    /// ComparisonConverter, ComparisonToValueConverter
    /// </summary>
    public enum CompareType {

        //Contains()
        Contains = 0,

        //==
        Equals = 1,

        //a.ToLower() == b.ToLower()
        EqualsIgnoreCase = 2,

        //Color Equal
        ColorEquals = 3,

        //string.IsNullOrEmtpy()
        NullOrEmpty = 4,

        //>
        GT = 5,

        //>=
        GE = 6,

        //<
        LT = 7,

        //<=
        LE = 8
    }

    /// <summary>
    /// CalculationConverter
    /// </summary>
    public enum OperatorType {

        // +
        Add = 0,

        // -
        Minus = 1,

        // *
        Multiply = 2,

        // param / value
        DividedByValue = 3,

        // value / param
        DividedByParam = 4,

        // dt.AddDays(value)
        AddDays = 5
    }

    #endregion Converter

    #region "Marketing"

    /// <summary>
    /// 用于市場部 客戶數據分析
    /// </summary>
    public enum MDChartGroupType {

        /// <summary>
        /// 業績 --> 1.1 地區分佈
        /// </summary>
        Area,

        /// <summary>
        /// 業績 --> 1.2 產品分佈
        /// </summary>
        Product,

        /// <summary>
        /// 業績 --> 1.3 現金及借貸業績比例
        /// </summary>
        RollingCashAndMarker,

        /// <summary>
        /// 業績 -->1.4 海外團出團次數
        /// </summary>
        ForeignTourCnt,

        /// <summary>
        /// 2.1 澳門產品分佈 pie
        /// </summary>
        AreaMacauProduct,

        /// <summary>
        /// 2.2 馬尼拉產品分佈 pie
        /// </summary>
        AreaManilaProduct,

        /// <summary>
        /// 2.3 海外廳轉碼分佈 pie
        /// </summary>
        AreaOversea,

        /// <summary>
        /// 2.4 海外廳產品分佈  pie
        /// </summary>
        AreaOverseaProduct,

        /// <summary>
        /// 3.1 入場-> 本月入場
        /// </summary>
        CurYearMthPlaceIn,

        /// <summary>
        ///  3.2 入場-> 批額入場
        /// </summary>
        CreditPlaceIn,

        /// <summary>
        ///  3.3 入場-> 現金及借貸入場
        /// </summary>
        CashAndMarkerPlaceIn,

        /// <summary>
        ///  3.3 入場-> 類別
        /// </summary>
        TripType,

        /// <summary>
        ///  3.3 入場-> 入場禮遇
        /// </summary>
        PlaceInGift,

        /// <summary>
        ///  3.3 入場-> 入場記錄
        /// </summary>
        PlaceInRecord,

        /// <summary>
        /// 借貸-> 批額戶口
        /// </summary>
        Credit,

        /// <summary>
        /// 借貸-> 過期額
        /// </summary>
        Overdue,

        /// <summary>
        /// 借貸-> 最長過期天數
        /// </summary>
        DayPass,

        /// <summary>
        /// 借貸-> 本月批額轉碼倍數
        /// </summary>
        RollingRatio,

        /// <summary>
        /// 借貸-> 新增批額戶口
        /// </summary>
        NewCreditAgentCnt,

        /// <summary>
        /// 借貸-> 新增批額使用狀況
        /// </summary>
        NewCreditAgentUsage,

        /// <summary>
        /// 本月戶口接觸
        /// </summary>
        ContactAgentCnt,

        /// <summary>
        /// 本月接觸類型
        /// </summary>
        ContactTypeAgentCnt,

        /// <summary>
        /// 累計約見/需求/投訴
        /// </summary>
        ContactTypeCnt,

        /// <summary>
        /// 需求及投訴個案
        /// </summary>
        AgentComplaintCnt,

        /// <summary>
        /// 需求及投訴個案 Demand and complaint cases
        /// </summary>
        DemandAndComplaint,

        /// <summary>
        /// 戶口結構-> 戶口主結構
        /// </summary>
        AccountMainStructure,

        /// <summary>
        /// 戶口結構-> 戶口主結構(總結)
        /// </summary>
        AccountMainStructure_Summary,

        /// <summary>
        /// 戶口結構-> 總客戶
        /// </summary>
        AllAccount,

        /// <summary>
        /// 戶口結構-> 總客戶
        /// </summary>
        AllCountHead,

        /// <summary>
        /// 戶口結構-> 代理總客戶
        /// </summary>
        AllAgent,

        /// <summary>
        /// 戶口結構-> 玩家總客戶
        /// </summary>
        AllGamblers,

        /// <summary>
        /// 戶口結構-> 總批額戶
        /// </summary>
        AllCreditAccount,

        /// <summary>
        /// 戶口結構-> 代理有批額戶
        /// </summary>
        AgentCredit,

        /// <summary>
        /// 戶口結構-> 玩家有批額戶
        /// </summary>
        GamblersCredit,

        /// <summary>
        /// 戶口結構V2-> 戶口主結構(總結)
        /// </summary>
        AccountMainStructureV2_Summary,

        /// <summary>
        /// 戶口結構V2-> 戶口主結構-有效
        /// </summary>
        AccountMainStructureV2_Active,

        /// <summary>
        /// 戶口結構V2-> 戶口主結構-不活躍
        /// </summary>
        AccountMainStructureV2_Inactive,

        /// <summary>
        /// 戶口變動V2
        /// </summary>
        AgentChange,

        /// <summary>
        /// 本月開工地區分佈
        /// </summary>
        LocationSummary,

        /// <summary>
        /// 澳門/菲律賓/韓國/越南/海外+開工概況
        /// </summary>
        Location,

        /// <summary>
        /// 澳門開工概況, 會轉做Location
        /// </summary>
        LocationMacau,

        /// <summary>
        /// 菲律賓開工概況, 會轉做Location
        /// </summary>
        LocationPhilippines,

        /// <summary>
        /// 韓國開工概況, 會轉做Location
        /// </summary>
        LocationKorea,

        /// <summary>
        /// 澳洲開工概況, 會轉做Location
        /// </summary>
        LocationAustralia,

        /// <summary>
        /// 越南開工概況, 會轉做Location
        /// </summary>
        LocationVietnam,

        /// <summary>
        /// 柬埔寨開工概況, 會轉做Location
        /// </summary>
        LocationCambodia,

        /// <summary>
        /// 海外開工概況, 會轉做Location
        /// </summary>
        LocationForeign,

        /// <summary>
        /// 入場天數分佈
        /// </summary>
        NoOfDays,
        /// <summary>
        /// 開工概況
        /// </summary>
        WorkingStatus,
        /// <summary>
        /// 開工
        /// </summary>
        WorkingStatusActive,
        /// <summary>
        /// 未開工
        /// </summary>
        WorkingStatusInactive,
        /// <summary>
        /// 產品分佈
        /// </summary>
        TotalRolling,
        /// 營運產品分佈
        /// </summary>
        TotalRollingOperate,
        /// 人民幣產品分佈
        /// </summary>
        TotalRollingCNY,
        /// 現金產品分佈
        /// </summary>
        TotalRollingCash,
        /// 借貸產品分佈
        /// </summary>
        TotalRollingMarker,
        /// 電投產品分佈
        /// </summary>
        TotalRollingTelebet,
        /// 新批額
        /// </summary>
        New_Credit,
        /// <summary>
        /// 戶口入場天數走勢
        /// </summary>
        DaysTrend,
        /// 預約
        /// </summary>
        Appointment,
        /// 收帳率週期
        /// </summary>
        IOURtnRatio,
        /// <summary>
        /// 約會
        /// </summary>
        Dating,
        /// <summary>
        /// 飯局
        /// </summary>
        Dinner,
        /// <summary>
        /// 組別比較
        /// </summary>
        TeamCompare,
        /// <summary>
        /// 組別比較(Ratio)
        /// </summary>
        TeamCompareRatio,
        /// <summary>
        /// 組別結構
        /// </summary>
        TeamStructure,
        MemberSpread,
        /// <summary>
        /// 組員比較
        /// </summary>
        TeamMemberCompare,
        /// <summary>
        /// 業績優異接觸
        /// </summary>
        ExcelPerfContact,
        /// <summary>
        /// 業績優異接觸 - DINNER
        /// </summary>
        ExcelPerfContact_DINNER,
        /// <summary>
        /// 業績優異接觸 - MEETING
        /// </summary>
        ExcelPerfContact_MEETING,
        /// <summary>
        /// 不達標約見
        /// </summary>
        NotStandardContact,
        /// <summary>
        /// 不達標約見 - MEETING
        /// </summary>
        NotStandardContact_MEETING,
        /// <summary>
        /// 不達標約見 - ENTERTAIN
        /// </summary>
        NotStandardContact_ENTERTAIN,
        /// <summary>
        /// 業績優異接觸 (概況)
        /// </summary>
        ExcelPerfContactSummary,
        /// <summary>
        /// 不達標約見 (概況)
        /// </summary>
        NotStandardContactSummary,
        /// <summary>
        /// 未收回M佣金 (年)
        /// </summary>
        ReturnMCommSet_Year,
        /// <summary>
        /// 未收回M佣金 (月)
        /// </summary>
        ReturnMCommSet_Month,
        /// <summary>
        /// 本月回M率
        /// </summary>
        ReturnMCommSet_IOURTNRatio,
        /// <summary>
        /// 指定飯局
        /// </summary>
        APPOINTDINNER
    }

    /// <summary>
    /// 市場部Pie Chart按哪些值來顯示百分比
    /// </summary>
    public enum MDChartGroupPercentBy {
        GroupAgentCnt,
        GroupAmt,
    }

    /// <summary>
    /// 市場部 Chart Bar類型
    /// </summary>
    public enum MDChartBarType {
        Rolling,
        WinLoss
    }

    /// <summary>
    ///  客戶數據分析頁面Top上面的數據
    /// </summary>
    public enum MDTopAccountType {

        /// <summary>
        /// 1.登入系統市場部同事 (如登入者已經是TEAM LEADER, (1) & (2) 姓名會相同)
        /// </summary>
        UserName,

        /// <summary>
        /// 2.登入系統市場部同事TEAM LEADER
        /// </summary>
        LeaderName,

        /// <summary>
        /// 3.同TEAM 同事之間的業績排名 (如登入者是TEAM LEADER, 不用顯示排名)
        /// </summary>

        TotalAchieveTeamRank,

        /// <summary>
        /// 4.登入系統市場部同事下的戶口數量 (如登入者是TEAM LEADER, 包含所有TEAM MEMBER的所有戶口數)
        /// </summary>
        TotalAgentCnt,

        /// <summary>
        /// 5.新轉到登入同事跟進但同事未進行聯絡 (詳情請參考Layer 2)
        /// </summary>
        NewAgentCnt,

        /// <summary>
        /// 6.新移除的戶口數量(7天; 詳情請參考Layer 2)
        /// </summary>
        NewRemoveAgentCnt,

        /// <summary>
        /// 7.所有跟進戶口總M轉碼 (HKD) *指不包"現金"類型轉碼
        /// </summary>
        TotalRollingMarker,

        /// <summary>
        /// 8.所有跟進戶口現金轉碼 (HKD)
        /// </summary>
        TotalRollingCash,

        /// <summary>
        /// 9.所有跟進戶口CNY轉碼 (CNY)
        /// </summary>

        TotalRollingCNY,

        /// <summary>
        /// 10.所有跟進戶口營運轉碼 (HKD)
        /// </summary>
        TotalRollingOperate,

        /// <summary>
        /// 11.所有跟進戶口已回M轉碼 (HKD)
        /// </summary>
        TotalRollingReturnM,

        /// <summary>
        /// 12.所有跟進戶口海外廳轉碼(HKD), 韓國,澳洲,越南加總3個海外廳總轉碼(不包括菲律賓及馬尼拉)
        /// </summary>
        TotalOverSeaRolling,

        /// <summary>
        /// 13.所有跟進戶口出海外團出團次數, 戶口在海外點開工團次(相同週期),(相同地點)(只計一團次)
        /// </summary>
        TotalForeignTourCnt,

        /// <summary>
        /// 14.所有跟進戶口當月新開戶口數量
        /// </summary>
        CurrentMonthNewAgentCnt,

        /// <summary>
        /// 15.所有跟進戶口有批額的戶口總轉碼數除以總批額數
        /// </summary>
        TotalRollingRatio,

        /// <summary>
        /// 16.所有跟進戶口本月總轉碼 (A數+B數+營運+海外團) (HKD)
        /// </summary>
        TotalAchieve,

        /// <summary>
        /// 17.所有跟進戶口場面入場(客人)入場次數
        /// </summary>
        PlaceInAgentCustCnt,

        /// <summary>
        /// 18.所有跟進戶口場面入場獨立戶口數量
        /// </summary>
        PlaceInAgentCnt,

        /// <summary>
        /// 19.所有跟進戶口場面入場獨立戶口數量除以所有跟進戶口%
        /// </summary>
        PlaceInRate,

        /// <summary>
        /// 20.所有跟進戶口CRM 接觸記錄 (包括入場接獨, 約見, 應酬, 致電, 飯局, 數碼通訊) 次數
        /// </summary>
        ContactCnt,

        /// <summary>
        /// 21.所大跟進戶口本月未進行CRM接觸的獨立戶口數量
        /// </summary>
        NoContactAgentCnt,

        /// <summary>
        /// 22.所有跟進戶口CRM未處理的需求個案
        /// </summary>
        TotalAdviceOpenCnt,

        /// <summary>
        /// 23.所有跟進戶口CRM未處理的投訴個案
        /// </summary>
        TotalComplaintOpenCnt,

        /// <summary>
        /// 24.所有跟進戶口總M大數 (HKD)
        /// </summary>
        TotalMarkerAmtHKD,

        /// <summary>
        /// 25.所有跟進戶口總過期M大數 (HKD)
        /// </summary>
        TotalOverdueMarkerAmtHKD,

        /// <summary>
        /// 26.所有跟進戶口總M大數除以總批額%
        /// </summary>

        TotalMarkerRatio,

        /// <summary>
        /// 27.總批額
        /// </summary>
        TotalCreditAmtHKD,

        /// <summary>
        /// 28.目標M轉碼
        /// </summary>
        TargetRollingMarker,

        /// <summary>
        /// 29.目標現金轉碼
        /// </summary>
        TargetRollingCash,

        /// <summary>
        /// 30.目標營運轉碼
        /// </summary>
        TargetRollingOperate,

        /// <summary>
        /// 31.目標人民幣轉碼
        /// </summary>
        TargetRollingCNY,

        /// <summary>
        /// 32.身份
        /// </summary>
        Role,

        /// <summary>
        /// 33.達標率
        /// </summary>
        GoalPercent,

        /// <summary>
        /// 34.新開戶轉碼(億)
        /// </summary>
        CurrentMonthNewAgentRolling,

        /// <summary>
        /// 35.新批M戶口
        /// </summary>
        CurrentMonthNewMarkerAgentCnt,

        /// <summary>
        /// 36.回頭率
        /// </summary>
        RetentionRatio,

        /// <summary>
        /// 37.預約戶比例
        /// </summary>
        BookingAgentRatio,

        /// <summary>
        /// 38.目標轉碼倍數
        /// </summary>
        TargetRollingMultiple,

        /// <summary>
        /// 39.目標海外廳轉碼
        /// </summary>
        TargetTotalOverseaRolling,

        /// <summary>
        /// 40.目標海外點團次
        /// </summary>
        TargetTotalForeignTourCnt,

        /// <summary>
        /// 41.目標新開戶
        /// </summary>
        TargetCurrentMonthNewAgentCnt,

        /// <summary>
        /// 42.目標新開戶轉碼
        /// </summary>
        TargetCurrentMonthNewAgentRolling,

        /// <summary>
        /// 43.目標新批M戶口
        /// </summary>
        TargetCurrentMonthNewMarkerAgentCnt,

        /// <summary>
        /// 44.目標回頭率
        /// </summary>
        TargetRetentionRatio,

        /// <summary>
        /// 45.目標預約戶比例
        /// </summary>
        TargetBookingAgentRatio,
        GroupTotalRolling,
        /// <summary>
        /// 47.總批M戶口
        /// </summary>
        TotalMarkerAgentCnt,
        /// <summary>
        /// 48.A+B數戶口
        /// </summary>
        TotalRolling_AandBAgentCnt,
        /// <summary>
        /// 49.好e投戶口
        /// </summary>
        TotalRolling_TelebetCnt,
        /// <summary>
        /// 50.集團總轉碼戶口
        /// </summary>
        GroupTotalRollingCnt,
        /// <summary>
        /// 51.營運轉碼戶口
        /// </summary>
        TotalRollingOperateCnt,

        /// <summary>
        /// 52.人民幣轉碼戶口
        /// </summary>
        TotalRollingCNYCnt,
        /// <summary>
        /// 51.好e投轉碼
        /// </summary>
        TotalRolling_Telebet,
        /// <summary>
        /// 52.電投戶口
        /// </summary>
        Product_Rolling_TelCnt,
        /// <summary>
        /// 53.電投轉碼
        /// </summary>
        Product_Rolling_Tel,
        /// <summary>
        /// 54.澳門
        /// </summary
        Area_MacauCnt,
        /// <summary>
        /// 55.韓國
        /// </summary>
        Area_KoreaCnt,
        /// <summary>
        /// 56.澳洲
        /// </summary>
        Area_AustraliaCnt,
        /// <summary>
        /// 57.菲律賓
        /// </summary>
        Area_PhilippinesCnt,
        /// <summary>
        /// 58.越南
        /// </summary>
        Area_VietnamCnt,
        /// <summary>
        /// 59.目標集團總轉碼數戶口
        /// </summary>
        TargetRollingAgentCnt,
        /// <summary>
        /// 60.目標總批M戶口
        /// </summary>
        TargetMarkerAgentCnt,
        /// <summary>
        /// 61.目標營運戶口
        /// </summary>
        TargetOperateAgentCnt,
        /// <summary>
        /// 62.目標人民幣戶口
        /// </summary>
        TargetCNYAgentCnt,
        /// <summary>
        /// 63.目標A+B數戶口
        /// </summary>
        TargetAandBAgentCnt,
        /// <summary>
        /// 64.目標電投戶口
        /// </summary>
        TargetTotalRollingTelAgentCnt,
        /// <summary>
        /// 65.目標好e投戶口
        /// </summary>
        TargetTotalTelebetAgentCnt,
        /// <summary>
        /// 66.目標集團總轉碼
        /// </summary>
        TargetTotalRolling,
        /// <summary>
        /// 67.目標電投轉碼
        /// </summary>
        TargetTotalRollingTel,
        /// <summary>
        /// 68.目標好e投轉碼
        /// </summary>
        TargetTotalRollingTelebet,
        /// <summary>
        /// 69.目標澳門
        /// </summary>
        TargetAreaMacau,
        /// <summary>
        /// 70.目標菲律賓
        /// </summary>
        TargetAreaPhilippines,
        /// <summary>
        /// 71.目標韓國
        /// </summary>
        TargetAreaKorea,
        /// <summary>
        /// 72.目標越南
        /// </summary>
        TargetAreaVietnam,
        /// <summary>
        /// 73.目標澳洲
        /// </summary>
        TargetAreaAustralia,
        /// <summary>
        /// 74.所有跟進戶口總未過期M大數 (HKD)
        /// </summary>
        TotalNonOverdueMarkerAmtHKD,
        /// <summary>
        /// 有效
        /// </summary>
        ActiveCnt,
        /// <summary>
        /// 壞帳
        /// </summary>
        BlackListCnt,
        /// <summary>
        /// 不活躍
        /// </summary>
        InactiveCnt,
        /// <summary>
        /// 流失戶口
        /// </summary>
        FlowAgentCnt,
        /// <summary>
        /// 電投
        /// </summary>
        TotalRollingTel,
        /// <summary>
        /// 有入場未接觸
        /// </summary>
        InPlaceNoContactAgentCnt,
        /// <summary>
        /// 有開工戶口
        /// </summary>
        Active,
        /// <summary>
        /// 未開工戶口
        /// </summary>
        Inactive,
        /// <summary>
        /// 回M額
        /// </summary>
        TotalReturnMarker,
        /// <summary>
        /// 未用額
        /// </summary>
        TotalPendingreditAmtHKD,
        /// <summary>
        /// 地區
        /// </summary>
        KPI_AREA,
        /// <summary>
        /// 產品
        /// </summary>
        KPI_PRODUCT,
        /// <summary>
        /// 比例
        /// </summary>
        KPI_ONDUTY,
        /// <summary>
        /// 場次
        /// </summary>
        KPI_INPLACE,
        /// <summary>
        /// 批額
        /// </summary>
        KPI_CREDIT,
        /// <summary>
        /// 工作總分
        /// </summary>
        KPI_TOTAL,
        /// <summary>
        /// 新批額
        /// </summary>
        KPI_NEW_MARKER_AGENT,
        /// <summary>
        /// Bouns
        /// </summary>
        KPI_BOUNS,
        /// <summary>
        /// 預約比例
        /// </summary>
        KPI_BOOKING_AGENT_RATIO,
        /// <summary>
        /// KPI_POINT_LEVEL
        /// </summary>
        KPI_POINT_LEVEL,
        /// <summary>
        /// 經理數
        /// </summary>
        ManagerCnt,
        /// <summary>
        /// 總組別數
        /// </summary>
        TeamCnt,
        /// <summary>
        /// 代理組
        /// </summary>
        AgentGroup,
        /// <summary>
        /// 代理-戶口/組
        /// </summary>
        AgentGroupWithAgentCnt,
        /// <summary>
        /// 代理-組員/組
        /// </summary>
        AgentGroupWithMemberCnt,
        /// <summary>
        /// 代理-新增戶口
        /// </summary>
        AgentGroupNewAgentCnt,
        /// <summary>
        /// 代理-流失戶口
        /// </summary>
        AgentGroupFlowAgentCnt,
        /// <summary>
        /// 玩家組
        /// </summary>
        PlayerGroup,
        /// <summary>
        /// 玩家-戶口/組
        /// </summary>
        PlayerGroupWithAgentCnt,
        /// <summary>
        /// 玩家-組員/組
        /// </summary>
        PlayerGroupWithMemberCnt,
        /// <summary>
        /// 玩家-新增戶口
        /// </summary>
        PlayerGroupNewAgentCnt,
        /// <summary>
        /// 玩家-流失戶口
        /// </summary>
        PlayerGroupFlowAgentCnt,

        ValidInPlaceContactCnt,
        InvalidInPlaceContactCnt,
        TotalDinnerCnt,
        TotalDatingCnt,
        TotalEntertainCnt,
        /// <summary>
        /// 業績優異接觸
        /// </summary>
        ExcelPerfContact,
        /// <summary>
        /// 不達標約見
        /// </summary>
        NotStandardContact
    }

    /// <summary>
    /// 市場部 Chart ->Tab類型，用于Load數據時分TabType
    ///Top(Top總數部分),Achieve(業績),PlaceIn(入場),Marker(借貸),Contact(接觸), AccountStructure (戶口結構)
    /// </summary>
    public enum MDChartTabType {
        Top,
        Achieve,
        PlaceIn,
        Marker,
        Contact,
        AccountStructure
    }

    /// <summary>
    /// 市場部數據分析Page->點Detail時換View
    ///  （LAYER 1 > 2 只是換了下面的VIEW, TOP 不要重新LOAD）
    /// </summary>
    public enum MDAccountDataAnalysicPageType {
        MainChart,
        Tracking,
        NewAssign,
        Transfer
    }

    /// <summary>
    /// 市場部Pie Chart 戶口結構按哪些值來計算流量
    /// </summary>
    public enum MDChartAccountStructureCount {
        AGENT,
        ROLLTRAN
    }

    /// <summary>
    /// 市場部-客戶組別分析,Team, TeamMember, Location Chart
    /// </summary>
    public enum MDChartTeamAnalsyisGroupType {
        Team,
        TeamMember,
        Location,
        SpecialIdentity
    }

    /// <summary>
    /// 組別目標單位
    /// </summary>
    public enum TeamTargetTypeUnit {
        TenK,
        Ratio,
        Person
    }

    public enum MDChartAccounStructureSummaryType {
        Active,
        BlackList,
        Inactive
    }

    public enum MDChartLocationSummaryType {
        Macau,
        Philippines,
        Korea,
        Australia,
        Vietnam,
        Cambodia,
        Foreign,
        None
    }
    public enum MDChartWorkingStatusType {
        Active,
        Inactive
    }

    public enum MDChartProductSpreadType {
        Operate,
        CNY,
        //Cash,
        //Marker,
        Telebet
    }
    public enum MDChartNewCreditType {
        NoCredit,
        YesCredit,
        NewCreditAgent
    }
    public enum MDChartAppiontmentType {
        Valid,
        InValid
    }
    public enum MDRoleTargetCategory {
        KPI_ITEM_RATIO,
        KPI_TARGET,
        BOOKING_AGENT_RATIO,
        CASH_ROLLING_RATIO,
        CNY_ROLLING_RATIO,
        CREDIT_ROLLING_RATIO,
        FOREIGN_ROLLING_RATIO,
        GROUP_TTL_ROLLING_RATIO,
        MARKER_RTN_RATIO,
        OPERATE_ROLLING_RATIO,
        OVERSEA_ROLLING_RATIO,
        RETENTION_RATIO,
        AGENTLOSS_RATIO,
        DINMEETINCOMP_RATIO,
        CREDITUSAGE_RATIO,
        NONFOLLOWBKING_RATIO,
        ACTAGINFOCOMP_RATIO
    }

    public enum MDChartAppointDinner {
        FINISHED,
        UNFINISHED
    }

    #endregion "Marketing"

    public enum Currency {
        HKD = 1,
        CNY = 2,
        PHP = 3,
        USD = 4,
        KRW = 5,
        AUD = 6,
        DONG = 7,
        UDC = 8,
        TWD = 99
    }
}
