using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class RemittanceTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceTranLstViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository = new OthersRepository();
        #endregion private properties


        public RemittanceTranLstViewModel(IOthersRepository pRepository) {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }




        public override void Set_ViewModel() {
            FunctionCd = "ALLPASS_INCODE";// ViewModelCode.REMITTANCETRANLST;
            ModuleTitle = Lang.typeREMITTANCETRANLST_Core;
            TitleName = Lang.typeREMITTANCETRANLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (base.ParamIn != null) {
                if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.REMITTANCETRANLST) {
                    FunctionCd = ViewModelCode.REMITTANCETRANLST;
                    ModuleTitle = Lang.typeREMITTANCETRANLST_Core;
                    TitleName = Lang.typeREMITTANCETRANLST_Core;
                } else {
                    FunctionCd = ViewModelCode.REMITTANCETRAN_EXLST;
                    ModuleTitle = Lang.typeRemittanceTran_EXLst_Core;
                    TitleName = Lang.typeRemittanceTran_EXLst_Core;
                }

            } else {
                FunctionCd = ViewModelCode.REMITTANCETRANLST;
            }

            HideColumns = "";

            if (FunctionCd == ViewModelCode.REMITTANCETRANLST) {
                HideColumns = "1,2";
            } else {
                _spvm.SearchPanelModel.Where(q => q.pControl == SearchControl.Company).FirstOrDefault().pVisibility = false;
            }

            Set_CommandEnable();
            if (base.ParamIn != null) {
                if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.REMITTANCETRAN_EXLST) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    Set_CommandEnable(CommandLst.DelCommand, false);
                }

                _spvm.wText1 = base.ParamIn.bRefNo;
                Run_Base_Command(CommandLst.SearchCommand);
            }

            RaisePropertyChanged("txtHeader");
            base.Preload();
        }

        #region getters and setters

        private string __HideColumns = "";
        public string HideColumns {
            get { return __HideColumns; }
            set { Set(() => HideColumns, ref __HideColumns, value); }
        }

        public string txtHeader { get { return TitleName; } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口，日期，類型 

                    _spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Company,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCompIsShowCurrCode = false,
                            pCompIsShowLocation = true,
                            pCompIsShowAllCompany = true,
                            pCompIsShowBPlayCompany = false,
                        });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wRefNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.RemittanceTransTypeLst.OptionsAll, pUcList_ItemListName = Lang.wTranType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.BPlay.BPlayExchangeStatusLst.Options_ALL, pUcList_ItemListName = Lang.txtBPlayExchangeStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.wDate;
                    _spvm.UcDateTimePeriodVM.Reset();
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

        private ObservableCollection<GetRemittanceTranListResult> _RemittanceTranListResult;
        public ObservableCollection<GetRemittanceTranListResult> RemittanceTranListResult {
            get { return _RemittanceTranListResult; }
            set { Set(() => RemittanceTranListResult, ref _RemittanceTranListResult, value); }
        }

        #endregion

        #region command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _ExchangeGrid;
        public ICommand ExchangeGrid {
            get {
                if (_ExchangeGrid == null) {
                    _ExchangeGrid = new RelayCommand<object>((param) => ExchangeData(param));
                }
                return _ExchangeGrid;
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

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        

        #endregion

        #region function
        public override void Run_AddCommand() {
            ModelBase _param = new EditRemittanceTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', Editable = true };
            _param.bFunctionCd = "REMITTANCETRANLST";
            CreatePageRemittanceTranDtl(_param);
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
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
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

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = ((GetRemittanceTranListResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT, Editable = true });
        }

        private void ExchangeData(object pRecord) {
            //Check_ActionCodeProcess("UPDATE", new EditRemittanceTranMessage() { RowId = ((GetRemittanceTranListResult)pRecord).RowID, pActionType = 'I', bActionType = ActionType.UPDATE, bGuid = ((GetRemittanceTranListResult)pRecord).wGuid, Editable = false });
        }
        private void OnPopDetail(object pRecord) {
            Check_ActionCodeProcess("DELETE", new EditRemittanceTranMessage() { RowId = ((GetRemittanceTranListResult)pRecord).RowID, pActionType = 'D', bActionType = ActionType.DELETE, bGuid = ((GetRemittanceTranListResult)pRecord).wGuid, Editable = false });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "REMITTANCETRANLST":
                    pParam.bFunctionCd = "REMITTANCETRANLST";
                    CreatePageRemittanceTranDtl(pParam);
                    break;
                case "REMITTANCETRAN_EXLST":
                    switch (pActionType) {
                        case "UPDATE":
                            ((EditRemittanceTranMessage)pParam).pUpdBy = UpdateUserRid ?? 0;
                            CreatePopup(typeof(View.Popup.RemittanceExchangeView), ViewModelCode.REMITTANCETRAN_EXCHANGE, pParam, false, pParam.bActionType, true, false);
                            break;
                        case "DELETE":
                            CreatePopup_TransferAllTran(((ModelBase)pParam).bGuid, "REMITTANCE");
                            break;
                        case "EDIT":
                            ((EditRemittanceTranMessage)pParam).Editable = false;
                            pParam.bFunctionCd = "REMITTANCETRAN_EXLST";
                            CreatePageRemittanceTranDtl(pParam);
                            break;

                        case "SEARCH_SECRET": 
                            VisNameColumn = true;  
                            break;

                    }
                    break;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            //if (pRtnType == PopupResultType.Success || pRtnType == PopupResultType.Cancel) {
            //    if (pFunctionCd == ViewModelCode.REMITTANCETRAN_EXCHANGE || pFunctionCd == "TRANSFERALLTRAN") {
            //        RemittanceTranListResult = new ObservableCollection<GetRemittanceTranListResult>();                    
            //        Run_Base_Command(CommandLst.SearchCommand);
            //    }                
            //}

            if (pRtn != null) {
                if (pRtn.bFunctionCd.ToString() == ViewModelCode.REMITTANCETRAN_EXLST) {
                    FunctionCd = ViewModelCode.REMITTANCETRAN_EXLST;
                    ModuleTitle = Lang.typeRemittanceTran_EXLst_Core;
                    TitleName = Lang.typeRemittanceTran_EXLst_Core;

                    Set_CommandEnable(CommandLst.AddCommand, false);
                    Set_CommandEnable(CommandLst.ExportCommand, false);
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                } else {
                    FunctionCd = ViewModelCode.REMITTANCETRANLST;
                    ModuleTitle = Lang.typeREMITTANCETRANLST_Core;
                    TitleName = Lang.typeREMITTANCETRANLST_Core;
                }
            }

            //if (pFunctionCd == ViewModelCode.REMITTANCETRAN_EXCHANGE || pFunctionCd == "TRANSFERALLTRAN") {
            //    RemittanceTranListResult = new ObservableCollection<GetRemittanceTranListResult>();
            //    Run_Base_Command(CommandLst.SearchCommand);
            //}

            RemittanceTranListResult = new ObservableCollection<GetRemittanceTranListResult>();
            Run_Base_Command(CommandLst.SearchCommand);

            HideColumns = "";

            if (FunctionCd == ViewModelCode.REMITTANCETRANLST) {
                HideColumns = "1,2";
            }

            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void CreatePageRemittanceTranDtl(ModelBase pParam) {

            CreatePage(typeof(RemittanceTranDtlView).Module.Name, typeof(RemittanceTranDtlView).FullName, ViewModelCode.REMITTANCETRANDTL, pParam, pParam.bActionType);

        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetRemittanceTranListRt _rt = new GetRemittanceTranListRt() { };
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.pTranType = (_spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? _spvm.UcList1VM.SelectedItem.Key : string.Empty;
                _rt.pExchangeStatus = (_spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.Key : string.Empty;
                _rt.pFromDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDateTime : null;
                _rt.pToDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDateTime : null;
                _rt.pRefNo = _spvm.wText1;
                _rt.pLocation = (FunctionCd == ViewModelCode.REMITTANCETRANLST ? _spvm.UcCompanyVM.wLocation : "");
                _rt.pCompNo = (FunctionCd == ViewModelCode.REMITTANCETRANLST ? _spvm.UcCompanyVM.wCompNo : LoginInfo.wCompNo);
                _rt.bCageCodeIn = (FunctionCd == ViewModelCode.REMITTANCETRANLST ? _spvm.UcCompanyVM.wCageCodeIn : LoginInfo.wCageCodeIn);
                _rt.pLineGrp = LoginInfo.wLineGrp;
                GetRemittanceTranListRp _u = await _repository.GetRemittanceTranList(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RemittanceTranListResult = new ObservableCollection<GetRemittanceTranListResult>(_u.wLst);
                        _UcPagerVM.RecordCount = RemittanceTranListResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (RemittanceTranListResult != null) {
                            RemittanceTranListResult.Clear();
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void ExcelReport() {
            if (_spvm.UcDateTimePeriodVM.wFmDateTime == null || _spvm.UcDateTimePeriodVM.wToDateTime == null) {
                ShowMessage(DialogType.Information, Lang.msgRptNeedDate);
            } else {
                string _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" : _spvm.UcAgentCodeVM.wAgentCodeIn;
                string _fromDate = _spvm.UcDateTimePeriodVM.wFmDateTime == null ? "" : ((DateTime)_spvm.UcDateTimePeriodVM.wFmDateTime).ToString(ConstantString.STR_DATETIME);
                string _toDate = _spvm.UcDateTimePeriodVM.wToDateTime == null ? "" : ((DateTime)_spvm.UcDateTimePeriodVM.wToDateTime).ToString(ConstantString.STR_DATETIME);
                string _type = _spvm.UcList1VM.SelectedItem.Key;
                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pFDate={2}&pTDate={3}&pType={4}&pCompNo={5}",
                   "RREMITTANCERPT", _agentCodeIn, _fromDate, _toDate, _type, LoginInfo.wCompNo);
                //string pFunctionCd = "RREMITTANCERPT";
                Call_ExcelExport(strExtend, base.FunctionCd);
            }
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

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                //AuthorizedModel _Authorized = __Authorized;
                //__Authorized = null;

                SearchStr = "匯款交易 - 姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.REMITTANCETRAN_EXLST, bType = "ShowNameColumn" }, ViewModelCode.REMITTANCETRAN_EXLST);

                SearchStr = "";

            }
        }
        #endregion
    }
}
