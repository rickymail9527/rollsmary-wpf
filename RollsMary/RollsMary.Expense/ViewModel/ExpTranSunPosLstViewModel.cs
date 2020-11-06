using System;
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
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// SUNPOS消費管理
    /// </summary>
    public class ExpTranSunPosLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        #region private properties

        private ExpenseRepository _repository = new ExpenseRepository();

        #endregion

        #region Constructor

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPTRANSUNPOSLST;
            ModuleTitle = Lang.typeEXPTRANSUNPOSLST_Core;
            TitleName = Lang.typeEXPTRANSUNPOSLST_Core;

            base.Set_ViewModel();
        }

        #endregion

        #region getters and setters

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });

                    if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
                        string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
                        _spvm.UcDateVM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
                    }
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

        private ObservableCollection<GetExpTranCardResult> _ExpTranSunPosResult;
        public ObservableCollection<GetExpTranCardResult> ExpTranSunPosResult { get { return _ExpTranSunPosResult; } set { Set(() => ExpTranSunPosResult, ref _ExpTranSunPosResult, value); } }
        #endregion

        #region Command

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        #endregion

        #region public function

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            CreatePageExpTranSunPosDtl(new EditExpTranSunPosMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' });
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
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CreatePageExpTranSunPosDtl(pParam);
        }

        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranSunPosLstViewModel>(TypeKey);
        }

        #endregion

        #region private Function

        private void OnExcelReport() {
            string _functionCd = "RSUNPOSEXPTRANRPT";
            int _compNo = (SearchPanelVM.UcCompanyVM.SelectedCompany == null) ? 0 : (SearchPanelVM.UcCompanyVM.SelectedCompany).wCompNo;
            string _currCode = SearchPanelVM.UcCompanyVM.wCurrCode;
            string _agentCodeIn = (SearchPanelVM.UcAgentCodeVM.AgentData == null) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            string _yearMth = SearchPanelVM.UcDateVM.wYearMth;

            String strExtend = string.Format("pReport={0}&pCompNo={1}&pCurrCode={2}&pAgentCodeIn={3}&pYearMth={4}&pLineGrp={5}", _functionCd, _compNo, _currCode, _agentCodeIn, _yearMth, LoginInfo.wLineGrp);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null) {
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

        private async void LoadData() {
            try {
                IsBusy = true;

                GetExpTranCardRt _rt = new GetExpTranCardRt();
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                _rt.pFromDate = null;
                _rt.pToDate = null;
                _rt.pExpGroup = "SUNPOS";
                _rt.pLocationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                _rt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                _rt.pExpSite = "";
                _rt.pCardNo = "";
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;

                GetExpTranCardRp _u = await _repository.GetExpTranCard(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        ExpTranSunPosResult = new ObservableCollection<GetExpTranCardResult>(_u.mLst);
                        _UcPagerVM.RecordCount = ExpTranSunPosResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (ExpTranSunPosResult != null)
                            ExpTranSunPosResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditExpTranSunPosMessage() { RowId = ((GetExpTranCardResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
        }

        private void CreatePageExpTranSunPosDtl(ModelBase pParam) {
            CreatePage(typeof(ExpTranSunPosDtlView).Module.Name, typeof(ExpTranSunPosDtlView).FullName, ViewModelCode.EXPTRANSUNPOSDTL, pParam, pParam.bActionType);
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

    }
}
