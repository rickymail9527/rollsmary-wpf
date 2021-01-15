using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Expense.View;
using RollsMary.Expense.Service;
using RollsMary.Expense.ExpenseService;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

using RollsMary.Expense.Model;
using RollsMary.Share.Global.Constants;
using System;
using System.IO;
using System.Diagnostics;
using RollsMary.Share.Models;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 卡消費管理
    /// </summary>
    public class ExpTranCardLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPTRANCARDLST;
            ModuleTitle = Lang.txtExpTranCardLst;

            TitleName = Lang.txtExpTranCardLst;

            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.MemberCardNo, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wMemberCardNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });

                    if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
                        string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
                        _spvm.UcDateVM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
                    }
                    //_spvm.UcCompanyVM.VisCurrCode2 = System.Windows.Visibility.Visible;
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

        private ObservableCollection<GetExpTranCardResult> _ExpTranCardResult;
        public ObservableCollection<GetExpTranCardResult> ExpTranCardResult { get { return _ExpTranCardResult; } set { Set(() => ExpTranCardResult, ref _ExpTranCardResult, value); } }

        private GetExpTranCardRt _InquiryModel = new GetExpTranCardRt();
        public GetExpTranCardRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        //Command Function
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }


        public override void Run_AddCommand() {
            ModelBase _param = new EditExpTranCardMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageExpTranCardDtl(_param);
            base.Run_AddCommand();
        }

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

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetExpTranCardResult>(pListView);
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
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

        #region Function
        private void OnExcelReport() {
            int _compNo = (SearchPanelVM.UcCompanyVM.SelectedCompany == null) ? 0 : (SearchPanelVM.UcCompanyVM.SelectedCompany).wCompNo;
            //string _agentCode = tbAgentCode.Text;
            string _agentCodeIn = (SearchPanelVM.UcAgentCodeVM.AgentData == null) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            string _cardNo = SearchPanelVM.wText1;
            string _yearMth = SearchPanelVM.UcDateVM.wYearMth;
            string pFunctionCd = "rCardExpenseTranReport";
            String strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pCardNo={3}&pYearMth={4}&pLineGrp={5}"
                                             , pFunctionCd, _compNo, _agentCodeIn, _cardNo, _yearMth, LoginInfo.wLineGrp);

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
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            catch (Exception ex) {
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

        private async void LoadData() {
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pLineGrp", Value = AcsShared.LoginInfo.wLineGrp });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCompNo", Value = __pxCompNo });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCageCodeIn", Value = __pxCageCodeIn });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pAgentCodeIn", Value = _agentCodeIn });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpCode", Value = "" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pPrtGrp", Value = "" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pYearMth", Value = __yearMth });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pFromDate", Value = null });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pToDate", Value = null });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pVoucherNo", Value = "" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pRoomNo", Value = "" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpGroup", Value = "UO" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pExpSite", Value = "" });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pLocationGrp", Value = __locationGrp });
            //ddsExpTran.QueryParameters.Add(new Parameter() { ParameterName = "pCurrCode", Value = __currCode });
            try {
                IsBusy = true;

                InquiryModel.pCompNo = _spvm.UcCompanyVM.wCompNo;
                InquiryModel.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                InquiryModel.pLineGrp = LoginInfo.wLineGrp;
                InquiryModel.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;//todo: wAgentCodeIn
                InquiryModel.pYearMth = _spvm.UcDateVM.wYearMth;
                InquiryModel.pFromDate = null;
                InquiryModel.pToDate = null;
                InquiryModel.pExpGroup = "UO";
                InquiryModel.pLocationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                InquiryModel.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                InquiryModel.pExpSite = "";
                InquiryModel.pCardNo = _spvm.wText1;
                InquiryModel.bPageNum = _UcPagerVM.PageNum;
                InquiryModel.bPageSize = _UcPagerVM.PageSize;
                //InquiryModel
                GetExpTranCardRp _u = await _repository.GetExpTranCard(InquiryModel);
                //_u.bPageNum = _UcPagerVM.PageNum;
                //_u.bPageSize = _UcPagerVM.PageSize;
                if (_u.wRecordCount > 0) {
                    ExpTranCardResult = new ObservableCollection<GetExpTranCardResult>(_u.mLst);
                    _UcPagerVM.RecordCount = ExpTranCardResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                }
                else {
                    _UcPagerVM.RecordCount = 0;
                    if (ExpTranCardResult != null)
                        ExpTranCardResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditExpTranCardMessage() { RowId = ((GetExpTranCardResult)pRecord).RowID, pActionType = 'U',bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageExpTranCardDtl(pParam);
        }

        private void CreatePageExpTranCardDtl(ModelBase pParam) {

            CreatePage(typeof(ExpTranCardDtlView).Module.Name, typeof(ExpTranCardDtlView).FullName, ViewModelCode.EXPTRANCARDDTL, pParam, pParam.bActionType);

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

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();
        }
    }
}
