using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Expense.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 卡消費管理
    /// </summary>
    public class AgentCardLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentCardLstViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCARDLST;
            ModuleTitle = Lang.txtAgentCardLst;

            TitleName = Lang.txtAgentCardLst;

            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtHolderCName });
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetAgentCardResult> _AgentCardResult;
        public ObservableCollection<GetAgentCardResult> AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private GetAgentCardRt _InquiryModel = new GetAgentCardRt();
        public GetAgentCardRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        //Command Function
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }


        //public override void Run_AddCommand() {
        //    ModelBase _param = new EditAgentCardMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
        //    base.Run_AddCommand();
        //}

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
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
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ExportCommand() {
        //    OnExcelReport();
        //    base.Run_ExportCommand();
        //}


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardResult>(pListView);
        //}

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

        private ICommand _setCredit;
        public ICommand setCredit {
            get {
                if (_setCredit == null) {
                    _setCredit = new RelayCommand<object>((param) => SetCredit(param));
                }
                return _setCredit;
            }
        }

        private ICommand _setTempCredit;
        public ICommand setTempCredit {
            get {
                if (_setTempCredit == null) {
                    _setTempCredit = new RelayCommand<object>((param) => SetTempCredit(param));
                }
                return _setTempCredit;
            }
        }

        private ICommand _newCashTran;
        public ICommand newCashTran {
            get {
                if (_newCashTran == null) {
                    _newCashTran = new RelayCommand<object>((param) => NewCashTran(param));
                }
                return _newCashTran;
            }
        }

        private ICommand _showDetailCommand;

        public ICommand showDetailCommand {
            get {
                if (_showDetailCommand == null) {
                    _showDetailCommand = new RelayCommand<object>((param) => OnShowDetailCommand(param));
                }
                return _showDetailCommand;
            }
        }

        #region Function
        //private void OnExcelReport() {
        //    int _compNo = (SearchPanelVM.UcCompanyVM.SelectedCompany == null) ? 0 : (SearchPanelVM.UcCompanyVM.SelectedCompany).wCompNo;
        //    //string _agentCode = tbAgentCode.Text;
        //    string _agentCodeIn = (SearchPanelVM.UcAgentCodeVM.AgentData == null) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
        //    string _cardNo = SearchPanelVM.wText1;
        //    string _yearMth = SearchPanelVM.UcDateVM.wYearMth;
        //    string pFunctionCd = "rCardExpenseTranReport";
        //    String strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pCardNo={3}&pYearMth={4}&pLineGrp={5}"
        //                                     , pFunctionCd, _compNo, _agentCodeIn, _cardNo, _yearMth, LoginInfo.wLineGrp);

        //    Call_ExcelExport(strExtend, base.FunctionCd);
        //}

        //private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
        //    try {
        //        GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
        //        if (_rp == null) return;
        //        if (_rp.msg == ConstantString.STR_OK) {
        //            GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
        //            if (_grp.msg == "OK") {
        //                if (_grp.pData == null || _grp.pData.Length == 0)
        //                    throw new CustomException(Lang.global_msgNoRecord);
        //                Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
        //            }
        //            else {
        //                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //            }
        //        }
        //        else {
        //            //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
        //        }
        //    }
        //    catch (CustomException _ce) {
        //        ShowMessage(_ce.dialogType, _ce.Message);
        //    }
        //    catch (Exception ex) {
        //        throw ex;
        //    }
        //}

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

        private async void LoadData() {

            try {
                IsBusy = true;
                string _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? string.Empty : _spvm.UcAgentCodeVM.wAgentCodeIn;
                GetAgentCardRt _rt = new GetAgentCardRt() {
                    pAgentCodeIn = _agentCodeIn, pHolderName = _spvm.wText1, pStatus = "A", pCardGroup = AgentCard_CardType.UO.ToString(),
                    bUserLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize
                };
                GetAgentCardRp _u = await _repository.GetAgentCard(_rt);

                if (_u.wRecordCount > 0) {
                    AgentCardResult = new ObservableCollection<GetAgentCardResult>(_u.mLst);
                    foreach (var info in AgentCardResult) {
                        info.IsCardCodeEnabled = true;
                        info.IsHolderCNameEnabled = true;
                        info.IsBirthDateEnabled = true;
                        info.IsIDNoEnabled = true;
                        info.IsCountryCodeEnabled = true;
                        info.IsTelNoEnabled = true;
                    }
                    _UcPagerVM.RecordCount = AgentCardResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (AgentCardResult != null)
                        AgentCardResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.AGENTCARDDTL, pActionType = 'U', bActionType = ActionType.EDIT });
        }

        private void SetCredit(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.SETCREDIT, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.SETCREDIT);
        }

        private void SetTempCredit(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardTranModel() { pCardCodeIn = ((GetAgentCardResult)pRecord).wCardCodeIn, RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.AGENTCARDCREDITTRAN, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.AGENTCARDCREDITTRAN);
        }

        private void NewCashTran(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardTranModel() { pCardCodeIn = ((GetAgentCardResult)pRecord).wCardCodeIn, bFunctionCd = ViewModelCode.AGENTCARDCASHTRAN, pActionType = 'I', bActionType = ActionType.INSERT }, ViewModelCode.AGENTCARDCASHTRAN);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            // Core View
            switch (pParam.bFunctionCd) {
                case ViewModelCode.AGENTCARDDTL:
                    CreatePageAgentCardDtl(pParam);
                    break;

                case ViewModelCode.SETCREDIT:
                    CreatePopupSetCredit(pParam);
                    break;

                case ViewModelCode.AGENTCARDCREDITTRAN:
                    CreatePopupAgentCardCreditTran(pParam);
                    break;

                case ViewModelCode.AGENTCARDCASHTRAN:
                    CreatePopupAgentCardCashTran(pParam);
                    break;

                case ViewModelCode.AGENTCARDLST:
                    if (pActionType == "SHOWCARDCODE") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowCardCode = selectedRecord.wCardCodeIn;
                        selectedRecord.IsCardCodeEnabled = false;
                    } else if (pActionType == "SHOWHOLDERCNAME") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowHolderCName = selectedRecord.wHolderCName;
                        selectedRecord.IsHolderCNameEnabled = false;
                    } else if (pActionType == "SHOWBIRTHDATE") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowBirthDate = selectedRecord.wBirthDay.ToString();
                        selectedRecord.IsBirthDateEnabled = false;
                    } else if (pActionType == "SHOWIDNO") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowIDNo = selectedRecord.wIdNo;
                        selectedRecord.IsIDNoEnabled = false;
                    } else if (pActionType == "SHOWCOUNTRYCODE") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowCountryCode = selectedRecord.wTelCountryCode;
                        selectedRecord.IsCountryCodeEnabled = false;
                    } else if (pActionType == "SHOWTELNO") {
                        var selectedRecord = (GetAgentCardResult)pParam.bData;
                        selectedRecord.wShowTelNo = selectedRecord.wTelNo;
                        selectedRecord.IsTelNoEnabled = false;
                    }
                    break;
            }

        }

        private void CreatePageAgentCardDtl(ModelBase pParam) {
            CreatePage(typeof(AgentCardDtlView).Module.Name, typeof(AgentCardDtlView).FullName, ViewModelCode.AGENTCARDDTL, pParam, pParam.bActionType);
        }

        private void CreatePopupSetCredit(ModelBase pParam) {
            //CreatePage(typeof(SetCreditView).Module.Name, typeof(SetCreditView).FullName, ViewModelCode.SETCREDIT, pParam, pParam.bActionType);
            CreatePopup(typeof(SetCreditView), "", pParam, true, pParam.bActionType);
        }

        private void CreatePopupAgentCardCreditTran(ModelBase pParam) {
            //CreatePage(typeof(AgentCardCreditTranView).Module.Name, typeof(AgentCardCreditTranView).FullName, ViewModelCode.AGENTCARDCREDITTRAN, pParam, pParam.bActionType);
            CreatePopup(typeof(AgentCardCreditTranView), "", pParam, true, pParam.bActionType);
        }

        private void CreatePopupAgentCardCashTran(ModelBase pParam) {
            //CreatePage(typeof(AgentCardCashTranView).Module.Name, typeof(AgentCardCashTranView).FullName, ViewModelCode.AGENTCARDCASHTRAN, pParam, pParam.bActionType);
            CreatePopup(typeof(AgentCardCashTranView), "", pParam, true, pParam.bActionType);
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

        private void OnShowDetailCommand(object pValue) {
            string _pShowField = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetAgentCardResult GetAgentCardResult = new GetAgentCardResult();

            switch (_pShowField) {
                case "ShowCardCode":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWCARDCODE", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowCardCode" }, ViewModelCode.AGENTCARDLST, null);
                    break;

                case "ShowHolderCName":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWHOLDERCNAME", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowHolderCName" }, ViewModelCode.AGENTCARDLST, null);
                    break;

                case "ShowBirthDate":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWBIRTHDATE", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowBirthDate" }, ViewModelCode.AGENTCARDLST, null);
                    break;

                case "ShowIDNo":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWIDNO", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowIDNo" }, ViewModelCode.AGENTCARDLST, null);
                    break;

                case "ShowTelNo":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWTELNO", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowTelNo" }, ViewModelCode.AGENTCARDLST, null);
                    break;

                case "ShowCountryCode":
                    GetAgentCardResult = _pRecord as GetAgentCardResult;
                    Check_ActionCodeProcess("SHOWCOUNTRYCODE", new ModelBase { bFunctionCd = ViewModelCode.AGENTCARDLST, bData = GetAgentCardResult, bType = "ShowCountryCode" }, ViewModelCode.AGENTCARDLST, null);
                    break;
            }

        }

        #endregion


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }
    }
}
