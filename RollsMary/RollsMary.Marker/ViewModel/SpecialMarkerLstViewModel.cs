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
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class SpecialMarkerLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialMarkerLstViewModel>(TypeKey);
        }

        #region private properties

        private IMarkerRepository _repository;
        private string __actionType;
        private bool __isSearch;
        /// <summary>
        /// 因加經手人後，會Set __isSearch = false，產生Search不了的情況，為了Fix此bug,__isForInitSearch
        /// </summary>
        private bool __isForInitSearch = false;
        private BottomSearchMessage __searchMessage;
        #endregion private properties

        public SpecialMarkerLstViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
        }

        #region getter and setter

        private ObservableCollection<GetSpecialIOUTranByCageResult> __SpecialIOUTranLst;
        public ObservableCollection<GetSpecialIOUTranByCageResult> SpecialIOUTranLst {
            get { return __SpecialIOUTranLst; }
            set {
                Set(() => SpecialIOUTranLst, ref __SpecialIOUTranLst, value);
            }
        }

        private GetSpecialIOUTranByCageResult __SpecialIOUTran;
        public GetSpecialIOUTranByCageResult SpecialIOUTran {
            get { return __SpecialIOUTran; }
            set {
                Set(() => SpecialIOUTran, ref __SpecialIOUTran, value);
                if (SpecialIOUTran != null) {
                    LoadReturnIOUData();
                }
            }
        }

        private ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> __IOUReturnLst;
        public ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> IOUReturnLst { get { return __IOUReturnLst; } set { Set(() => IOUReturnLst, ref __IOUReturnLst, value); } }

        public Visibility VisReturnPanel {
            get {
                if (IOUReturnLst != null && IOUReturnLst.Count() > 0) {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            }

        }

        private string __wHeaderTitle;
        public string wHeaderTitle { get { return __wHeaderTitle; } set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); } }

        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //上線
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pAgentCode_Text = Lang.global_txtUpperAgent });

                    //日期
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_IsShowDateShift = true, pDatePeriod_IsShowTime = true });

                    //公司
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Company, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowDropDownComp = true, pCompIsShowLocation = false, pCompIsShowCurrCode = true });

                    //所有、只顯示尚未未清還、只顯示已輕還
                    List<RollsMary.Share.Models.Option> Options1 = new List<Share.Models.Option>();
                    Options1.Add(new Share.Models.Option() { Key = "", Title = Lang.txtAll });
                    Options1.Add(new Share.Models.Option() { Key = "O", Title = Lang.txtOnlyIOUStatusOpen });
                    Options1.Add(new Share.Models.Option() { Key = "C", Title = Lang.txtOnlyIOUStatusComplete });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Options1 });

                    //場地(Y)
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.txtSite });

                    ////地區(F)
                    List<Option> ddsArea = new List<Option>();
                    ddsArea = RollsMary.Share.Global.OptionLst.AreaLst.OptionsAll;

                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ComboBox, pUcList_ItemList = ddsArea, pUcList_ItemListName = Lang.txtArea });

                    //單號碼
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.global_txtRefNo });

                    //營運編號(Y)
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text3, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.txtOperateRefNo });

                    //海外團號碼(F)
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text4, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.txtForeignTourNo });

                    //類型(Y)
                    List<RollsMary.Share.Models.Option> Options2 = new List<Share.Models.Option>();
                    Options2 = Share.Global.OptionLst.IOUTranTypeLst.Options_SPIOU_Y;
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList3, pSeq = 10, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ComboBox, pUcList_ItemList = Options2, pUcList_ItemListName = Lang.wTranType });

                    //類型(F)
                    List<Option> Options3 = new List<Option>();
                    Options3 = Share.Global.OptionLst.IOUTranTypeLst.Options_SPIOU_F;
                    __spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList4, pSeq = 11, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ComboBox, pUcList_ItemList = Options3, pUcList_ItemListName = Lang.wTranType });

                    __spvm.UcList1VM.SelectedItem = __spvm.UcList1VM.ItemList.Where(e => e.Key == "O").FirstOrDefault();//"O";
                    __spvm.UcList3VM.SelectedItem = null;
                    __spvm.UcList4VM.SelectedItem = null;
                    __spvm.wCurrCode = null;
                    __spvm.UcCompanyVM.IsShowAllCurrency = true;
                    __spvm.UcCompanyVM.wCurrCode = "";
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private string __wDisplayType;
        public string wDisplayType { get { return __wDisplayType; } set { Set(() => wDisplayType, ref __wDisplayType, value); } }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private bool __IsReturnBusy;
        public bool IsReturnBusy { get { return __IsReturnBusy; } set { Set(() => IsReturnBusy, ref __IsReturnBusy, value); } }

        private string __wMarkerReturnTitle;
        public string wMarkerReturnTitle { get { return __wMarkerReturnTitle; } set { Set(() => wMarkerReturnTitle, ref __wMarkerReturnTitle, value); } }

        #endregion getter and setter

        #region ICommands

        private ICommand __EditGridCommand;
        public ICommand EditGridCommand {
            get {
                if (__EditGridCommand == null) {
                    __EditGridCommand = new RelayCommand<GetSpecialIOUTranByCageResult>((value) => EditGrid(value));
                }
                return __EditGridCommand;
            }
        }

        private ICommand __ReturnGridCommand;
        public ICommand ReturnGridCommand {
            get {
                if (__ReturnGridCommand == null) {
                    __ReturnGridCommand = new RelayCommand<GetSpecialIOUTranByCageResult>((value) => ReturnGrid(value));
                }
                return __ReturnGridCommand;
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
        #endregion

        #region public funtions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SPECIALMARKERLST_Y;
            //@@ModuleTitle = this.TitleName;
            base.TitleName = Lang.typeSPECIALMARKERLST_Y_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (__spvm != null) {
                __spvm.UcDateTimePeriodVM.wToDateTime = (Utils.Now > (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate)) ? Utils.Now : (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate);
            }

            HideColumns = "";

            if (base.MenuFunctionCd == ViewModelCode.SPECIALMARKERLST_Y) {
                FunctionCd = ViewModelCode.SPECIALMARKERLST_Y;
                wHeaderTitle = Lang.typeSPECIALMARKERLST_Y_Core;
                this.TitleName = Lang.typeSPECIALMARKERLST_Y_Core;
                wDisplayType = "Y";
                HideColumns = "3,10";
            } else {
                FunctionCd = ViewModelCode.SPECIALMARKERLST_F;
                wHeaderTitle = Lang.typeSPECIALMARKERLST_F_Core;
                this.TitleName = Lang.typeSPECIALMARKERLST_F_Core;
                wDisplayType = "F";
                HideColumns = "8,9,11,18,19,20,21";
            }

            if (ParamIn != null) {
                if (ParamIn is BottomSearchMessage) {
                    __searchMessage = ParamIn as BottomSearchMessage;
                    __isSearch = true;
                    __isForInitSearch = true;
                    FunctionCd = __searchMessage.pType == "Y" ? ViewModelCode.SPECIALMARKERLST_Y : ViewModelCode.SPECIALMARKERLST_F;
                    wHeaderTitle = __searchMessage.pType == "Y" ? Lang.typeSPECIALMARKERLST_Y_Core : Lang.typeSPECIALMARKERLST_F_Core;
                    this.TitleName = __searchMessage.pType == "Y" ? Lang.typeSPECIALMARKERLST_Y_Core : Lang.typeSPECIALMARKERLST_F_Core;
                }
            }

            IniSearchPanel(wDisplayType);
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            // 因加經手人後，會Set __isSearch = false，產生Search不了的情況，為了Fix此bug,__isForInitSearch
            if (__isForInitSearch) {
                __isForInitSearch = false;
            } else {
                __isSearch = false;
            }

            //LoadIOUData();
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = null;

            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                _param = new Model.MarkerModel() {
                    bData = new GetSpecialIOUTranByCageResult() { wType = wDisplayType, RowID = -1 }
            ,
                    bActionType = ActionType.INSERT
            ,
                    bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? ViewModelCode.MARKERDTLV2_Y : ViewModelCode.MARKERDTLV2_F
            ,
                    wMarkerType = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? MarkerType.Y : MarkerType.F
                };
            } else {
                _param = new ModelBase() { bData = new GetSpecialIOUTranByCageResult() { wType = wDisplayType, RowID = -1 }, bActionType = ActionType.INSERT, bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? ViewModelCode.SPECIALMARKERDTL_Y : ViewModelCode.SPECIALMARKERDTL_F, };
            }

            CreateDtlPage(_param);
            //base.Run_AddCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (__actionType == "Return") { //RETURN

                CreatePopup(typeof(SpecialMarkerReturnView), typeof(SpecialMarkerReturnView).Name, new ModelBase() {
                    bRowID = ((GetSpecialIOUTranByCageResult)pParam.bData).RowID,
                    bData = pParam.bData,
                    bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERLST_F ? ViewModelCode.SPECIALMARKERRETURN_F : ViewModelCode.SPECIALMARKERRETURN_Y),
                    bActionType = pParam.bActionType
                }, true, ActionType.EDIT);


            } else if (__actionType == "EditGrid") {
                CreateDtlPage(pParam);

            }
        }
        public override void Run_ResetCommand() {
            __spvm.Reset();
            //重置按鈕
            __spvm.wCheckBox1 = "Y";
            __spvm.UcList1VM.SelectedItem = __spvm.UcList1VM.ItemList.Where(x => x.Key == "O").FirstOrDefault();
            __spvm.UcList3VM.SelectedItem = null;
            __spvm.UcList4VM.SelectedItem = null;
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetSpecialIOUTranByCage_ReturnResult":
        //            base.Base_ListViewExport<GetSpecialIOUTranByCage_ReturnResult>(pListView);
        //            break;
        //        default:
        //            base.Base_ListViewExport<GetSpecialIOUTranByCageResult>(pListView);
        //            break;
        //    }
        //}

        #endregion public funtions

        #region private functions
        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetSpecialIOUTranByCageResult)pRecord).wGuid);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadIOUData();

            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }

        }

        private void IniSearchPanel(string pType) {
            if (pType == "Y") {
                __spvm.SearchPanelModel[5].pVisibility = false;
                __spvm.SearchPanelModel[8].pVisibility = false;
                __spvm.SearchPanelModel[10].pVisibility = false;
            } else {
                __spvm.SearchPanelModel[4].pVisibility = false;
                __spvm.SearchPanelModel[7].pVisibility = false;
                __spvm.SearchPanelModel[9].pVisibility = false;
            }
            __spvm.RefreshLayout();
        }

        void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadIOUData();
                    }
                    break;
            }
        }
        private async void LoadReturnIOUData() {
            IsReturnBusy = true;
            try {
                if (SpecialIOUTran.wRecordCount != 0) {
                    wMarkerReturnTitle = SpecialIOUTran.wRefNo + Lang.txtRelatedMarkerReturn;
                    GetSpecialIOUTranByCage_ReturnRt _rt = new GetSpecialIOUTranByCage_ReturnRt() {
                        pCageCodeIn = "",
                        pTranType = SpecialIOUTran.wTranType,
                        pRefNo = SpecialIOUTran.wRefNo,
                        pLineGrp = LoginInfo.wLineGrp
                    };
                    GetSpecialIOUTranByCage_ReturnRp _u = await _repository.GetSpecialIOUTranByCage_Return(_rt);
                    if (_u.wRecordCount > 0) {
                        IOUReturnLst = new ObservableCollection<GetSpecialIOUTranByCage_ReturnResult>(_u.wLst);
                    } else {
                        if (IOUReturnLst != null) {
                            IOUReturnLst.Clear();
                        }
                    }
                }
                RaisePropertyChanged("VisReturnPanel");
            } finally {
                IsReturnBusy = false;
            }
        }

        private async void LoadIOUData() {
            IsBusy = true;
            try {
                if (!__isSearch) {
                    //int _pageNum = flag ? 1 : UcPagerVM.PageNum;
                    string _wLocation = "";
                    string _wLocationGrp = "";
                    string _wTranType = "";
                    if (wDisplayType == "Y") {
                        _wTranType = __spvm.UcList3VM.SelectedItem == null ? "" : __spvm.UcList3VM.SelectedItem.Key;
                    } else {
                        _wTranType = __spvm.UcList4VM.SelectedItem == null ? "" : __spvm.UcList4VM.SelectedItem.Key;
                    }

                    if (__spvm.UcCompanyVM.SelectedLocation != null) {
                        _wLocation = __spvm.UcCompanyVM.SelectedLocation.wLocation;
                        _wLocationGrp = __spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                    } else {
                        _wLocation = LoginInfo.wCompLocation;
                        _wLocationGrp = LoginInfo.wCompLocationGrp;
                    }

                    GetSpecialIOUTranByCageRt _rt = new GetSpecialIOUTranByCageRt() {
                        pCompCurrCode = __spvm.UcCompanyVM.wCurrCode,
                        pSite = __spvm.UcList2VM == null ? "" : __spvm.UcList2VM.SelectedItem.Key.ToString(),
                        pBetLocation = __spvm.wText1,
                        pAllLevelAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn,
                        pIsStatusOpenOnly = (__spvm.UcList1VM.SelectedItem.Key == "O"),
                        pIsStatusCompleteOnly = (__spvm.UcList1VM.SelectedItem.Key == "C"),
                        pCompNo = __spvm.UcCompanyVM.wCompNo,
                        pCompLocation = _wLocation,
                        pCompLocationGrp = _wLocationGrp,
                        pRefNo = __spvm.wText2,
                        pOperateRefNo = __spvm.wText3,
                        pForeignTourNo = __spvm.wText4,
                        pType = wDisplayType,
                        pFromDate = __spvm.UcDateTimePeriodVM.wFmDate,
                        pToDate = __spvm.UcDateTimePeriodVM.wToDate,
                        pCageCodeIn = __spvm.UcCompanyVM.wCageCodeIn,
                        pTranType = _wTranType,
                        bPageNum = __UcPagerVM.PageNum
                    };
                    GetSpecialIOUTranByCageRp _u = await _repository.GetSpecialIOUTranByCage(_rt);
                    if (_u.wRecordCount > 0) {
                        SpecialIOUTranLst = new ObservableCollection<GetSpecialIOUTranByCageResult>(_u.wLst);
                        SpecialIOUTran = SpecialIOUTranLst.FirstOrDefault();
                        __UcPagerVM.RecordCount = SpecialIOUTran.wRecordCount ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (SpecialIOUTranLst != null) {
                            SpecialIOUTranLst.Clear();
                        }
                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    GetIOUTran_BySearchRt _rt = new GetIOUTran_BySearchRt() {
                        pRefNo = __searchMessage.bRefNo,
                        pAgentCode = __searchMessage.pAgentCode,
                        pAgentCName = __searchMessage.pAgentCName,
                        pAgentEName = __searchMessage.pAgentEName,
                        pType = __searchMessage.pType,
                        bPageNum = __UcPagerVM.PageNum,
                        bPageSize = __UcPagerVM.PageSize
                    };
                    GetSpIOUTran_BySearchRp _c = await _repository.GetSpIOUTran_BySearch(_rt);
                    if (_c.msg == "OK") {
                        if (_c.wRecordCount > 0) {
                            List<GetSpIOUTran_BySearchResult> _temp = _c.wLst.ToList();
                            SpecialIOUTranLst = new ObservableCollection<GetSpecialIOUTranByCageResult>();
                            _temp.ForEach(e => SpecialIOUTranLst.Add(e.CastWithPropertyNames<GetSpecialIOUTranByCageResult>()));
                            __UcPagerVM.RecordCount = SpecialIOUTranLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        } else {
                            __UcPagerVM.RecordCount = 0;
                            if (SpecialIOUTranLst != null) {
                                SpecialIOUTranLst.Clear();
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }
        private void EditGrid(object pData) {
            __actionType = "EditGrid";
            if (pData != null) {
                string _actionType = ActionType.EDIT.ToString();

                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                    Check_ActionCodeProcess(_actionType,
                    new Model.MarkerModel() {
                        bData = pData,
                        bActionType = ActionType.EDIT,
                        bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? ViewModelCode.MARKERDTLV2_Y : ViewModelCode.MARKERDTLV2_F,
                        wMarkerType = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? MarkerType.Y : MarkerType.F,
                        bRowID = ((GetSpecialIOUTranByCageResult)pData).RowID,
                        bPageActionType = 'U'
                    });
                } else {
                    Check_ActionCodeProcess(_actionType, new ModelBase() { bData = pData, bActionType = ActionType.EDIT, bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERLST_Y) ? ViewModelCode.SPECIALMARKERDTL_Y : ViewModelCode.SPECIALMARKERDTL_F, bRowID = ((GetSpecialIOUTranByCageResult)pData).RowID, bPageActionType = 'U' });
                }
            }
        }
        private void ReturnGrid(object pData) {
            __actionType = "Return";
            if (pData != null) {
                string _actionType = ActionType.EDIT.ToString();
                Check_ActionCodeProcess(_actionType, new ModelBase() { bData = pData, bActionType = ActionType.NONE }, FunctionCd);
            }
        }



        private void CreateDtlPage(ModelBase pParam) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage(typeof(MarkerDtlV2View).Module.Name, typeof(MarkerDtlV2View).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            } else {
                CreatePage(typeof(SpecialMarkerDtlView).Module.Name, typeof(SpecialMarkerDtlView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
            }
        }
        #endregion private functions
    }
}
