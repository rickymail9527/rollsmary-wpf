using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentMeetUpViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }

            if (__spvmV2 != null) {
                __spvmV2.Cleanup();
            }

            if (_UcChartPieAgentContactVM != null) {
                _UcChartPieAgentContactVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentMeetUpViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public CRMDashboardAgentMeetUpViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            SearchCommand = new RelayCommand(OnSearchCommand);
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }

        #region getter and setter 
        private string __wAgentCodeIn;
        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); } }

        private ObservableCollection<GetAgentContactLstResult> __AgentContactLst = new ObservableCollection<GetAgentContactLstResult>();
        public ObservableCollection<GetAgentContactLstResult> AgentContactLst { get { return __AgentContactLst; } set { Set(() => AgentContactLst, ref __AgentContactLst, value); } }

        private ObservableCollection<GetAgentContactByAgentResult> __AgentContactPieChart = new ObservableCollection<GetAgentContactByAgentResult>();
        public ObservableCollection<GetAgentContactByAgentResult> AgentContactPieChart { get { return __AgentContactPieChart; } set { Set(() => AgentContactPieChart, ref __AgentContactPieChart, value); } }


        private GetAgentContactSituationByAgentResult __AgentContactSituation = new GetAgentContactSituationByAgentResult();
        public GetAgentContactSituationByAgentResult AgentContactSituation { get { return __AgentContactSituation; } set { Set(() => AgentContactSituation, ref __AgentContactSituation, value); } }

        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetAgentContactLst");
                }
                return __spvmV2;
            }
        }

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 10;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.UseNewStyle = true;
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAgentContactVM;
        public UcChartPieViewModel UcChartPieAgentContactVM {
            get {
                if (_UcChartPieAgentContactVM == null) {
                    _UcChartPieAgentContactVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtContactType,
                        ColorOptList = ChartColorOptLst.OptionsColor2,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAgentContactVM;

            }
        }

        private bool __IsShowFilter = false;
        public bool IsShowFilter { get { return __IsShowFilter; } set { Set(() => IsShowFilter, ref __IsShowFilter, value); } }

        //private UcCompanyViewModel _UcCompAllStatusVM;

        //public UcCompanyViewModel UcCompAllStatusVM {
        //    get {
        //        if (_UcCompAllStatusVM == null) {
        //            _UcCompAllStatusVM = new UcCompanyViewModel();
        //            _UcCompAllStatusVM.IsShowCurrCode = false;
        //            _UcCompAllStatusVM.IsShowComp = false;
        //            _UcCompAllStatusVM.wLocationText = Lang.txtArea;
        //            _UcCompAllStatusVM.wCompNo = 0;
        //            _UcCompAllStatusVM.wCageCodeIn = "";
        //        }
        //        return _UcCompAllStatusVM;
        //    }
        //}

        //private UcDateViewModel __UcTopDateVM;

        //public UcDateViewModel UcTopDateVM {
        //    get {
        //        if (__UcTopDateVM == null) {
        //            __UcTopDateVM = new UcDateViewModel();
        //            __UcTopDateVM.IsShowDate = false;
        //            __UcTopDateVM.IsShowYear = false;
        //            __UcTopDateVM.IsShowYearMth = true;
        //            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
        //                var array = LoginInfo.wPeriodCodeIn.Split('_');
        //                if (array.Length > 1) {
        //                    __UcTopDateVM.wYearMth = array[1];
        //                }
        //            } else {
        //                __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
        //            }
        //        }
        //        return __UcTopDateVM;
        //    }
        //}

        //private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        //public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
        //    get {
        //        if (__UcAgentLabelMDViewModel == null) {
        //            __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
        //            __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTMEETUP;
        //        }
        //        return __UcAgentLabelMDViewModel;
        //    }
        //}

        //private ObservableCollection<GetAgentMeetUpResult> __AgentMeetUpList = new ObservableCollection<GetAgentMeetUpResult>();

        //public ObservableCollection<GetAgentMeetUpResult> AgentMeetUpList { get { return __AgentMeetUpList; } set { Set(() => AgentMeetUpList, ref __AgentMeetUpList, value); } }

        //public List<Option> MeetUpType {
        //    get {
        //        return AgentMeetUpTypeLst.OptionsAll;
        //    }
        //}

        //private string __SelectedType = "";
        //public string SelectedType {
        //    get { return __SelectedType; }
        //    set {
        //        Set(() => SelectedType, ref __SelectedType, value);
        //        OnSearchCommand();
        //    }
        //}


        #endregion

        #region Command
        public RelayCommand ShowFilterCommand { get; private set; }
        public RelayCommand SearchCommand { get; private set; }

        private ICommand _editMeetup;
        public ICommand EditMeetup {
            get {
                if (_editMeetup == null) {
                    _editMeetup = new RelayCommand<object>((param) => EditMeetupData(param));
                }
                return _editMeetup;
            }
        }

        #endregion Command

        #region Private Function

        private void __UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadAgentContactLst();
                    break;
            }
        }

        public void LoadData() {
            if (!string.IsNullOrEmpty(wAgentCodeIn)) {
                IsBusy = true;
                {
                    try {

                        LoadAgentContactLst();
                        LoadAgentContactPieChart();
                        LoadAgentContactSituation();

                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, ex.Message);
                    } finally {
                        IsBusy = false;
                    }
                }
            }
        }

        private void OnSearchCommand() {
            UcPagerVM.PageNum = 1;
            LoadAgentContactPieChart();
        }

        private async void LoadAgentContactLst() {
            try {
                IsBusy = true;
                AgentContactLst.Clear();
                GetAgentContactLstRp _Rp = await __repository.GetAgentContactLst(new AgentService.GetAgentContactLstRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchPanelV2VM.GetSearchXML(),
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    if (_Rp.wLst.Count() > 0) {
                        AgentContactLst = new ObservableCollection<GetAgentContactLstResult>(_Rp.wLst);
                        UcPagerVM.RecordCount = AgentContactLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord + "\n");
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAgentContactPieChart() {
            try {
                IsBusy = true;
                GetAgentContactByAgentRp _Rp = await __repository.GetAgentContactByAgent(new AgentService.GetAgentContactByAgentRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchPanelV2VM.GetSearchXML(),
                });
                if (_Rp.msg == "OK") {
                    AgentContactPieChart = new ObservableCollection<GetAgentContactByAgentResult>(_Rp.wLst);

                    if (AgentContactPieChart.Count > 0) {
                        List<ChartPieModel> _agentContactList = new List<ChartPieModel>();

                        decimal sumLineTotal = (from p in AgentContactPieChart
                                                select (int)p.wGroupAgentCnt).Sum();

                        foreach (GetAgentContactByAgentResult p in AgentContactPieChart) {
                            _agentContactList.Add(new ChartPieModel {
                                wPercent = (decimal)p.wGroupAgentCnt / sumLineTotal,
                                wPointName = AgentContactMethodLst.Options.Where(o => o.Key == p.wGroupName).FirstOrDefault().Title,
                                wSubDesc = string.Format(Lang.txtAgentContactPieChartDesc, (sumLineTotal == 0) ? 0 : (p.wGroupAgentCnt / sumLineTotal), p.wGroupAgentCnt)
                            });
                        }

                        UcChartPieAgentContactVM.PieDataList = _agentContactList;
                    } else {
                        UcChartPieAgentContactVM.PieDataList = new List<ChartPieModel>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAgentContactSituation() {
            try {
                IsBusy = true;
                GetAgentContactSituationByAgentRp _Rp = await __repository.GetAgentContactSituationByAgent(new GetByAgentCodeIn() {
                    pAgentCodeIn = wAgentCodeIn
                });
                if (_Rp.msg == "OK") {
                    AgentContactSituation = _Rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        private void EditMeetupData(object pRecord) {
            GetAgentContactLstResult AgentContactData = pRecord as GetAgentContactLstResult;

            GetAgentContactResult _tmp = new GetAgentContactResult() {
                RowID = (long)AgentContactData.RowID,
                wAgentCodeIn = AgentContactData.wAgentCodeIn,
                wDeptRid = (long)AgentContactData.wDeptRid,
                wTeamRid = (long)AgentContactData.wTeamRid,
                wContactPersonRid = (long)AgentContactData.wContactPersonRid,
                wContactMethod = AgentContactData.wContactMethod,
                wContactContent = AgentContactData.wContactContent,
                wExpenseAmt = (decimal)AgentContactData.wExpenseAmt,
                wCurrCode = AgentContactData.wCurrCode,
                wRemark = AgentContactData.wRemark,
                wContactCategory = AgentContactData.wContactCategory,
                wContactDateTime = (DateTime)AgentContactData.wContactDateTime,
                wContactLocation = AgentContactData.wContactLocation,
                wContactNumber = AgentContactData.wContactNumber,
                wCurDateTime = (DateTime)AgentContactData.wCurDateTime
            };

            ModelBase _param = new ModelBase() { bData = _tmp, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL, bRowID = (long)AgentContactData.RowID };

            //CreatePage(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, "", _param, true, _param.bActionType, false);

            LoadAgentContactLst();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion  Private Function

    }
}
