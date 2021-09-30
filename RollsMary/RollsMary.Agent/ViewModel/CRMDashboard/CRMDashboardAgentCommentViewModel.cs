using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Share.Global.Constants;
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
    public class CRMDashboardAgentCommentViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__UcComplaintPagerVM != null) {
                __UcComplaintPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcComplaintPagerVM.Cleanup();
            }

            if (__UcRequestPagerVM != null) {
                __UcRequestPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcRequestPagerVM.Cleanup();
            }

            if (__UcAdvicePagerVM != null) {
                __UcAdvicePagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcAdvicePagerVM.Cleanup();
            }

            if (__UcChartXYBarComplaintVM != null) {
                __UcChartXYBarComplaintVM.Cleanup();
            }

            if (__UcChartXYBarRequestVM != null) {
                __UcChartXYBarRequestVM.Cleanup();
            }

            if (__SearchAdvicePanelV2VM != null) {
                __SearchAdvicePanelV2VM.Cleanup();
            }

            if (__SearchRequestPanelV2VM != null) {
                __SearchRequestPanelV2VM.Cleanup();
            }

            if (__SearchComplaintPanelV2VM != null) {
                __SearchComplaintPanelV2VM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCommentViewModel>(TypeKey);
        }

        public CRMDashboardAgentCommentViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            SearchComplaintCommand = new RelayCommand(OnSearchComplaintCommand);
            SearchRequestCommand = new RelayCommand(OnSearchRequestCommand);
            SearchAdviceCommand = new RelayCommand(OnSearchAdviceCommand);
            ShowComplaintFilterCommand = new RelayCommand(ShowComplaintFilter);
            ShowAdviceFilterCommand = new RelayCommand(ShowAdviceFilter);
            ShowRequestFilterCommand = new RelayCommand(ShowRequestFilter);
        }

        #region getter and setter 

        private Service.IAgentRepository __repository;
        private ObservableCollection<GetComplaintLstResult> __AgentComplaintLst;
        public ObservableCollection<GetComplaintLstResult> AgentComplaintLst { get { return __AgentComplaintLst; } set { Set(() => AgentComplaintLst, ref __AgentComplaintLst, value); } }

        private ObservableCollection<GetAdviceLstResult> __AgentRequestLst;
        public ObservableCollection<GetAdviceLstResult> AgentRequestLst { get { return __AgentRequestLst; } set { Set(() => AgentRequestLst, ref __AgentRequestLst, value); } }


        private ObservableCollection<GetAdviceLstResult> __AgentAdviceLst;
        public ObservableCollection<GetAdviceLstResult> AgentAdviceLst { get { return __AgentAdviceLst; } set { Set(() => AgentAdviceLst, ref __AgentAdviceLst, value); } }

        private GetAgentCommentSituationByAgentResult __AgentCommentSituation;
        public GetAgentCommentSituationByAgentResult AgentCommentSituation { get { return __AgentCommentSituation; } set { Set(() => AgentCommentSituation, ref __AgentCommentSituation, value); } }


        private UcPagerViewModel __UcComplaintPagerVM;

        public UcPagerViewModel UcComplaintPagerVM {
            get {
                if (__UcComplaintPagerVM == null) {
                    __UcComplaintPagerVM = new UcPagerViewModel();
                    __UcComplaintPagerVM.PageSize = 10;
                    __UcComplaintPagerVM.PageNum = 1;
                    __UcComplaintPagerVM.UseNewStyle = true;
                    __UcComplaintPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcComplaintPagerVM;
            }
        }

        private UcPagerViewModel __UcRequestPagerVM;

        public UcPagerViewModel UcRequestPagerVM {
            get {
                if (__UcRequestPagerVM == null) {
                    __UcRequestPagerVM = new UcPagerViewModel();
                    __UcRequestPagerVM.PageSize = 10;
                    __UcRequestPagerVM.PageNum = 1;
                    __UcRequestPagerVM.UseNewStyle = true;
                    __UcRequestPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcRequestPagerVM;
            }
        }

        private UcPagerViewModel __UcAdvicePagerVM;

        public UcPagerViewModel UcAdvicePagerVM {
            get {
                if (__UcAdvicePagerVM == null) {
                    __UcAdvicePagerVM = new UcPagerViewModel();
                    __UcAdvicePagerVM.PageSize = 10;
                    __UcAdvicePagerVM.PageNum = 1;
                    __UcAdvicePagerVM.UseNewStyle = true;
                    __UcAdvicePagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcAdvicePagerVM;
            }
        }

        private UcChartXYBarViewModel __UcChartXYBarComplaintVM;
        public UcChartXYBarViewModel UcChartXYBarComplaintVM {
            get {
                if (__UcChartXYBarComplaintVM == null) {
                    __UcChartXYBarComplaintVM = new UcChartXYBarViewModel() {
                        ChartTitle = Lang.txtComplain
                        , HorizontalBar = false
                        , AxisXTitle = "(" + Lang.txtNumberOfTimes + ")"
                        , AxisYTitle = "(" + Lang.wMontly + ")"
                    };
                }
                return __UcChartXYBarComplaintVM;
            }
        }

        private UcChartXYBarViewModel __UcChartXYBarRequestVM;
        public UcChartXYBarViewModel UcChartXYBarRequestVM {
            get {
                if (__UcChartXYBarRequestVM == null) {
                    __UcChartXYBarRequestVM = new UcChartXYBarViewModel() {
                        ChartTitle = Lang.txtRequest
                        , HorizontalBar = false
                        , AxisXTitle = "(" + Lang.txtNumberOfTimes + ")"
                        , AxisYTitle = "(" + Lang.wMontly + ")"
                    };
                }
                return __UcChartXYBarRequestVM;
            }
        }

        private SearchPanelV2ViewModel __SearchComplaintPanelV2VM;
        public SearchPanelV2ViewModel SearchComplaintPanelV2VM {
            get {
                if (__SearchComplaintPanelV2VM == null) {
                    __SearchComplaintPanelV2VM = new SearchPanelV2ViewModel("GetComplaintLst");
                }
                return __SearchComplaintPanelV2VM;
            }
        }

        private SearchPanelV2ViewModel __SearchRequestPanelV2VM;
        public SearchPanelV2ViewModel SearchRequestPanelV2VM {
            get {
                if (__SearchRequestPanelV2VM == null) {
                    __SearchRequestPanelV2VM = new SearchPanelV2ViewModel("GetAdviceLst");
                }
                return __SearchRequestPanelV2VM;
            }
        }

        private SearchPanelV2ViewModel __SearchAdvicePanelV2VM;
        public SearchPanelV2ViewModel SearchAdvicePanelV2VM {
            get {
                if (__SearchAdvicePanelV2VM == null) {
                    __SearchAdvicePanelV2VM = new SearchPanelV2ViewModel("GetAdviceLst");
                }
                return __SearchAdvicePanelV2VM;
            }
        }

        private bool __IsShowComplaintFilter = false;
        public bool IsShowComplaintFilter { get { return __IsShowComplaintFilter; } set { Set(() => IsShowComplaintFilter, ref __IsShowComplaintFilter, value); } }

        private bool __IsShowRequestFilter = false;
        public bool IsShowRequestFilter { get { return __IsShowRequestFilter; } set { Set(() => IsShowRequestFilter, ref __IsShowRequestFilter, value); } }

        private bool __IsShowAdviceFilter = false;
        public bool IsShowAdviceFilter { get { return __IsShowAdviceFilter; } set { Set(() => IsShowAdviceFilter, ref __IsShowAdviceFilter, value); } }
        public string wAgentCodeIn { get; set; }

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

        //private UcDateRangeViewModel _UcDateVM;

        //public UcDateRangeViewModel UcDateVM {
        //    get {
        //        if (_UcDateVM == null) {
        //            _UcDateVM = new UcDateRangeViewModel();
        //            _UcDateVM.IsShowTimePeriod = true;
        //            _UcDateVM.IsShowDateRange = true;
        //        }
        //        return _UcDateVM;
        //    }
        //}

        //private ObservableCollection<Option> _CommentType;
        //public List<Option> CommentType {
        //    get {
        //if (_CommentType == null) {
        //    _CommentType = new ObservableCollection<Option>();
        //    _CommentType.Add(new Option() { Key = "A", Title = "全部" });
        //    _CommentType.Add(new Option() { Key = "R", Title = "意見/需求" });
        //    _CommentType.Add(new Option() { Key = "C", Title = "投訴" });
        //}
        //return _CommentType;
        //        return CRMCommentTypeLst.OptionsAll;
        //    }
        //}



        //private string _SelectedType;
        //public string SelectedType {
        //    get { return _SelectedType; }
        //    set {
        //        Set(() => SelectedType, ref _SelectedType, value);
        //        if (OriginalList != null) {
        //            AgentCommentDtl = new ObservableCollection<GetAgentCommentResult>(_SelectedType == "A" ? OriginalList : OriginalList.Where(x => x.wType == _SelectedType));
        //        }
        //    }
        //}

        #endregion


        #region Command
        public RelayCommand ShowComplaintFilterCommand { get; private set; }
        public RelayCommand SearchComplaintCommand { get; private set; }

        public RelayCommand ShowRequestFilterCommand { get; private set; }
        public RelayCommand SearchRequestCommand { get; private set; }

        public RelayCommand ShowAdviceFilterCommand { get; private set; }
        public RelayCommand SearchAdviceCommand { get; private set; }

        private ICommand _editComplaint;

        public ICommand EditComplaint {
            get {
                if (_editComplaint == null) {
                    _editComplaint = new RelayCommand<object>((param) => EditComplaintData(param));
                }
                return _editComplaint;
            }
        }

        private ICommand _editAdvice;

        public ICommand EditAdvice {
            get {
                if (_editAdvice == null) {
                    _editAdvice = new RelayCommand<object>((param) => EditAdviceData(param));
                }
                return _editAdvice;
            }
        }

        #endregion Command

        #region Private Function

        private void OnSearchAdviceCommand() {
            UcAdvicePagerVM.PageNum = 1;
        }

        private void OnSearchRequestCommand() {
            UcRequestPagerVM.PageNum = 1;
            LoadRequestBarChart();
        }

        private void OnSearchComplaintCommand() {
            UcComplaintPagerVM.PageNum = 1;
            LoadComplaintBarChart();
        }

        //private void onSearchCommand() {
        //    if (UcDateVM.wFmDate.HasValue && UcDateVM.wToDate.HasValue) {
        //        IsBusy = true;
        //        OriginalList.Clear();
        //        AgentCommentDtl.Clear();
        //        var rp = __repository.GetAgentComment(new AgentService.GetAgentCommentRt() {
        //            pAgentCodeIn = wAgentCodeIn,
        //            pType = string.IsNullOrEmpty(SelectedType) ? "A" : SelectedType,
        //            pLangCode = LoginInfo.wUsrSysLang,
        //            pDateFrom = UcDateVM.wFmDate.Value,
        //            pDateTo = UcDateVM.wToDate.Value,
        //            pCompNo = UcCompAllStatusVM.wCompNo,
        //            pLocation = UcCompAllStatusVM.wLocation
        //        });
        //        if (rp.wRecordCount > 0) {
        //            OriginalList = rp.wLst.ToList();
        //            AgentCommentDtl = new ObservableCollection<GetAgentCommentResult>(OriginalList);
        //        } else {
        //            ShowMessage(Share.Global.Constants.DialogType.Information, Lang.global_msgNoRecord);
        //        }
        //        IsBusy = false;
        //    } else {
        //        ShowMessage(Share.Global.Constants.DialogType.Caution, Lang.msgRptNeedDate);
        //    }
        //}

        private void __UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (sender.Equals(UcComplaintPagerVM)) {
                        LoadComplaintLst();
                        LoadComplaintBarChart();
                    } else if (sender.Equals(UcRequestPagerVM)) {
                        LoadRequestLst();
                        LoadRequestBarChart();
                    } else if (sender.Equals(UcAdvicePagerVM))
                        LoadAdviceLst();
                    break;
            }
        }

        private async void LoadAgentCommentSituation() {
            try {
                IsBusy = true;
                GetAgentCommentSituationByAgentRp _Rp = await __repository.GetAgentCommentSituationByAgent(new GetByAgentCodeIn() {
                    pAgentCodeIn = wAgentCodeIn
                });
                if (_Rp.msg == "OK") {
                    AgentCommentSituation = _Rp.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAdviceLst() {
            try {
                IsBusy = true;
                GetAdviceLstRp _Rp = await __repository.GetAdviceLst(new AgentService.GetAdviceLstRt() {
                    pType = "02",
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchAdvicePanelV2VM.GetSearchXML(),
                    bPageNum = UcAdvicePagerVM.PageNum,
                    bPageSize = UcAdvicePagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    if (_Rp.wLst.Count() > 0) {
                        AgentAdviceLst = new ObservableCollection<GetAdviceLstResult>(_Rp.wLst);
                        UcAdvicePagerVM.RecordCount = (int)AgentAdviceLst.Select(s => s.wRecordCount).FirstOrDefault();
                    } else {
                        AgentAdviceLst = new ObservableCollection<GetAdviceLstResult>();
                        UcAdvicePagerVM.RecordCount = 0;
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

        private async void LoadRequestLst() {
            try {
                IsBusy = true;
                GetAdviceLstRp _Rp = await __repository.GetAdviceLst(new AgentService.GetAdviceLstRt() {
                    pType = "01",
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchRequestPanelV2VM.GetSearchXML(),
                    bPageNum = UcRequestPagerVM.PageNum,
                    bPageSize = UcRequestPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    if (_Rp.wLst.Count() > 0) {
                        AgentRequestLst = new ObservableCollection<GetAdviceLstResult>(_Rp.wLst);
                        UcRequestPagerVM.RecordCount = (int)AgentRequestLst.Select(s => s.wRecordCount).FirstOrDefault();
                    } else {
                        AgentRequestLst = new ObservableCollection<GetAdviceLstResult>();
                        UcRequestPagerVM.RecordCount = 0;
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

        private async void LoadComplaintLst() {
            try {
                IsBusy = true;
                GetComplaintLstRp _Rp = await __repository.GetComplaintLst(new AgentService.GetComplaintLstRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchComplaintPanelV2VM.GetSearchXML(),
                    bPageNum = UcComplaintPagerVM.PageNum,
                    bPageSize = UcComplaintPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    if (_Rp.wLst.Count() > 0) {
                        AgentComplaintLst = new ObservableCollection<GetComplaintLstResult>(_Rp.wLst);
                        UcComplaintPagerVM.RecordCount = (int)AgentComplaintLst.Select(s => s.wRecordCount).FirstOrDefault();
                    } else {
                        AgentComplaintLst = new ObservableCollection<GetComplaintLstResult>();
                        UcComplaintPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord + "\n");
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
                RaisePropertyChanged("AgentComplaintLst");
            }
        }

        private async void LoadRequestBarChart() {
            try {
                IsBusy = true;
                GetAdviceByAgentRp _Rp = await __repository.GetAdviceByAgent(new AgentService.GetAdviceByAgentRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchComplaintPanelV2VM.GetSearchXML()
                });
                if (_Rp.msg == "OK") {
                    List<ChartXYBarModel> _barDataList = new List<ChartXYBarModel>();
                    List<GetAdviceByAgentResult> _dataList = new List<GetAdviceByAgentResult>(_Rp.wLst);
                    if (_Rp.wLst.Count() != 0) {
                        for (int i = 1; i <= 12; i++) {
                            _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = _dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault() == null ?
                                            0 : (int)_dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault().wGroupAgentCnt,
                                wBarDesc = string.Format("{0}{1}", _dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault() == null ?
                                0 : (int)_dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault().wGroupAgentCnt, Lang.txtNumberOfTimesShort),
                                wArgumentDesc = string.Format("{0}{1}", i, Lang.wMonth),//1月
                            });
                        }
                        UcChartXYBarRequestVM.BarDataList = _barDataList;
                    } else {
                        UcChartXYBarRequestVM.BarDataList = _barDataList;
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

        private async void LoadComplaintBarChart() {
            try {
                IsBusy = true;
                GetComplaintByAgentRp _Rp = await __repository.GetComplaintByAgent(new AgentService.GetComplaintByAgentRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pConditionXML = SearchComplaintPanelV2VM.GetSearchXML()
                });
                if (_Rp.msg == "OK") {
                    List<ChartXYBarModel> _barDataList = new List<ChartXYBarModel>();
                    List<GetComplaintByAgentResult> _dataList = new List<GetComplaintByAgentResult>(_Rp.wLst);
                    if (_Rp.wLst.Count() != 0) {
                        for (int i = 1; i <= 12; i++) {
                            _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = _dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault() == null ?
                                            0 : (int)_dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault().wGroupAgentCnt,
                                wBarDesc = string.Format("{0}{1}", _dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault() == null ?
                                0 : (int)_dataList.Where(d => d.wGroupName == i.ToString()).FirstOrDefault().wGroupAgentCnt, Lang.txtNumberOfTimesShort),
                                wArgumentDesc = string.Format("{0}{1}", i, Lang.wMonth),//1月
                            });
                        }
                        UcChartXYBarComplaintVM.BarDataList = _barDataList;
                    } else {
                        UcChartXYBarComplaintVM.BarDataList = _barDataList;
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

        public void LoadData() {
            if (!string.IsNullOrEmpty(wAgentCodeIn)) {
                IsBusy = true;
                {
                    try {
                        LoadComplaintLst();
                        LoadComplaintBarChart();
                        LoadRequestLst();
                        LoadRequestBarChart();
                        LoadAdviceLst();
                        LoadAgentCommentSituation();
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, ex.Message);
                    } finally {
                        IsBusy = false;
                    }
                }
            }
        }

        private void ShowRequestFilter() {
            IsShowRequestFilter = !IsShowRequestFilter;
        }

        private void ShowAdviceFilter() {
            IsShowAdviceFilter = !IsShowAdviceFilter;
        }

        private void ShowComplaintFilter() {
            IsShowComplaintFilter = !IsShowComplaintFilter;
        }

        private void EditComplaintData(object pRecord) {
            GetComplaintLstResult _rec = pRecord as GetComplaintLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CORPEVENTLST, bRowID = (long)(pRecord as GetComplaintLstResult).RowID };
            //CreatePopup(typeof(ComplaintDtlView), "", _param, true, _param.bActionType);
            CreatePopup("CRM.Other.dll", "CRM.Other.View.ComplaintDtlView", "COMPLAINTDTL", _param, true, _param.bActionType);

            LoadComplaintLst();
        }

        private void EditAdviceData(object pRecord) {
            GetAdviceLstResult _rec = pRecord as GetAdviceLstResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ADVICELST, bRowID = (long)(pRecord as GetAdviceLstResult).RowID };
            //CreatePopup(typeof(AdviceDtlView), "", _param, true, _param.bActionType);
            CreatePopup("CRM.Other.dll", "CRM.Other.View.AdviceDtlView", "ADVICEDTL", _param, true, _param.bActionType);

            LoadAdviceLst();
            LoadRequestLst();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion  Private Function
    }
}
