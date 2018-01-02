using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Helpers;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls.Chart {
    public class UcMDChartTopInfoViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartTopInfoViewModel>(TypeKey);
        }


        public UcMDChartTopInfoViewModel() {
            __repository = new BaseRepository();

        }
        private BaseRepository __repository;
        private bool _isLoaded = false;


        #region getter and setter
        private MDTopAccountModel _topAccountData;
        public MDTopAccountModel TopAccountData {
            get { return _topAccountData; }
            set { Set(() => TopAccountData, ref _topAccountData, value); }
        }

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

        private ICommand _selectTeamLstCommand;
        public ICommand SelectTeamLstCommand {
            get {
                if (_selectTeamLstCommand == null) {
                    _selectTeamLstCommand = new RelayCommand(() => OnSelectTeamLstCommand());
                }
                return _selectTeamLstCommand;
            }
        }
        private ICommand _PopUpMDCustomerTargetCommand;
        public ICommand PopUpMDCustomerTargetCommand {
            get {
                if (_PopUpMDCustomerTargetCommand == null) {
                    _PopUpMDCustomerTargetCommand = new RelayCommand(() => OnPopUpMDCustomerTargetCommand());
                }
                return _PopUpMDCustomerTargetCommand;
            }
        }



        private string _goalPercent;
        public string GoalPercent {
            get { return _goalPercent; }
            set { Set(() => GoalPercent, ref _goalPercent, value); }
        }
        #endregion

        private async void LoadChartDataFromDb() {
            try {
                this.IsBusy = true;
                GetMD_AgentDataAnalysis_BaseRp _u = await __repository.GetMD_AgentDataAnalysis_Base(new GetMD_AgentDataAnalysis_BaseRt() {
                    pUsrRid = UsrID,
                    pYearMth = pYearMth,
                    pLineGrp = LoginInfo.wLineGrp,
                    pTabType = MDChartTabType.Top.ToString(),
                    pRole = Role,
                    pTeamRID = TeamRID
                });
                if (_u.msg == "OK") {
                    List<GetMD_AgentDataAnalysisResult> _dataList = _u.wLst.ToList();

                    TopAccountData = ChartDbUtil.GetMDTopAccountData(_dataList);

                    SetToolTips();
                    SetGoalPercent();
                    //SetTargetBar();
                    LoadDateTime = DateTime.UtcNow.AddHours(8);

                    _isLoaded = true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);

                    _isLoaded = false;
                }

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public void PreLoad() {
            LoadChartDataFromDb();
        }

        private void SetToolTips() {
            TargetRollingMarkerTips = (IsAgentTeam ? Lang.txtTargetRollingReturnM : Lang.txtTargetRollingMarker) + "\n"
                       + (TopAccountData.TargetRollingMarker / 100000000).ToString() + Lang.hundredm; // 代理組 : 已回M轉碼數(億), TOTAL_ROLLING_RETURNM; 玩家組 : 總轉碼數(億) M+現, TOTAL_ROLLING_MARKER;
            TargetRollingCashTips = Lang.txtTargetRollingCash + "\n"
                + (TopAccountData.TargetRollingCash / 100000000).ToString() + Lang.hundredm;
            TargetRollingOperateTips = Lang.txtTargetRollingOperate + "\n"
                + (TopAccountData.TargetRollingOperate / 100000000).ToString() + Lang.hundredm;
            TargetRollingCNYTips = Lang.txtTargetRollingCNY + "\n"
                + (TopAccountData.TargetRollingCNY / 100000000).ToString() + Lang.hundredm;
            TargetRollingMultipleTips = Lang.txtTargetRollingMultiple + "\n"
                + (TopAccountData.TargetRollingMultiple / 100000000).ToString() + Lang.hundredm;

            TargetRollingMultipleTips = Lang.txtTargetRollingMultiple + "\n"
                + (TopAccountData.TargetRollingMultiple / 100000000).ToString() + Lang.hundredm;
            TargetTotalOverSeaRollingTips = Lang.txtTargetTotalOverSeaRolling + "\n"
                + (TopAccountData.TargetTotalOverseaRolling / 100000000).ToString() + Lang.hundredm;
            TargetTotalForeignTourCntTips = Lang.txtTargetTotalForeignTourCnt + "\n"
                + (TopAccountData.TargetTotalForeignTourCnt).ToString();
            TargetCurrentMonthNewAgentCntTips = Lang.txtTargetCurrentMonthNewAgentCnt + "\n"
                + (TopAccountData.TargetCurrentMonthNewAgentCnt).ToString();
            TargetCurrentMonthNewAgentRollingTips = Lang.txtTargetCurrenMonthtNewAgentRolling + "\n"
                + (TopAccountData.TargetCurrentMonthNewAgentRolling).ToString();
            TargetCurrentMonthNewMarkerAgentCntTips = Lang.txtTargetCurrentMonthNewMarkerAgentCnt + "\n"
                + (TopAccountData.TargetCurrentMonthNewMarkerAgentCnt).ToString();
            TargetRetentionRatioTips = Lang.txtTargetRetentionRatio + "\n"
                + (TopAccountData.TargetRetentionRatio).ToString();
            TargetBookingAgentRatioTips = Lang.txtTargetBookingAgentRatio + "\n"
                + (TopAccountData.TargetBookingAgentRatio).ToString();

            IsNotMeetTarget_Marker = (TopAccountData.TargetRollingMarker > TopAccountData.TotalRollingMarker);
            IsNotMeetTarget_Cash = (TopAccountData.TargetRollingCash > TopAccountData.TotalRollingCash);
            IsNotMeetTarget_Operate = (TopAccountData.TargetRollingOperate > TopAccountData.TotalRollingOperate);
            IsNotMeetTarget_CNY = (TopAccountData.TargetRollingCNY > TopAccountData.TotalRollingCNY);

            IsNotMeetTargetRollingMultiple = (TopAccountData.TargetRollingMultiple > TopAccountData.tmpRollingMultiple);
            IsNotMeetTargetTotalOverSeaRolling = (TopAccountData.TargetTotalOverseaRolling > TopAccountData.TotalOverSeaRolling);
            IsNotMeetTargetTotalForeignTourCnt = (TopAccountData.TargetTotalForeignTourCnt > TopAccountData.TotalForeignTourCnt);
            IsNotMeetTargetCurrentMonthNewAgentCnt = (TopAccountData.TargetCurrentMonthNewAgentCnt > TopAccountData.CurrentMonthNewAgentCnt);
            IsNotMeetTargetCurrentMonthNewAgentRolling = (TopAccountData.TargetCurrentMonthNewAgentRolling > TopAccountData.CurrentMonthNewAgentRolling);
            IsNotMeetTargetCurrentMonthNewMarkerAgentCnt = (TopAccountData.TargetCurrentMonthNewMarkerAgentCnt > TopAccountData.CurrentMonthNewMarkerAgentCnt);
            IsNotMeetTargetRetentionRatio = (TopAccountData.TargetRetentionRatio > TopAccountData.RetentionRatio);
            IsNotMeetTargetBookingAgentRatio = (TopAccountData.TargetBookingAgentRatio > TopAccountData.BookingAgentRatio);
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

        //private void SetTargetBar() {
        //    //pAccountData.GoalPercent = 100;
        //    if (TopAccountData.GoalPercent >= 100) wRecColor = "#17b498";
        //    else if (TopAccountData.GoalPercent < 100) wRecColor = "#f05050";

        //    if (TopAccountData.GoalPercent >= 160) wRecWidth = 180;
        //    else if (TopAccountData.GoalPercent != 0) wRecWidth = 180 * TopAccountData.GoalPercent / 160;

        //    wGoalPercent_TargetLeft = (TopAccountData.GoalPercent - 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);

        //}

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

        private void OnSelectTeamLstCommand() {
            if (_isLoaded) {
                ModelBase _param = new ModelBase() { bRowID = UsrID, bData = pYearMth };
                CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTeamMemberListView), "TeamMemberList", _param, true, ActionType.NONE, false);
            }
        }

        private void OnPopUpMDCustomerTargetCommand() {

            if (this.TopAccountData != null) {
                CreatePopupCustom(typeof(PopUpMDCustomerTargetView), this.FunctionCd,
                     new ModelBase() { bData = this.TopAccountData },
                     false, ActionType.NONE, false, false, false, ScrollBarVisibility.Auto, Lang.txtTarget);
            }
        }

    }
}
