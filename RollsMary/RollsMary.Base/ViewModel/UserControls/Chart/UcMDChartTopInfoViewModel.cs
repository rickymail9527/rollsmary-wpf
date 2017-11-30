using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Helpers;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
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


        private string _pYearMth;
        public string pYearMth {
            get { return _pYearMth; }
            set { Set(() => pYearMth, ref _pYearMth, value); }
        }

        private long _usrID = LoginInfo.wUserRid ?? 0;
        public long UsrID { get { return _usrID; } set { Set(() => UsrID, ref _usrID, value); } }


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

        private string _TargetRollingReturnMTips;
        public string TargetRollingReturnMTips {
            get { return _TargetRollingReturnMTips; }
            set { Set(() => TargetRollingReturnMTips, ref _TargetRollingReturnMTips, value); }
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

        private string _wGoalPercent_TargetLeft = "0%";
        public string wGoalPercent_TargetLeft {
            get { return _wGoalPercent_TargetLeft; }
            set { Set(() => wGoalPercent_TargetLeft, ref _wGoalPercent_TargetLeft, value); }
        }

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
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
                    SetTargetBar();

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
            TargetRollingMarkerTips = Lang.txtTargetRollingMarker + "\n"
                       + (TopAccountData.TargetRollingMarker / 100000000).ToString() + Lang.hundredm;
            TargetRollingCashTips = Lang.txtTargetRollingCash + "\n"
                + (TopAccountData.TargetRollingCash / 100000000).ToString() + Lang.hundredm;
            TargetRollingOperateTips = Lang.txtTargetRollingOperate + "\n"
                + (TopAccountData.TargetRollingOperate / 100000000).ToString() + Lang.hundredm;
            TargetRollingCNYTips = Lang.txtTargetRollingCNY + "\n"
                + (TopAccountData.TargetRollingCNY / 100000000).ToString() + Lang.hundredm;
            TargetRollingReturnMTips = Lang.txtTargetRollingReturnM + "\n"
                + (TopAccountData.TotalRollingReturnM / 100000000).ToString() + Lang.hundredm;

            IsNotMeetTarget_Marker = (TopAccountData.TargetRollingMarker > TopAccountData.TotalRollingMarker);
            IsNotMeetTarget_Cash = (TopAccountData.TargetRollingCash > TopAccountData.TotalRollingCash);
            IsNotMeetTarget_CNY = (TopAccountData.TargetRollingOperate > TopAccountData.TotalRollingOperate);
            IsNotMeetTarget_Operate = (TopAccountData.TargetRollingCNY > TopAccountData.TotalRollingCNY);
        }

        private void SetTargetBar() {
            //pAccountData.GoalPercent = 100;
            if (TopAccountData.GoalPercent >= 100) wRecColor = "#17b498";
            else if (TopAccountData.GoalPercent < 100) wRecColor = "#f05050";

            if (TopAccountData.GoalPercent >= 160) wRecWidth = 180;
            else if (TopAccountData.GoalPercent != 0) wRecWidth = 180 * TopAccountData.GoalPercent / 160;

            wGoalPercent_TargetLeft = (TopAccountData.GoalPercent - 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);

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

        private void OnSelectTeamLstCommand() {
            if (_isLoaded) {
                ModelBase _param = new ModelBase() { bRowID = UsrID, bData = pYearMth };
                CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTeamMemberListView), "TeamMemberList", _param, true, ActionType.NONE, false);
            }
        }
    }
}
