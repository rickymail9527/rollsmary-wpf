using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Marker.ViewModel {
    public class CreditLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= __ucPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __ucPagerVM = null;

            _spvm.Cleanup();
            _spvm = null;

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditLstViewModel>(TypeKey);
        }

        #region private properties
        private IMarkerRepository __repository;
        #endregion private properties

        //Constructor
        public CreditLstViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITLST;
            //@@ModuleTitle = Lang.typeCREDITLST_Core;

            base.TitleName = Lang.typeCREDITLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            SetInitSearchPanel();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }



        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCreditResult>(pListView);
        //}

        #region Data Binding
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    var options1 = new List<Option>();
                    options1.Add(new Option() { Key = "Y", Title = Lang.global_txtStanda });
                    options1.Add(new Option() { Key = "N", Title = Lang.txtUnderAgent });
                    var options2 = new List<Option>();
                    options2.Add(new Option() { Key = "A", Title = Lang.global_txtAll });
                    options2.Add(new Option() { Key = "C", Title = Lang.txtShowUCredit });//可簽額
                    options2.Add(new Option() { Key = "U", Title = Lang.txtShowUCredit_Share });//U可簽額
                    options2.Add(new Option() { Key = "S", Title = Lang.txtShowShareCredit });//股本
                    options2.Add(new Option() { Key = "p", Title = Lang.wForeignCapitalAmt });//海外股本
                    options2.Add(new Option() { Key = "M", Title = Lang.txtShowMthInt });//月息
                    options2.Add(new Option() { Key = "L", Title = Lang.txtShowCashLoanInt });//個人借貸額
                    options2.Add(new Option() { Key = "Y", Title = Lang.txtShowYellowCredit });//營運批額
                    options2.Add(new Option() { Key = "F", Title = Lang.txtShowForeignCredit });//海外批額

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = options1 });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtIncludeTerminalHistory });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox2, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtDirectCreditAcc });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = options2, pUcList_ItemListName = Lang.txtDisplay });
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.IsShowAllCompany = true;
                    _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowComp = false;
                    _spvm.UcCompanyVM.IsShowCurrCode = false;

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                }
                return _spvm;
            }
            private set {
                _spvm = value;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        protected bool __IsBusy;
        public bool IsBusy { get { return __IsBusy; } set { Set(() => IsBusy, ref __IsBusy, value); } }

        private ObservableCollection<GetAgentCreditResult> __AgentCreditList;
        public ObservableCollection<GetAgentCreditResult> AgentCreditList {
            get { return __AgentCreditList; }
            set { Set(() => AgentCreditList, ref __AgentCreditList, value); }
        }
        #endregion

        #region Command
        public override void Run_AddCommand() {

            CreatePage(typeof(CreditDtlView).Module.Name, typeof(CreditDtlView).FullName, ViewModelCode.CREDITDTL, new ModelBase() { bData = null }, ActionType.INSERT);

            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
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
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        private RelayCommand<GetAgentCreditResult> __EditGrid;
        public RelayCommand<GetAgentCreditResult> EditGrid {
            get {
                if (__EditGrid == null) {
                    __EditGrid = new RelayCommand<GetAgentCreditResult>((pRecord) => EditData(pRecord));
                }
                return __EditGrid;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }



        #endregion

        #region Function
        private void OnExcelReport() {
            string _type = "A";
            string _uCredit = "1", _uCreditShare = "1", _shareCredit = "1", _mthInt = "1", _cashLoanAmt = "1", _yellowCredit = "1", _foreignCredit = "1", _foreignCapital = "1";
            string _UserLineGrp = LoginInfo.wLineGrp;
            string _agentCodeIn = SearchPanelVM.UcAgentCodeVM.AgentData == null ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            string _includeDownLine = "";

            if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Y") {
                _includeDownLine = "N";
            } else {
                _includeDownLine = "Y";
            }

            _type = SearchPanelVM.UcList2VM.SelectedItem.Key;

            string strExtend = "";

            strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pIncludeAll={2}&puCredit={3}&puCreditShare={4}&pShareCredit={5}&pMthInt={6}&pCompNo={7}&pType={8}&pLineGrp={9}&pCashLoan={10}&pYellowCredit={11}&pForeignCredit={12}&pIncludeDownLine={13}&pDirectCreditAcc={14}&pSearchType={15}&pFDate={16}&pTDate={17}&pForeignCapital={18}&pIsLvl2Credit={19}",
                "RPTCREDITTRANRPT", _agentCodeIn, (SearchPanelVM.wCheckBox1 == "Y") ? "Y" : "", _uCredit, _uCreditShare, _shareCredit, _mthInt, SearchPanelVM.UcCompanyVM.wCompNo, _type, _UserLineGrp, _cashLoanAmt, _yellowCredit, _foreignCredit, _includeDownLine, (SearchPanelVM.wCheckBox2 == "Y") ? "Y" : "", "", "", "", _foreignCapital, "N");

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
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
        //public override void Set_InitObject(object pInitObject, object pPassbackObject, ActionType pActionType = ActionType.NONE) {
        //    if (pPassbackObject is SearchPanelViewModel)
        //        SearchPanelVM = pPassbackObject as SearchPanelViewModel;
        //    base.Set_InitObject(pInitObject, pPassbackObject, pActionType);

        //    LoadData();
        //}
        private void EditData(GetAgentCreditResult pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT });
        }
        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private async void LoadData() {
            IsBusy = true;
            try {
                //if (_showAllCredit == 0) {
                //    if (_showUCredit == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCreditAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showUCredit_Share == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCreditCapitalAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showShareCredit == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCapitalAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showForeignCapital == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wForeignCapitalAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showMthInt == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wMthInterestAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showCashLoan == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCashLoanAmt", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showYellowCredit == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCreditAmtYellow", FilterOperator.IsNotEqualTo, null, 0);
                //    if (_showForeignCredit == 1)
                //        AcsShared.ddsFilter(ddsCredit, "wCreditAmtForeign", FilterOperator.IsNotEqualTo, null, 0);
                //}
                GetAgentCreditRt _rt = new GetAgentCreditRt();
                _rt.pCompNo = SearchPanelVM.UcCompanyVM.wCompNo;
                _rt.bCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn;
                _rt.pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                _rt.pIsShowOne = SearchPanelVM.UcList1VM.SelectedItem.Key == "Y";
                _rt.pIsShowHistory = SearchPanelVM.wCheckBox1 == "Y";
                _rt.pIsDirectCreditAcc = SearchPanelVM.wCheckBox2 == "Y";

                _rt.pIsShowAllCredit = SearchPanelVM.UcList2VM.SelectedItem.Key == "A";
                _rt.pIsShowUCredit = SearchPanelVM.UcList2VM.SelectedItem.Key == "C";
                _rt.pIsShowUCredit_Share = SearchPanelVM.UcList2VM.SelectedItem.Key == "U";
                _rt.pIsShowShareCredit = SearchPanelVM.UcList2VM.SelectedItem.Key == "S";
                _rt.pIsShowForeignCapital = SearchPanelVM.UcList2VM.SelectedItem.Key == "P";
                _rt.pIsShowMthInt = SearchPanelVM.UcList2VM.SelectedItem.Key == "M";
                _rt.pIsShowCashLoan = SearchPanelVM.UcList2VM.SelectedItem.Key == "L";
                _rt.pIsShowYellowCredit = SearchPanelVM.UcList2VM.SelectedItem.Key == "Y";
                _rt.pIsShowForeignCredit = SearchPanelVM.UcList2VM.SelectedItem.Key == "F";
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                GetAgentCreditRp _a = await __repository.GetAgentCredit(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    AgentCreditList = new ObservableCollection<GetAgentCreditResult>(_a.wLst);
                    UcPagerVM.RecordCount = AgentCreditList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (AgentCreditList != null) {
                        AgentCreditList.Clear();
                    }
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.CREDITLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }

            if (pFunctionCd == ViewModelCode.CREDITDTL) {
                CreatePage(typeof(CreditDtlView).Module.Name, typeof(CreditDtlView).FullName, ViewModelCode.CREDITDTL, pParam, pParam.bActionType);
            }
        }
        

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = 0;
        }


        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "代理信貸額管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.CREDITLST, bType = "ShowNameColumn" }, ViewModelCode.CREDITLST);

                SearchStr = "";

            }
        }


        #endregion
    }
}
