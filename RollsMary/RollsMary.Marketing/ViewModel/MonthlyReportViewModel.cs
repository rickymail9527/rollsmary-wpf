using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Marketing.ViewModel {
    public class MonthlyReportViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MonthlyReportViewModel>(TypeKey);
        }

        #region private properties
        private IMarketingRepository _repository = new MarketingRepository();
        #endregion

        //private bool __IsBusy2;
        //public bool IsBusy2 { get { return __IsBusy2; } set { Set(() => IsBusy2, ref __IsBusy2, value); } }
        private bool __IsBusy3;
        public bool IsBusy3 { get { return __IsBusy3; } set { Set(() => IsBusy3, ref __IsBusy3, value); } }
        private bool __IsBusy4;
        public bool IsBusy4 { get { return __IsBusy4; } set { Set(() => IsBusy4, ref __IsBusy4, value); } }

        #region Constructor
        //public MonthlyReportViewModel(IMarketingRepository repository) {
        //    _repository = repository;
        //}
        #endregion


        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDMTHREPORT;
            ModuleTitle = Lang.typeMDMTHREPORT_Core;
            TitleName = Lang.typeMDMTHREPORT_Core;
            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pVisibility = true,
                        pControl = SearchControl.Date,
                        pDateIsShowDate = false,
                        pDateIsShowYearMth = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wYearMth
                    });
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetAgent_MDMonthlyReportResult> __Agent_MDMonthlyReportResult;
        public ObservableCollection<GetAgent_MDMonthlyReportResult> Agent_MDMonthlyReportResult {
            get { return __Agent_MDMonthlyReportResult; }
            set {
                Set(() => Agent_MDMonthlyReportResult, ref __Agent_MDMonthlyReportResult, value);
            }
        }

        private ObservableCollection<GetTeam_MDMonthlyReportResult> __Team_MDMonthlyReportResult;
        public ObservableCollection<GetTeam_MDMonthlyReportResult> Team_MDMonthlyReportResult {
            get { return __Team_MDMonthlyReportResult; }
            set {
                Set(() => Team_MDMonthlyReportResult, ref __Team_MDMonthlyReportResult, value);
            }
        }

        private ObservableCollection<GetTeamTarget_MDMonthlyReportResult> __TeamTarget_MDMonthlyReportResult;
        public ObservableCollection<GetTeamTarget_MDMonthlyReportResult> TeamTarget_MDMonthlyReportResult {
            get { return __TeamTarget_MDMonthlyReportResult; }
            set {
                Set(() => TeamTarget_MDMonthlyReportResult, ref __TeamTarget_MDMonthlyReportResult, value);
            }
        }

        private ObservableCollection<GetTeamRolling_MDMonthlyReportResult> __TeamRolling_MDMonthlyReportResult;
        public ObservableCollection<GetTeamRolling_MDMonthlyReportResult> TeamRolling_MDMonthlyReportResult {
            get { return __TeamRolling_MDMonthlyReportResult; }
            set {
                Set(() => TeamRolling_MDMonthlyReportResult, ref __TeamRolling_MDMonthlyReportResult, value);
            }
        }

        private TargetRollingModel __OverallRolling;
        public TargetRollingModel OverallRolling {
            get { return __OverallRolling; }
            set {
                Set(() => OverallRolling, ref __OverallRolling, value);
            }
        }

        private ObservableCollection<TeamAgentModel> __AllTeamAgentLst;
        public ObservableCollection<TeamAgentModel> AllTeamAgentLst { get { return __AllTeamAgentLst; } set { Set(() => AllTeamAgentLst, ref __AllTeamAgentLst, value); } }

        private ObservableCollection<TeamAgentModel> __TeamAgentLstHvCredit;
        public ObservableCollection<TeamAgentModel> TeamAgentLstHvCredit { get { return __TeamAgentLstHvCredit; } set { Set(() => TeamAgentLstHvCredit, ref __TeamAgentLstHvCredit, value); } }

        private ObservableCollection<TeamTargetRolling> __TeamTargetRollingLst;
        public ObservableCollection<TeamTargetRolling> TeamTargetRollingLst { get { return __TeamTargetRollingLst; } set { Set(() => TeamTargetRollingLst, ref __TeamTargetRollingLst, value); } }


        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {

            LoadTeamAgent();
            LoadTeamRollTarget();

            _spvm.ShowShortSearchPanel();

            base.Run_SearchCommand();
        }


        #endregion

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }

        #region private Function
        private void InitOverallRolling() {
            OverallRolling = new TargetRollingModel();

            OverallRolling.wDatePeriod = _spvm.UcDateVM.wYearMth;

            OverallRolling.wTTLRolling_expect = TeamTarget_MDMonthlyReportResult.Select(m => m.wTarget).Sum();
            OverallRolling.wTTLRolling_actual = TeamRolling_MDMonthlyReportResult.Select(m => m.wRollingHKD ?? 0).Sum();
            OverallRolling.wTTLRolling_compare = OverallRolling.wTTLRolling_expect == 0 ? 0 : ((OverallRolling.wTTLRolling_actual / OverallRolling.wTTLRolling_expect) - 1) * 100;
            OverallRolling.wTTLRolling_adjust = TeamRolling_MDMonthlyReportResult.Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            OverallRolling.wTTLRolling_diff = OverallRolling.wTTLRolling_expect == 0 ? 0 : ((OverallRolling.wTTLRolling_adjust / OverallRolling.wTTLRolling_expect) - 1) * 100;

            OverallRolling.wIOURolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wTarget).Sum();
            OverallRolling.wIOURolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            OverallRolling.wIOURolling_compare = OverallRolling.wIOURolling_expect == 0 ? 0 : ((OverallRolling.wIOURolling_actual / OverallRolling.wIOURolling_expect) - 1) * 100;
            OverallRolling.wIOURolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            OverallRolling.wIOURolling_diff = OverallRolling.wIOURolling_expect == 0 ? 0 : ((OverallRolling.wIOURolling_adjust / OverallRolling.wIOURolling_expect) - 1) * 100;

            OverallRolling.wHKDRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wTarget).Sum();
            OverallRolling.wHKDRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            OverallRolling.wHKDRolling_compare = OverallRolling.wHKDRolling_expect == 0 ? 0 : ((OverallRolling.wHKDRolling_actual / OverallRolling.wHKDRolling_expect) - 1) * 100;
            OverallRolling.wHKDRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            OverallRolling.wHKDRolling_diff = OverallRolling.wHKDRolling_expect == 0 ? 0 : ((OverallRolling.wHKDRolling_adjust / OverallRolling.wHKDRolling_expect) - 1) * 100;

            OverallRolling.wCNYRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wTarget).Sum();
            OverallRolling.wCNYRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            OverallRolling.wCNYRolling_compare = OverallRolling.wCNYRolling_expect == 0 ? 0 : ((OverallRolling.wCNYRolling_actual / OverallRolling.wCNYRolling_expect) - 1) * 100;
            OverallRolling.wCNYRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            OverallRolling.wCNYRolling_diff = OverallRolling.wCNYRolling_expect == 0 ? 0 : ((OverallRolling.wCNYRolling_adjust / OverallRolling.wCNYRolling_expect) - 1) * 100;

            OverallRolling.wOperateRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wTarget).Sum();
            OverallRolling.wOperateRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            OverallRolling.wOperateRolling_compare = OverallRolling.wOperateRolling_expect == 0 ? 0 : ((OverallRolling.wOperateRolling_actual / OverallRolling.wOperateRolling_expect) - 1) * 100;
            OverallRolling.wOperateRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            OverallRolling.wOperateRolling_diff = OverallRolling.wOperateRolling_expect == 0 ? 0 : ((OverallRolling.wOperateRolling_adjust / OverallRolling.wOperateRolling_expect) - 1) * 100;
        }

        private TargetRollingModel HandleTeamRolling(ICollection<GetTeamTarget_MDMonthlyReportResult> TeamTarget_MDMonthlyReportResult, ICollection<GetTeamRolling_MDMonthlyReportResult> TeamRolling_MDMonthlyReportResult) {
            var result = new TargetRollingModel();

            result.wDatePeriod = _spvm.UcDateVM.wYearMth;

            result.wTTLRolling_expect = TeamTarget_MDMonthlyReportResult.Select(m => m.wTarget).Sum();
            result.wTTLRolling_actual = TeamRolling_MDMonthlyReportResult.Select(m => m.wRollingHKD ?? 0).Sum();
            result.wTTLRolling_compare = result.wTTLRolling_actual - result.wTTLRolling_expect;
            result.wTTLRolling_adjust = TeamRolling_MDMonthlyReportResult.Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            result.wTTLRolling_diff = result.wTTLRolling_adjust - result.wTTLRolling_expect;

            result.wIOURolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wTarget).Sum();
            result.wIOURolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            result.wIOURolling_compare = result.wIOURolling_actual - result.wIOURolling_expect;
            result.wIOURolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "IOU_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            result.wIOURolling_diff = result.wIOURolling_adjust - result.wIOURolling_expect;

            result.wHKDRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wTarget).Sum();
            result.wHKDRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            result.wHKDRolling_compare = result.wHKDRolling_actual - result.wHKDRolling_expect;
            result.wHKDRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CASH_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            result.wHKDRolling_diff = result.wHKDRolling_adjust - result.wHKDRolling_expect;

            result.wCNYRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wTarget).Sum();
            result.wCNYRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            result.wCNYRolling_compare = result.wCNYRolling_actual - result.wCNYRolling_expect;
            result.wCNYRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "CNY_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            result.wCNYRolling_diff = result.wCNYRolling_adjust - result.wCNYRolling_expect;

            result.wOperateRolling_expect = TeamTarget_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wTarget).Sum();
            result.wOperateRolling_actual = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wRollingHKD ?? 0).Sum();
            result.wOperateRolling_compare = result.wOperateRolling_actual - result.wOperateRolling_expect;
            result.wOperateRolling_adjust = TeamRolling_MDMonthlyReportResult.Where(d => d.wType == "OPERATE_ROLLING").Select(m => m.wRollRatioHKD_Adjust ?? 0).Sum();
            result.wOperateRolling_diff = result.wOperateRolling_adjust - result.wOperateRolling_expect;

            return result;
        }

        private void InitAllTeamTargetRolling() {
            var _teams = Team_MDMonthlyReportResult.ToList();
            var _lst = new List<TeamTargetRolling>();

            foreach (var _t in _teams) {
                var _target = TeamTarget_MDMonthlyReportResult.Where(m => m.wName == _t.wName).ToList();
                var _rolling = TeamRolling_MDMonthlyReportResult.Where(m => m.wName == _t.wName).ToList();

                var _tmp = new TeamTargetRolling() {
                    wTeamName = _t.wName,
                    wGroupID = _t.wGroupID,
                    wMemberCount = (_t.wMemberCount ?? 0) + Lang.txtTeamMember,
                    wDtl = HandleTeamRolling(_target, _rolling)
                };
                _lst.Add(_tmp);
            }

            TeamTargetRollingLst = new ObservableCollection<TeamTargetRolling>(_lst);
        }

        private void InitTeamAgent() {
            var _teams = Team_MDMonthlyReportResult.Select(m => m.wName).ToList();

            // All
            var _lst = new List<TeamAgentModel>();

            _lst.Add(new TeamAgentModel() {
                wTeam = "總戶口",
                wTotal = Agent_MDMonthlyReportResult.Count().ToString(),
                wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE").Count().ToString(),
                wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT").Count().ToString(),
                wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS").Count().ToString(),
            });

            foreach (var _t in _teams) {
                _lst.Add(new TeamAgentModel() {
                    wTeam = _t,
                    wTotal = Agent_MDMonthlyReportResult.Where(m => m.wName == _t).Count().ToString(),
                    wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE" && m.wName == _t).Count().ToString(),
                    wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT" && m.wName == _t).Count().ToString(),
                    wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS" && m.wName == _t).Count().ToString(),
                });
            }

            _lst.Add(new TeamAgentModel() {
                wTeam = "開工戶口",
                wTotal = Agent_MDMonthlyReportResult.Where(m => m.wHaveWork == "Y").Count().ToString(),
                wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE" && m.wHaveWork == "Y").Count().ToString(),
                wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT" && m.wHaveWork == "Y").Count().ToString(),
                wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS" && m.wHaveWork == "Y").Count().ToString(),
            });

            _lst.Add(new TeamAgentModel() {
                wTeam = "開工率",
                wTotal = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wTotal) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wTotal) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wTotal)) * 100).ToString() + "%",
                wShare = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wShare) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wShare) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wShare)) * 100).ToString() + "%",
                wAgent = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wAgent) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wAgent) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wAgent)) * 100).ToString() + "%",
                wPlayer = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wPlayer) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wPlayer) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wPlayer)) * 100).ToString() + "%",
            });

            AllTeamAgentLst = new ObservableCollection<TeamAgentModel>(_lst);

            // Have Credit Only
            _lst = new List<TeamAgentModel>();

            _lst.Add(new TeamAgentModel() {
                wTeam = "總戶口",
                wTotal = Agent_MDMonthlyReportResult.Where(m => m.wHaveCredit == "Y").Count().ToString(),
                wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE" && m.wHaveCredit == "Y").Count().ToString(),
                wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT" && m.wHaveCredit == "Y").Count().ToString(),
                wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS" && m.wHaveCredit == "Y").Count().ToString(),
            });

            foreach (var _t in _teams) {
                _lst.Add(new TeamAgentModel() {
                    wTeam = _t,
                    wTotal = Agent_MDMonthlyReportResult.Where(m => m.wName == _t && m.wHaveCredit == "Y").Count().ToString(),
                    wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE" && m.wName == _t && m.wHaveCredit == "Y").Count().ToString(),
                    wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT" && m.wName == _t && m.wHaveCredit == "Y").Count().ToString(),
                    wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS" && m.wName == _t && m.wHaveCredit == "Y").Count().ToString(),
                });
            }

            _lst.Add(new TeamAgentModel() {
                wTeam = "開工戶口",
                wTotal = Agent_MDMonthlyReportResult.Where(m => m.wHaveWork == "Y" && m.wHaveCredit == "Y").Count().ToString(),
                wShare = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "STORE" && m.wHaveWork == "Y" && m.wHaveCredit == "Y").Count().ToString(),
                wAgent = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "AGENT" && m.wHaveWork == "Y" && m.wHaveCredit == "Y").Count().ToString(),
                wPlayer = Agent_MDMonthlyReportResult.Where(m => m.wAgentType == "GAMBLERS" && m.wHaveWork == "Y" && m.wHaveCredit == "Y").Count().ToString(),
            });

            _lst.Add(new TeamAgentModel() {
                wTeam = "開工率",
                wTotal = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wTotal) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wTotal) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wTotal)) * 100).ToString() + "%",
                wShare = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wShare) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wShare) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wShare)) * 100).ToString() + "%",
                wAgent = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wAgent) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wAgent) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wAgent)) * 100).ToString() + "%",
                wPlayer = decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wPlayer) == 0 ? "0%" : Math.Round((decimal.Parse(_lst.First(m => m.wTeam == "開工戶口").wPlayer) / decimal.Parse(_lst.First(m => m.wTeam == "總戶口").wPlayer)) * 100).ToString() + "%",
            });

            TeamAgentLstHvCredit = new ObservableCollection<TeamAgentModel>(_lst);
        }

        private async void LoadTeamRollTarget() {
            IsBusy = true;
            IsBusy4 = true;
            try {
                GetTeamTarget_MDMonthlyReportRt _rt = new GetTeamTarget_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                GetTeamTarget_MDMonthlyReportRp _rp = await _repository.GetTeamTarget_MDMonthlyReportAsync(_rt);

                GetTeamRolling_MDMonthlyReportRt _rt2 = new GetTeamRolling_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                GetTeamRolling_MDMonthlyReportRp _rp2 = await _repository.GetTeamRolling_MDMonthlyReportAsync(_rt2);

                GetTeam_MDMonthlyReportRt _rt3 = new GetTeam_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                GetTeam_MDMonthlyReportRp _rp3 = await _repository.GetTeam_MDMonthlyReportAsync(_rt3);

                if (_rp.msg == "OK" && _rp2.msg == "OK" && _rp3.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamTarget_MDMonthlyReportResult = new ObservableCollection<GetTeamTarget_MDMonthlyReportResult>(_rp.wLst);

                    } else {
                        if (TeamTarget_MDMonthlyReportResult != null)
                            TeamTarget_MDMonthlyReportResult.Clear();
                        else
                            TeamTarget_MDMonthlyReportResult = new ObservableCollection<GetTeamTarget_MDMonthlyReportResult>();
                    }

                    if (_rp2.wRecordCount > 0) {
                        TeamRolling_MDMonthlyReportResult = new ObservableCollection<GetTeamRolling_MDMonthlyReportResult>(_rp2.wLst);

                    } else {
                        if (TeamRolling_MDMonthlyReportResult != null)
                            TeamRolling_MDMonthlyReportResult.Clear();
                        else
                            TeamRolling_MDMonthlyReportResult = new ObservableCollection<GetTeamRolling_MDMonthlyReportResult>();
                    }

                    if (_rp3.wRecordCount > 0) {
                        Team_MDMonthlyReportResult = new ObservableCollection<GetTeam_MDMonthlyReportResult>(_rp3.wLst);

                    } else {
                        if (Team_MDMonthlyReportResult != null)
                            Team_MDMonthlyReportResult.Clear();
                        else
                            Team_MDMonthlyReportResult = new ObservableCollection<GetTeam_MDMonthlyReportResult>();
                    }

                    InitOverallRolling();
                    InitAllTeamTargetRolling();

                    //if (_rp.wRecordCount > 0 && _rp2.wRecordCount > 0) {

                    //} else {
                    //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //}

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
                IsBusy4 = false;
                //__loadTeamFinish = true;
            }
        }

        private async void LoadTeamAgent() {
            IsBusy2 = true;
            IsBusy3 = true;
            try {
                GetTeam_MDMonthlyReportRt _rt = new GetTeam_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                GetTeam_MDMonthlyReportRp _rp = await _repository.GetTeam_MDMonthlyReportAsync(_rt);

                GetAgent_MDMonthlyReportRt _rt2 = new GetAgent_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };
                GetAgent_MDMonthlyReportRp _rp2 = await _repository.GetAgent_MDMonthlyReportAsync(_rt2);
                if (_rp.msg == "OK" && _rp2.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        Team_MDMonthlyReportResult = new ObservableCollection<GetTeam_MDMonthlyReportResult>(_rp.wLst);

                    } else {
                        if (Team_MDMonthlyReportResult != null)
                            Team_MDMonthlyReportResult.Clear();
                        else
                            Team_MDMonthlyReportResult = new ObservableCollection<GetTeam_MDMonthlyReportResult>();
                    }

                    if (_rp2.wRecordCount > 0) {
                        Agent_MDMonthlyReportResult = new ObservableCollection<GetAgent_MDMonthlyReportResult>(_rp2.wLst);
                    } else {
                        if (Agent_MDMonthlyReportResult != null)
                            Agent_MDMonthlyReportResult.Clear();
                        else
                            Agent_MDMonthlyReportResult = new ObservableCollection<GetAgent_MDMonthlyReportResult>();
                    }

                    InitTeamAgent();

                    //if (_rp.wRecordCount > 0 && _rp2.wRecordCount > 0) {
                    //    InitTeamAgent();
                    //} else {
                    //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //}
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy2 = false;
                IsBusy3 = false;
            }
        }

        private async void LoadTeam_MDMonthlyReport() {
            try {
                GetTeam_MDMonthlyReportRt _rt = new GetTeam_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };

                GetTeam_MDMonthlyReportRp _rp = await _repository.GetTeam_MDMonthlyReportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        Team_MDMonthlyReportResult = new ObservableCollection<GetTeam_MDMonthlyReportResult>(_rp.wLst);

                    } else {
                        if (Team_MDMonthlyReportResult != null)
                            Team_MDMonthlyReportResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                //IsBusy = false;
            }
        }

        private async void LoadTeamTarget_MDMonthlyReport() {
            try {
                GetTeamTarget_MDMonthlyReportRt _rt = new GetTeamTarget_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };

                GetTeamTarget_MDMonthlyReportRp _rp = await _repository.GetTeamTarget_MDMonthlyReportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamTarget_MDMonthlyReportResult = new ObservableCollection<GetTeamTarget_MDMonthlyReportResult>(_rp.wLst);

                    } else {
                        if (TeamTarget_MDMonthlyReportResult != null)
                            TeamTarget_MDMonthlyReportResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                //IsBusy = false;
            }
        }

        private async void LoadTeamRolling_MDMonthlyReport() {
            try {
                GetTeamRolling_MDMonthlyReportRt _rt = new GetTeamRolling_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };

                GetTeamRolling_MDMonthlyReportRp _rp = await _repository.GetTeamRolling_MDMonthlyReportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamRolling_MDMonthlyReportResult = new ObservableCollection<GetTeamRolling_MDMonthlyReportResult>(_rp.wLst);

                    } else {
                        if (TeamRolling_MDMonthlyReportResult != null)
                            TeamRolling_MDMonthlyReportResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                //IsBusy = false;
            }
        }

        private async void LoadAgent_MDMonthlyReport() {
            try {
                GetAgent_MDMonthlyReportRt _rt = new GetAgent_MDMonthlyReportRt() {
                    pYearMth = _spvm.UcDateVM.wYearMth
                };

                GetAgent_MDMonthlyReportRp _rp = await _repository.GetAgent_MDMonthlyReportAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        Agent_MDMonthlyReportResult = new ObservableCollection<GetAgent_MDMonthlyReportResult>(_rp.wLst);

                        InitTeamAgent();
                    } else {
                        if (Agent_MDMonthlyReportResult != null)
                            Agent_MDMonthlyReportResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                //IsBusy = false;
            }
        }


        #endregion

    }
}
