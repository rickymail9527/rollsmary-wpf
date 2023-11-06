using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Expense.ViewModel
{
    /// <summary>
    /// 消費->消費管理(List & Dtl在同一個頁面)
    /// </summary>
    public class ExpTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase
    {

        public override void Cleanup()
        {
            if (_spvm != null && _spvm.UcList2VM != null) {
                _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranDtlViewModel>(TypeKey);
        }

        private static string __addSign = "*";
        private ExpenseRepository _repository = new ExpenseRepository();
        private bool __isLoadingEditData = false;
        public override void Set_ViewModel()
        {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPTRANDTL;
            ModuleTitle = Lang.txtExpTranLst;

            TitleName = Lang.txtExpTranLst;

            base.Set_ViewModel();
        }

        public ExpTranDtlViewModel(IExpenseRepository pRepository)
        {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowCustNameColumnCommand = new RelayCommand(OnShowCustNameColumnCommand);
        }


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ExpSiteLst.OptionsAll, pUcList_ItemListName = Lang.txtExpSite, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = new List<Option>(), pUcList_ItemListName = Lang.global_txtExpType, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = new List<Option>(), pUcList_ItemListName = Lang.txtHotelType, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList4, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ExpCategoryOptLst.OptionsAll_ENG, pUcList_ItemListName = Lang.wExpTypeCode, pUcList_ShowType = UcListShowType.ComboBox, });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, pDate_YearMthText = Lang.global_txtYearMth }); // 2018-07-30 OP#18661,加yearmth
                    _spvm.UcDateVM.HasAllYearMthLst = true;
                    _spvm.UcList3VM.IsShow = Visibility.Collapsed;
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.wDebitDate;

                    //單號，房號，線組
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.txtLineGrp, pText_Text_Ext = "(A-Z)" });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.wVoucherNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 10, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pText_Text = Lang.wRoomNo });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }



        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private ICommand _PrintAllRoomCommand;
        public ICommand PrintAllRoomCommand {
            get {
                if (_PrintAllRoomCommand == null) {
                    _PrintAllRoomCommand = new RelayCommand(OnPrintAllRoomCommand);
                }
                return _PrintAllRoomCommand;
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

        void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e)
        {
            var obj = (UcAgentViewModel)sender;
            if (e.PropertyName == "AgentData" && ExpTranDtlResult != null && obj.AgentData != null) {
                ExpTranDtlResult.wCustName = obj.AgentData.wCName;
            }
        }

        private List<UcCompanyModel> _CompanyResult;
        public List<UcCompanyModel> CompanyResult {
            get {
                if (_CompanyResult == null) {
                    _CompanyResult = SysInfo.UcCompany.Where(q => q.wLocation == LoginInfo.wLocation).ToList();
                }
                return _CompanyResult;
            }
        }

        private UcCompanyModel _SelectedCompany;
        public UcCompanyModel SelectedCompany {
            get { return _SelectedCompany; }
            set {
                Set(() => SelectedCompany, ref _SelectedCompany, value);
                RaisePropertyChanged("CurrencyList");
            }
        }

        //private List<Option> _ExpSiteResult;
        //public List<Option> ExpSiteResult {
        //    get {
        //        if (_ExpSiteResult == null) {
        //            _ExpSiteResult = ExpSiteLst.Options;
        //        }
        //        return _ExpSiteResult;
        //    }
        //}

        private ObservableCollection<Option> _currencyList = new ObservableCollection<Option>(CurrCodeLst.Options);
        public ObservableCollection<Option> CurrencyList {
            get {
                if ((SelectedCompany == null ? 0 : SelectedCompany.wCompNo) == 0)
                    return _currencyList;
                else {
                    ObservableCollection<Option> _tempCurrency;
                    _tempCurrency = new ObservableCollection<Option>(_currencyList.Where(q => SelectedCompany.wCurrCodeAvailable.Contains(q.Key)));
                    return _tempCurrency;
                }
            }
        }

        private ObservableCollection<GetExpTranCardResult> _ExpTranResult;
        public ObservableCollection<GetExpTranCardResult> ExpTranResult { get { return _ExpTranResult; } set { Set(() => ExpTranResult, ref _ExpTranResult, value); } }

        private GetExpTranCard_ByRowIDResult _ExpTranDtlResult;
        public GetExpTranCard_ByRowIDResult ExpTranDtlResult { get { return _ExpTranDtlResult; } set { Set(() => ExpTranDtlResult, ref _ExpTranDtlResult, value); } }

        private GetExpTranCardRt _InquiryModel = new GetExpTranCardRt();
        public GetExpTranCardRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private ObservableCollection<GetExpenseManagementResult> _ExpTypeResult;
        public ObservableCollection<GetExpenseManagementResult> ExpTypeResult {
            get { return _ExpTypeResult; }
            set {
                Set(() => ExpTypeResult, ref _ExpTypeResult, value);
                ExpTypeResult_Level0 = new ObservableCollection<GetExpenseManagementResult>(ExpTypeResult.Where(x => x.wType == "TYPE" && x.wLevel == 0).ToList());
            }
        }

        private ObservableCollection<GetExpenseManagementResult> _ExpTypeResult_Level0;
        public ObservableCollection<GetExpenseManagementResult> ExpTypeResult_Level0 {
            get { return _ExpTypeResult_Level0; }
            set {
                Set(() => ExpTypeResult_Level0, ref _ExpTypeResult_Level0, value);
                if (_ExpTypeResult_Level0 != null && _ExpTypeResult_Level0.Count > 0) {
                    ExpTranDtlResult.wExpTypeCode = _ExpTypeResult_Level0[0].wExpTypeCode;
                }
            }
        }

        private ObservableCollection<GetExpenseManagementResult> _ExpTypeResult_Level1;
        public ObservableCollection<GetExpenseManagementResult> ExpTypeResult_Level1 {
            get { return _ExpTypeResult_Level1; }
            set {
                Set(() => ExpTypeResult_Level1, ref _ExpTypeResult_Level1, value);
                if (_ExpTypeResult_Level1 != null && _ExpTypeResult_Level1.Count > 0) {
                    ExpTranDtlResult.wExpTargetCode = _ExpTypeResult_Level1[0].wExpCode;
                }
            }
        }

        private GetExpenseManagementResult _SelectedItem_Level0;
        public GetExpenseManagementResult SelectedItem_Level0 {
            get { return _SelectedItem_Level0; }
            set {
                Set(() => SelectedItem_Level0, ref _SelectedItem_Level0, value);
                if (value != null && value.wExpCode != AcsExpType.OTHER.ToString()) {
                    ExpTranDtlResult.wRoomExpAmt = null;
                }
            }
        }

        private GetExpenseManagementResult _SelectedItem_Level1;
        public GetExpenseManagementResult SelectedItem_Level1 {
            get { return _SelectedItem_Level1; }
            set {
                Set(() => SelectedItem_Level1, ref _SelectedItem_Level1, value);
            }
        }

        //private GetExpenseManagementResult _SelectedItem_Level2;
        //public GetExpenseManagementResult SelectedItem_Level2 {
        //    get { return _SelectedItem_Level2; }
        //    set {
        //        Set(() => SelectedItem_Level2, ref _SelectedItem_Level2, value);
        //    }
        //}

        //private GetExpenseManagementResult _SelectedItem_Level3;
        //public GetExpenseManagementResult SelectedItem_Level3 {
        //    get { return _SelectedItem_Level3; }
        //    set {
        //        Set(() => SelectedItem_Level3, ref _SelectedItem_Level3, value);
        //    }
        //}
        private decimal __TotalAmount = 0;
        public decimal TotalAmount { get { return __TotalAmount; } set { Set(() => TotalAmount, ref __TotalAmount, value); } }

        private ObservableCollection<GetExpenseManagementResult> _ExpTypeResult_Level2;
        public ObservableCollection<GetExpenseManagementResult> ExpTypeResult_Level2 { get { return _ExpTypeResult_Level2; } set { Set(() => ExpTypeResult_Level2, ref _ExpTypeResult_Level2, value); } }

        private ObservableCollection<GetExpenseManagementResult> _ExpTypeResult_Level3;
        public ObservableCollection<GetExpenseManagementResult> ExpTypeResult_Level3 { get { return _ExpTypeResult_Level3; } set { Set(() => ExpTypeResult_Level3, ref _ExpTypeResult_Level3, value); } }

        private bool _IsNew;
        public bool IsNew {
            get { return _IsNew; }
            set {
                Set(() => IsNew, ref _IsNew, value);
                RaisePropertyChanged("EditVisable");
                UcAgentCodeVM.wIsEnabled = value;
                Set_CommandEnable(CommandLst.DelCommand, !_IsNew);
            }
        }

        private bool _IsRoomExt;
        public bool IsRoomExt { get { return _IsRoomExt; } set { Set(() => IsRoomExt, ref _IsRoomExt, value); } }
        //__isRoomExt
        private bool _IsAddSign2Enabled = false;
        public bool IsAddSign2Enabled { get { return _IsAddSign2Enabled; } set { Set(() => IsAddSign2Enabled, ref _IsAddSign2Enabled, value); } }

        private bool _IsAddSign3Enabled = false;
        public bool IsAddSign3Enabled { get { return _IsAddSign3Enabled; } set { Set(() => IsAddSign3Enabled, ref _IsAddSign3Enabled, value); } }

        public Visibility EditVisable {
            get {
                return IsNew ? Visibility.Collapsed : Visibility.Visible;
            }
        }


        private string _LabelText_Level2;
        public string LabelText_Level2 {
            get { return _LabelText_Level2; }
            set {
                Set(() => LabelText_Level2, ref _LabelText_Level2, value);
            }
        }

        private string _LabelText_Level3;
        public string LabelText_Level3 {
            get { return _LabelText_Level3; }
            set {
                Set(() => LabelText_Level3, ref _LabelText_Level3, value);
            }
        }

        private Visibility _RoomExtVisibility = Visibility.Collapsed;
        public Visibility RoomExtVisibility { get { return _RoomExtVisibility; } set { Set(() => RoomExtVisibility, ref _RoomExtVisibility, value); } }
        //__isRoomExt



        private ICommand _Company_SelectionChangedCommand;
        public ICommand Company_SelectionChangedCommand {
            get {
                if (_Company_SelectionChangedCommand == null) {
                    _Company_SelectionChangedCommand = new RelayCommand<UcCompanyModel>((param) => Company_SelectionChanged(param));
                }
                return _Company_SelectionChangedCommand;
            }
        }

        private ICommand _Level0_SelectionChangedCommand;
        public ICommand Level0_SelectionChangedCommand {
            get {
                if (_Level0_SelectionChangedCommand == null) {
                    _Level0_SelectionChangedCommand = new RelayCommand<GetExpenseManagementResult>((param) => Level0_SelectionChanged(param));
                }
                return _Level0_SelectionChangedCommand;
            }
        }

        private ICommand _Level1_SelectionChangedCommand;
        public ICommand Level1_SelectionChangedCommand {
            get {
                if (_Level1_SelectionChangedCommand == null) {
                    _Level1_SelectionChangedCommand = new RelayCommand<GetExpenseManagementResult>((param) => Level1_SelectionChanged(param));
                }
                return _Level1_SelectionChangedCommand;
            }
        }

        private ICommand _Level2_SelectionChangedCommand;
        public ICommand Level2_SelectionChangedCommand {
            get {
                if (_Level2_SelectionChangedCommand == null) {
                    _Level2_SelectionChangedCommand = new RelayCommand<GetExpenseManagementResult>((param) => Level2_SelectionChanged(param));
                }
                return _Level2_SelectionChangedCommand;
            }
        }

        private ICommand _Level3_SelectionChangedCommand;
        public ICommand Level3_SelectionChangedCommand {
            get {
                if (_Level3_SelectionChangedCommand == null) {
                    _Level3_SelectionChangedCommand = new RelayCommand<GetExpenseManagementResult>((param) => Level3_SelectionChanged(param));
                }
                return _Level3_SelectionChangedCommand;
            }
        }

        private ICommand _PriceAndUnitTextChangedCommand;
        public ICommand PriceAndUnitTextChangedCommand {
            get {
                if (_PriceAndUnitTextChangedCommand == null) {
                    _PriceAndUnitTextChangedCommand = new RelayCommand(() => PriceAndUnitTextChanged());
                }
                return _PriceAndUnitTextChangedCommand;
            }
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetExpTranCardResult>((param) => LoadEditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _RoomExtCommand;
        public ICommand RoomExtCommand {
            get {
                if (_RoomExtCommand == null) {
                    _RoomExtCommand = new RelayCommand(() => RoomExt());
                }
                return _RoomExtCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowCustNameColumnCommand { get; private set; }

        private bool __VisCustNameColumn = false;

        public bool VisCustNameColumn {
            get { return __VisCustNameColumn; }
            set { Set(() => VisCustNameColumn, ref __VisCustNameColumn, value); }
        }


        ////private Visibility _Level1_Visable;
        ////public Visibility Level1_Visable { get { return _Level1_Visable; } set { Set(() => Level1_Visable, ref _Level1_Visable, value); } }



        //Command Function
        public override void Preload()
        {
            var param = ((ModelBase)ParamIn);
            UcAgentCodeVM.wAgentCodeIn = param.bAgentCodeIn;
            if (param.bRowID != null && param.bRowID != 0) {
                LoadData();
            } else {
                LoadNewData();
            }
            //Run_Base_Command(CommandLst.SearchCommand);
            //base.Preload();
        }

        public override void Run_AddCommand()
        {
            LoadNewData();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand()
        {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand()
        {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand()
        {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_SaveCommand()
        {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_ExportCommand()
        {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        public override bool Before_DelCommand()
        {
            //檢查是否有刪除的權限
            if (LoginInfo.wCompNo != ExpTranDtlResult.wCompNo) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand()
        {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            DeleteData();
            //}
        }

        public override bool Before_SaveCommand()
        {
            //檢查是否有修改的權限
            if (!Validation())
                return false;

            #region oldValidate
            /*
            if (ExpTranDtlResult.wDate == null || UcAgentCodeVM.AgentData == null || UcAgentCodeVM.wAgentCodeIn == null ||
                    ExpTranDtlResult.wExpTypeCode == null || ExpTranDtlResult.wExpTargetCode == null || ExpTranDtlResult.wExpCode == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }
            if (ExpTranDtlResult.wCurCode == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + ": " + Lang.wCurrCode);
                return false;
            }
            */
            #endregion

            return base.Before_SaveCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetExpTranCardResult>(pListView);
        //}

        #region Function

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e)
        {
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

        private void OnExcelReport()
        {
            int __pxCompNo = SearchPanelVM.UcCompanyVM.SelectedCompany.wCompNo;
            string __pxCageCodeIn = SearchPanelVM.UcCompanyVM.SelectedCompany.wCageCodeIn ?? "";
            string _prtGrp = SearchPanelVM.UcList3VM.SelectedItem == null ? "" : SearchPanelVM.UcList3VM.SelectedItem.Key;
            // if SunCity (A Line), they can select the line group to show
            string _lineGrp = String.IsNullOrWhiteSpace(SearchPanelVM.wText1) ? LoginInfo.wLineGrp : SearchPanelVM.wText1;
            string _refNo = SearchPanelVM.wText2;
            string _roomNo = SearchPanelVM.wText3;
            string _expSite = SearchPanelVM.UcList1VM.SelectedItem == null ? "ALL" : SearchPanelVM.UcList1VM.SelectedItem.Key;
            string _agentCodeIn = (SearchPanelVM.UcAgentCodeVM.wAgentCode == null) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            string __locationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp;
            string _expCode = SearchPanelVM.UcList2VM.SelectedItem == null ? "" : SearchPanelVM.UcList2VM.SelectedItem.Key;
            string _expCategory = SearchPanelVM.UcList4VM.SelectedItem == null ? "" : SearchPanelVM.UcList4VM.SelectedItem.Key;
            string pFunctionCd = "rExpenseTranReport";
            string strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pExpCode={3}&pPrtGrp={4}" +
                                                "&pFDate={5}&pTDate={6}&pLineGrp={7}&pAgentCodeIn={8}&pYearMth={9}&pVoucherNo={10}" +
                                                "&pRoomNo={11}&pExpSite={12}&pLocationGrp={13}&pExpCategory={14}"
                                                , "rExpenseTranReport", __pxCompNo, __pxCageCodeIn, _expCode, _prtGrp
                                                , Utils.DateTimeToString(SearchPanelVM.UcDateTimePeriodVM.wFmDate), Utils.DateTimeToString(SearchPanelVM.UcDateTimePeriodVM.wToDate)
                                                , _lineGrp, _agentCodeIn, "", _refNo, _roomNo, _expSite, __locationGrp, _expCategory);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0)
        {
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
        void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e)
        {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (_spvm.UcList2VM.SelectedItem != null && _spvm.UcList2VM.SelectedItem.Key == AcsExpType.HOTEL.ToString()) {
                        _spvm.UcList3VM.IsShow = Visibility.Visible;
                    } else {
                        _spvm.UcList3VM.IsShow = Visibility.Collapsed;
                    }
                    break;
                default:
                    break;
            }
        }
        private void RoomExt()
        {
            IsRoomExt = true;
            IsNew = true;
            //RoomExtVisibility = Visibility.Visible;


            ExpTranDtlResult = CreateRoomExtInfo(ExpTranDtlResult);
            ExpTranDtlResult.RowID = 0;
            UcAgentCodeVM.wIsEnabled = false;
            UcAgentCodeVM.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
        }
        private void Company_SelectionChanged(UcCompanyModel obj)
        {
            ExpTypeResult_Level0 = ExpTypeResult_Level1 = ExpTypeResult_Level2 = ExpTypeResult_Level3 = null;
            if (obj != null) {
                LoadExpenseManagement(obj.wCompNo);
            }
        }
        private void Level0_SelectionChanged(GetExpenseManagementResult obj)
        {
            if (obj == null || ExpTypeResult == null) return;

            if (obj.wExpCode == AcsExpType.HOTEL.ToString()) {
                LabelText_Level2 = Lang.ResourceManager.GetString("global_txtRoomType", Thread.CurrentThread.CurrentCulture);//房間類型
                LabelText_Level3 = Lang.ResourceManager.GetString("global_txtExpType", Thread.CurrentThread.CurrentCulture);//消費類型
                if (IsNew == true && IsRoomExt == false) {
                    ExpTranDtlResult.wRoomBookDt = DateTime.UtcNow.AddHours(8);
                    ExpTranDtlResult.wRoomCheckInDt = DateTime.UtcNow.AddHours(8).Date;
                    ExpTranDtlResult.wRoomDeptDt = DateTime.UtcNow.AddHours(8).Date.AddDays(1);
                    ExpTranDtlResult.wDate = DateTime.UtcNow.AddHours(8).Date;
                    ExpTranDtlResult.wVoucherDt = DateTime.UtcNow.AddHours(8).Date;
                }


                //if (__loadEditData == false && __isRoomExt == false) {
                //    tpRoomBookDt.Value = DateTime.UtcNow.AddHours(8);
                //    dpDate.SelectedDate = DateTime.UtcNow.AddHours(8).Date;
                //    dpVoucherDt.SelectedDate = DateTime.UtcNow.AddHours(8).Date;
                //    dpRoomInDt.SelectedDate = DateTime.UtcNow.AddHours(8).Date;
                //    dpRoomDeptDt.SelectedDate = DateTime.UtcNow.AddHours(8).Date.AddDays(1);
                //}
            } else if (obj.wExpCode == AcsExpType.SHIP.ToString()) {
                LabelText_Level2 = Lang.ResourceManager.GetString("global_txtDest", Thread.CurrentThread.CurrentCulture);//目的地
                LabelText_Level3 = Lang.ResourceManager.GetString("global_txtSitType", Thread.CurrentThread.CurrentCulture);//座位類型
            } else if (obj.wExpCode == AcsExpType.HP.ToString() || obj.wExpCode == AcsExpType.CAR.ToString()) {
                LabelText_Level2 = Lang.ResourceManager.GetString("global_txtVehicleType", Thread.CurrentThread.CurrentCulture);//工具類型
                LabelText_Level3 = Lang.ResourceManager.GetString("global_txtExpType", Thread.CurrentThread.CurrentCulture);//消費類型
            } else if (obj.wExpCode == AcsExpType.DRINK.ToString()) {
                LabelText_Level2 = Lang.ResourceManager.GetString("global_txtResturant", Thread.CurrentThread.CurrentCulture);//餐廳
                LabelText_Level3 = Lang.ResourceManager.GetString("global_txtExpSubCode", Thread.CurrentThread.CurrentCulture);//消費分類

                ExpTranDtlResult.wUnit = null;
                ExpTranDtlResult.wAmount = null;
            } else if (obj.wExpCode == AcsExpType.OTHER.ToString()) {
                LabelText_Level2 = Lang.ResourceManager.GetString("global_txtMiscType", Thread.CurrentThread.CurrentCulture);//雜項類型
                LabelText_Level3 = Lang.ResourceManager.GetString("global_txtMiscSubType", Thread.CurrentThread.CurrentCulture);//雜項分類
            } else {//obj.wExpCode == AcsExpType.TICKET_1.ToString() || obj.wExpCode == AcsExpType.TICKET_2.ToString()
                LabelText_Level2 = Lang.ResourceManager.GetString("wExpParentCode", Thread.CurrentThread.CurrentCulture);//消費類型
                LabelText_Level3 = Lang.ResourceManager.GetString("wExpSubCode", Thread.CurrentThread.CurrentCulture);//消費分類
            }

            ExpTypeResult_Level2 = ExpTypeResult_Level3 = null;
            ExpTypeResult_Level1 = new ObservableCollection<GetExpenseManagementResult>(ExpTypeResult.Where(x => x.wType == "TARGET" && x.wLevel == 1 && x.wExpParentCode == obj.wExpCode).ToList());

        }
        private void Level1_SelectionChanged(GetExpenseManagementResult obj)
        {
            if (obj == null || ExpTypeResult == null) return;
            if (!__isLoadingEditData) {
                ExpTypeResult_Level3 = null;
            }
            ExpTypeResult_Level2 = new ObservableCollection<GetExpenseManagementResult>(ExpTypeResult.Where(x => (x.wType == "EXPITEM" && x.wLevel == 2 && x.wExpParentCode == obj.wExpCode) ||
                                                                       x.wExpCode == __addSign || x.wExpCode == "").ToList());
        }

        private void Level2_SelectionChanged(GetExpenseManagementResult obj)
        {
            if (obj == null || ExpTypeResult == null || SelectedItem_Level0 == null) return;

            ExpTypeResult_Level3 = new ObservableCollection<GetExpenseManagementResult>(ExpTypeResult.Where(x => (x.wType == "EXPITEM" && x.wLevel == 3 && x.wExpTypeCode == SelectedItem_Level0.wExpCode) ||
                                                                       x.wExpCode == __addSign || x.wExpCode == "").ToList());
            if (!__isLoadingEditData) {
                ExpTranDtlResult.wExpSubCode1 = "";
            }
            if (obj.wExpCode == __addSign) {
                IsAddSign2Enabled = true;
            } else {
                IsAddSign2Enabled = false;
                ExpTranDtlResult.wExpCName = obj.wCName;
                ExpTranDtlResult.wExpEName = obj.wEName;
            }

            if (!__isLoadingEditData) {
                GetExpDefault(ExpTranDtlResult.wExpTypeCode, ExpTranDtlResult.wExpTargetCode, ExpTranDtlResult.wExpCode, ExpTranDtlResult.wExpSubCode1);
            }
        }

        private void Level3_SelectionChanged(GetExpenseManagementResult obj)
        {
            if (obj == null) return;

            if (obj.wExpCode == __addSign) {
                IsAddSign3Enabled = true;
            } else {
                IsAddSign3Enabled = false;
                ExpTranDtlResult.wExpSubCName = obj.wCName;
                ExpTranDtlResult.wExpSubEName = obj.wEName;
            }

            if (!__isLoadingEditData) {
                GetExpDefault(ExpTranDtlResult.wExpTypeCode, ExpTranDtlResult.wExpTargetCode, ExpTranDtlResult.wExpCode, ExpTranDtlResult.wExpSubCode1);
            }
        }

        private void PriceAndUnitTextChanged()
        {
            if (ExpTranDtlResult != null && ExpTranDtlResult.wPrice.HasValue && ExpTranDtlResult.wUnit.HasValue) {
                ExpTranDtlResult.wAmount = ExpTranDtlResult.wPrice * ExpTranDtlResult.wUnit;
            }
            //else {
            //    ExpTranDtlResult.wAmount = null;
            //}
        }

        private async void GetExpDefault(string pExpTypeCode, string pExpTargetCode, string pExpCode, string pExpSubCode1)
        {

            ExpTranDtlResult.wPrice = await _repository.GetExpDefault(new GetExpDefaultRt() { pExpTypeCode = pExpTypeCode, pExpTargetCode = pExpTargetCode, pExpCode = pExpCode, pExpSubCode1 = pExpSubCode1 });
            PriceAndUnitTextChanged();

        }

        private async void LoadExpenseManagement(int pCompNo)
        {
            GetExpenseManagementRp _u = await _repository.GetExpenseManagement(pCompNo);
            //__ddsTypeExpLst.Add(new mExpense() { wCompNo = 0, wExpCode = "", wCName = " ", wEName = " " });
            //__ddsTypeExpLst.Add(new mExpense() { wCompNo = 0, wExpCode = __addSign, wCName = "[" + Lang.btnAddNew + "]", wEName = "[" + Lang.btnAddNew + "]" });
            var _list = _u.mLst.ToList();
            _list.Insert(0, new GetExpenseManagementResult() { wCompNo = 0, wExpCode = __addSign, wCName = "[" + Lang.global_btnAdd + "]", wEName = "[" + Lang.global_btnAdd + "]" });
            _list.Insert(0, new GetExpenseManagementResult() { wCompNo = 0, wExpCode = "", wCName = " ", wEName = " " });
            ExpTypeResult = new ObservableCollection<GetExpenseManagementResult>(_list);

            var _itemList = _list.Where(q =>
                                         (q.wCompNo == LoginInfo.wCompNo && q.wType == "TYPE"))
                                         .Select(x => new Option() { Key = x.wExpCode, Title = x.wCName }).ToList();
            var _hotel = _list.Where(q => (q.wCompNo == LoginInfo.wCompNo && q.wType == "TARGET" && q.wLevel == 1 &&
                                                                     q.wExpParentCode == AcsExpType.HOTEL.ToString())).OrderBy(q => q.wExpCode)
                                                                     .Select(x => new Option() { Key = x.wPrtGrp, Title = x.wCName }).ToList();
            _itemList.Insert(0, new Option() {
                Key = "",
                Title = "--",
            });
            _hotel.Insert(0, new Option() {
                Key = "",
                Title = "--",
            });
        }

        private void LoadNewData()
        {
            IsNew = true;
            IsRoomExt = false;
            RoomExtVisibility = Visibility.Collapsed;
            ExpTranDtlResult = new GetExpTranCard_ByRowIDResult() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wShift = LoginInfo.wInputShift[0],
                wDate = LoginInfo.wInputDate,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wCustName = "",
                wExpTypeCode = AcsExpType.HOTEL.ToString(),
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn ?? "",
                wExpCName = "",
                wExpEName = "",
                wExpSubCName = "",
                wExpSubEName = "",
                wCurCode = LoginInfo.wCurrCode,
                wPrice = 0,
                wUnit = 1,
                wAmount = 0,
                wRemark = "",
                wRoomNo = "",
                wRoomCfmCode = "",
                wRoomExpAmt = 0,
                wExpLocation = "M",
                wExpGroup = "",
                wDeductType = "",
                wVoucherNo = "",
                wNight = 0,
                wPrtPage = 1,
                wPrtRow = 1,
                wIsAdj = 'Y',
                //wIsRoomExtent = false,
                wExpSite = "",
                wIsDepositExposed = 'N',
                wBookingStatus = ""
            };

            LoadExpenseManagement(ExpTranDtlResult.wCompNo);
        }


        private async void LoadEditData(GetExpTranCardResult pRecord)
        {
            IsNew = false;
            //check 如果不是該記錄的公司不等於登入的公司就不讓修改和刪除
            Set_CommandEnable(CommandLst.SaveCommand, LoginInfo.wCompNo == pRecord.wCompNo);
            Set_CommandEnable(CommandLst.DelCommand, LoginInfo.wCompNo == pRecord.wCompNo);

            IsRoomExt = false;
            RoomExtVisibility = Visibility.Collapsed;
            __isLoadingEditData = true;
            GetExpTranCard_ByRowIDRp _u = await _repository.GetExpTranCard_ByRowId(pRecord.RowID);
            ExpTranDtlResult = _u.wLst;
            __isLoadingEditData = false;
            //UcAgentCodeVM.wAgentCode = ExpTranDtlResult.wAgentCode;
            UcAgentCodeVM.wAgentCodeIn = ExpTranDtlResult.wAgentCodeIn;
            UcAgentCodeVM.GetAgentCommand.Execute(null);

            RoomExtVisibility = !IsNew && ExpTranDtlResult.wExpTypeCode == AcsExpType.HOTEL.ToString() ? Visibility.Visible : Visibility.Collapsed;
        }

        private async void LoadData()
        {
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pLineGrp", Value = _lineGrp });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCompNo", Value = __pxCompNo });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCageCodeIn", Value = __pxCageCodeIn });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pAgentCodeIn", Value = _agentCodeIn });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpCode", Value = _expCode });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pPrtGrp", Value = _prtGrp });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pYearMth", Value = "" });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pFromDate", Value = _fmDate });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pToDate", Value = _toDate });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pVoucherNo", Value = _refNo });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pRoomNo", Value = _roomNo });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpGroup", Value = "" });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpSite", Value = _expSite });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pLocationGrp", Value = __locationGrp });
            ////ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCurrCode", Value = ucCompany.BindingCurrCode });
            try {
                IsBusy = true;
                ////線組
                //InquiryModel.pLineGrp = String.IsNullOrWhiteSpace(SearchPanelVM.wText1) ? LoginInfo.wLineGrp : SearchPanelVM.wText1;
                //InquiryModel.pCompNo = SearchPanelVM.UcCompanyVM.wCompNo;
                //InquiryModel.pCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn ?? "";
                ////pExpCode 消費項目
                //InquiryModel.pExpCode = SearchPanelVM.UcList2VM.SelectedItem == null ? "" : SearchPanelVM.UcList2VM.SelectedItem.Key;
                ////pPrtGrp 酒店項目
                //InquiryModel.pPrtGrp = SearchPanelVM.UcList3VM.SelectedItem == null ? "" : SearchPanelVM.UcList3VM.SelectedItem.Key;
                ////pVoucherNo 單編號
                //InquiryModel.pVoucherNo = SearchPanelVM.wText2;
                ////pRoomNo 房號
                //InquiryModel.pRoomNo = SearchPanelVM.wText3;

                //InquiryModel.pExpCategory = SearchPanelVM.UcList4VM.SelectedItem == null ? "" : SearchPanelVM.UcList4VM.SelectedItem.Key;

                //InquiryModel.pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn ?? "";
                //// 2018-07-30 OP#18661,加yearmth,如果選擇了yearmth就不需要扣數日期
                //if (string.IsNullOrWhiteSpace(SearchPanelVM.UcDateVM.wYearMth) || SearchPanelVM.UcDateVM.wYearMth.Length < 6) {
                //    InquiryModel.pFromDate = SearchPanelVM.UcDateTimePeriodVM.wFmDate;
                //    InquiryModel.pToDate = SearchPanelVM.UcDateTimePeriodVM.wToDate;
                //} else {
                //    InquiryModel.pYearMth = SearchPanelVM.UcDateVM.wYearMth;
                //}
                //InquiryModel.pFromDate = SearchPanelVM.UcDateTimePeriodVM.wFmDate;
                //InquiryModel.pToDate = SearchPanelVM.UcDateTimePeriodVM.wToDate;
                //InquiryModel.pExpGroup = "";
                //InquiryModel.pExpSite = SearchPanelVM.UcList1VM.SelectedItem == null ? "ALL" : SearchPanelVM.UcList1VM.SelectedItem.Key;//pExpSite 消費場地
                //InquiryModel.pLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp;
                //InquiryModel.pCurrCode = SearchPanelVM.UcCompanyVM.wCurrCode;
                //InquiryModel.bSort = "EXPTRAN";
                //InquiryModel.bPageNum = UcPagerVM.PageNum;
                //InquiryModel.bPageSize = UcPagerVM.PageSize;
                ////InquiryModel
                //GetExpTranCardRp _u = await _repository.GetExpTranCard(InquiryModel);
                GetExpTranCard_ByRowIDRp _u = new GetExpTranCard_ByRowIDRp();
                if (ParamIn.bRowID != null && ParamIn.bRowID != 0) {
                    IsRoomExt = false;
                    RoomExtVisibility = Visibility.Collapsed;
                    __isLoadingEditData = true;
                    _u = await _repository.GetExpTranCard_ByRowId(ParamIn.bRowID);

                    IsNew = false;
                    ExpTranDtlResult = _u.wLst;
                    //check 如果不是該記錄的公司不等於登入的公司就不讓修改和刪除
                    Set_CommandEnable(CommandLst.SaveCommand, LoginInfo.wCompNo == ExpTranDtlResult.wCompNo);
                    Set_CommandEnable(CommandLst.DelCommand, LoginInfo.wCompNo == ExpTranDtlResult.wCompNo);
                    __isLoadingEditData = false;
                    //UcAgentCodeVM.wAgentCode = ExpTranDtlResult.wAgentCode;
                    UcAgentCodeVM.wAgentCodeIn = ExpTranDtlResult.wAgentCodeIn;
                    UcAgentCodeVM.GetAgentCommand.Execute(null);

                    RoomExtVisibility = !IsNew && ExpTranDtlResult.wExpTypeCode == AcsExpType.HOTEL.ToString() ? Visibility.Visible : Visibility.Collapsed;
                    LoadExpenseManagement(ExpTranDtlResult.wCompNo);

                }
            } finally {
                IsBusy = false;
            }
        }
        private async void SaveData()
        {
            ExpTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
            ExpTranDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);

            if (IsNew) {
                //_data.wCompNo = (int)ucCompany.cbCompany.SelectedValue;
                ExpTranDtlResult.wCageCodeIn = SelectedCompany.wCageCodeIn;
                ExpTranDtlResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                ExpTranDtlResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                ExpTranDtlResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                ExpTranDtlResult.wExpDesc = SelectedItem_Level1 == null ? "" : SelectedItem_Level1.wCName +
                                (String.IsNullOrWhiteSpace(ExpTranDtlResult.wExpCName) ? "" : " - " + ExpTranDtlResult.wExpCName) +
                                (String.IsNullOrWhiteSpace(ExpTranDtlResult.wExpSubCName) ? "" : " - " + ExpTranDtlResult.wExpSubCName);
                //ExpTranDtlResult.wDate = dpDate.SelectedDate.Value.Date;
                //ExpTranDtlResult.wShift = lbShift.SelectedValue.ToString();
                //ExpTranDtlResult.wExpSite = (cbExpSite.SelectedItem as mLookUp).wCode ?? "";


            }


            SetExpTranCardRp _rtn = await _repository.SetExpTranCard(new List<GetExpTranCard_ByRowIDResult>() { ExpTranDtlResult }, IsNew ? 'I' : 'U');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
                if (IsNew) {
                    LoadNewData();
                } else {
                    LoadEditData(new GetExpTranCardResult() { RowID = ExpTranDtlResult.RowID });
                }
                Run_CloseCommand(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private async void DeleteData()
        {
            SetExpTranCardRp _rtn = await _repository.SetExpTranCard(new List<GetExpTranCard_ByRowIDResult>() { ExpTranDtlResult }, 'D');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
                LoadNewData();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void SetInitSearchPanel()
        {
            _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
            _spvm.UcCompanyVM.SelectedLocation = _spvm.UcCompanyVM.LocationResult.Where(q => q.wLocation == LoginInfo.wLocation).FirstOrDefault();
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcCompanyVM.SelectedCompany = _spvm.UcCompanyVM.CompanyResult.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            //_spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();

            _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = true;
            _spvm.UcCompanyVM.VisCurrCode = Visibility.Visible;

            _spvm.UcDateTimePeriodVM.IsShowTime = false;
            _spvm.UcDateTimePeriodVM.IsShowDateShift = false;
            _spvm.UcDateTimePeriodVM.wFmDate = DateTime.Now.Date;
            _spvm.UcDateTimePeriodVM.wToDate = DateTime.Now.Date.AddDays(1).AddMilliseconds(-1);

        }

        private GetExpTranCard_ByRowIDResult CreateRoomExtInfo(GetExpTranCard_ByRowIDResult __roomExtRec)
        {
            GetExpTranCard_ByRowIDResult _data = new GetExpTranCard_ByRowIDResult();
            _data.wCompNo = __roomExtRec.wCompNo;
            _data.wCageCodeIn = __roomExtRec.wCageCodeIn;
            _data.wCompCName = __roomExtRec.wCompCName;
            _data.wCompEName = __roomExtRec.wCompEName;
            _data.wCageCName = __roomExtRec.wCageCName;
            _data.wCageEName = __roomExtRec.wCageEName;
            _data.wCompSeq = __roomExtRec.wCompSeq;
            _data.wAgentCodeIn = __roomExtRec.wAgentCodeIn;
            _data.wAgentCode = __roomExtRec.wAgentCode;
            _data.wAgentCName = __roomExtRec.wAgentCName;
            _data.wAgentEName = __roomExtRec.wAgentEName;
            _data.wAllLevelAgentCodeIn = __roomExtRec.wAllLevelAgentCodeIn;
            _data.wCardCodeIn = __roomExtRec.wCardCodeIn;
            _data.wMemberCardNo = __roomExtRec.wMemberCardNo;
            _data.wCustName = __roomExtRec.wCustName;
            _data.wExpType = __roomExtRec.wExpType;
            _data.wExpTypeCode = __roomExtRec.wExpTypeCode;
            _data.wExpTargetCode = __roomExtRec.wExpTargetCode;
            _data.wExpTargetCName = __roomExtRec.wExpTargetCName;
            _data.wExpTargetEName = __roomExtRec.wExpTargetEName;
            _data.wExpSubCode1 = __roomExtRec.wExpSubCode1;
            _data.wExpSubCName = __roomExtRec.wExpSubCName;
            _data.wExpSubEName = __roomExtRec.wExpSubEName;
            _data.wExpCode = __roomExtRec.wExpCode;
            _data.wExpCName = __roomExtRec.wExpCName;
            _data.wExpEName = __roomExtRec.wExpEName;
            _data.wExpDesc = __roomExtRec.wExpDesc;
            _data.wCurCode = __roomExtRec.wCurCode;
            _data.wPrice = __roomExtRec.wPrice;
            _data.wUnit = __roomExtRec.wUnit;
            _data.wAmount = __roomExtRec.wAmount;
            _data.wRemark = __roomExtRec.wRemark;
            _data.wRoomNo = __roomExtRec.wRoomNo;
            _data.wRoomExpAmt = __roomExtRec.wRoomExpAmt;
            _data.wExpLocation = __roomExtRec.wExpLocation;
            _data.wExpGroup = __roomExtRec.wExpGroup;
            _data.wDeductType = __roomExtRec.wDeductType;
            _data.wNight = __roomExtRec.wNight;
            _data.wFmDate = __roomExtRec.wFmDate;
            _data.wToDate = __roomExtRec.wToDate;
            _data.wFmDateTime = __roomExtRec.wFmDateTime;
            _data.wToDateTime = __roomExtRec.wToDateTime;
            _data.wInAmt = __roomExtRec.wInAmt;
            _data.wOutAmt = __roomExtRec.wOutAmt;
            _data.wOutstandAmt = __roomExtRec.wOutstandAmt;
            _data.wLineGrp = __roomExtRec.wLineGrp;
            _data.wPrtGrp = __roomExtRec.wPrtGrp;
            _data.wShopName = __roomExtRec.wShopName;
            _data.wTotSetAmt = __roomExtRec.wTotSetAmt;
            _data.wTranNo = __roomExtRec.wTranNo;
            _data.wUpdBy = __roomExtRec.wUpdBy;
            _data.wUpdCName = __roomExtRec.wUpdCName;
            _data.wUpdEName = __roomExtRec.wUpdEName;
            _data.wUpdDt = __roomExtRec.wUpdDt;
            _data.wUpdExpItem = __roomExtRec.wUpdExpItem;
            _data.wUpLvlAgentCodeIn = __roomExtRec.wUpLvlAgentCodeIn;
            _data.wYearMth = __roomExtRec.wYearMth;
            _data.wExpSite = __roomExtRec.wExpSite;
            //            
            _data.wDate = __roomExtRec.wRoomDeptDt;
            _data.wShift = LoginInfo.wInputShift[0];
            _data.wCurDateTime = null;
            _data.wRoomCfmCode = "";
            _data.wVoucherNo = "";
            _data.wRoomBookDt = DateTime.UtcNow.AddHours(8);
            _data.wRoomCheckInDt = __roomExtRec.wRoomDeptDt;
            _data.wRoomDeptDt = __roomExtRec.wRoomDeptDt.Value.AddDays(1);
            _data.wVoucherDt = DateTime.UtcNow.AddHours(8).Date;
            _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
            _data.wPrtPage = 1;
            _data.wPrtRow = 1;
            _data.wIsAdj = __roomExtRec.wIsAdj;
            //_data.wIsRoomExtent = true;
            return _data;
        }

        private void OnPrintAllRoomCommand()
        {
            CreatePopup(typeof(RollsMary.Expense.View.Popup.HotelRoomPrintoutPreview), "", new ModelBase() { });
        }

        private bool Validation()
        {
            if (LoginInfo.wCompNo != ExpTranDtlResult.wCompNo) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wInputDate), ExpTranDtlResult.wDate ==null },
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAgentCode),UcAgentCodeVM.wAgentCodeIn == null },
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wExpTypeCode),string.IsNullOrEmpty(ExpTranDtlResult.wExpTypeCode) },
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wHotelType),string.IsNullOrEmpty(ExpTranDtlResult.wExpTargetCode) },
                {string.Format(Lang.global_msgInfoFieldSelectMissing,LabelText_Level2),string.IsNullOrEmpty(ExpTranDtlResult.wExpCode) },
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode),string.IsNullOrEmpty(ExpTranDtlResult.wCurCode) }
            });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam)
        {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.EXPTRANLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
                if (pParam.bType == "ShowCustNameColumn") {
                    VisCustNameColumn = true;
                    return;
                }
            }
        }

        private void OnShowNameColumnCommand()
        {

            if (!VisNameColumn) {

                SearchStr = "消費管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.EXPTRANLST, bType = "ShowNameColumn" }, ViewModelCode.EXPTRANLST);

                SearchStr = "";

            }
        }

        private void OnShowCustNameColumnCommand()
        {

            if (!VisCustNameColumn) {

                SearchStr = "消費管理 - 客人名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.EXPTRANLST, bType = "ShowCustNameColumn" }, ViewModelCode.EXPTRANLST);

                SearchStr = "";

            }
        }


        #endregion Function
    }
}
