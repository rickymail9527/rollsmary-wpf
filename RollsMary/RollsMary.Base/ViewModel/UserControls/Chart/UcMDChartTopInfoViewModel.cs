using DevExpress.Mvvm;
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
                GetMD_AgentDataAnalysis_BaseRp _u = await __repository.GetMD_AgentDataAnalysis_Base(new GetMD_AgentDataAnalysis_BaseRt() {
                    pUsrRid = UsrID,
                    pYearMth = pYearMth,
                    pLineGrp = LoginInfo.wLineGrp,
                    pTabType = MDChartTabType.Top.ToString()
                });
                if (_u.msg == "OK") {
                    List<GetMD_AgentDataAnalysisResult> _dataList = _u.wLst.ToList();

                    TopAccountData = ChartDbUtil.GetMDTopAccountData(_dataList);

                    _isLoaded = true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);

                    _isLoaded = false;
                }

            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {

            }
        }

        public void PreLoad() {
            LoadChartDataFromDb();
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
                ModelBase _param = new ModelBase() { bRowID = UsrID };
                CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTeamMemberListView), "TeamMemberList", _param, true, ActionType.NONE, false);
            }
        }
    }
}
