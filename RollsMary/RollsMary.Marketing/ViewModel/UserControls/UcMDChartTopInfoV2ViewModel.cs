using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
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
            LoadDateTime = DateTime.UtcNow.AddHours(8);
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

        private decimal _InPlaceNoContactAgentCnt;
        public decimal InPlaceNoContactAgentCnt {
            get { return _InPlaceNoContactAgentCnt; }
            set { Set(() => InPlaceNoContactAgentCnt, ref _InPlaceNoContactAgentCnt, value); }
        }

        private decimal _NoContactAgentCnt;
        public decimal NoContactAgentCnt {
            get { return _NoContactAgentCnt; }
            set { Set(() => NoContactAgentCnt, ref _NoContactAgentCnt, value); }
        }

        private decimal _TotalAdviceOpenCnt;
        public decimal TotalAdviceOpenCnt {
            get { return _TotalAdviceOpenCnt; }
            set { Set(() => TotalAdviceOpenCnt, ref _TotalAdviceOpenCnt, value); }
        }

        private decimal _TotalComplaintOpenCnt;
        public decimal TotalComplaintOpenCnt {
            get { return _TotalComplaintOpenCnt; }
            set { Set(() => TotalComplaintOpenCnt, ref _TotalComplaintOpenCnt, value); }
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

        #endregion

        #region KPI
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
                return new SolidColorBrush(Color.FromRgb(199, 086, 113));// 低於標準 顏色
            else if (score < 100)
                return new SolidColorBrush(Color.FromRgb(253, 193, 078));// 標準 顏色
            else
                return new SolidColorBrush(Color.FromRgb(128, 242, 208));// 高於標準、完美、爆數 顏色
        }
        #endregion

        #endregion

        private DateTime __loadDateTime;
        public DateTime LoadDateTime {
            get { return __loadDateTime; }
            set { Set(() => LoadDateTime, ref __loadDateTime, value); }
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
        #endregion

        private async void LoadAchieve() {
            try {
                this.IsBusy = true;

                var achieveLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_AchieveAsync(_rt);
                TotalRollingOperate = TotalRollingCNY = TotalRollingCash = TotalRollingMarker = TotalRollingTel = decimal.Zero;

                TotalAchieve = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalAchieve.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0;
                if (TotalAchieve != 0) {
                    TotalRollingOperate = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingOperate.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0 / TotalAchieve * 100;
                    TotalRollingCNY = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingCNY.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0 / TotalAchieve * 100;
                    TotalRollingCash = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingCash.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0 / TotalAchieve * 100;
                    TotalRollingMarker = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingMarker.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0 / TotalAchieve * 100;
                    TotalRollingTel = achieveLst.wLst.Where(x => x.wGroupType == MDTopAccountType.TotalRollingTel.ToString()).Select(s => s.wGroupAmtHKD).FirstOrDefault() ?? 0 / TotalAchieve * 100;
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
                            CircleColor = circleColor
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
                this.IsBusy = false;
            }
        }

        private async void LoadUserInfo() {
            try {
                this.IsBusy = true;
                var userInfoLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_UserInfoAsync(_rt);
                UserName = userInfoLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.UserName.ToString()).wGroupName;
                TotalAgentCnt = userInfoLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalAgentCnt.ToString()).wGroupAgentCnt.Value;
                ActiveCnt = userInfoLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.ActiveCnt.ToString()).wGroupAgentCnt.Value;
                BlackListCnt = userInfoLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.BlackListCnt.ToString()).wGroupAgentCnt.Value;
                InactiveCnt = userInfoLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.InactiveCnt.ToString()).wGroupAgentCnt.Value;
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadMarker() {
            try {
                this.IsBusy = true;

                var markerLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_MarkerAsync(_rt);
                TotalReturnMarker = markerLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalReturnMarker.ToString()).wGroupAmtHKD ?? 0;
                TotalPendingreditAmtHKD = markerLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalPendingreditAmtHKD.ToString()).wGroupAmtHKD ?? 0;
                TotalMarkerAmtHKD = markerLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalMarkerAmtHKD.ToString()).wGroupAmtHKD ?? 0;
                TotalOverdueMarkerAmtHKD = markerLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalOverdueMarkerAmtHKD.ToString()).wGroupAmtHKD ?? 0;

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadAgent() {
            try {
                this.IsBusy = true;

                var agentLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_AgentAsync(_rt);
                NewAgentCnt = agentLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.NewAgentCnt.ToString()).wGroupAgentCnt.Value;
                NewRemoveAgentCnt = agentLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.NewRemoveAgentCnt.ToString()).wGroupAgentCnt.Value;
                FlowAgentCnt = agentLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.FlowAgentCnt.ToString()).wGroupAgentCnt.Value;

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadPlaceIn() {
            try {
                this.IsBusy = true;

                var placeLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_PlaceInAsync(_rt);
                PlaceInAgentCustCnt = placeLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.PlaceInAgentCustCnt.ToString()).wGroupAgentCnt.Value;
                Active = placeLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.Active.ToString()).wGroupAgentCnt.Value;
                Inactive = placeLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.Inactive.ToString()).wGroupAgentCnt.Value;
                PlaceInRate = placeLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.PlaceInRate.ToString()).wGroupAgentCnt.Value;

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadContact() {
            try {
                this.IsBusy = true;

                var contactLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_ContactAsync(_rt);
                ContactCnt = contactLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.ContactCnt.ToString()).wGroupAgentCnt.Value;
                InPlaceNoContactAgentCnt = contactLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.InPlaceNoContactAgentCnt.ToString()).wGroupAgentCnt.Value;
                NoContactAgentCnt = contactLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.NoContactAgentCnt.ToString()).wGroupAgentCnt.Value;
                TotalAdviceOpenCnt = contactLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalAdviceOpenCnt.ToString()).wGroupAgentCnt.Value;
                TotalComplaintOpenCnt = contactLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.TotalComplaintOpenCnt.ToString()).wGroupAgentCnt.Value;

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private async void LoadKPIRank() {
            try {
                this.IsBusy = true;

                var ranktLst = await __repository.GetMD_AgentDataAnalysis_V2_Top_KPI_V2Async(_rt);
                if (ranktLst.wLst.Select(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString()).Count() > 0)
                    KpiArea = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiArea = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_AREA.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString()).Count() > 0)
                    KpiInPlace = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiInPlace = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_INPLACE.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString()).Count() > 0)
                    KpiNewMarkerAgent = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiNewMarkerAgent = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_NEW_MARKER_AGENT.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString()).Count() > 0)
                    KpiOnDuty = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiOnDuty = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_ONDUTY.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString()).Count() > 0)
                    KpiProduct = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiProduct = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_PRODUCT.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString()).Count() > 0)
                    KpiTotal = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiTotal = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_TOTAL.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString()).Count() > 0)
                    KpiBouns = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiBouns = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_BOUNS.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString()).Count() > 0)
                    KpiBookingRatio = ranktLst.wLst.Where(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString()).FirstOrDefault().wGroupOtherAmtHKD ?? 0;
                //KpiBookingRatio = ranktLst.wLst.FirstOrDefault(x => x.wGroupType == MDTopAccountType.KPI_BOOKING_AGENT_RATIO.ToString())?.wGroupOtherAmtHKD.Value;

                if (ranktLst.wLst.Where(y => y.wGroupType == MDTopAccountType.KPI_POINT_LEVEL.ToString()).Count() > 0)
                    wStandardTitle = ranktLst.wLst.Where(y => y.wGroupType == MDTopAccountType.KPI_POINT_LEVEL.ToString()).Select(x => x.wGroupCode).FirstOrDefault();
                wStandardTitle = Share.Global.OptionLst.TeamTargetTypeLst.Options.Where(x => x.Key == (wStandardTitle == "" ? "KPI_POINT_LEVEL_T1" : wStandardTitle)).FirstOrDefault().Title;
                IsPlusBouns = (KpiBouns > 0);

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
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
            LoadUserInfo();
            LoadPlaceIn();
            LoadContact();
            LoadMarker();
            LoadKPIRank();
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
