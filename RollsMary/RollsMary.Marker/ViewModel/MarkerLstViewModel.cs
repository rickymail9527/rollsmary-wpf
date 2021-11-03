using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    /*
       借貸 > 貸款管理, 個人貸款管理
       只有一個field, wIOUType的區別
       一般借貸, wIOUType = 'IOU'
        個人借貸, wIOUType = 'CH'
    */
    public class MarkerLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MarkerLstViewModel>(TypeKey);
        }

        private IMarkerRepository _repository;

        private BottomSearchMessage _searchMessage;
        private bool _isSearch = false;

        public MarkerLstViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            SetFunctionCodeAndTitle(base.MenuFunctionCd);

            //@@ModuleTitle = this.TitleName;

            base.Set_ViewModel();
        }
        public override void Preload() {
            //if (_spvm != null) {
            //    _spvm.UcDateTimePeriodVM.wToDateTime = (Utils.Now > (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate)) ? Utils.Now : (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate);
            //}

            if (ParamIn != null) {
                if (ParamIn is BottomSearchMessage) {
                    _searchMessage = ParamIn as BottomSearchMessage;
                    _isSearch = true;
                    SetFunctionCodeAndTitle(_searchMessage.bFunctionCd);
                } else {
                    SetFunctionCodeAndTitle(ParamIn.bFunctionCd);
                }
            } else {
                SetFunctionCodeAndTitle(base.MenuFunctionCd);
            }

            Set_CommandEnable(CommandLst.AddCommand, true, false);
            Set_CommandEnable(CommandLst.ExportCommand, true, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Set_ViewModel();


            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    //GetIOUTran_ReturnResult
        //    //GetIOUTran_ByCageResult
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetIOUTran_ReturnResult":
        //            base.Base_ListViewExport<GetIOUTran_ReturnResult>(pListView);
        //            break;
        //        case "GetIOUTran_ByCageResult":
        //            base.Base_ListViewExport<GetIOUTran_ByCageResult>(pListView);
        //            break;
        //    }
        //}


        //commands
        #region "commands"
        public override void Run_AddCommand() {

            ModelBase _param = null;
            Type = MarkerActionType.Marker;

            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                _param = new Model.MarkerModel() {
                    bData = new GetIOUTran_ByCageResult(),
                    bActionType = ActionType.INSERT,
                    bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTLV2 : ViewModelCode.MARKERDTLV2_CH,
                    wMarkerType = (FunctionCd == ViewModelCode.MARKERLST) ? MarkerType.IOU : MarkerType.CH
                };
            } else {
                _param = new ModelBase() { bData = new GetIOUTran_ByCageResult(), bActionType = ActionType.INSERT, bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTL : ViewModelCode.MARKERDTL_C, };
            }

            CreatePageMarkerDtl(_param);
            // base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                //SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _isSearch = false;
            UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        #endregion "commands"

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //日期， 地區，公司，貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowLocation = true, pCompIsShowCurrCode = true });
                    var _statusList = new List<Option>();
                    _statusList.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _statusList.Add(new Option() { Title = Lang.global_onlyIOUStatusOpen, Key = "O" });
                    _statusList.Add(new Option() { Title = Lang.global_onlyIOUStatusComplete, Key = "C" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _statusList });
                    //單號碼
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 5, pText_Text = Lang.wRefNo, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = true;
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtUpperAgent;
                    // _spvm.UcDateTimePeriodVM.Reset();

                    //_spvm.UcDateTimePeriod2VM.Reset();
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetIOUTran_ByCageResult> _IOUTran_ByCageResult;
        public ObservableCollection<GetIOUTran_ByCageResult> IOUTran_ByCageResult {
            get { return _IOUTran_ByCageResult; }
            set { Set(() => IOUTran_ByCageResult, ref _IOUTran_ByCageResult, value); }
        }

        private IOUType __pageType = IOUType.IOU;
        public IOUType PageType {
            get { return __pageType; }
            set {
                if (!ReferenceEquals(__pageType, value)) {
                    Set(() => PageType, ref __pageType, value);
                }

            }
        }

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<GetIOUTran_ByCageResult>((param) => OnSelectionChangedCommand(param));
                }
                return _selectionChangedCommand;
            }
        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _PopDetail;
        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        private ObservableCollection<GetIOUTran_ReturnResult> _IOUTran_ReturnResult;
        public ObservableCollection<GetIOUTran_ReturnResult> IOUTran_ReturnResult {
            get { return _IOUTran_ReturnResult; }
            set {
                Set(() => IOUTran_ReturnResult, ref _IOUTran_ReturnResult, value);

            }
        }


        public Visibility VisReturnPanel {
            get {
                if (IOUTran_ReturnResult != null && IOUTran_ReturnResult.Count() > 0) {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            }

        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }


        private string _TxtMarkReturnTitle;
        public string TxtMarkReturnTitle {
            get { return _TxtMarkReturnTitle; }
            set { Set(() => TxtMarkReturnTitle, ref _TxtMarkReturnTitle, value); }
        }

        private GetIOUTran_ByCageResult _SelectedIOUTran_ByCageResult;

        private ICommand _ReturnGrid;
        public ICommand ReturnGrid {
            get {
                if (_ReturnGrid == null) {
                    _ReturnGrid = new RelayCommand<object>((param) => ReturnData(param));
                }
                return _ReturnGrid;
            }
        }


        private MarkerActionType Type = MarkerActionType.Marker;
        #endregion

        #region function
        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetIOUTran_ByCageResult)pRecord).wGuid);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();

            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private void OnEditRollingCentre(Object pRecord) {
            //Call Edit Rolling Centre Model 
            if (pRecord == null || !(pRecord is GetIOUTran_ByCageResult)) {
                return;
            }

            if (String.IsNullOrEmpty((pRecord as GetIOUTran_ByCageResult).wRelatedRefNo)) {
                return;
            } else if ((pRecord as GetIOUTran_ByCageResult).wPlayType.ToUpper() == "A") {

                if (string.IsNullOrEmpty(pRecord.GetType().GetProperty("wBatchGuid").GetValue(pRecord, null).ToString())) {
                    return;
                }

                //-------------For edit unit "A' Record---
                CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL
                    , new ModelBase() {
                        bActionType = ActionType.EDIT
                                        , bAgentCodeIn = (pRecord as GetIOUTran_ByCageResult).wAgentCodeIn
                                        , bGuid = (pRecord as GetIOUTran_ByCageResult).wBatchGuid
                                        , bRefNo = (pRecord as GetIOUTran_ByCageResult).wRelatedRefNo
                    }, ActionType.EDIT);
            } else if ((pRecord as GetIOUTran_ByCageResult).wPlayType.ToUpper() == "B") {
                //---------------For edit unit "B" Record---
                CallBPlayPopup(pRecord);
            }
        }

        private async void CallBPlayPopup(Object pRecord) {
            try {
                IsBusy = true;
                GetIOUTran_ByCageResult objResult = (GetIOUTran_ByCageResult)pRecord;

                if (!string.IsNullOrEmpty(objResult.wRelatedRefNo)) {
                    GetBPlayTranDtl_MarkerRp _u = await _repository.GetBPlayTranDtl_MarkerAsync(new GetBPlayTranDtl_MarkerRt() {
                        pAgentCodeIn = objResult.wAgentCodeIn, //"1000049270"
                        pStartDate = null,
                        pEndDate = null,
                        pGameSite = 0,
                        pBPlayTranRefNo = objResult.wRelatedRefNo, //"BTA00885"
                        pSettleDate = null,
                        pStatusBPlay = null,
                        pRollTranYearMth = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pCageCodeIn = "",
                        bPageNum = 1,
                        bPageSize = 20
                    });
                    if (_u.wRecordCount > 0) {
                        GetBPlayTranDtl_MarkerResult _bRst = new GetBPlayTranDtl_MarkerResult();
                        _bRst = _u.wLst.FirstOrDefault();
                        CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL,
                            new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _bRst.wRefNo, pCapitalType = _bRst.wCapitalType, pCapLimit = _bRst.wCapLimit ?? 'N', pBPlayRollSource = _bRst.wRollSource, bActionType = ActionType.EDIT, pRateType = _bRst.wRateType },
                            new BPlayModel() { bRowID = _bRst.RowID, bRefNo = _bRst.wRefNo, pBPlayTranRID = _bRst.wBPlayTranRID }, ActionType.EDIT);
                    }
                }
            } catch (Exception) {
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData() {
            try {

                IsBusy = true;
                if (!_isSearch) {
                    if (IOUTran_ReturnResult != null) {
                        IOUTran_ReturnResult.Clear();
                    }
                    GetIOUTran_ByCageRt _rt = new GetIOUTran_ByCageRt() { };
                    _rt.pAllLevelAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                    _rt.pStatus = SearchPanelVM.UcList1VM.Key;
                    if (_rt.pStatus == "O") {
                        _rt.pPendingAmount = 0;
                    }

                    _rt.pLineGrp = LoginInfo.wLineGrp;
                    _rt.pIOUType = __pageType.ToString();
                    _rt.pCurDateFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate;
                    _rt.pCurDateTo = SearchPanelVM.UcDateTimePeriodVM.wToDate;
                    _rt.pCompNo = SearchPanelVM.UcCompanyVM.wCompNo;
                    _rt.pRefNo = SearchPanelVM.wText1;
                    _rt.pCompLocation = SearchPanelVM.UcCompanyVM.wLocation;
                    _rt.pCompLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation != null ? SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp : string.Empty;
                    _rt.pCurrCode = SearchPanelVM.UcCompanyVM.wCurrCode;
                    _rt.bPageNum = _UcPagerVM.PageNum;
                    _rt.bPageSize = _UcPagerVM.PageSize;
                    _rt.pCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn;

                    GetIOUTran_ByCageRp _c = await _repository.GetIOUTran_ByCage(_rt);
                    if (_c.msg == "OK") {
                        if (_c.wRecordCount > 0) {
                            IOUTran_ByCageResult = new ObservableCollection<GetIOUTran_ByCageResult>(_c.wLst);
                            _UcPagerVM.RecordCount = IOUTran_ByCageResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                            if (_spvm != null) {
                                _spvm.ShowShortSearchPanel();
                            }
                        } else {
                            _UcPagerVM.RecordCount = 0;
                            if (IOUTran_ByCageResult != null) {
                                IOUTran_ByCageResult.Clear();
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }
                } else {
                    GetIOUTran_BySearchRt _rt = new GetIOUTran_BySearchRt() {
                        pRefNo = _searchMessage.bRefNo,
                        pAgentCode = _searchMessage.pAgentCode,
                        pAgentCName = _searchMessage.pAgentCName,
                        pAgentEName = _searchMessage.pAgentEName,
                        pType = _searchMessage.pType,
                        bPageNum = _UcPagerVM.PageNum,
                        bPageSize = _UcPagerVM.PageSize
                    };
                    GetIOUTran_BySearchRp _c = await _repository.GetIOUTran_BySearch(_rt);
                    if (_c.msg == "OK") {
                        if (_c.wRecordCount > 0) {
                            List<GetIOUTran_BySearchResult> _temp = _c.wLst.ToList();
                            IOUTran_ByCageResult = new ObservableCollection<GetIOUTran_ByCageResult>();
                            _temp.ForEach(e => IOUTran_ByCageResult.Add(e.CastWithPropertyNames<GetIOUTran_ByCageResult>()));
                            _UcPagerVM.RecordCount = IOUTran_ByCageResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        } else {
                            _UcPagerVM.RecordCount = 0;
                            if (IOUTran_ByCageResult != null) {
                                IOUTran_ByCageResult.Clear();
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }
                }
            } catch (System.Exception) {

                throw;
            } finally {
                IsBusy = false;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.MARKERLST) {
                if (pParam.bType == "ShowNameColumn") VisNameColumn = true; return;
            }

            switch (Type) {
                case MarkerActionType.Marker:
                    CreatePageMarkerDtl(pParam);
                    break;
                case MarkerActionType.Return:
                    /* Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
                            pLibraryName = typeof(MarkerReturnDtlView).Module.Name,
                            pNamespace = typeof(MarkerReturnDtlView).FullName,
                            pMenuFunctionCd = ViewModelCode.MARKERDRETURNDTL,
                            pParentTypeKey = TypeKey,
                            pParam = pParam,
                            pViewModelInitObject = pParam.Data,
                            pActionType = pParam.ActionType,
                            //pPassBackObject = SearchPanelVM
                            pPassBackObject = pParam,

                        });*/
                    CreatePopup(typeof(MarkerReturnDtlView), typeof(MarkerReturnDtlView).Name, new ModelBase() {
                        bRowID = ((GetIOUTran_ByCageResult)pParam.bData).RowID,
                        bData = pParam.bData,
                        bFunctionCd = FunctionCd == ViewModelCode.MARKERLST ? ViewModelCode.MARKERRETURNDTL : ViewModelCode.MARKERRETURNDTL_C,
                        bActionType = ActionType.EDIT
                    },
                                true, ActionType.EDIT);
                    break;
                    //AgentInfoLite已经改成Template
                    //case MarkerActionType.AgentInfoList:
                    //    if (pParam.bData is GetIOUTran_ByCageResult) {
                    //        GetIOUTran_ByCageResult _data = pParam.bData as GetIOUTran_ByCageResult;

                    //        CreatePopup_AgentSummary(_data.wAgentCodeIn);

                    //    }
                    //    break;

            }


        }


        private void SetFunctionCodeAndTitle(string pViewType) {
            if (pViewType == ViewModelCode.MARKERLST_C) {
                FunctionCd = ViewModelCode.MARKERLST_C;
                TitleName = Lang.typeMARKERLST_C_Core;
                PageType = IOUType.CH;
            } else {
                FunctionCd = ViewModelCode.MARKERLST;
                TitleName = Lang.typeMARKERLST_Core;
                PageType = IOUType.IOU;
            }
        }
        private void OnSelectionChangedCommand(GetIOUTran_ByCageResult g) {
            try {
                //  ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                if (g != null) {
                    _SelectedIOUTran_ByCageResult = g;
                    TxtMarkReturnTitle = _SelectedIOUTran_ByCageResult.wRefNo + Lang.txtRelatedMarkerReturn;
                    LoadReturnData();
                }
            } catch (Exception) {

            }
        }

        private async void LoadReturnData() {
            try {

                IsReturnBusy = true;
                GetIOUTran_ReturnRt _rt = new GetIOUTran_ReturnRt() { };
                _rt.pRefNo = _SelectedIOUTran_ByCageResult.wRefNo;
                _rt.pTranType = "R";
                _rt.pLineGrp = LoginInfo.wLineGrp;

                GetIOUTran_ReturnRp _c = await _repository.GetIOUTran_Return(_rt);
                if (_c.msg == "OK") {
                    if (_c.wLst.Count() > 0) {
                        IOUTran_ReturnResult = new ObservableCollection<GetIOUTran_ReturnResult>(_c.wLst);
                    } else {
                        if (IOUTran_ReturnResult != null) {
                            IOUTran_ReturnResult.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
                RaisePropertyChanged("VisReturnPanel");

                IsReturnBusy = false;
            } catch (System.Exception) {

                throw;
            }
        }

        private void CreatePageMarkerDtl(ModelBase pParam) {
            if (LoginInfo.wIsDICJ && SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage(typeof(MarkerDtlV2_DICJView).Module.Name, typeof(MarkerDtlV2_DICJView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            } else if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage(typeof(MarkerDtlV2View).Module.Name, typeof(MarkerDtlV2View).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            } else {
                CreatePage(typeof(MarkerDtlView).Module.Name, typeof(MarkerDtlView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            }

        }

        private void EditData(object pRecord) {
            Type = MarkerActionType.Marker;

            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), new Model.MarkerModel() {
                    bData = (GetIOUTran_ByCageResult)pRecord,
                    bActionType = ActionType.EDIT,
                    bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTLV2 : ViewModelCode.MARKERDTLV2_CH,
                    wMarkerType = (FunctionCd == ViewModelCode.MARKERLST) ? MarkerType.IOU : MarkerType.CH,
                    bRowID = ((GetIOUTran_ByCageResult)pRecord).RowID, bPageActionType = 'U'
                });
            } else {
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = (GetIOUTran_ByCageResult)pRecord, bActionType = ActionType.EDIT, bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTL : ViewModelCode.MARKERDTL_C, bRowID = ((GetIOUTran_ByCageResult)pRecord).RowID, bPageActionType = 'U' });
            }
        }

        private void ReturnData(object pRecord) {
            Type = MarkerActionType.Return;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = (GetIOUTran_ByCageResult)pRecord, bActionType = ActionType.EDIT });
        }



        private void ExcelReport() {
            string _allAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" : _spvm.UcAgentCodeVM.wAgentCodeIn;
            string _status = _spvm.UcList1VM.Key;
            int _compNo = _spvm.UcCompanyVM.wCompNo;
            string _refNo = _spvm.wText1;
            string _fmDateStr = (_spvm.UcDateTimePeriodVM.wFmDate != null) ? _spvm.UcDateTimePeriodVM.wFmDate.Value.ToString(ConstantString.STR_DATETIME_LONG) : string.Empty;
            string _toDateStr = (_spvm.UcDateTimePeriodVM.wToDate != null) ? _spvm.UcDateTimePeriodVM.wToDate.Value.ToString(ConstantString.STR_DATETIME_LONG) : string.Empty;
            //ConstantString.STR_SYS_DATETIME)
            string strExtend = string.Format("pReport={0}&pAllLevelAgentCodeIn={1}&pStatus={2}"
                                           + "&pFDate={3}&pTDate={4}"
                                           + "&pCompNo={5}&pRefNo={6}&pLineGrp={7}&pIOUType={8}&pCurrCode={9}&pLocationGrp={10}"
                                           , "rVwIOUTranByCage", _allAgentCodeIn, _status
                                           , _fmDateStr, _toDateStr
                                           , _compNo, _refNo, LoginInfo.wLineGrp, __pageType.ToString(), (_spvm.UcCompanyVM.wCurrCode == null) ? "HKD" : _spvm.UcCompanyVM.wCurrCode, _spvm.UcCompanyVM.SelectedCompany.wLocationGrp);
            //string pFunctionCd = "MARKERLST";
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}

        private void SetInitSearchPanel() {
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == "O").FirstOrDefault();
            //var dateShift = _spvm.UcDateTimePeriodVM.CompShiftResult.Where(x => x.Key!="").Select(x => x.Key).FirstOrDefault();
            //Share.Models.CompShift ds = Share.Global.SysInfo.CompShift.Where(q => q.wDateShift == dateShift).FirstOrDefault();
            //_spvm.UcDateTimePeriodVM.wDateShift = dateShift;
            //_spvm.UcDateTimePeriodVM.wToTime = ds.wEndDateTime < DateTime.Today.AddYears(-1000) ? DateTime.Now.AddHours(1) : ds.wEndDateTime;
            //_spvm.UcDateTimePeriodVM.wFmTime = ds.wStartDateTime;
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "貸款管理 - 戶口";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MARKERLST, bType = "ShowNameColumn" }, ViewModelCode.MARKERLST);

                SearchStr = "";

            }
        }

        #endregion


    }
}
