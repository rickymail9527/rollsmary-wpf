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
    public class CompSalaryLstViewModel : ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompSalaryLstViewModel>(TypeKey);
        }

        #region properties

        private IAccountingRepository __repository = new AccountingRepository();

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPSALARYLST;
            TitleName = Lang.typeCOMPSALARYLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            if (IsInitState) {
                if (LocationLst != null && LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Any()) {
                    _spvm.UcList1VM.SelectedValue = LocationLst.Where(q => q.Title == LoginInfo.wLocationName).Select(s => s.Key).FirstOrDefault();
                }
                else {
                    _spvm.UcList1VM.SelectedValue = "";
                }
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
            UcPagerVM_Group.PageNum = 1;
            LoadData();
            LoadData_Group();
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

            GetAccountingMiscLstRp _rp = __repository.GetAccountingMiscLst(new GetAccountingMiscLstRt() { pYearMth = _spvm.UcDateVM.wYearMth, pGroup = "STAFF_SALARY", pLocationGrp = _spvm.UcList1VM.SelectedValue, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
            if (_rp != null && _rp.wLst.Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return false;
            }
            return base.Before_AddCommand();
        }
        public override void Run_AddCommand() {
            GetAccountingMiscLstResult _result = new GetAccountingMiscLstResult();
            _result.wLocationGrp = _spvm.UcList1VM.SelectedValue;
            _result.wYearMth = _spvm.UcDateVM.wYearMth;

            // CreatePopup(typeof(CompSalaryDtlView), "", new ModelBase() { bActionType = ActionType.INSERT, bData = _result,bType= "LOCATION" }, true, ActionType.INSERT);
            ModelBase _param = new ModelBase();
            _param.bActionType = ActionType.INSERT;
            _param.bData = _result;
            _param.bType = "LOCATION";
            CreatePageMiscDtl(_param);

            base.Run_AddCommand();
        }

        private void CreatePageMiscDtl(ModelBase pParam) {
            CreatePage(typeof(CompSalaryDtlView).Module.Name, typeof(CompSalaryDtlView).FullName, "COMPSALARYDTL", pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            ModelBase _param = new ModelBase();

            switch (_actionType) {
                case ActionType.INSERT:
                    if (pParam.bType == "LOCATION") {
                        GetAccountingMiscLstResult _result = new GetAccountingMiscLstResult();
                        _result.wLocationGrp = _spvm.UcList1VM.SelectedValue;
                        _result.wLocationName = _spvm.UcList1VM.SelectedItem.Title;
                        _result.wYearMth = _spvm.UcDateVM.wYearMth;
                        _param.bData = _result;
                    }
                    else {
                        GetAccountingMiscLstByGrpResult _result = new GetAccountingMiscLstByGrpResult();
                        _result.wYearMth = _spvm.UcDateVM.wYearMth;
                        _param.bData = _result;
                    }
                    _param.bActionType = ActionType.INSERT;
                    _param.bType = pParam.bType;
                    CreatePageMiscDtl(_param);
                    break;

                case ActionType.EDIT:
                    //CreatePopup(typeof(MiscDtlView), "", pParam, true, ActionType.INSERT);
                    _param.bActionType = ActionType.EDIT;
                    _param.bData = pParam.bData;
                    _param.bType = pParam.bType;
                    CreatePageMiscDtl(_param);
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


        private ObservableCollection<GetAccountingMiscLstResult> _MiscLst;
        public ObservableCollection<GetAccountingMiscLstResult> MiscLst {
            get {
                return _MiscLst;
            }
            set {
                Set(() => MiscLst, ref _MiscLst, value);
            }
        }

        private ObservableCollection<GetAccountingMiscLstByGrpResult> _MiscLstByGrp;
        public ObservableCollection<GetAccountingMiscLstByGrpResult> MiscLstByGrp {
            get {
                return _MiscLstByGrp;
            }
            set {
                Set(() => MiscLstByGrp, ref _MiscLstByGrp, value);
            }
        }

        private ObservableCollection<GetAccountingMiscItemResult> _MiscItemLst;
        public ObservableCollection<GetAccountingMiscItemResult> MiscItemLst {
            get {
                return _MiscItemLst;
            }
            set {
                Set(() => MiscItemLst, ref _MiscItemLst, value);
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
                    _EditCommand = new RelayCommand<GetAccountingMiscLstResult>(OnEditData);
                }
                return _EditCommand;
            }
        }

        private ICommand _EditCommand_Group;
        public ICommand EditCommand_Group {
            get {
                if (_EditCommand_Group == null) {
                    _EditCommand_Group = new RelayCommand<GetAccountingMiscLstByGrpResult>(OnEditData_Group);
                }
                return _EditCommand_Group;
            }
        }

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
                GetAccountingMiscLstRt _rt = new GetAccountingMiscLstRt {
                    pLocationGrp = _spvm.UcList1VM.SelectedValue,
                    pGroup = "STAFF_SALARY",
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pStatus = 'A',
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                };

                GetAccountingMiscLstRp _u = await __repository.GetAccountingMiscLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        MiscLst = new ObservableCollection<GetAccountingMiscLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    }
                    else {
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord + " - " + Lang.txtLocation);
                        if (MiscLst != null) {
                            MiscLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (MiscLst != null) {
                        MiscLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            }
            finally {
                IsBusy = false;
            }
        }

        private async void LoadData_Group() {
            IsBusy = true;
            try {
                GetAccountingMiscLstByGrpRt _rt = new GetAccountingMiscLstByGrpRt {
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pGroup = "STAFF_SALARY",
                    pStatus = 'A',
                    pPageNum = _UcPagerVM_Group.PageNum,
                    pPageSize = _UcPagerVM_Group.PageSize
                };

                GetAccountingMiscLstByGrpRp _u = await __repository.GetAccountingMiscLstByGrpAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        MiscLstByGrp = new ObservableCollection<GetAccountingMiscLstByGrpResult>(_u.wLst);
                        _UcPagerVM_Group.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    }
                    else {
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord + " - " + Lang.CompanyGroup);
                        if (MiscLstByGrp != null) {
                            MiscLstByGrp.Clear();
                        }
                        _UcPagerVM_Group.RecordCount = 0;
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (MiscLstByGrp != null) {
                        MiscLstByGrp.Clear();
                    }
                    _UcPagerVM_Group.RecordCount = 0;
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

        private void _UcPagerVM_Group_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData_Group();
                    break;
            }
        }

        private void OnEditData(GetAccountingMiscLstResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bType = "LOCATION" });
        }

        private void OnEditData_Group(GetAccountingMiscLstByGrpResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bType = "GROUP" });
        }

        private void OnAddData() {
            if (string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLocation));
                return;
            }
            else if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wYearMth));
                return;
            }
            GetAccountingMiscLstRp _rp = __repository.GetAccountingMiscLst(new GetAccountingMiscLstRt() { pYearMth = _spvm.UcDateVM.wYearMth, pGroup = "STAFF_SALARY", pLocationGrp = _spvm.UcList1VM.SelectedValue, pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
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
            GetAccountingMiscLstByGrpRp _rp = __repository.GetAccountingMiscLstByGrp(new GetAccountingMiscLstByGrpRt() { pYearMth = _spvm.UcDateVM.wYearMth, pGroup = "STAFF_SALARY", pStatus = 'A', pPageNum = 1, pPageSize = int.MaxValue });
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

                MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>();

                GetAccountingMiscItemRp _u = __repository.GetAccountingMiscItem(new GetAccountingMiscItemRt { pGroup = "STAFF_SALARY", pLocationGrp = "", pYearMth = "", pStatus = 'A' });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        MiscItemLst = new ObservableCollection<GetAccountingMiscItemResult>(_u.wLst);

                        var _grpLst = MiscItemLst.Where(q => q.wLocationGrp != "").ToList().GroupBy(x => new { x.wLocationName, x.wLocationGrp })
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
                if (pParam.bData is GetAccountingMiscLstResult) {
                    _yearMth = ((GetAccountingMiscLstResult)pParam.bData).wYearMth;
                    _locationGrp = ((GetAccountingMiscLstResult)pParam.bData).wLocationGrp;
                }
                else {
                    _yearMth = ((GetAccountingMiscLstByGrpResult)pParam.bData).wYearMth;
                    _locationGrp = "";
                }

                GetAccountingMiscRp _rp = __repository.GetAccountingMisc(new GetAccountingMiscRt() { pYearMth = _yearMth, pGroup = "STAFF_SALARY", pLocationGrp = _locationGrp, pStatus = 'A' });
                string _type = pParam.bType;

                if (_rp != null && _rp.wLst.Count() > 0) {
                    List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                    foreach (GetAccountingMiscResult _rc in _rp.wLst.Where(q => q.RowID > 0 && ((q.wLocationGrp != "" && _type == "LOCATION") || (q.wLocationGrp == "" && _type == "GROUP"))).ToList()) {
                        _rc.RecordState = "D";
                        _rc.wUpdby = (long)base.UpdateUserRid;
                        _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst.Add(_rc);
                    }
                    SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                    _rt.pLst = _lst.ToArray();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bIp = LoginInfo.wCurrentIp;

                    SetAccountingMiscRp _rtn = __repository.SetAccountingMisc(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                        if (_type == "LOCATION") {
                            LoadData();
                        }
                        else {
                            LoadData_Group();
                        }

                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                    }
                }
                //LoadData();
            }
        }
        #endregion
    }
}

