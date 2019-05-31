using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Share.OptionItem {

    public class AcsOptionItem {
    }

    public enum AcsRollVer {   // MVC - Macau VIP Rolling

        // MBC - Macau Big Place (大場) eg. Rio
        // SHIP - Ship Rolling
        // SUNxx - Special for SUNCITY, CMxx - Common
        MVC_SUN01,

        MVC_CM01,
        MBC,
        SHIP,
    }

    public enum ENUM_MESSAGE_TYPE_AGENT_SELECTION {
        AGENT = 0,
        INTRODUCER
    }

    public enum ENUM_MESSAGE_TYPE_OBJECT_SELECTION {
        OPERATE_TRAN_COMP_LIST = 0,
        AGENT_CUSTOMER,
        CUSTOMER
    }

    public enum AcsPageAction {
        NoAction,
        New,                // use at Wcf-CheckBeforeProcess check (save)
        Edit,               // use at Wcf-CheckBeforeProcess check (save)
        Delete,             // use at Wcf-CheckBeforeProcess check (delete)
        DeleteReturn,       // use at Wcf-CheckBeforeProcess check (deleteReturn)
        OperateContinue,
        Print,
        Export,
        Save_And_Print,     // use at Wcf-CheckBeforeProcess check (save and print)
        ROLLING_EXIT,
        COMP_SHIFTCUT,
        REVIEW
    }

    public enum AcsAuthFunction {
        AGENTAMEND_AUTH_EXCLUDE_DEPT,   // Exclude Role when authorize Agent Amendment
        VOIDMARKER_ROLE,                // Super Role 在不同更可Void回M, 正常只可Void本更
        SETTLE_AUTH_DEPT_ROLE,          // 出糧時檢查用戶是否中央帳房
        POPUP_AGENTINFOLITE             // Popup 查數易
    }

    public enum AcsPreloadType {
        Save,
        Del,
        Print,
        Reload_Save,
        Reload_Del,
        Reload_DelReturn,
        Reload_Save_And_Print,
        Reload_Unhandle,
        None
    }

    public enum AcsExpType {
        SHIP,
        HP,
        CAR,
        HOTEL,
        DRINK,
        OTHER,
        TICKET_1,
        TICKET_2
    }

    public enum ENUM_REMOTE_OPERATION_TYPE {
        ROLL,
        ROLL_C,
        STORE_M,
        CHIP_B,
        COMM
    }

    public enum ENUM_ROLE_PROG_DTL_TYPE {
        ACCOUNTING_DEPT = 0
    }

    public enum AcsSMSTemplateType {
        SMS_IOU,
        SMS_IOURTN,
        SMS_IOU_OPERATE,
        SMS_IOURTN_OPERATE,
        SMS_IOU_FOREIGN,
        SMS_IOURTN_FOREIGN,
        SMS_TABLEROLL,
        SMS_STORE,
        SMS_CHIPI,
        SMS_MANUAL,
        SMS_ROLLDAILY,
        SMS_ROLLDAILYSHARE,
        SMS_WELCOME,
        SMS_EXP,
        SMS_MONTHLYINT,
        SMS_IOUWARN,
        SMS_CAPITAL,
        SMS_CAPITAL_M,
        SMS_CAPITAL_H,
        SMS_CAPITAL_F,
        SMS_CAPITAL_O,
        SMS_CAPITAL_S,
        SMS_CAPITAL_Y,
        SMS_AGENTUPD,
        SMS_ELITE_CHECKIN,
        SMS_CREDIT,
        SMS_SUBAGENT_INFO,
        SMS_OPERATE_OPEN,
        SMS_OPERATE_OPENCONT,
        SMS_OPERATE_CLOSE,
        SMS_OPERATE_CLOSECONT,
        SMS_OPERATE_ADDCAPITAL,
        SMS_OPERATE_SETTLE_CU,
        SMS_OPERATE_SETTLEPROCESS,
        SMS_OPERATE_DAILY,
        SMS_ROLLING_CASH,
        SMS_FOREIGN_OPEN,
        SMS_FOREIGN_OPENCONT,
        SMS_FOREIGN_CLOSE,
        SMS_FOREIGN_CLOSECONT,
        SMS_FOREIGN_ADDCAPITAL,
        SMS_FOREIGN_SETTLE_CU,
        SMS_FOREIGN_SETTLEPROCESS,
        SMS_BPLAY_OPEN,
        SMS_BPLAY_OPENCONT,
        SMS_BPLAY_CLOSE,
        SMS_BPLAY_CLOSECONT,
        SMS_BPLAY_ADDCAPITAL,
        SMS_BPLAY_SETTLE_CU,
        SMS_BPLAY_SETTLEPROCESS,
        SMS_CUSTWINLOSS_OPEN,
        SMS_CUSTWINLOSS_EXIT,
        SMS_ACCOUNTTYPE,
        SMS_MONTH_END_SETTLE, //出糧管理 > 出佣SMS
        SMS_BONUSPOINTS,     //贈送積分批核後出SMS
        SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2
    }

    public enum AcsMonthlyInterestStatus {
        I,
        A,
        S,
        T
    }

    public enum LinkOpenType {
        None,
        Page,
        ChildWindow,
        ChildWindowPopup
    }

    public enum AgentSummaryByCageDetailType {
        IOU,
        IOU_With_DownLv,
        ChipI,
        ChipB,
        Expense,
        BFExpense,
        Country,
        CardExpense,
        BFDrink,
        Rolling,
        DrinkShare,
        DrinkNonShare,
        Commission,
        AgentCredit,
        IOUPenalty,
        IOUFPenalty,
        IOUYPenalty,
        OperationIOU,
        OperationIOU_With_DownLv,
        ForeignIOU,
        ForeignIOU_With_DownLv,
        CreditControl,
        ForeignDtl,
        SecondShareHolderCredit,
        IOUCash,
        IOUCash_With_DownLv,
        FreezeIOU,
        FreezeIOU_With_DownLv,
        HoldChip
    }

    public enum AgentSummaryByCreditCageDetailType {
        Outstanding,
        ExpireOutstanding,
        SettleStatusOutstanding,
        IOUStore,
        IOU_With_DownLv,
        IOU,
        OperationIOU_With_DownLv,
        OperationIOU,
        ForeignIOU_With_DownLv,
        ForeignIOU,
        IOUCash,
        Freeze,
        Freeze_With_DownLv
    }

    public enum ExpDeductType {
        DC,     // Drink & Commission
        C,      // Commission
        D       // Drink
    }

    public enum ExpGroup {
        UO,     // Card Expense
    }

    public enum BFTran {
        BFEXP,      // B/F Expense
        DRINK,     // B/F Drink
    }

    public enum AgentLockType {
        FIRST_SET_PWD,
        RESET_PWD,
        INS_CHIP_B,
        INS_CHIP_I,
        INS_IOU,
        INS_SIOU,
        UPD_AGENT,
        AGENT_SUMMARY,
        AGENTCRMDASHBOARD,
        AGENTSUMMARYMAIN,
        COMMISSION_SRC,
        COMMISSION_PAID,
        COMMISSION_PAID_CENTRAL,
        BYPASS
    }

    public class GeneralStatus {
        public String Key { get; set; }

        public String Title { get; set; }
    };

    public class ShortGeneralStatus {
        public short Key { get; set; }

        public String Title { get; set; }
    };

    public class StatusLst : ObservableCollection<GeneralStatus> {

        public StatusLst() {
        }

        public void Add(string key, string title) {
            Add(new GeneralStatus() { Key = key, Title = title });
        }

        public ObservableCollection<GeneralStatus> OptionList {
            get { return (ObservableCollection<GeneralStatus>)(this); }
        }
    }

    public class ShortStatusLst : ObservableCollection<ShortGeneralStatus> {

        public ShortStatusLst() {
        }

        public void Add(short key, string title) {
            Add(new ShortGeneralStatus() { Key = key, Title = title });
        }
    }

    public class UserStatusLst : StatusLst {

        public UserStatusLst() {
            Add("ACTIVE", Lang.typeStatus_A);
            Add("SUSPEND", Lang.global_btnStop);
        }
    }

    public class RollingDaily : StatusLst {

        public RollingDaily() {
            Add("SHARE", DbLang.wShareGrp);
            Add("AGENT", DbLang.wAgentCName);
        }
    }

    public class YesNoStatusLst : StatusLst {

        public YesNoStatusLst() {
            this.InitOptions();
        }

        public YesNoStatusLst(bool search) {
            if (search) Add("[ignored]", Lang.txtStatusPlsSelect);
            this.InitOptions();
        }

        public void InitOptions() {
            Add("Y", Lang.txtStatusYes);
            Add("N", Lang.txtStatusNo);
        }
    }

    //public class SexOptLst {
    //    private static List<GeneralStatus> __lst = new List<GeneralStatus>();

    //    static SexOptLst() {
    //        __lst.Add(new GeneralStatus() { Key = "M", Title = Lang.txtSexOptM });
    //        __lst.Add(new GeneralStatus() { Key = "F", Title = Lang.txtSexOptF });
    //    }
    //}

    public class SexOptLst : StatusLst {

        public SexOptLst() {
            Add("M", Lang.txtSexOptM);
            Add("F", Lang.txtSexOptF);
        }
    }

    public class AgentStatusLst : StatusLst {

        public AgentStatusLst() {
            Add("A", Lang.typeStatus_A);
            // Add("I", Lang.typeStatus_I);
            Add("T", Lang.typeStatus_T);
        }
    }

    public class AgentStatusLstAll : StatusLst {

        public AgentStatusLstAll() {
            Add("", Lang.txtSearchComboEmpty);
            Add("A", Lang.typeStatus_A);
            Add("I", Lang.typeStatus_I);
            Add("T", Lang.typeStatus_T);
        }
    }

    public class ActivityStatusLst : StatusLst {

        public ActivityStatusLst() {
            Add("A", Lang.typeStatus_A);
            Add("T", Lang.typeStatus_T);
        }
    }

    public class ActivityStatusLstAll : StatusLst {

        public ActivityStatusLstAll() {
            Add("", Lang.txtSearchComboEmpty);
            Add("A", Lang.typeStatus_A);
            Add("T", Lang.typeStatus_T);
        }
    }

    public class EliteStatusLst : StatusLst {

        public EliteStatusLst() {
            Add("ACTIVE", Lang.typeStatus_A);
            Add("TERMINATE", Lang.typeStatus_T);
        }
    }

    public class EliteCardTypeLst : StatusLst {

        public EliteCardTypeLst() {
            Add("NOBILITY", Lang.txtEliteNOBILITY);
            Add("ROYALTY", Lang.txtEliteROYALTY);
        }
    }

    public class CreditTranStatusLst : StatusLst {

        public CreditTranStatusLst() {
            Add("O", Lang.typeStatus_A);
            Add("C", Lang.txtCreditTranStatusC);
        }
    }

    public class AgentAccTypeLst : StatusLst {

        public AgentAccTypeLst() {
            //Add("NEW", Lang.txtAgentTypeNew);
            Add("NORMAL", Lang.txtAgentTypeNormal);
            Add("VIP", Lang.txtAgentTypeVIP);
            Add("VVIP", Lang.txtAgentTypeVVIP);
            Add("GOLDEN", Lang.txtAgentTypeGolden);
        }
    }

    public class AgentAccountTypeLst : StatusLst {

        public AgentAccountTypeLst() {
            //Add("NEW", Lang.txtAgentTypeNew);
            Add("1", Lang.txtAgentAccountType1);
            Add("2", Lang.txtAgentAccountType2);
            Add("3", Lang.txtAgentAccountType3);
            Add("4", Lang.txtAgentAccountType4);
            Add("5", Lang.txtAgentAccountType5);
            Add("6", Lang.txtAgentAccountType6);
            Add("7", Lang.txtAgentAccountType7);
        }
    }

    public class PotentialAgentEnquiryAgentAccTypeLst : StatusLst {

        public PotentialAgentEnquiryAgentAccTypeLst() {
            Add("", Lang.txtAll);
            Add("NORMAL", Lang.txtAgentTypeNormal);
            Add("VIP", Lang.txtAgentTypeVIP);
            Add("VVIP", Lang.txtAgentTypeVVIP);
            Add("GOLDEN", Lang.txtAgentTypeGolden);
        }
    }

    public class PotentialAgentEnquiryTypeLst : StatusLst {

        public PotentialAgentEnquiryTypeLst() {
            Add("A", Lang.txtRollingUnder10MLst);
            Add("B", Lang.txtCreditOver1MRollingUnder10MLst);
            Add("C", Lang.txtNoCreditThisWeekRollingOver10MLst);
            Add("D", Lang.txtNoCreditThisMonthRollingOver10MLst);
        }
    }

    public class MonthlyRptDateOptLst : StatusLst {

        public MonthlyRptDateOptLst() {
            Add("ID", Lang.txtInterestDateOpt);
            Add("UD", Lang.txtUpdtOpt);
        }
    }

    public class DeductTypeLst : StatusLst {

        public DeductTypeLst() {
            Add("01", DbLang.wDeductType01);
            Add("02", DbLang.wDeductType02);
        }
    }

    public class SettleTypeLst : StatusLst {

        public SettleTypeLst() {
            Add("M", DbLang.wSettleTypeM);
            Add("I", DbLang.wSettleTypeI);
        }
    }

    public class AccTypeUpDnLst : StatusLst {

        public AccTypeUpDnLst() {
            Add("U", Lang.AccTypeUp);
            Add("E", Lang.AccTypeExtend);
            Add("D", Lang.AccTypeDn);
        }
    }

    public class ShiftLst : StatusLst {

        public ShiftLst() {
            Add("1", Lang.Shift1);
            Add("2", Lang.Shift2);
            Add("3", Lang.Shift3);
        }
    }

    public class ShiftOptLst : StatusLst {

        public ShiftOptLst() {
            Add("4", Lang.All);
            Add("1", Lang.Shift1);
            Add("2", Lang.Shift2);
            Add("3", Lang.Shift3);
        }
    }

    public class CashTypeLst : StatusLst {

        public CashTypeLst() {
            Add("", Lang.All);
            Add("CH", Lang.CashTypeCH);
            Add("IOU", Lang.CashTypeIOU);
        }
    }

    public class CreditSearchTypeLst : StatusLst {

        public CreditSearchTypeLst() {
            Add("", Lang.btnShowAll);
            Add("IncreaseAmt", Lang.txtAddAmt);
            Add("DecreaseAmt", Lang.txtDecreaseAmt);
            Add("StopM", Lang.CreditTypeStopM);
            Add("CancelStopM", Lang.CancelCreditTypeStopM);
        }
    }

    public class CreditDetailLst : StatusLst {

        public CreditDetailLst() {
            Add("wCapitalAmt", Lang.global_txtIOUTran_SO);
            Add("wMthInterestAmt", Lang.txtCapitalTranM);
            Add("wMasterCasinoCreditAmt", Lang.txtCasinoCreditAmt);
            Add("wCreditAmt", Lang.txtCreditAmt);
            Add("wCreditCapitalAmt", Lang.txtCreditAmtU);
            Add("wFreezeAmt", Lang.txtIOUFreeze);
            Add("wCreditAmtYellow", Lang.txtOperating);
            Add("wCreditAmtForeign", Lang.txtForeign);
            Add("wCashLoanAmt", Lang.txtCash);
        }
    }

    public class HourLst : StatusLst {

        public HourLst() {
            for (int i = 0; i <= 23; i++)
                Add(i.ToString(), i.ToString());
        }
    }

    public class MinuteLst : StatusLst {

        public MinuteLst() {
            for (int i = 0; i <= 59; i++)
                Add(i.ToString(), i.ToString());
        }
    }

    public class ExpenseCateLst : StatusLst {

        public ExpenseCateLst() {
            Add("H", Lang.ExpenseCateH);
            Add("S", Lang.ExpenseCateS);
            Add("T/C", Lang.ExpenseCateTC);
            Add("F", Lang.ExpenseCateF);
            Add("O", Lang.ExpenseCateO);
        }
    }

    public class SMSAreaCodeLst : StatusLst {

        public SMSAreaCodeLst() {
            Add("+86", DbLang.wTelSMS_CHN);
            Add("+853", DbLang.wTelSMS_MAC);
            Add("+852", DbLang.wTelSMS_HK);
        }
    }

    public class IDTypeLst : StatusLst {

        public IDTypeLst() {
            Add("ID", DbLang.wIDType_ID);
            Add("Passport", DbLang.wIDType_Passport);
            Add("VISA", DbLang.wIDType_VISA);
            Add("MOID", DbLang.wIDType_MOID);
        }
    }

    public class AgentTypeLst : StatusLst {

        public AgentTypeLst() {
            Add("AGENT", Lang.mAgent);
            Add("AUTH", DbLang.wAuthoize);
            Add("STORE", Lang.txtTransferCard);
        }
    }

    public class CreditTypeLst : StatusLst {

        public CreditTypeLst() {
            Add("", "--");
            Add("LongTerm", Lang.CreditTypeLongTerm);
            Add("Once", Lang.CreditTypeOnce);
            Add("MonRate", Lang.CreditTypeMonRate);
            Add("StopM", Lang.CreditTypeStopM);
        }
    }

    public class IOUTranTypeLst : StatusLst {

        public IOUTranTypeLst() {
            Add("IO", Lang.txtTranGroupI);
            Add("IR", Lang.txtTranGroupReI);
            Add("SO", Lang.global_txtIOUTran_SO);
            Add("SR", Lang.txtTranGroupReS);
            Add("CIO", Lang.txtComIOU);
            Add("CIR", Lang.txtTranGroupReCI);
            Add("PO", Lang.type_PO);
            Add("PR", Lang.type_PR);
        }
    }

    public class RollingIOUTranTypeLst : StatusLst {

        public RollingIOUTranTypeLst() {
            Add("IO", Lang.txtTranGroupI);
            Add("IR", Lang.txtTranGroupReI);
            Add("SO", Lang.global_txtIOUTran_SO);
            Add("CASH", Lang.RollTypeCodeCash);
            Add("PO", Lang.type_PO);
        }
    }

    public class IOUTranTypeOptLst : StatusLst {

        public IOUTranTypeOptLst() {
            Add("IO", Lang.txtTranGroupI);
            Add("SO", Lang.global_txtIOUTran_SO);
            Add("CIO", Lang.txtComIOU);
            Add("PO", Lang.type_PO);
        }
    }

    public class IOUReturnTypeOptLst : StatusLst {

        public IOUReturnTypeOptLst() {
            Add("", "  ");
            Add("M", Lang.ReturnType_M);
            Add("C", Lang.ReturnType_C);
            Add("R", Lang.ReturnType_R);
            Add("W", Lang.ReturnType_W);
        }
    }

    public class SpIOUTranTypeLst : StatusLst {

        public SpIOUTranTypeLst() {
            Add("IO", Lang.txtTranGroupI);
            Add("IR", Lang.txtTranGroupReI);
            Add("SO", Lang.global_txtIOUTran_SO);
            Add("SR", Lang.txtTranGroupReS);
            Add("PO", Lang.type_PO);
            Add("PR", Lang.type_PR);
            Add("CIO", Lang.txtComIOU);
            Add("CIR", Lang.txtTranGroupReCI);
            Add("TSO", Lang.txtInsSave);
            Add("TSR", Lang.txtReturnType_TS);
            Add("CWO", Lang.txtIOUTranTypeLst);
            Add("CWR", Lang.txtTranGroupCWG);
        }
    }

    public class SpIOUTranTypeOptLst : StatusLst {

        public SpIOUTranTypeOptLst() {
            Add("IO", Lang.txtTranGroupI);
            Add("SO", Lang.global_txtIOUTran_SO);
            Add("CIO", Lang.txtComIOU);
            Add("TSO", Lang.txtInsSave);
            //Add("CWO", Lang.txtIOUTranTypeLst);
        }
    }

    public class SpIOUReturnTypeOptLst : StatusLst {

        public SpIOUReturnTypeOptLst() {
            Add("", "  ");
            Add("M", Lang.ReturnType_M);
            Add("C", Lang.ReturnType_C);
            Add("R", Lang.ReturnType_R);
            Add("W", Lang.ReturnType_W);
        }
    }

    public class ChipTranTypeOptLst : StatusLst {

        public ChipTranTypeOptLst() {
            Add("I", Lang.global_txtChipTranTypeI);
            Add("B", Lang.txtChipTranTypeB);
            Add("M", Lang.txtMSOrder);
            Add("F", Lang.txtFMSCard);
            Add("S", Lang.txtHSCard);
            Add("H", Lang.txtCapitalTranTypeH);
            Add("O", Lang.txtCapitalTranTypeO);
        }
    }

    public class ChipTranStoreTypeOptLst : StatusLst {

        public ChipTranStoreTypeOptLst() {
            Add("STORE_M", Lang.txtStore_Marker);
            Add("STORE_C", Lang.txtStore_Cash);
            Add("CHIP", Lang.txtNNChip);
        }
    }

    public class SuggestTranTypeOptLst : StatusLst {

        public SuggestTranTypeOptLst() {
            Add("COMP", DbLang.wComp);
            Add("DEPT", Lang.txtDept);
            Add("USER", Lang.txtStaff);
        }
    }

    public class MonthFilterOptLst : StatusLst {

        public MonthFilterOptLst() {
            Add("", "--");
            Add(DateTime.UtcNow.AddHours(8).ToString("yyyy-MM"), Lang.txtMonthFilterOptLstThis);
            Add(DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString("yyyy-MM"), Lang.txtMonthFilterOptLstPre);
            Add(DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("yyyy-MM"), DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("yyyy-MM"));
            Add(DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("yyyy-MM"), DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("yyyy-MM"));
            Add(DateTime.UtcNow.AddHours(8).AddMonths(-4).ToString("yyyy-MM"), DateTime.UtcNow.AddHours(8).AddMonths(-4).ToString("yyyy-MM"));
            Add(DateTime.UtcNow.AddHours(8).AddMonths(-5).ToString("yyyy-MM"), DateTime.UtcNow.AddHours(8).AddMonths(-5).ToString("yyyy-MM"));
        }
    }

    public class VisibilityOptLst : StatusLst {

        public VisibilityOptLst() {
            Add("Y", Lang.visible);
            Add("N", Lang.hidden);
        }
    }

    public class TureFalseOptLst : StatusLst {

        public TureFalseOptLst() {
            Add("T", Lang.txtTrue);
            Add("F", Lang.txtFalse);
        }
    }

    public class MarkerReportSearchTypeOptLst : StatusLst {

        public MarkerReportSearchTypeOptLst() {
            Add("O", Lang.MarkerReportSearchType_Outstanding);
            Add("C", Lang.MarkerReportSearchType_Completed);
        }
    }

    public class ActionStatusLst : StatusLst {

        public ActionStatusLst() {
            Add("", "--");
            Add("1", Lang.global_btnDelete);
            Add("2", Lang.global_btnNew);
            Add("3", DbLang.wUpd);
        }
    }

    public class RollTypeCodeLst : StatusLst {

        public RollTypeCodeLst() {
            //Add("", "--");
            Add("C", Lang.RollTypeCodeCash);
            Add("I", Lang.RollTypeCodeIOU);
            Add("CI", Lang.RollTypeCodeCIOU);
            Add("S", Lang.RollTypeCodeCaptital);
        }
    }

    public class IOUTypeLst : StatusLst {

        public IOUTypeLst() {
            Add("", Lang.txtAll);
            Add("S", Lang.global_txtIOUTran_SO);
            Add("I", Lang.txtTranGroupI);
            Add("CI", Lang.txtComIOU);
        }
    }

    public class SpIOUTypeLst : StatusLst {

        public SpIOUTypeLst() {
            Add("", Lang.txtAll);
            Add("S", Lang.global_txtIOUTran_SO);
            Add("I", Lang.txtTranGroupI);
            Add("CI", Lang.txtComIOU);
            Add("TS", Lang.txtInsSave);
        }
    }

    //-- 歸還類 ('' = 全部, R= 存M還M, M= M還M, C= 現碼還M, W= 贏錢回舊M )
    public class MarkerReturnTypeLst : StatusLst {

        public MarkerReturnTypeLst() {
            Add("", Lang.txtAll);
            Add("R", Lang.txtSMRM);
            Add("M", Lang.txtMRM);
            Add("C", Lang.txtCRM);
            Add("W", Lang.txtWMRM);
        }
    }

    public class AccountGroupType : StatusLst {

        public AccountGroupType() {
            Add("1", Lang.FixedAssets);
            Add("2", Lang.CurrentAssets);
            Add("3", Lang.CurrentLib);
            Add("4", Lang.Capital);
            Add("5", Lang.ManufacturingAcc);
            Add("6", Lang.TradingAccount);
            Add("7", Lang.GeneralExpense);
            Add("8", Lang.ProvisionForTaxation);
        }
    }

    public class RollStatusOptLst : StatusLst {

        public RollStatusOptLst() {
            Add("O", Lang.RollStatusOptO);
            Add("C", Lang.RollStatusOptC);
        }
    }

    public class TableTranStatusOptLst : StatusLst {

        public TableTranStatusOptLst() {
            Add("O", Lang.TableTranStatusOptO);
            Add("C", Lang.TableTranStatusOptC);
        }
    }

    public class SettleSetStatus : StatusLst {

        public SettleSetStatus() {
            Add("", Lang.All);
            Add("C", Lang.SettleSetConfirm);
            Add("O", Lang.SettleSetNotConfirm);
        }
    }

    public class SettleDrinkSetStatus : StatusLst {

        public SettleDrinkSetStatus() {
            Add("", Lang.All);
            Add("C", Lang.txtIndividualSetting);
        }
    }

    public class MonthLst : StatusLst {

        public MonthLst() {
            Add("01", "01");
            Add("02", "02");
            Add("03", "03");
            Add("04", "04");
            Add("05", "05");
            Add("06", "06");
            Add("07", "07");
            Add("08", "08");
            Add("09", "09");
            Add("10", "10");
            Add("11", "11");
            Add("12", "12");
        }
    }

    public class ExpTypeLst : StatusLst {

        public ExpTypeLst() {
            Add("I", Lang.txtInternalExp);
            Add("E", Lang.txtExternalExp);
        }
    }

    public class CustomerTypeLst : StatusLst {

        public CustomerTypeLst() {
            Add("IOU", Lang.GrpMarker);
            Add("CHIP", Lang.global_txtChipTranTypeI);
            Add("CUST", Lang.GrpWinLoss);
        }
    }

    public class CustomerGroup : StatusLst {

        public CustomerGroup() {
            Add("", Lang.All);
            Add("OP", Lang.txtOperating);
        }
    }

    public class SuggestLocLst : StatusLst {

        public SuggestLocLst() {
            Add("CAGE", Lang.txtDept_Cage);
            Add("FRONT", Lang.txtDept_Front);
            Add("ROOM", Lang.txtDept_Room);
            Add("MEMBER", Lang.txtDept_Member);
            Add("VEHICLE", Lang.txtDept_Vehicle);
            Add("HOUSEKEEPER", Lang.txtDept_CustRelate);
            Add("DEVELOP", Lang.txtDept_Develop);
        }
    }

    public class StoreNegativeOptLst : StatusLst {

        public StoreNegativeOptLst() {
            Add(string.Empty, Lang.txtAll);
            Add("Y", Lang.txtStoreNegative);
            Add("N", Lang.txtStoreNonNegative);
        }
    }

    public class MonthlyIntStatusLstwoT : StatusLst {

        public MonthlyIntStatusLstwoT() {
            Add(AcsMonthlyInterestStatus.I.ToString(), DbLang.wStatusI_MonthlyInterest);
            Add(AcsMonthlyInterestStatus.A.ToString(), DbLang.wStatusA_NoInterest);
            Add(AcsMonthlyInterestStatus.S.ToString(), DbLang.wStatusS_InterestDist);
            //Add(AcsMonthlyInterestStatus.T.ToString(), DbLang.wStatusT_InterestCancel);
        }
    }

    public class MonthlyIntStatusLstwT : StatusLst {

        public MonthlyIntStatusLstwT() {
            Add(AcsMonthlyInterestStatus.I.ToString(), DbLang.wStatusI_MonthlyInterest);
            Add(AcsMonthlyInterestStatus.A.ToString(), DbLang.wStatusA_NoInterest);
            Add(AcsMonthlyInterestStatus.S.ToString(), DbLang.wStatusS_InterestDist);
            Add(AcsMonthlyInterestStatus.T.ToString(), DbLang.wStatusT_InterestCancel);
        }
    }

    public class RemoteOperationTypeLst : StatusLst {

        public RemoteOperationTypeLst() {
            Add(ENUM_REMOTE_OPERATION_TYPE.ROLL.ToString(), Lang.txtRoll);
            Add(ENUM_REMOTE_OPERATION_TYPE.ROLL_C.ToString(), Lang.txtAddCapital);
            Add(ENUM_REMOTE_OPERATION_TYPE.STORE_M.ToString(), Lang.txtStore_Marker);
            Add(ENUM_REMOTE_OPERATION_TYPE.CHIP_B.ToString(), Lang.txtChipTranTypeB);
        }
    }

    public class SMSTypeLst : StatusLst {

        public SMSTypeLst() {
            Add(AcsSMSTemplateType.SMS_IOU.ToString(), Lang.GrpMarker);
            Add(AcsSMSTemplateType.SMS_IOURTN.ToString(), Lang.txtIOURtn);
            Add(AcsSMSTemplateType.SMS_IOU_OPERATE.ToString(), Lang.txtOperating + Lang.GrpMarker);
            Add(AcsSMSTemplateType.SMS_IOURTN_OPERATE.ToString(), Lang.txtOperating + Lang.txtIOURtn);
            Add(AcsSMSTemplateType.SMS_IOU_FOREIGN.ToString(), Lang.txtForeign + Lang.GrpMarker);
            Add(AcsSMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), Lang.txtForeign + Lang.txtIOURtn);
            Add(AcsSMSTemplateType.SMS_TABLEROLL.ToString(), Lang.txtRollWinLoss);
            Add(AcsSMSTemplateType.SMS_ROLLING_CASH.ToString(), Lang.txtRollingWithCash);
            Add(AcsSMSTemplateType.SMS_ROLLDAILY.ToString(), Lang.SMS_ROLLDAILY);
            Add(AcsSMSTemplateType.SMS_ROLLDAILYSHARE.ToString(), Lang.SMS_ROLLDAILYSHARE);
            Add(AcsSMSTemplateType.SMS_STORE.ToString(), Lang.txtChipTranTypeB);
            Add(AcsSMSTemplateType.SMS_CHIPI.ToString(), Lang.global_txtChipTranTypeI);
            Add(AcsSMSTemplateType.SMS_CAPITAL_M.ToString(), Lang.txtCapitalTranM);
            Add(AcsSMSTemplateType.SMS_CAPITAL_H.ToString(), Lang.txtCapitalTranH);
            Add(AcsSMSTemplateType.SMS_CAPITAL_S.ToString(), Lang.txtCapitalTranS);
            Add(AcsSMSTemplateType.SMS_CAPITAL_F.ToString(), Lang.txtCapitalTranF);
            Add(AcsSMSTemplateType.SMS_CAPITAL_O.ToString(), Lang.txtCapitalTranO);
            Add(AcsSMSTemplateType.SMS_WELCOME.ToString(), Lang.txtAgentTypeNew);
            Add(AcsSMSTemplateType.SMS_EXP.ToString(), Lang.mExpense);
            Add(AcsSMSTemplateType.SMS_MANUAL.ToString(), Lang.txtSMSManual);
            Add(AcsSMSTemplateType.SMS_MONTHLYINT.ToString(), Lang.txtMonthlyInt);
            Add(AcsSMSTemplateType.SMS_IOUWARN.ToString(), Lang.uIOUWarnLst);
            Add(AcsSMSTemplateType.SMS_AGENTUPD.ToString(), Lang.SMS_AGENTUPD);
            Add(AcsSMSTemplateType.SMS_CREDIT.ToString(), Lang.SMS_CREDIT);
            Add(AcsSMSTemplateType.SMS_SUBAGENT_INFO.ToString(), Lang.SMS_SUBAGENT_INFO);
            Add(AcsSMSTemplateType.SMS_ACCOUNTTYPE.ToString(), Lang.SMS_ACCOUNTTYPE);
            Add("SMS_EXPDAILY", Lang.SMS_EXPDAILY);
            Add("SMS_DAIROLLRPT", Lang.SMS_DAIROLLRPT);
            Add(AcsSMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString(), Lang.txtSMS_OPEN);
            Add(AcsSMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), Lang.txtSMS_EXIT);
            Add(AcsSMSTemplateType.SMS_MONTH_END_SETTLE.ToString(), Lang.txtSMS_MONTH_END_SETTLE);
            Add(AcsSMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2.ToString(), Lang.txtSMS_TRIP);
        }
    }

    public class OperateSMSTypeLst : StatusLst {

        public OperateSMSTypeLst() {
            Add(AcsSMSTemplateType.SMS_OPERATE_OPEN.ToString(), Lang.SMS_OPERATE_OPEN);
            Add(AcsSMSTemplateType.SMS_OPERATE_OPENCONT.ToString(), Lang.SMS_OPERATE_OPENCONT);
            Add(AcsSMSTemplateType.SMS_OPERATE_CLOSE.ToString(), Lang.SMS_OPERATE_CLOSE);
            Add(AcsSMSTemplateType.SMS_OPERATE_CLOSECONT.ToString(), Lang.SMS_OPERATE_CLOSECONT);
            Add(AcsSMSTemplateType.SMS_OPERATE_ADDCAPITAL.ToString(), Lang.SMS_OPERATE_ADDCAPITAL);
            Add(AcsSMSTemplateType.SMS_OPERATE_SETTLE_CU.ToString(), Lang.SMS_OPERATE_SETTLE_CU);
        }
    }

    public class ForeignSMSTypeLst : StatusLst {

        public ForeignSMSTypeLst() {
            Add(AcsSMSTemplateType.SMS_FOREIGN_OPEN.ToString(), Lang.SMS_FOREIGN_OPEN);
            Add(AcsSMSTemplateType.SMS_FOREIGN_OPENCONT.ToString(), Lang.SMS_FOREIGN_OPENCONT);
            Add(AcsSMSTemplateType.SMS_FOREIGN_CLOSE.ToString(), Lang.SMS_FOREIGN_CLOSE);
            Add(AcsSMSTemplateType.SMS_FOREIGN_CLOSECONT.ToString(), Lang.SMS_FOREIGN_CLOSECONT);
            Add(AcsSMSTemplateType.SMS_FOREIGN_ADDCAPITAL.ToString(), Lang.SMS_FOREIGN_ADDCAPITAL);
            Add(AcsSMSTemplateType.SMS_FOREIGN_SETTLE_CU.ToString(), Lang.SMS_FOREIGN_SETTLE_CU);
        }
    }

    public class TableBookingStatusLst : StatusLst {

        public TableBookingStatusLst() {
            Add("EMPTY", Lang.TableBookingStatus_Empty);
            Add("BOOKED", Lang.TableBookingStatus_Booked);
            Add("OCCUPIED", Lang.TableBookingStatus_Occupied);
        }
    }

    public class ChipTranTypeLst : StatusLst {

        public ChipTranTypeLst() {
            Add("CS", Lang.ChipTranTranTypeCS);
            Add("CR", Lang.ChipTranTranTypeCR);
        }
    }

    public class CreditIOUTypeLst : StatusLst {

        public CreditIOUTypeLst() {
            Add("IOU", Lang.txtIOURecord);
            Add("CH", Lang.txtCashIOU);
            Add("FIOU", Lang.txtForeignIOU);
            Add("YIOU", Lang.txtOperateIOU);
            Add("FM", Lang.txtCapitalTranF);
        }
    }

    public class CreditYellowTypeLst : StatusLst {

        public CreditYellowTypeLst() {
            Add("1", Lang.txtCommon);
            Add("2", Lang.txtSettleAlone);
        }
    }

    public class CreditForeignTypeLst : StatusLst {

        public CreditForeignTypeLst() {
            Add("1", Lang.txtCommon);
        }
    }

    public class AgentCardTypeLst : StatusLst {

        public AgentCardTypeLst() {
            Add("3", DbLang.wAgentCardType3);
            Add("6", DbLang.wAgentCardType6);
            Add("9", DbLang.wAgentCardType9);
            Add("29", DbLang.wAgentCardType29);
            Add("30", DbLang.wAgentCardType30);
            Add("31", DbLang.wAgentCardType31);
        }
    }

    public class AgentCardCreditTypeLst : StatusLst {

        public AgentCardCreditTypeLst() {
            Add("NONE", DbLang.wAgentCardCreditTypeNone);
            Add("SHARE", DbLang.wAgentCardCreditTypeShare);
            Add("SOLE", DbLang.wAgentCardCreditTypeSole);
        }
    }

    public class ExpRtnTypeLst : StatusLst {

        public ExpRtnTypeLst() {
            Add("RTN", "");
            Add("COMM", Lang.txtCommission);
        }
    }

    public class SMSStatus : StatusLst {

        public SMSStatus() {
            Add("O", Lang.SMSStatus_O);
            Add("T", Lang.SMSStatus_T);
            Add("F", Lang.SMSStatus_F);
            Add("C1", Lang.SMSStatus_C1);
            Add("A1", Lang.SMSStatus_A1);
        }
    }

    public class SMSProviderLst : StatusLst {

        public SMSProviderLst() {
            Add("UO", "UO");
            Add("MD", "MD");
            Add("GCM", "GCM");
            Add("INT", Lang.txtStore);
        }
    }

    public class SMSStatusHdr : StatusLst {

        public SMSStatusHdr() {
            Add("Q", Lang.global_btnSend);
            Add("H", Lang.global_btnHold);
            Add("C", Lang.btnDontSend);
        }
    }

    public class SMSLang : StatusLst {

        public SMSLang() {
            Add("HKG", Lang.txtLangBig5);
            Add("CHN", Lang.txtLangCHN);
            Add("ENG", Lang.txtLangEn);
            Add("JPN", Lang.txtLangJPN);
            Add("KOR", Lang.txtLangKOR);
            Add("TH", Lang.txtLangTH);
        }
    }

    public class RollingPeriod : StatusLst {

        public RollingPeriod() {
            Add("DAY", Lang.txtRollingPeriod_DAY);
            Add("MTH", Lang.txtRollingPeriod_MTH);
            Add("YER", Lang.txtRollingPeriod_YER);
        }
    }

    public class eSettleTranStatusOpt : StatusLst {

        public eSettleTranStatusOpt() {
            Add("", Lang.All);
            Add("O", Lang.eSettleTranStatusOpt_O);
            Add("C", Lang.eSettleTranStatusOpt_C);
        }
    }

    public class eSettleTranInstantTypeOpt : StatusLst {

        public eSettleTranInstantTypeOpt() {
            Add("", Lang.All);
            Add("NORMAL", Lang.eSettleTranStatusOpt_C);
            Add("VOID", Lang.global_btnCancel);
        }
    }

    public class eCreditTranURemarkOpt : StatusLst {

        public eCreditTranURemarkOpt() {
            Add("", Lang.emptyString);
            Add("PAUSE", DbLang.wURemarkOptPause);
            Add("CIOU", DbLang.wURemarkOptCIOU);
        }
    }

    public class eImportanceOpt : ShortStatusLst {

        public eImportanceOpt() {
            Add(1, "1");
            Add(2, "2");
            Add(3, "3");
            Add(4, "4");
            Add(5, "5");
        }
    }

    public class wSettleStatus : StatusLst {

        public wSettleStatus() {
            Add("OutStanding", Lang.txtSettleStatusOutstanding);
            Add("Settled", Lang.txtSettleStatusSettled);
        }
    }

    public class eRemarkTypeOpt : StatusLst {

        public eRemarkTypeOpt() {
            Add("REMARK", DbLang.wRemark);
        }
    }

    public class wTaskType : StatusLst {

        public wTaskType() {
            Add("Own", Lang.CashTypeIOU);
            Add("Penalty", Lang.txtPenalty);
            Add("OutStanding", Lang.txtOutStanding);
            Add("Operating", Lang.txtOperating);
            Add("Foreign", Lang.txtForeign);
        }
    }

    public class wStatusOperateNullStatus : StatusLst {

        public wStatusOperateNullStatus() {
            Add("All", Lang.btnSelAll);
            Add("1", DbLang.wStatusOperateSetting);
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("3", DbLang.wStatusOperateReqEdit);
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("5", DbLang.wStatusOperateReqAddCapital);
            Add("6", DbLang.wStatusOperateRequestExit);
            Add("8", DbLang.wStatusOperateSentExitSMS);
            Add("9", DbLang.wStatusOperateCancel);
            Add("10", DbLang.wStatusOperateExit);
            Add("11", DbLang.wStatusOperateSettle);
        }
    }

    public class wStatus_Place_NotConfrim_OperateStatus : StatusLst {

        public wStatus_Place_NotConfrim_OperateStatus() {
            Add("1", DbLang.wStatusOperateSetting);
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("4", DbLang.wStatusOperateReqCancel);
        }
    }

    public class wStatus_Place_ApproveRequestEdit_OperateStatus : StatusLst {

        public wStatus_Place_ApproveRequestEdit_OperateStatus() {
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("3", DbLang.wStatusOperateReqEdit);
        }
    }

    public class wStatus_Place_ApproveRequestCancel_OperateStatus : StatusLst {

        public wStatus_Place_ApproveRequestCancel_OperateStatus() {
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("6", DbLang.wStatusOperateRequestExit);
        }
    }

    public class wStatus_Place_NotApproveRequestEdit_OperateStatus : StatusLst {

        public wStatus_Place_NotApproveRequestEdit_OperateStatus() {
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("3", DbLang.wStatusOperateReqEdit);
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("5", DbLang.wStatusOperateReqAddCapital);
            Add("6", DbLang.wStatusOperateRequestExit);
        }
    }

    public class wStatus_Place_Confrim_Request_Change_OperateStatus : StatusLst {

        public wStatus_Place_Confrim_Request_Change_OperateStatus() {
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("3", DbLang.wStatusOperateReqEdit);
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("5", DbLang.wStatusOperateReqAddCapital);
            Add("6", DbLang.wStatusOperateRequestExit);
        }
    }

    public class wStatus_Place_SendSMS_OperateStatus : StatusLst {

        public wStatus_Place_SendSMS_OperateStatus() {
            Add("3", DbLang.wStatusOperateReqEdit);
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("5", DbLang.wStatusOperateReqAddCapital);
        }
    }

    public class wStatusOperateStatus : StatusLst {

        public wStatusOperateStatus() {
            Add("1", DbLang.wStatusOperateSetting);
            Add("2", DbLang.wStatusOperateRequestOpenGame);
            Add("3", DbLang.wStatusOperateReqEdit);
            Add("4", DbLang.wStatusOperateReqCancel);
            Add("5", DbLang.wStatusOperateReqAddCapital);
            Add("6", DbLang.wStatusOperateRequestExit);
            Add("8", DbLang.wStatusOperateSentExitSMS);
            Add("9", DbLang.wStatusOperateCancel);
            Add("10", DbLang.wStatusOperateExit);
            Add("11", DbLang.wStatusOperateSettle);
        }
    }

    public class wStatusPlaceNullStatus : StatusLst {

        public wStatusPlaceNullStatus() {
            Add("All", Lang.btnSelAll);
            Add("1", DbLang.wStatusPlaceNotConfrim);
            Add("2", DbLang.wStatusPlaceConfrimed);
            Add("3", DbLang.wStatusPlaceNotApproved);
        }
    }

    public class wStatusPlaceStatus : StatusLst {

        public wStatusPlaceStatus() {
            Add("1", DbLang.wStatusPlaceNotConfrim);
            Add("2", DbLang.wStatusPlaceConfrimed);
            Add("3", DbLang.wStatusPlaceNotApproved);
        }
    }

    public class wCreditControlStatus : StatusLst {

        public wCreditControlStatus() {
            Add("*", "");
            Add("Processing", Lang.tProcessing);
            Add("Delay", Lang.tDelayPaid);
            Add("ExpectPaid", Lang.tExpectPaid);
            Add("Installments", Lang.tInstallments);
            Add("AssetsProcess", Lang.tAssetsProcess);
            Add("SeekInterest", Lang.tSeekInterest);
            Add("BlackList", Lang.tBlackList);
            Add("NotConfrimPaidDate", Lang.tNotConfrimPaidDate);
            Add("RepeatedlyDelay", Lang.tRepeatedlyDelay);
        }
    }

    public class wCreditControlNullStatus : StatusLst {

        public wCreditControlNullStatus() {
            Add("All", Lang.btnSelAll);
            Add("Processing", Lang.tProcessing);
            Add("Delay", Lang.tDelayPaid);
            Add("ExpectPaid", Lang.tExpectPaid);
            Add("Installments", Lang.tInstallments);
            Add("AssetsProcess", Lang.tAssetsProcess);
            Add("SeekInterest", Lang.tSeekInterest);
            Add("BlackList", Lang.tBlackList);
            Add("NotConfrimPaidDate", Lang.tNotConfrimPaidDate);
            Add("RepeatedlyDelay", Lang.tRepeatedlyDelay);
        }
    }

    public class wCreditControlDtlStatus : StatusLst {

        public wCreditControlDtlStatus() {
            Add("*", " ");
            Add("ReceiveCall", Lang.tReceiveCall);
            Add("NoReceiveCall", Lang.tNoReceiveCall);
            Add("OtherPplReceiveCall", Lang.tOtherPplReceiveCall);
            Add("ReceiveNotStable", Lang.tReceiveNotStable);
            Add("CannotConnect", Lang.tCannotConnect);
            Add("EmptyNo", Lang.tEmptyNo);
            Add("ShutDown", Lang.tShutDown);
        }
    }

    public class wCreditControlDtlNullStatus : StatusLst {

        public wCreditControlDtlNullStatus() {
            Add("All", Lang.btnSelAll);
            Add("ReceiveCall", Lang.tReceiveCall);
            Add("NoReceiveCall", Lang.tNoReceiveCall);
            Add("OtherPplReceiveCall", Lang.tOtherPplReceiveCall);
            Add("ReceiveNotStable", Lang.tReceiveNotStable);
            Add("CannotConnect", Lang.tCannotConnect);
            Add("EmptyNo", Lang.tEmptyNo);
            Add("ShutDown", Lang.tShutDown);
        }
    }

    public class IOUTranConditionTypeOpt : StatusLst {

        public IOUTranConditionTypeOpt() {
            Add("NORMAL", DbLang.wConditionTypeNormal);
            Add("30DAY", DbLang.wConditionType30Day);
            //Add("30DAY", DbLang.wConditionType30Day);
            //Add("30DAY", DbLang.wConditionType30Day);
        }
    }

    public class eCreditTranURemark : StatusLst {

        public eCreditTranURemark() {
            Add("PAUSE", DbLang.wURemarkOptPause);
            Add("CIOU", DbLang.wURemarkOptCIOU);
            Add("PAUSE,CIOU", DbLang.wURemarkOptPause + ", " + DbLang.wURemarkOptCIOU);
        }
    }

    public class DateTimeYearOptionLst : StatusLst {

        public DateTimeYearOptionLst() {
            Add("1", Lang.txtDateTimePeriodOption);
            Add("2", Lang.txtDatePeriodOption);
            Add("3", Lang.txtDateOption);
            Add("4", Lang.txtYearMonthOption);
            Add("5", Lang.txtYearOption);
        }
    }

    public class WinLossPeriodLst : StatusLst {

        public WinLossPeriodLst() {
            Add("ALL", Lang.All);
            Add("WEEK", Lang.txtOneWeek);
            Add("MONTH", Lang.txtOneMonth);
            Add("YEAR", Lang.txtOneYear);
        }
    }

    public class OperateExternalPeriodLst : StatusLst {

        public OperateExternalPeriodLst() {
            Add("DAY", Lang.txtRptByDay);
            Add("WEEK", Lang.txtRptByWeek);
            Add("MONTH", Lang.txtRptByMonth);
        }
    }

    public class IOUBonusStatusLst : StatusLst {

        public IOUBonusStatusLst() {
            //Add("", Lang.All);
            Add("A", Lang.IOUBonusStatusA);
            Add("P", Lang.IOUBonusStatusP);
            Add("H", Lang.IOUBonusStatusH);
            Add("C", Lang.IOUBonusStatusC);
            Add("I", Lang.IOUBonusStatusI);
        }
    }

    public class TableStatusLst : StatusLst {

        public TableStatusLst() {
            Add("O", Lang.typeStatus_A);
            Add("C", Lang.global_btnStop);
        }
    }

    public class CounterType : StatusLst {

        public CounterType() {
            Add("A", "A");
            Add("B", "B");
        }
    }

    public class AuthIdentityLst : StatusLst {

        public AuthIdentityLst() {
            Add("AUTH", Lang.AuthIdentityAUTH);
            Add("OWNER", Lang.AuthIdentityOWNER);
            Add("BOSS", Lang.AuthIdentityBOSS);
            Add("STAFF", Lang.AuthIdentitySTAFF);
            Add("ASSISTANT", Lang.AuthIdentityASSISTANT);
            Add("FAMILY", Lang.AuthIdentityFAMILY);
            Add("PARTNER", Lang.AuthIdentityPARTNER);
            Add("CLIENT", Lang.AuthIdentityCLIENT);
            Add("WARRANTOR", Lang.AuthIdentityWARRANTOR);
            Add("MARKETNG", Lang.AuthIdentityMARKETING);
            Add("DIRECTOR", Lang.AuthIdentityDIRECTOR);
        }
    }

    public class SysLangLst : StatusLst {

        public SysLangLst() {
            Add("zh-TW", Lang.txtLangBig5);
            Add("en-US", Lang.txtLangEn);
        }
    }

    public class WithdrawOpOptLst : StatusLst {

        public WithdrawOpOptLst() {
            Add("W", DbLang.withdrawOpW);
            Add("T", DbLang.withdrawOpT);
            Add("R", DbLang.withdrawOpR);
        }
    }

    public class OperateGameStatus : StatusLst {

        public OperateGameStatus() {
            Add("1", Lang.txtStart);
            Add("2", Lang.txtStop);
            Add("3", Lang.txtCancel);
            Add("4", DbLang.wStatusOperateExit);
            Add("5", DbLang.wStatusOperateSettle);
        }
    }

    public class OperateStatusSMS : StatusLst {

        public OperateStatusSMS() {
            Add("0", DbLang.wStatusSMSOpt0);
            Add("1", DbLang.wStatusSMSOpt1);
            Add("2", DbLang.wStatusSMSOpt2);
            Add("3", DbLang.wStatusSMSOpt3);
        }
    }

    public class OperateInfoDetailLst : StatusLst {

        public OperateInfoDetailLst() {
            Add("0", Lang.All);
            Add("1", Lang.lblMainIntroduce);
            Add("2", Lang.lblOthersIntroduce);
        }
    }

    public class ForeignGameTypeLst : StatusLst {

        public ForeignGameTypeLst() {
            Add("CHECKIN", Lang.txtForeignCapitalCheckInType);
            Add("ROLLING", Lang.txtForeignCapitalRollingType);
            Add("CHECKIN_WL", Lang.txtForeignCapitalCheckIn_WLType);
        }
    }

    public class ForeignTranDtlInOutTypeLst : StatusLst {

        public ForeignTranDtlInOutTypeLst() {
            Add("EXP", Lang.txtForeignExpense);
            Add("CASH", Lang.txtForeignCashOut);
        }
    }

    public class TourTypeLst : StatusLst {

        public TourTypeLst() {
            Add("FOREIGN", Lang.txtForeignTour);
            Add("LOCAL", Lang.txtLocalTour);
        }
    }

    public class CrmAgentReportName : StatusLst {

        public CrmAgentReportName() {
            Add("", "");
            Add("rAgentWinLossTop20", Lang.rAgentWinLossTop20);
            Add("rSubstandardAgentCreditOver1M", Lang.rSubstandardAgentCreditOver1M);
            Add("rAgentCreditOver100KRollUnder1M", Lang.rAgentCreditOver100KRollUnder1M);
            Add("rAgentBookingProgressive", Lang.rAgentBookingProgressive);
            Add("rNoMarkerList", Lang.rNoMarkerList);
            Add("rLatest30DaysFirstMarkerAccount", Lang.rLatest30DaysFirstMarkerAccount);
            Add("rCreditAndRollingList", Lang.rCreditAndRollingList);
            Add("rFollowZZSAccount", Lang.rFollowZZSAccount);
            Add("rAgentCreditAmount", Lang.rAgentCreditAmount);
            Add("rNewAgentCreditRolling", Lang.rNewAgentCreditRolling);
            Add("rAgentChipBookMoreThanMarker", Lang.rAgentChipBookMoreThanMarker);
        }
    }

    public class SeasonOptionLst : StatusLst {

        public SeasonOptionLst() {
            Add("", "");
            Add("1", "1-3");
            Add("2", "4-6");
            Add("3", "7-9");
            Add("4", "10-12");
        }
    }

    public class ChipRtnMTypeLst : StatusLst {

        public ChipRtnMTypeLst() {
            Add("IOU", Lang.txtIOURecord);
            Add("CH", Lang.txtPersonal + Lang.txtIOURecord);
            Add("Y", Lang.txtOperateIOU);
            Add("F", Lang.txtForeignIOU);
        }
    }

    public class OperateTypeLst : StatusLst {

        public OperateTypeLst() {
            Add("", Lang.emptyString);
            Add("OP", Lang.GrpOperate);
            Add("EXOP", Lang.txtOperateExternal);
        }
    }

    public class MthEndSettleCurrCode : StatusLst {

        public MthEndSettleCurrCode() {
            Add("", "");
            Add("HKD", DbLang.wCurrCodeOptHKD);
            //Add("RMB", DbLang.wCurrCodeOptRMB);
        }
    }

    public class TableTypeLst : StatusLst {

        public TableTypeLst() {
            Add("", Lang.txtLocalTable);  // 本地枱
            // Add("HKD", Lang.txtHKDTable);
        }
    }

    public class CapitalRemarkTypeLst : StatusLst {

        public CapitalRemarkTypeLst() {
            Add("M", "M");
            Add("MM", "MM");
            Add("CMM", Lang.txtCapitalRemark_CMM);
            Add("SM", Lang.txtCapitalRemark_StoreM);
            Add("C", "C");
            Add("WC", "WC");
            Add("CC", Lang.txtCapitalRemark_CardC);
            Add("CA", Lang.txtCapitalRemark_Cash);
            Add("CH", Lang.txtCapitalRemark_Chip);
            Add("CCRD", Lang.txtCapitalRemark_CreditCard);
            Add("W", Lang.txtCapitalRemarkType_Work);
        }
    }

    public class LeaveRemarkTypeLst : StatusLst {

        public LeaveRemarkTypeLst() {
            Add("M", "M");
            Add("MM", "MM");
            Add("CMM", Lang.txtCapitalRemark_CMM);
            Add("OM", Lang.txtLeaveRemarkType_W);
            Add("WC", "WC");
            Add("CA", Lang.txtCapitalRemark_Cash);
            Add("CH", Lang.txtCapitalRemark_Chip);
            Add("W", Lang.txtCapitalRemarkType_Work);
            Add("NIL", Lang.emptyString);
        }
    }

    public class LeaveRemarkActionLst : StatusLst {

        public LeaveRemarkActionLst() {
            Add("R", Lang.btnLeaveRemarkReturn);
            Add("D", Lang.btnLeaveRemarkDeposit);
            Add("T", Lang.btnLeaveRemarkTake);
            Add("K", Lang.txtLeaveRemarkAction_K);
            Add("TIP", Lang.txtLeaveRemarkType_Tip);
        }
    }

    public class CustWinLossRemarkTypeLst : StatusLst {

        public CustWinLossRemarkTypeLst() {
            Add("LEAVE", "LeaveRemarkTypeLst");
            Add("CAPITAL", "CapitalRemarkTypeLst");
        }
    }

    public class RemittanceTransTypeLst : StatusLst {

        public RemittanceTransTypeLst() {
            Add("", Lang.All);
            Add("CS", DbLang.wRemittanceDeposit);
            Add("CR", DbLang.wRemittanceWithdraw);
        }
    }

    public class RoleLst : StatusLst {

        public RoleLst() {
            // foreach (object _role in RollsMary.Models.AcsShared.Roles) {
            //Add(_role.wRoleCd, _role.wTitle);
            // }
        }
    }

    //public class CreidtControlContactsType : StatusLst {
    //    public CreidtControlContactsType() {
    //        Add("METTING", Lang.txtMeeting);
    //        Add("PHONE", Lang.txtPhone);
    //    }
    //}

    public class AcsOpShared {

        public static double FloatMax {
            get {
                return 9999999999.9999;
            }
        }

        public static double FloatMin {
            get {
                return -9999999999.9999;
            }
        }
    }

    public enum CheckUserActionMode {
        NULL = 0,
        ActionCode = 1,
        CardCode = 2,
        ActionAndCardCode = 3
    }
}