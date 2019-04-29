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
    public class IncomeLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            if (_UcPagerVM_Group != null) {
                _UcPagerVM_Group.PropertyChanged -= _UcPagerVM_Group_PropertyChanged;
                _UcPagerVM_Group.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IncomeLstViewModel>(TypeKey);
        }

        #region properties

        private IAccountingRepository __repository = new AccountingRepository();
        private string __curGrp = "INCOME";

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.INCOMELST;
            TitleName = Lang.typeINCOMELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            if (IsInitState) {
                // if (LocationLst != null && LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Any()) {
                //     _spvm.UcList1VM.SelectedValue = LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Select(s => s.Key).FirstOrDefault();
                // } else {
                _spvm.UcList1VM.SelectedValue = "";
                //}
            }
            IsInitState = false;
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
            UcPagerVM_Group.PageNum = 1;
            LoadData_Group();
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExportData();
            base.Run_ExportCommand();
        }

        public override void Run_ResetCommand() {

            if (LocationLst != null && LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Any()) {
                _spvm.UcList1VM.SelectedValue = LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Select(s => s.Key).FirstOrDefault();
            } else {
                _spvm.UcList1VM.SelectedValue = "";
            }
            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        public override bool Before_ExportCommand() {
            if (string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtLocation));
                return false;
            } else if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return false;
            }
            return base.Before_ExportCommand();
        }
        public override bool Before_AddCommand() {
            if (string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtLocation));
                return false;
            } else if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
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
        /* public override void Run_AddCommand() {
             GetAccountingIncomeLstResult _result = new GetAccountingIncomeLstResult();
             _result.wLocationGrp = _spvm.UcList1VM.SelectedValue;
             _result.wLocationName = _spvm.UcList1VM.SelectedItem.Title;
             _result.wYearMth = _spvm.UcDateVM.wYearMth;

             ModelBase _param = new ModelBase();
             _param.bActionType = ActionType.INSERT;
             _param.bData = _result;
             CreatePageDtl(_param);
             base.Run_AddCommand();
         }*/

        private void CreatePageDtl(ModelBase pParam) {
            CreatePage(typeof(IncomeDtlView).Module.Name, typeof(IncomeDtlView).FullName, "INCOMEDTL", pParam, pParam.bActionType);
        }

        private void OnExportData() {
            string strExtend = string.Format("pReport=RINCOMEREPORT&pLocationGrp={0}&pGroup={1}&pYearMth={2}",
            _spvm.UcList1VM.SelectedValue, __curGrp, _spvm.UcDateVM.wYearMth, "A");
            Call_ExcelExport(strExtend, base.FunctionCd);
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            ModelBase _param = new ModelBase();

            switch (_actionType) {
                case ActionType.INSERT:
                    if (pParam.bType == "LOCATION") {
                        GetAccountingIncomeLstResult _result = new GetAccountingIncomeLstResult();
                        _result.wLocationGrp = _spvm.UcList1VM.SelectedValue;
                        _result.wLocationName = _spvm.UcList1VM.SelectedItem.Title;
                        _result.wYearMth = _spvm.UcDateVM.wYearMth;
                        _param.bData = _result;
                    } else {
                        GetAccountingIncomeLstByGrpResult _result = new GetAccountingIncomeLstByGrpResult();
                        _result.wYearMth = _spvm.UcDateVM.wYearMth;
                        _param.bData = _result;
                    }
                    _param.bActionType = ActionType.INSERT;
                    _param.bType = pParam.bType;
                    CreatePageDtl(_param);
                    break;

                case ActionType.EDIT:
                    _param.bActionType = ActionType.EDIT;
                    _param.bData = pParam.bData;
                    _param.bType = pParam.bType;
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

        private UcPagerViewModel _UcPagerVM_Group;
        public UcPagerViewModel UcPagerVM_Group {
            get {
                if (_UcPagerVM_Group == null) {
                    _UcPagerVM_Group = new UcPagerViewModel();
                    _UcPagerVM_Group.PropertyChanged += _UcPagerVM_Group_PropertyChanged;
                }
                return _UcPagerVM_Group;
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

        private ObservableCollection<GetAccountingIncomeLstByGrpResult> _IncomeLstByGrp;
        public ObservableCollection<GetAccountingIncomeLstByGrpResult> IncomeLstByGrp {
            get {
                return _IncomeLstByGrp;
            }
            set {
                Set(() => IncomeLstByGrp, ref _IncomeLstByGrp, value);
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

        private ICommand _AddCommand;
        public ICommand AddCommand {
            get {
                if (_AddCommand == null) {
                    _AddCommand = new RelayCommand(() => OnAddData());
                }
                return _AddCommand;
            }
        }

        private ICommand _AddCommand_Group;
        public ICommand AddCommand_Group {
            get {
                if (_AddCommand_Group == null) {
                    _AddCommand_Group = new RelayCommand(() => OnAddData_Group());
                }
                return _AddCommand_Group;
            }
        }

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetAccountingIncomeLstResult>(OnEditData);
                }
                return _EditCommand;
            }
        }

        private ICommand _EditCommand_Group;
        public ICommand EditCommand_Group {
            get {
                if (_EditCommand_Group == null) {
                    _EditCommand_Group = new RelayCommand<GetAccountingIncomeLstByGrpResult>(OnEditData_Group);
                }
                return _EditCommand_Group;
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

        private ICommand _delGrid_Group;
        public ICommand delGrid_Group {
            get {
                if (_delGrid_Group == null) {
                    _delGrid_Group = new RelayCommand<object>((param) => DelData_Group(param));
                }
                return _delGrid_Group;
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
                    } else {
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord + " - " + Lang.txtLocation);
                        if (IncomeLst != null) {
                            IncomeLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (IncomeLst != null) {
                        IncomeLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData_Group() {
            IsBusy = true;
            try {
                GetAccountingIncomeLstByGrpRt _rt = new GetAccountingIncomeLstByGrpRt {
                    pGroup = __curGrp,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pStatus = 'A',
                    pPageNum = _UcPagerVM_Group.PageNum,
                    pPageSize = _UcPagerVM_Group.PageSize
                };

                GetAccountingIncomeLstByGrpRp _u = await __repository.GetAccountingIncomeLstByGrpAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IncomeLstByGrp = new ObservableCollection<GetAccountingIncomeLstByGrpResult>(_u.wLst);
                        _UcPagerVM_Group.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        if (IncomeLstByGrp != null) {
                            IncomeLstByGrp.Clear();
                        }
                        _UcPagerVM_Group.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (IncomeLstByGrp != null) {
                        IncomeLstByGrp.Clear();
                    }
                    _UcPagerVM_Group.RecordCount = 0;
                }

            } finally {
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

        private void _UcPagerVM_Group_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData_Group();
                    break;
            }
        }

        private void OnEditData(GetAccountingIncomeLstResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bType = "LOCATION" });
        }
        private void OnEditData_Group(GetAccountingIncomeLstByGrpResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bType = "GROUP" });
        }

        private void OnAddData() {
            if (string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLocation));
                return;
            } else if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return;
            }
            GetAccountingIncomeLstRp _rp = __repository.GetAccountingIncomeLst(new GetAccountingIncomeLstRt() { pYearMth = _spvm.UcDateVM.wYearMth, pGroup = __curGrp, pLocationGrp = _spvm.UcList1VM.SelectedValue, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
            if (_rp != null && _rp.wLst.Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return;
            }
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase { bType = "LOCATION" });
        }

        private void OnAddData_Group() {
            if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return;
            }
            GetAccountingIncomeLstByGrpRp _rp = __repository.GetAccountingIncomeLstByGrp(new GetAccountingIncomeLstByGrpRt() { pYearMth = _spvm.UcDateVM.wYearMth, pGroup = __curGrp, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
            if (_rp != null && _rp.wLst.Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return;
            }
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase { bType = "GROUP" });
        }

        private void DelData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bActionType = ActionType.DELETE, bType = "LOCATION" });
            }
        }
        private void DelData_Group(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bActionType = ActionType.DELETE, bType = "GROUP" });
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

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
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
                } else {
                    _yearMth = ((GetAccountingIncomeLstByGrpResult)pParam.bData).wYearMth;
                    _locationGrp = "";
                }

                GetAccountingIncomeRp _rp = __repository.GetAccountingIncome(new GetAccountingIncomeRt() { pYearMth = _yearMth, pGroup = __curGrp, pLocationGrp = _locationGrp, pStatus = 'A' });
                string _type = pParam.bType;

                if (_rp != null && _rp.wLst.Count() > 0) {
                    List<GetAccountingIncomeResult> _lst = new List<GetAccountingIncomeResult>();
                    foreach (GetAccountingIncomeResult _rc in _rp.wLst.Where(q => q.RowID > 0 && ((q.wLocationGrp != "" && _type == "LOCATION") || (q.wLocationGrp == "" && _type == "GROUP"))).ToList()) {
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
                        if (_type == "LOCATION") {
                            LoadData();
                        } else {
                            LoadData_Group();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                    }
                }
            }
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
                        } else {
                            _isNoData = true;
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                        }
                    } else {
                        //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                } catch (Share.Helper.CustomException _ce) {
                    _isNoData = true;
                    ShowMessage(_ce.dialogType, _ce.Message);
                } catch (Exception ex) {
                    _isNoData = true;
                    throw ex;
                } finally {
                    this.IsBusy = false;
                    bool _isShowMsg = (_isNoData) ? false : true;
                    bool _isRemoveProgress = (_isNoData) ? true : false;
                    SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);

                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
