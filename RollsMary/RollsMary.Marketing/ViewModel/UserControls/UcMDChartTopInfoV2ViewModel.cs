using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartTopInfoV2ViewModel : ViewModelBase {
        private GetMD_AgentDataAnalysis_V2Rt _rt;

        public event EventHandler OnTopbarPartClicked;

        private void LoadData(object sender, EventArgs e) {
            OnTopbarPartClicked?.Invoke(sender, e);
        }

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartTopInfoV2ViewModel>(TypeKey);
        }


        public UcMDChartTopInfoV2ViewModel() {
            __repository = new MarketingRepository();

        }
        private MarketingRepository __repository;
        private bool _isLoaded = false;

        #region getter and setter

        #region UI Binding Properties

        #region UserInfo
        private string _UserName;
        public string UserName {
            get { return _UserName; }
            set { Set(() => UserName, ref _UserName, value); }
        }

        private string _LeaderName;
        public string LeaderName {
            get { return _LeaderName; }
            set { Set(() => LeaderName, ref _LeaderName, value); }
        }

        private string _TeamName;
        public string TeamName {
            get { return _TeamName; }
            set { Set(() => TeamName, ref _TeamName, value); }
        }

        private int _TotalAgentCnt;
        public int TotalAgentCnt {
            get { return _TotalAgentCnt; }
            set { Set(() => TotalAgentCnt, ref _TotalAgentCnt, value); }
        }
        private int _ActiveCnt;
        public int ActiveCnt {
            get { return _ActiveCnt; }
            set { Set(() => ActiveCnt, ref _ActiveCnt, value); }
        }
        private int _BlackListCnt;
        public int BlackListCnt {
            get { return _BlackListCnt; }
            set { Set(() => BlackListCnt, ref _BlackListCnt, value); }
        }

        private int _InactiveCnt;
        public int InactiveCnt {
            get { return _InactiveCnt; }
            set { Set(() => InactiveCnt, ref _InactiveCnt, value); }
        }

        private int? _ManagerCnt;
        public int? ManagerCnt {
            get { return _ManagerCnt; }
            set { Set(() => ManagerCnt, ref _ManagerCnt, value); }
        }
        private int? _TeamCnt = 0;
        public int? TeamCnt {
            get { return _TeamCnt; }
            set { Set(() => TeamCnt, ref _TeamCnt, value); }
        }

        private int? _AgentGroup = 0;
        public int? AgentGroup {
            get { return _AgentGroup; }
            set { Set(() => AgentGroup, ref _AgentGroup, value); }
        }

        private int? _AgentGroupWithAgentCnt = 0;
        public int? AgentGroupWithAgentCnt {
            get { return _AgentGroupWithAgentCnt; }
            set { Set(() => AgentGroupWithAgentCnt, ref _AgentGroupWithAgentCnt, value); }
        }

        private int? _AgentGroupWithMemberCnt = 0;
        public int? AgentGroupWithMemberCnt {
            get { return _AgentGroupWithMemberCnt; }
            set { Set(() => AgentGroupWithMemberCnt, ref _AgentGroupWithMemberCnt, value); }
        }

        private int? _AgentGroupNewAgentCnt = 0;
        public int? AgentGroupNewAgentCnt {
            get { return _AgentGroupNewAgentCnt; }
            set { Set(() => AgentGroupNewAgentCnt, ref _AgentGroupNewAgentCnt, value); }
        }

        private int? _AgentGroupFlowAgentCnt = 0;
        public int? AgentGroupFlowAgentCnt {
            get { return _AgentGroupFlowAgentCnt; }
            set { Set(() => AgentGroupFlowAgentCnt, ref _AgentGroupFlowAgentCnt, value); }
        }

        private int? _PlayerGroup = 0;
        public int? PlayerGroup {
            get { return _PlayerGroup; }
            set { Set(() => PlayerGroup, ref _PlayerGroup, value); }
        }

        private int? _PlayerGroupWithAgentCnt = 0;
        public int? PlayerGroupWithAgentCnt {
            get { return _PlayerGroupWithAgentCnt; }
            set { Set(() => PlayerGroupWithAgentCnt, ref _PlayerGroupWithAgentCnt, value); }
        }

        private int? _PlayerGroupWithMemberCnt = 0;
        public int? PlayerGroupWithMemberCnt {
            get { return _PlayerGroupWithMemberCnt; }
            set { Set(() => PlayerGroupWithMemberCnt, ref _PlayerGroupWithMemberCnt, value); }
        }

        private int? _PlayerGroupNewAgentCnt = 0;
        public int? PlayerGroupNewAgentCnt {
            get { return _PlayerGroupNewAgentCnt; }
            set { Set(() => PlayerGroupNewAgentCnt, ref _PlayerGroupNewAgentCnt, value); }
        }

        private int? _PlayerGroupFlowAgentCnt = 0;
        public int? PlayerGroupFlowAgentCnt {
            get { return _PlayerGroupFlowAgentCnt; }
            set { Set(() => PlayerGroupFlowAgentCnt, ref _PlayerGroupFlowAgentCnt, value); }
        }

        private string _wIOURtnRatio = "0%";
        public string wIOURtnRatio {
            get { return _wIOURtnRatio; }
            set { Set(() => wIOURtnRatio, ref _wIOURtnRatio, value); }
        }

        private int? _wMeeting_Complete = 0;
        public int? wMeeting_Complete {
            get { return _wMeeting_Complete; }
            set { Set(() => wMeeting_Complete, ref _wMeeting_Complete, value); }
        }

        private int? _wMeeting_Incomplete = 0;
        public int? wMeeting_Incomplete {
            get { return _wMeeting_Incomplete; }
            set { Set(() => wMeeting_Incomplete, ref _wMeeting_Incomplete, value); }
        }

        private int? _wDinner_Complete = 0;
        public int? wDinner_Complete {
            get { return _wDinner_Complete; }
            set { Set(() => wDinner_Complete, ref _wDinner_Complete, value); }
        }

        private int? _wDinner_Incomplete = 0;
        public int? wDinner_Incomplete {
            get { return _wDinner_Incomplete; }
            set { Set(() => wDinner_Incomplete, ref _wDinner_Incomplete, value); }
        }

        private int? _wExcelPerformance_Complete = 0;
        public int? wExcelPerformance_Complete {
            get { return _wExcelPerformance_Complete; }
            set { Set(() => wExcelPerformance_Complete, ref _wExcelPerformance_Complete, value); }
        }

        private int? _wExcelPerformance_Incomplete = 0;
        public int? wExcelPerformance_Incomplete {
            get { return _wExcelPerformance_Incomplete; }
            set { Set(() => wExcelPerformance_Incomplete, ref _wExcelPerformance_Incomplete, value); }
        }

        private int? _wNotStandard_Complete = 0;
        public int? wNotStandard_Complete {
            get { return _wNotStandard_Complete; }
            set { Set(() => wNotStandard_Complete, ref _wNotStandard_Complete, value); }
        }

        private int? _wNotStandard_Incomplete = 0;
        public int? wNotStandard_Incomplete {
            get { return _wNotStandard_Incomplete; }
            set { Set(() => wNotStandard_Incomplete, ref _wNotStandard_Incomplete, value); }
        }

        private int? _wAppointDinner_Complete = 0;
        public int? wAppointDinner_Complete {
            get { return _wAppointDinner_Complete; }
            set { Set(() => wAppointDinner_Complete, ref _wAppointDinner_Complete, value); }
        }

        private int? _wAppointDinner_Incomplete = 0;
        public int? wAppointDinner_Incomplete {
            get { return _wAppointDinner_Incomplete; }
            set { Set(() => wAppointDinner_Incomplete, ref _wAppointDinner_Incomplete, value); }
        }

        private decimal? _wCurYearMthReturnComm = 0;
        public decimal? wCurYearMthReturnComm {
            get { return _wCurYearMthReturnComm; }
            set { Set(() => wCurYearMthReturnComm, ref _wCurYearMthReturnComm, value); }
        }

        private decimal? _wOutstandingComm = 0;
        public decimal? wOutstandingComm {
            get { return _wOutstandingComm; }
            set { Set(() => wOutstandingComm, ref _wOutstandingComm, value); }
        }


        #endregion

        #region Agent
        private int _NewAgentCnt;
        public int NewAgentCnt {
            get { return _NewAgentCnt; }
            set { Set(() => NewAgentCnt, ref _NewAgentCnt, value); }
        }

        private int _NewRemoveAgentCnt;
        public int NewRemoveAgentCnt {
            get { return _NewRemoveAgentCnt; }
            set { Set(() => NewRemoveAgentCnt, ref _NewRemoveAgentCnt, value); }
        }

        private int _FlowAgentCnt;
        public int FlowAgentCnt {
            get { return _FlowAgentCnt; }
            set { Set(() => FlowAgentCnt, ref _FlowAgentCnt, value); }
        }
        #endregion

        #region Achieve
        private decimal _TotalAchieve;
        public decimal TotalAchieve {
            get { return _TotalAchieve; }
            set { Set(() => TotalAchieve, ref _TotalAchieve, value); }
        }

        private decimal _TotalRollingOperate;
        public decimal TotalRollingOperate {
            get { return _TotalRollingOperate; }
            set { Set(() => TotalRollingOperate, ref _TotalRollingOperate, value); }
        }

        private decimal _TotalRollingCNY;
        public decimal TotalRollingCNY {
            get { return _TotalRollingCNY; }
            set { Set(() => TotalRollingCNY, ref _TotalRollingCNY, value); }
        }

        private decimal _TotalRollingCash;
        public decimal TotalRollingCash {
            get { return _TotalRollingCash; }
            set { Set(() => TotalRollingCash, ref _TotalRollingCash, value); }
        }

        private decimal _TotalRollingMarker;
        public decimal TotalRollingMarker {
            get { return _TotalRollingMarker; }
            set { Set(() => TotalRollingMarker, ref _TotalRollingMarker, value); }
        }

        private decimal _TotalRollingTel;
        public decimal TotalRollingTel {
            get { return _TotalRollingTel; }
            set { Set(() => TotalRollingTel, ref _TotalRollingTel, value); }
        }
        #endregion

        #region Contact
        private decimal _ContactCnt;
        public decimal ContactCnt {
            get { return _ContactCnt; }
            set { Set(() => ContactCnt, ref _ContactCnt, value); }
        }

        private decimal _ValidInPlaceContactCnt;
        public decimal ValidInPlaceContactCnt {
            get { return _ValidInPlaceContactCnt; }
            set { Set(() => ValidInPlaceContactCnt, ref _ValidInPlaceContactCnt, value); }
        }

        private decimal _InvalidInPlaceContactCnt;
        public decimal InvalidInPlaceContactCnt {
            get { return _InvalidInPlaceContactCnt; }
            set { Set(() => InvalidInPlaceContactCnt, ref _InvalidInPlaceContactCnt, value); }
        }

        private decimal _TotalDinnerCnt;
        public decimal TotalDinnerCnt {
            get { return _TotalDinnerCnt; }
            set { Set(() => TotalDinnerCnt, ref _TotalDinnerCnt, value); }
        }

        private decimal _TotalDatingCnt;
        public decimal TotalDatingCnt {
            get { return _TotalDatingCnt; }
            set { Set(() => TotalDatingCnt, ref _TotalDatingCnt, value); }
        }

        private decimal _TotalEntertainCnt;
        public decimal TotalEntertainCnt {
            get { return _TotalEntertainCnt; }
            set { Set(() => TotalEntertainCnt, ref _TotalEntertainCnt, value); }
        }
        #endregion

        #region Place
        private decimal _PlaceInAgentCustCnt;
        public decimal PlaceInAgentCustCnt {
            get { return _PlaceInAgentCustCnt; }
            set { Set(() => PlaceInAgentCustCnt, ref _PlaceInAgentCustCnt, value); }
        }

        private decimal _Active;
        public decimal Active {
            get { return _Active; }
            set { Set(() => Active, ref _Active, value); }
        }

        private decimal _Inactive;
        public decimal Inactive {
            get { return _Inactive; }
            set { Set(() => Inactive, ref _Inactive, value); }
        }

        private decimal _PlaceInRate;
        public decimal PlaceInRate {
            get { return _PlaceInRate; }
            set { Set(() => PlaceInRate, ref _PlaceInRate, value); }
        }
        #endregion

        #region Marker
        private decimal _TotalReturnMarker;
        public decimal TotalReturnMarker {
            get { return _TotalReturnMarker; }
            set { Set(() => TotalReturnMarker, ref _TotalReturnMarker, value); }
        }

        private decimal _TotalPendingreditAmtHKD;
        public decimal TotalPendingreditAmtHKD {
            get { return _TotalPendingreditAmtHKD; }
            set { Set(() => TotalPendingreditAmtHKD, ref _TotalPendingreditAmtHKD, value); }
        }

        private decimal _TotalMarkerAmtHKD;
        public decimal TotalMarkerAmtHKD {
            get { return _TotalMarkerAmtHKD; }
            set { Set(() => TotalMarkerAmtHKD, ref _TotalMarkerAmtHKD, value); }
        }

        private decimal _TotalOverdueMarkerAmtHKD;
        public decimal TotalOverdueMarkerAmtHKD {
            get { return _TotalOverdueMarkerAmtHKD; }
            set { Set(() => TotalOverdueMarkerAmtHKD, ref _TotalOverdueMarkerAmtHKD, value); }
        }

        private decimal _TotalNonOverdueMarkerAmtHKD;
        public decimal TotalNonOverdueMarkerAmtHKD {
            get { return _TotalNonOverdueMarkerAmtHKD; }
            set { Set(() => TotalNonOverdueMarkerAmtHKD, ref _TotalNonOverdueMarkerAmtHKD, value); }
        }

        #endregion

        #region KPI


        private bool _IsMember = false;
        public bool IsMember {
            get { return _IsMember; }
            set {
                Set(() => IsMember, ref _IsMember, value);
            }
        }

        private string _wStandardTitle = "";
        public string wStandardTitle {
            get { return _wStandardTitle; }
            set {
                Set(() => wStandardTitle, ref _wStandardTitle, value);
            }
        }

        private decimal _KpiArea;
        public decimal KpiArea {
            get { return _KpiArea; }
            set {
                Set(() => KpiArea, ref _KpiArea, value);
                if (value != null)
                    KpiAreaColor = KPIToColor(value);
            }
        }
        private Brush _KpiAreaColor;
        public Brush KpiAreaColor {
            get { return _KpiAreaColor; }
            set { Set(() => KpiAreaColor, ref _KpiAreaColor, value); }
        }

        private decimal _KpiProduct;
        public decimal KpiProduct {
            get { return _KpiProduct; }
            set {
                Set(() => KpiProduct, ref _KpiProduct, value);
                if (value != null)
                    KpiProductColor = KPIToColor(value);
            }
        }
        public Brush _KpiProductColor;
        public Brush KpiProductColor {
            get { return _KpiProductColor; }
            set { Set(() => KpiProductColor, ref _KpiProductColor, value); }
        }

        private decimal _KpiOnDuty;
        public decimal KpiOnDuty {
            get { return _KpiOnDuty; }
            set {
                Set(() => KpiOnDuty, ref _KpiOnDuty, value);
                if (value != null)
                    KpiOnDutyColor = KPIToColor(value);
            }
        }
        private Brush _KpiOnDutyColor;
        public Brush KpiOnDutyColor {
            get { return _KpiOnDutyColor; }
            set { Set(() => KpiOnDutyColor, ref _KpiOnDutyColor, value); }
        }

        private decimal _KpiInPlace;
        public decimal KpiInPlace {
            get { return _KpiInPlace; }
            set {
                Set(() => KpiInPlace, ref _KpiInPlace, value);
                if (value != null)
                    KpiInPlaceColor = KPIToColor(value);
            }
        }
        private Brush _KpiInPlaceColor;
        public Brush KpiInPlaceColor {
            get { return _KpiInPlaceColor; }
            set { Set(() => KpiInPlaceColor, ref _KpiInPlaceColor, value); }
        }

        private decimal _KpiTotal;
        public decimal KpiTotal {
            get { return _KpiTotal; }
            set {
                Set(() => KpiTotal, ref _KpiTotal, value);
                if (value != null)
                    KpiTotalColor = KPIToColor(value);
            }
        }
        private Brush _KpiTotalColor;
        public Brush KpiTotalColor {
            get { return _KpiTotalColor; }
            set { Set(() => KpiTotalColor, ref _KpiTotalColor, value); }
        }

        private decimal _KpiBouns;
        public decimal KpiBouns {
            get { return _KpiBouns; }
            set {
                Set(() => KpiBouns, ref _KpiBouns, value);
                if (value != null)
                    KpiBounsColor = KPIToColor(value);
            }
        }
        private Brush _KpiBounsColor;
        public Brush KpiBounsColor {
            get { return _KpiBounsColor; }
            set { Set(() => KpiBounsColor, ref _KpiBounsColor, value); }
        }

        private decimal _KpiBookingRatio;
        public decimal KpiBookingRatio {
            get { return _KpiBookingRatio; }
            set {
                Set(() => KpiBookingRatio, ref _KpiBookingRatio, value);
                if (value != null)
                    KpiBookingRatioColor = KPIToColor(value);
            }
        }
        private Brush _KpiBookingRatioColor;
        public Brush KpiBookingRatioColor {
            get { return _KpiBookingRatioColor; }
            set { Set(() => KpiBookingRatioColor, ref _KpiBookingRatioColor, value); }
        }


        private decimal? _KpiNewMarkerAgent;
        public decimal? KpiNewMarkerAgent {
            get { return _KpiNewMarkerAgent; }
            set {
                Set(() => KpiNewMarkerAgent, ref _KpiNewMarkerAgent, value);
                if (value != null)
                    KpiNewMarkerAgentColor = KPIToColor(value.Value);
            }
        }
        private Brush _KpiNewMarkerAgentColor;
        public Brush KpiNewMarkerAgentColor {
            get { return _KpiNewMarkerAgentColor; }
            set { Set(() => KpiNewMarkerAgentColor, ref _KpiNewMarkerAgentColor, value); }
        }

        public Brush KPIToColor(decimal score) {
            if (score < 75)
                return new SolidColorBrush((Color)ColorConverter.ConvertFromString("#CE5263"));// 低於標準 顏色
            else if (score < 100)
                return new SolidColorBrush((Color)ColorConverter.ConvertFromString("#ffbe54"));// 標準 顏色
            else
                return new SolidColorBrush((Color)ColorConverter.ConvertFromString("#84f2cb"));// 高於標準、完美、爆數 顏色
        }

        private bool _IsShowBookingBtn = true;
        public bool IsShowBookingBtn {
            get { return _IsShowBookingBtn; }
            set { Set(() => IsShowBookingBtn, ref _IsShowBookingBtn, value); }
        }

        #endregion

        #endregion

        private DateTime __loadDateTime;
        public DateTime LoadDateTime {
            get { return __loadDateTime; }
            set { Set(() => LoadDateTime, ref __loadDateTime, value); }
        }

        private UcDateViewModel __UcDateVM = null;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = false;
                    __UcDateVM.IsShowTime = false;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = true;
                    __UcDateVM.IsShowDateText = false;
                    //__UcDateVM.wYearMth = LoginInfo.wPlaceDate.Value.ToString("yyyyMM");
                }
                return __UcDateVM;
            }
        }

        private string _pYearMth;
        public string pYearMth {
            get { return _pYearMth; }
            set { Set(() => pYearMth, ref _pYearMth, value); }
        }

        private long _usrID = LoginInfo.wUserRid ?? 0;
        public long UsrID { get { return _usrID; } set { Set(() => UsrID, ref _usrID, value); } }

        // 代理組 : 已回M轉碼數(億), TOTAL_ROLLING_RETURNM; 玩家組 : 總轉碼數(億) M+現, TOTAL_ROLLING_MARKER;
        private string _TargetRollingMarkerTips;
        public string TargetRollingMarkerTips {
            get { return _TargetRollingMarkerTips; }
            set { Set(() => TargetRollingMarkerTips, ref _TargetRollingMarkerTips, value); }
        }

        private string _TargetRollingCashTips;
        public string TargetRollingCashTips {
            get { return _TargetRollingCashTips; }
            set { Set(() => TargetRollingCashTips, ref _TargetRollingCashTips, value); }
        }

        private string _TargetRollingOperateTips;
        public string TargetRollingOperateTips {
            get { return _TargetRollingOperateTips; }
            set { Set(() => TargetRollingOperateTips, ref _TargetRollingOperateTips, value); }
        }

        private string _TargetRollingCNYTips;
        public string TargetRollingCNYTips {
            get { return _TargetRollingCNYTips; }
            set { Set(() => TargetRollingCNYTips, ref _TargetRollingCNYTips, value); }
        }

        private string _TargetRetentionRatioTips;
        public string TargetRetentionRatioTips {
            get { return _TargetRetentionRatioTips; }
            set { Set(() => TargetRetentionRatioTips, ref _TargetRetentionRatioTips, value); }
        }

        private string _TargetRollingMultipleTips;
        public string TargetRollingMultipleTips {
            get { return _TargetRollingMultipleTips; }
            set { Set(() => TargetRollingMultipleTips, ref _TargetRollingMultipleTips, value); }
        }

        private string _TargetBookingAgentRatioTips;
        public string TargetBookingAgentRatioTips {
            get { return _TargetBookingAgentRatioTips; }
            set { Set(() => TargetBookingAgentRatioTips, ref _TargetBookingAgentRatioTips, value); }
        }

        private string _TargetTotalOverSeaRollingTips;
        public string TargetTotalOverSeaRollingTips {
            get { return _TargetTotalOverSeaRollingTips; }
            set { Set(() => TargetTotalOverSeaRollingTips, ref _TargetTotalOverSeaRollingTips, value); }
        }

        private string _TargetTotalForeignTourCntTips;
        public string TargetTotalForeignTourCntTips {
            get { return _TargetTotalForeignTourCntTips; }
            set { Set(() => TargetTotalForeignTourCntTips, ref _TargetTotalForeignTourCntTips, value); }
        }

        private string _TargetCurrentMonthNewAgentCntTips;
        public string TargetCurrentMonthNewAgentCntTips {
            get { return _TargetCurrentMonthNewAgentCntTips; }
            set { Set(() => TargetCurrentMonthNewAgentCntTips, ref _TargetCurrentMonthNewAgentCntTips, value); }
        }

        private string _TargetCurrentMonthNewAgentRollingTips;
        public string TargetCurrentMonthNewAgentRollingTips {
            get { return _TargetCurrentMonthNewAgentRollingTips; }
            set { Set(() => TargetCurrentMonthNewAgentRollingTips, ref _TargetCurrentMonthNewAgentRollingTips, value); }
        }

        private string _TargetCurrentMonthNewMarkerAgentCntTips;
        public string TargetCurrentMonthNewMarkerAgentCntTips {
            get { return _TargetCurrentMonthNewMarkerAgentCntTips; }
            set { Set(() => TargetCurrentMonthNewMarkerAgentCntTips, ref _TargetCurrentMonthNewMarkerAgentCntTips, value); }
        }

        private bool _IsNotMeetTarget_Marker = false;
        public bool IsNotMeetTarget_Marker {
            get { return _IsNotMeetTarget_Marker; }
            set { Set(() => IsNotMeetTarget_Marker, ref _IsNotMeetTarget_Marker, value); }
        }

        private bool _IsNotMeetTarget_Cash = false;
        public bool IsNotMeetTarget_Cash {
            get { return _IsNotMeetTarget_Cash; }
            set { Set(() => IsNotMeetTarget_Cash, ref _IsNotMeetTarget_Cash, value); }
        }

        private bool _IsNotMeetTarget_CNY = false;
        public bool IsNotMeetTarget_CNY {
            get { return _IsNotMeetTarget_CNY; }
            set { Set(() => IsNotMeetTarget_CNY, ref _IsNotMeetTarget_CNY, value); }
        }

        private bool _IsPlusBouns = false;
        public bool IsPlusBouns {
            get { return _IsPlusBouns; }
            set { Set(() => IsPlusBouns, ref _IsPlusBouns, value); }
        }


        private bool _IsNotMeetTarget_Operate = false;
        public bool IsNotMeetTarget_Operate {
            get { return _IsNotMeetTarget_Operate; }
            set { Set(() => IsNotMeetTarget_Operate, ref _IsNotMeetTarget_Operate, value); }
        }

        private bool _IsNotMeetTargetRetentionRatio = false;
        public bool IsNotMeetTargetRetentionRatio {
            get { return _IsNotMeetTargetRetentionRatio; }
            set { Set(() => IsNotMeetTargetRetentionRatio, ref _IsNotMeetTargetRetentionRatio, value); }
        }

        private bool _IsNotMeetTargetRollingMultiple = false;
        public bool IsNotMeetTargetRollingMultiple {
            get { return _IsNotMeetTargetRollingMultiple; }
            set { Set(() => IsNotMeetTargetRollingMultiple, ref _IsNotMeetTargetRollingMultiple, value); }
        }

        private bool _IsNotMeetTargetBookingAgentRatio = false;
        public bool IsNotMeetTargetBookingAgentRatio {
            get { return _IsNotMeetTargetBookingAgentRatio; }
            set { Set(() => IsNotMeetTargetBookingAgentRatio, ref _IsNotMeetTargetBookingAgentRatio, value); }
        }

        private bool _IsNotMeetTargetTotalOverSeaRolling = false;
        public bool IsNotMeetTargetTotalOverSeaRolling {
            get { return _IsNotMeetTargetTotalOverSeaRolling; }
            set { Set(() => IsNotMeetTargetTotalOverSeaRolling, ref _IsNotMeetTargetTotalOverSeaRolling, value); }
        }

        private bool _IsNotMeetTargetTotalForeignTourCnt = false;
        public bool IsNotMeetTargetTotalForeignTourCnt {
            get { return _IsNotMeetTargetTotalForeignTourCnt; }
            set { Set(() => IsNotMeetTargetTotalForeignTourCnt, ref _IsNotMeetTargetTotalForeignTourCnt, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewAgentCnt = false;
        public bool IsNotMeetTargetCurrentMonthNewAgentCnt {
            get { return _IsNotMeetTargetCurrentMonthNewAgentCnt; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewAgentCnt, ref _IsNotMeetTargetCurrentMonthNewAgentCnt, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewAgentRolling = false;
        public bool IsNotMeetTargetCurrentMonthNewAgentRolling {
            get { return _IsNotMeetTargetCurrentMonthNewAgentRolling; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewAgentRolling, ref _IsNotMeetTargetCurrentMonthNewAgentRolling, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt = false;
        public bool IsNotMeetTargetCurrentMonthNewMarkerAgentCnt {
            get { return _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewMarkerAgentCnt, ref _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt, value); }
        }

        // Agent Team / Player Team
        public bool IsAgentTeam {
            get { return TeamGroupID == "AGENT"; }
        }

        private decimal _wRecWidth = 0;
        public decimal wRecWidth {
            get { return _wRecWidth; }
            set { Set(() => wRecWidth, ref _wRecWidth, value); }
        }

        private string _wRecColor;
        public string wRecColor {
            get { return _wRecColor; }
            set { Set(() => wRecColor, ref _wRecColor, value); }
        }

        //private string _wGoalPercent_TargetLeft = "0%";
        //public string wGoalPercent_TargetLeft {
        //    get { return _wGoalPercent_TargetLeft; }
        //    set { Set(() => wGoalPercent_TargetLeft, ref _wGoalPercent_TargetLeft, value); }
        //}

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }

        private string __teamGroupID;

        public string TeamGroupID {
            get { return __teamGroupID; }
            set { Set(() => TeamGroupID, ref __teamGroupID, value); RaisePropertyChanged("IsAgentTeam"); }
        }

        private long __teamRID;
        public long TeamRID {
            get { return __teamRID; }
            set { Set(() => TeamRID, ref __teamRID, value); }
        }

        private List<CircleItem> __LocationCircleItemList;
        public List<CircleItem> LocationCircleItemList {
            get { return __LocationCircleItemList; }
            set {
                Set(() => LocationCircleItemList, ref __LocationCircleItemList, value);
            }
        }

        private List<CircleItem> __ProductCircleItemList;
        public List<CircleItem> ProductCircleItemList {
            get { return __ProductCircleItemList; }
            set {
                Set(() => ProductCircleItemList, ref __ProductCircleItemList, value);
            }
        }

        private ICommand _selectTotalAgentCntCommand;
        public ICommand SelectTotalAgentCntCommand {
            get {
                if (_selectTotalAgentCntCommand == null) {
                    _selectTotalAgentCntCommand = new RelayCommand(() => OnSelectTotalAgentCntCommand());
                }
                return _selectTotalAgentCntCommand;
            }
        }

        private ICommand _selectTmpNewAgentCntCommand;
        public ICommand SelectTmpNewAgentCntCommand {
            get {
                if (_selectTmpNewAgentCntCommand == null) {
                    _selectTmpNewAgentCntCommand = new RelayCommand(() => OnSelectTmpNewAgentCntCommand());
                }
                return _selectTmpNewAgentCntCommand;
            }
        }

        private ICommand _selectNewRemoveAgentCntCommand;
        public ICommand SelectNewRemoveAgentCntCommand {
            get {
                if (_selectNewRemoveAgentCntCommand == null) {
                    _selectNewRemoveAgentCntCommand = new RelayCommand(() => OnSelectNewRemoveAgentCntCommand());
                }
                return _selectNewRemoveAgentCntCommand;
            }
        }

        private ICommand _selectRankCommand;
        public ICommand SelectRankCommand {
            get {
                if (_selectRankCommand == null) {
                    _selectRankCommand = new RelayCommand(() => OnSelectRankCommand());
                }
                return _selectRankCommand;
            }
        }

        private ICommand _selectGroupTabCommand;
        public ICommand SelectGroupTabCommand {
            get {
                if (_selectGroupTabCommand == null) {
                    _selectGroupTabCommand = new RelayCommand<string>((type) => OnSelectGroupTabCommand(type));
                }
                return _selectGroupTabCommand;
            }
        }

        //private ICommand _selectTeamLstCommand;
        //public ICommand SelectTeamLstCommand {
        //    get {
        //        if (_selectTeamLstCommand == null) {
        //            _selectTeamLstCommand = new RelayCommand(() => OnSelectTeamLstCommand());
        //        }
        //        return _selectTeamLstCommand;
        //    }
        //}

        //private ICommand _PopUpMDCustomerTargetCommand;
        //public ICommand PopUpMDCustomerTargetCommand {
        //    get {
        //        if (_PopUpMDCustomerTargetCommand == null) {
        //            _PopUpMDCustomerTargetCommand = new RelayCommand(() => OnPopUpMDCustomerTargetCommand());
        //        }
        //        return _PopUpMDCustomerTargetCommand;
        //    }
        //}

        private string _goalPercent;
        public string GoalPercent {
            get { return _goalPercent; }
            set { Set(() => GoalPercent, ref _goalPercent, value); }
        }

        private string _New_CreditAmt;
        public string New_CreditAmt {
            get { return _New_CreditAmt; }
            set { Set(() => New_CreditAmt, ref _New_CreditAmt, value); }
        }

        private int _New_CreditCnt;
        public int New_CreditCnt {
            get { return _New_CreditCnt; }
            set { Set(() => New_CreditCnt, ref _New_CreditCnt, value); }
        }

        private string _TotalCreditAmt;
        public string TotalCreditAmt {
            get { return _TotalCreditAmt; }
            set { Set(() => TotalCreditAmt, ref _TotalCreditAmt, value); }
        }

        private int _TotalCreditCnt;
        public int TotalCreditCnt {
            get { return _TotalCreditCnt; }
            set { Set(() => TotalCreditCnt, ref _TotalCreditCnt, value); }
        }

        private string _OverRatio;
        public string OverRatio {
            get { return _OverRatio; }
            set { Set(() => OverRatio, ref _OverRatio, value); }
        }

        private int _OverRatioCnt;
        public int OverRatioCnt {
            get { return _OverRatioCnt; }
            set { Set(() => OverRatioCnt, ref _OverRatioCnt, value); }
        }

        private bool _IsAchieveBusy = false;
        public bool IsAchieveBusy {
            get { return _IsAchieveBusy; }
            set { Set(() => IsAchieveBusy, ref _IsAchieveBusy, value); }
        }
        private bool _UserBusy = false;
        public bool UserBusy {
            get { return _UserBusy; }
            set { Set(() => UserBusy, ref _UserBusy, value); }
        }
        private bool _ManagerBusy = false;
        public bool ManagerBusy {
            get { return _ManagerBusy; }
            set { Set(() => ManagerBusy, ref _ManagerBusy, value); }
        }
        private bool _Manager2Busy = false;
        public bool Manager2Busy {
            get { return _Manager2Busy; }
            set { Set(() => Manager2Busy, ref _Manager2Busy, value); }
        }
        private bool _MarkerBusy = false;
        public bool MarkerBusy {
            get { return _MarkerBusy; }
            set { Set(() => MarkerBusy, ref _MarkerBusy, value); }
        }
        private bool _AgentBusy = false;
        public bool AgentBusy {
            get { return _AgentBusy; }
            set { Set(() => AgentBusy, ref _AgentBusy, value); }
        }
        private bool _PlaceBusy = false;
        public bool PlaceBusy {
            get { return _PlaceBusy; }
            set { Set(() => PlaceBusy, ref _PlaceBusy, value); }
        }
        private bool _ContactBusy = false;
        public bool ContactBusy {
            get { return _ContactBusy; }
            set { Set(() => ContactBusy, ref _ContactBusy, value); }
        }
        private bool _KPIRankBusy = false;
        public bool KPIRankBusy {
            get { return _KPIRankBusy; }
            set { Set(() => KPIRankBusy, ref _KPIRankBusy, value); }
        }
        private bool _MeetingBusy = false;
        public bool MeetingBusy {
            get { return _MeetingBusy; }
            set { Set(() => MeetingBusy, ref _MeetingBusy, value); }
        }

        private bool _DinningBusy = false;
        public bool DinningBusy {
            get { return _DinningBusy; }
            set { Set(() => DinningBusy, ref _DinningBusy, value); }
        }

        private bool _ManageContactBusy = false;
        public bool ManageContactBusy {
            get { return _ManageContactBusy; }
            set { Set(() => ManageContactBusy, ref _ManageContactBusy, value); }
        }

        private bool _ReturnMCommBusy = false;
        public bool ReturnMCommBusy {
            get { return _ReturnMCommBusy; }
            set { Set(() => ReturnMCommBusy, ref _ReturnMCommBusy, value); }
        }

        private bool _AppointDinnerBusy = false;
        public bool AppointDinnerBusy {
            get { return _AppointDinnerBusy; }
            set { Set(() => AppointDinnerBusy, ref _AppointDinnerBusy, value); }
        }

        #endregion

        private async void LoadAchieve() {
            try {
                this.IsAchieveBusy = true;

                var achieveLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_AchieveAsync(_rt);
                TotalRollingOperate = TotalRollingCNY = TotalRollingCash = TotalRollingMarker = TotalRollingTel = decimal.Zero;

                TotalAchieve = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalAchieve.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0;
                if (TotalAchieve != 0) {
                    TotalRollingOperate = ((achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingOperate.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0) / TotalAchieve) * 100;
                    TotalRollingCNY = ((achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingCNY.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0) / TotalAchieve) * 100;
                    TotalRollingCash = ((achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingCash.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0) / TotalAchieve) * 100;
                    TotalRollingMarker = ((achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingMarker.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0) / TotalAchieve) * 100;
                    TotalRollingTel = ((achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingTel.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0) / TotalAchieve) * 100;
                }
                decimal circleDiameter = 38;
                decimal circleFontSize = 12;
                string circleBackGroundColor = "White";
                string circleTextColor = "#8f3c46";
                string circleColor = "#d6bbbe";

                List<CircleItem> tmpProductLst = new List<CircleItem>();
                List<CircleItem> tmpLocationLst = new List<CircleItem>();

                foreach (var item in achieveLst.wLst.Where(x => x.wGroupCode.ToUpper().StartsWith("TOTALROLLING"))) {
                    if (item.wGroupAmtHKD > 0) {
                        circleTextColor = "#0f8457";
                        circleColor = "#84f2cb";
                    } else {
                        circleTextColor = "#8f3c46";
                        circleColor = "#d6bbbe";
                    }
                    if (item.wGroupCode != "TotalRollingCash" && item.wGroupCode != "TotalRollingMarker")
                        tmpProductLst.Add(new CircleItem() {
                            CircleHeight = circleDiameter,
                            CircleWidth = circleDiameter,
                            CircleFontSize = circleFontSize,
                            CircleBackGroundColor = circleBackGroundColor,
                            CircleText = item.wGroupName,
                            CircleTextColor = circleTextColor,
                            CircleColor = circleColor,
                            CircleCode = item.wGroupCode
                        });
                }

                foreach (MDChartLocationSummaryType _item in Enum.GetValues(typeof(MDChartLocationSummaryType))) {
                    if (_item == MDChartLocationSummaryType.None)
                        continue;

                    string _itemName = Utils.GetLangByKey("txt" + _item.ToString());
                    circleTextColor = "#8f3c46";
                    circleColor = "#d6bbbe";
                    if (achieveLst.wLst.Any(x => x.wGroupName == _itemName)) {
                        if (achieveLst.wLst.FirstOrDefault(x => x.wGroupName == _itemName)?.wGroupAmtHKD > 0) {
                            circleTextColor = "#0f8457";
                            circleColor = "#84f2cb";
                        }
                    }
                    tmpLocationLst.Add(new CircleItem() {
                        CircleHeight = circleDiameter,
                        CircleWidth = circleDiameter,
                        CircleFontSize = circleFontSize,
                        CircleBackGroundColor = circleBackGroundColor,
                        CircleText = _itemName,
                        CircleTextColor = circleTextColor,
                        CircleColor = circleColor,
                        CircleCode = MDChartGroupType.Location.ToString() + _item.ToString()
                    });
                }

                ProductCircleItemList = tmpProductLst;
                LocationCircleItemList = tmpLocationLst;

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsAchieveBusy = false;
            }
        }

        private async void LoadUserInfo() {
            try {
                this.UserBusy = true;
                var userInfoLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_UserInfoAsync(_rt);
                UserName = userInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.UserName.ToString()).Select(x => x.wGroupName).FirstOrDefault();
                LeaderName = userInfoLst.wLst.Where(x => x.wGroupType == "LeaderName").Select(x => x.wGroupName).FirstOrDefault();
                TeamName = userInfoLst.wLst.Where(x => x.wGroupType == "TeamName").Select(x => x.wGroupName).FirstOrDefault();
                TotalAgentCnt = (int)(userInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                ActiveCnt = (int)(userInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.ActiveCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                BlackListCnt = (int)(userInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.BlackListCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                InactiveCnt = (int)(userInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.InactiveCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.UserBusy = false;
            }
        }

        private async void LoadMangerInfo() {
            try {
                this.UserBusy = true;
                var ManageInfoLst = await __repository.GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoAsync(_rt);
                ManagerCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.ManagerCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                TeamCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TeamCnt.ToString()).Select(x => x.wGroupAgentCnt + x.wGroupOtherCnt).FirstOrDefault() ?? 0;
                TotalAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                ActiveCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.ActiveCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                BlackListCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.BlackListCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                InactiveCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.InactiveCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                if (ManageInfoLst.wLst.Where(x => x.wGroupType == "AgentGroup").Any()) {
                    AgentGroup = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.AgentGroup.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    AgentGroupWithAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.AgentGroupWithAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    AgentGroupWithMemberCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.AgentGroupWithMemberCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    AgentGroupNewAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.AgentGroupNewAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    AgentGroupFlowAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.AgentGroupFlowAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                }
                if (ManageInfoLst.wLst.Where(x => x.wGroupType == "PlayerGroup").Any()) {
                    PlayerGroup = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlayerGroup.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    PlayerGroupWithAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlayerGroupWithAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    PlayerGroupWithMemberCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlayerGroupWithMemberCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    PlayerGroupNewAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlayerGroupNewAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                    PlayerGroupFlowAgentCnt = ManageInfoLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlayerGroupFlowAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.UserBusy = false;
            }
        }

        private async void LoadMangerPart2Info() {
            try {
                this.Manager2Busy = true;
                var ManageInfoLst = await __repository.GetMD_AgentDataAnalysis_V2_Manage_Top_KPIAsync(_rt);
                if (ManageInfoLst != null && ManageInfoLst.wLst.Count() > 0) {
                    wIOURtnRatio = (ManageInfoLst.wLst.FirstOrDefault().wIOURtnRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                    KpiTotal = ManageInfoLst.wLst.Select(x => x.wKPI_Total).FirstOrDefault() ?? 0;
                    wStandardTitle = ManageInfoLst.wLst.Select(x => x.wKPI_Desc).FirstOrDefault();
                    //wMeeting_Complete = ManageInfoLst.wLst.Select(x => x.wMeeting_Complete).FirstOrDefault() ?? 0;
                    //wMeeting_Incomplete = ManageInfoLst.wLst.Select(x => x.wMeeting_Incomplete).FirstOrDefault() ?? 0;
                    //wDinner_Complete = ManageInfoLst.wLst.Select(x => x.wDinner_Complete).FirstOrDefault() ?? 0;
                    //wDinner_Incomplete = ManageInfoLst.wLst.Select(x => x.wDinner_Incomplete).FirstOrDefault() ?? 0;

                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.Manager2Busy = false;
            }

        }



        private async void LoadMarker() {
            try {
                this.MarkerBusy = true;

                var markerLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_MarkerAsync(_rt);
                TotalReturnMarker = (decimal)(markerLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalReturnMarker.ToString()).Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                TotalPendingreditAmtHKD = (decimal)(markerLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalPendingreditAmtHKD.ToString()).Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                TotalMarkerAmtHKD = (decimal)(markerLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalMarkerAmtHKD.ToString()).Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                TotalOverdueMarkerAmtHKD = (decimal)(markerLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalOverdueMarkerAmtHKD.ToString()).Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                TotalNonOverdueMarkerAmtHKD = (decimal)(markerLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalNonOverdueMarkerAmtHKD.ToString()).Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                TotalCreditAmt = Convert.ToInt32((markerLst.wLst.Where(x => x.wGroupType == "TotalCreditAmtHKD").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0) / 10000000).ToString();
                TotalCreditCnt = Convert.ToInt32(markerLst.wLst.Where(x => x.wGroupType == "TotalCreditAgentCount").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                New_CreditAmt = Convert.ToInt32((markerLst.wLst.Where(x => x.wGroupType == "TotalNewCreditAmtHKD").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0) / 10000000).ToString();
                New_CreditCnt = Convert.ToInt32(markerLst.wLst.Where(x => x.wGroupType == "TotalNewCreditAgentCount").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);
                OverRatio = (markerLst.wLst.Where(x => x.wGroupType == "TotalOverdueMarkerRatio").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                OverRatioCnt = Convert.ToInt32(markerLst.wLst.Where(x => x.wGroupType == "TotalOverdueAgentCount").Select(x => x.wGroupAmtHKD).FirstOrDefault() ?? 0);

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.MarkerBusy = false;
            }
        }

        private async void LoadAgent() {
            try {
                this.AgentBusy = true;

                var agentLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_AgentAsync(_rt);
                NewAgentCnt = (int)(agentLst.wLst.Where(x => x.wGroupType == MDTopAccountType.NewAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                NewRemoveAgentCnt = (int)(agentLst.wLst.Where(x => x.wGroupType == MDTopAccountType.NewRemoveAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                FlowAgentCnt = (int)(agentLst.wLst.Where(x => x.wGroupType == MDTopAccountType.FlowAgentCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);

                LoadDateTime = DateTime.UtcNow.AddHours(8);
            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.AgentBusy = false;
            }
        }


        private async void LoadPlaceIn() {
            try {
                this.PlaceBusy = true;

                var placeLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_PlaceInAsync(_rt);
                PlaceInAgentCustCnt = (decimal)(placeLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlaceInAgentCustCnt.ToString()).Select(x => x.wGroupOtherCnt).FirstOrDefault() ?? 0);
                Active = (decimal)(placeLst.wLst.Where(x => x.wGroupType == MDTopAccountType.Active.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                Inactive = (decimal)(placeLst.wLst.Where(x => x.wGroupType == MDTopAccountType.Inactive.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                PlaceInRate = (decimal)(placeLst.wLst.Where(x => x.wGroupType == MDTopAccountType.PlaceInRate.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.PlaceBusy = false;
            }
        }

        private async void LoadContact() {
            try {
                this.ContactBusy = true;

                var contactLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_ContactAsync(_rt);
                ContactCnt = (int)contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.ContactCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault();
                ValidInPlaceContactCnt = (int)(contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.ValidInPlaceContactCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                InvalidInPlaceContactCnt = (int)(contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.InvalidInPlaceContactCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                TotalDinnerCnt = (int)(contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalDinnerCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                TotalDatingCnt = (int)(contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalDatingCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);
                TotalEntertainCnt = (int)(contactLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalEntertainCnt.ToString()).Select(x => x.wGroupAgentCnt).FirstOrDefault() ?? 0);

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.ContactBusy = false;
            }
        }

        private async void LoadKPIRank() {
            try {
                this.KPIRankBusy = true;

                var ranktLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_KPI_V2Async(_rt);

                if (ranktLst == null || ranktLst.wLst == null || ranktLst.wLst.Count() <= 0)
                    return;

                if (ranktLst.wLst.Select(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString()).Count() > 0)
                    KpiArea = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiArea = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString()).Count() > 0)
                    KpiInPlace = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiInPlace = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString()).Count() > 0)
                    KpiNewMarkerAgent = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiNewMarkerAgent = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString()).Count() > 0)
                    KpiOnDuty = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiOnDuty = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString()).Count() > 0)
                    KpiProduct = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiProduct = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString()).Count() > 0)
                    KpiTotal = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiTotal = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString()).Count() > 0)
                    KpiBouns = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;
                //KpiBouns = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString()).Count() > 0)
                    KpiBookingRatio = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString()).Select(x => x.wGroupOtherAmtHKD).FirstOrDefault() ?? 0;

                if (KpiBookingRatio == 0)
                    IsShowBookingBtn = false;

                //KpiBookingRatio = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(y => y.wGroupType == MDTopAccountType.KPI_POINT_LEVEL.ToString()).Count() > 0)
                    wStandardTitle = ranktLst.wLst.Where(y => y.wGroupType == MDTopAccountType.KPI_POINT_LEVEL.ToString()).Select(x => x.wGroupCode).FirstOrDefault();
                wStandardTitle = Share.Global.OptionLst.TeamTargetTypeLst.Options.Where(x => x.Key == (wStandardTitle == "" ? "KPI_POINT_LEVEL_T1" : wStandardTitle)).FirstOrDefault().Title;
                IsPlusBouns = (KpiBouns > 0);

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.KPIRankBusy = false;
            }
        }



        public void PreLoad() {
            //UsrID = 1000000124;
            //pYearMth = "201510";
            //Role = "LEADER";
            //TeamRID = 99000000010023;
            //LoadDateTime = DateTime.UtcNow;
            _rt = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrID,
                pYearMonth = pYearMth,
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };

            LoadAgent();
            if (IsMember) {
                LoadUserInfo();
                LoadKPIRank();
            } else {
                LoadMangerInfo();
                LoadMangerPart2Info();
            };
            LoadPlaceIn();
            LoadContact();
            LoadMarker();
            LoadAchieve();
        }

        private void SetGoalPercent() {
            int _noOfGoals = 0;
            int _noOfGoalsAchieve = 0;
            if (IsAgentTeam) {
                _noOfGoals = 10;

                _noOfGoalsAchieve += !IsNotMeetTargetRollingMultiple ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTarget_Operate ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTarget_CNY ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTarget_Cash ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetRollingMultiple ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetTotalOverSeaRolling ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetTotalForeignTourCnt ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetCurrentMonthNewAgentCnt ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetCurrentMonthNewAgentRolling ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetCurrentMonthNewMarkerAgentCnt ? 1 : 0;

            } else {
                _noOfGoals = 9;

                _noOfGoalsAchieve += !IsNotMeetTargetRollingMultiple ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTarget_Operate ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTarget_CNY ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetRetentionRatio ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetBookingAgentRatio ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetTotalOverSeaRolling ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetTotalForeignTourCnt ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetCurrentMonthNewAgentCnt ? 1 : 0;
                _noOfGoalsAchieve += !IsNotMeetTargetCurrentMonthNewAgentRolling ? 1 : 0;
            }

            GoalPercent = string.Format("{0}/{1}", _noOfGoalsAchieve.ToString(), _noOfGoals.ToString());
        }

        private void OnSelectTotalAgentCntCommand() {
            if (_isLoaded)
                RaisePropertyChanged("TotalAgentCnt");
        }

        private void OnSelectTmpNewAgentCntCommand() {
            if (_isLoaded)
                RaisePropertyChanged("TmpNewAgentCnt");
        }

        private void OnSelectNewRemoveAgentCntCommand() {
            if (_isLoaded)
                RaisePropertyChanged("NewRemoveAgentCnt");
        }

        private void OnSelectRankCommand() {
            if (_isLoaded)
                RaisePropertyChanged("TotalAchieveTeamRank");
        }

        private void OnSelectGroupTabCommand(string type) {
            LoadData(type, null);
        }

    }
}
