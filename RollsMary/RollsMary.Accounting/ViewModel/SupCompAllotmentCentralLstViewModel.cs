using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class SupCompAllotmentCentralLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SupCompAllotmentCentralLstViewModel>(TypeKey);
        }

        #region private properties

        private IAccountingRepository __repository = new AccountingRepository();
        private string __curGrp = "CENTRE_SUPPORT";
        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUPCOMPALLOTMENTCENTRALLST;
            TitleName = Lang.typeSUPCOMPALLOTMENTCENTRALLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            if (LocationLst != null && LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Any()) {
                _spvm.UcList1VM.SelectedValue = LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Select(s => s.Key).FirstOrDefault();
            }
            else {
                _spvm.UcList1VM.SelectedValue = "";
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (LocationLst != null && LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Any()) {
                _spvm.UcList1VM.SelectedValue = LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Select(s => s.Key).FirstOrDefault();
            }
            else {
                _spvm.UcList1VM.SelectedValue = "";
            }
            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;


            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        public override bool Before_AddCommand() {
            if (string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLocation));
                return false;
            }
            else if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return false;
            }

            GetAccountingIncomeLstRp _rp = __repository.GetAccountingIncomeLst(new GetAccountingIncomeLstRt() { pYearMth = _spvm.UcDateVM.wYearMth, pLocationGrp = _spvm.UcList1VM.SelectedValue, pGroup = __curGrp, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
            if (_rp != null && _rp.wLst.Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return false;
            }
            return base.Before_AddCommand();
        }
        public override void Run_AddCommand() {
            GetAccountingIncomeLstResult _result = new GetAccountingIncomeLstResult();
            _result.wLocationGrp = _spvm.UcList1VM.SelectedValue;
            _result.wYearMth = _spvm.UcDateVM.wYearMth;

            ModelBase _param = new ModelBase();
            _param.bActionType = ActionType.INSERT;
            _param.bData = _result;
            CreatePageDtl(_param);
            base.Run_AddCommand();
        }

        private void CreatePageDtl(ModelBase pParam) {
            CreatePage(typeof(SupCompAllotmentCentralDtlView).Module.Name, typeof(SupCompAllotmentCentralDtlView).FullName, "SUPCOMPALLOTMENTCENTRALDTL", pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            ModelBase _param = new ModelBase();

            switch (_actionType) {
                case ActionType.EDIT:
                    _param.bActionType = ActionType.EDIT;
                    _param.bData = pParam.bData;
                    CreatePageDtl(_param);
                    break;

                case ActionType.DELETE:
                    DeleteRec(pParam);
                    break;

                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ExportCommand() {
            OnExportData();
            base.Run_ExportCommand();
        }

        #endregion public function

        #region getter and setter     

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadLocation();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pUcList_ItemListName = Lang.txtLocation, pVisibility = true, pSeq = 1, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = LocationLst.ToList(), pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pDateIsShowYearMth = true, pDateIsShowDate = false, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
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

        private ObservableCollection<GetAccountingIncomeLstResult> _IncomeLst;
        public ObservableCollection<GetAccountingIncomeLstResult> IncomeLst {
            get {
                return _IncomeLst;
            }
            set {
                Set(() => IncomeLst, ref _IncomeLst, value);
            }
        }

        private ObservableCollection<GetAccountingIncomeItemResult> _IncomeItemLst;
        public ObservableCollection<GetAccountingIncomeItemResult> IncomeItemLst {
            get {
                return _IncomeItemLst;
            }
            set {
                Set(() => IncomeItemLst, ref _IncomeItemLst, value);
            }
        }

        private ObservableCollection<Option> __locationLst;
        public ObservableCollection<Option> LocationLst {
            get { return this.__locationLst; }
            set {
                Set(() => LocationLst, ref __locationLst, value);
                RaisePropertyChanged("LocationLst");
            }
        }
        #endregion

        #region icommand

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetAccountingIncomeLstResult>(OnEditData);
                }
                return _EditCommand;
            }
        }


        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }

        #endregion icommand

        #region private function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetAccountingIncomeLstRt _rt = new GetAccountingIncomeLstRt {
                    pLocationGrp = _spvm.UcList1VM.SelectedValue,
                    pGroup = __curGrp,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pStatus = 'A',
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                };

                GetAccountingIncomeLstRp _u = await __repository.GetAccountingIncomeLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IncomeLst = new ObservableCollection<GetAccountingIncomeLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord + " - " + Lang.txtLocation);
                        if (IncomeLst != null) {
                            IncomeLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (IncomeLst != null) {
                        IncomeLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            }
            finally {
                IsBusy = false;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }


        private void OnEditData(GetAccountingIncomeLstResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj });
        }

        private void DelData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bActionType = ActionType.DELETE });
            }
        }

        private void LoadLocation() {
            IsBusy = true;
            try {
                LocationLst = new ObservableCollection<Option>();
                LocationLst.Add(new Option { Title = Lang.txtAll, Key = "" });

                IncomeItemLst = new ObservableCollection<GetAccountingIncomeItemResult>();

                GetAccountingIncomeItemRp _u = __repository.GetAccountingIncomeItem(new GetAccountingIncomeItemRt { pLocationGrp = "", pGroup = __curGrp, pYearMth = "", pStatus = 'A' });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IncomeItemLst = new ObservableCollection<GetAccountingIncomeItemResult>(_u.wLst);

                        var _grpLst = IncomeItemLst.Where(q => q.wLocationGrp != "").ToList().GroupBy(x => new { x.wLocationName, x.wLocationGrp })
                                .Select(cl => new {
                                    wLocationName = cl.First().wLocationName,
                                    wLocationGrp = cl.First().wLocationGrp
                                }).ToList();

                        foreach (var _rec in _grpLst) {
                            LocationLst.Add(new Option { Title = _rec.wLocationName, Key = _rec.wLocationGrp });
                        }

                    }
                }

            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            finally {
                IsBusy = false;
            }
        }
        private void DeleteRec(ModelBase pParam) {
            if (pParam is ModelBase) {
                string _yearMth = "";
                string _locationGrp = "";
                if (pParam.bData is GetAccountingIncomeLstResult) {
                    _yearMth = ((GetAccountingIncomeLstResult)pParam.bData).wYearMth;
                    _locationGrp = ((GetAccountingIncomeLstResult)pParam.bData).wLocationGrp;
                }

                GetAccountingIncomeRp _rp = __repository.GetAccountingIncome(new GetAccountingIncomeRt() { pYearMth = _yearMth, pLocationGrp = _locationGrp, pGroup = __curGrp, pStatus = 'A' });
                string _type = pParam.bType;

                if (_rp != null && _rp.wLst.Count() > 0) {
                    List<GetAccountingIncomeResult> _lst = new List<GetAccountingIncomeResult>();
                    foreach (GetAccountingIncomeResult _rc in _rp.wLst.Where(q => q.RowID > 0).ToList()) {
                        _rc.RecordState = "D";
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                    SetAccountingIncomeRt _rt = new SetAccountingIncomeRt();
                    _rt.pLst = _lst.ToArray();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bIp = LoginInfo.wCurrentIp;

                    SetAccountingIncomeRp _rtn = __repository.SetAccountingIncome(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                        LoadData();
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                    }
                }
            }
        }

        private void OnExportData() {
            //pLocationGrp = _spvm.UcList1VM.SelectedValue,
            //        pGroup = __curGrp,
            //        pYearMth = _spvm.UcDateVM.wYearMth,
            //        pStatus = 'A',
            //        pPageNum = _UcPagerVM.PageNum,
            //        pPageSize = _UcPagerVM.PageSize
            string strExtend = string.Format("pReport=SUPCOMPALLOTMENTCENTRAL&pLocationGrp={0}&pGroup={1}&pYearMth={2}&pStatus={3}",
            _spvm.UcList1VM.SelectedValue, __curGrp, _spvm.UcDateVM.wYearMth,"A");
            // Call_ExcelExport("pReport=SUPCOMPALLOTMENTCENTRALLST&pLocationGrp=mac01&pYearMth=201801", base.FunctionCd);
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GetExcelExportRp _grp = new GetExcelExportRp();

                string _taskKey = Variable.Get_IncrementTaskKey("Report");
                bool _isNoData = false;
                try {
                    GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                    if (_rp == null) return;
                    if (_rp.msg == ConstantString.STR_OK) {
                        this.IsBusy = true;
                        SetTaskInProgress(true, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);

                        _grp = await __repository.GetExcelExport(_rp.bToken);
                        if (_grp.msg == "OK") {
                            if (_grp.pData == null || _grp.pData.Length == 0) {
                                _isNoData = true;
                                throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                            }
                            Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                        }
                        else {
                            _isNoData = true;
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                        }
                    }
                    else {
                        //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                }
                catch (Share.Helper.CustomException _ce) {
                    _isNoData = true;
                    ShowMessage(_ce.dialogType, _ce.Message);
                }
                catch (Exception ex) {
                    _isNoData = true;
                    throw ex;
                }
                finally {
                    this.IsBusy = false;
                    bool _isShowMsg = (_isNoData) ? false : true;
                    bool _isRemoveProgress = (_isNoData) ? true : false;
                    SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);

                }
            }
            finally {
                IsBusy = false;
            }
        }

        #endregion
    }
}
