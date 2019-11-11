using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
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
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class VouDtlLstEnquiryViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            if (_spvm != null && _spvm.UcDateVM != null) {
                _spvm.UcDateVM.PropertyChanged -= UcDateVM_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VouDtlLstEnquiryViewModel>(TypeKey);
        }
        /// <summary>
        /// Initializes a new instance of the VouQueryViewModel class.
        /// </summary>
        /// 
        private AccountingRepository __repository = new AccountingRepository();
        private bool __hasAllPermission = true;
        private List<Option> __deptList = new List<Option>();
        private List<Option> __accountCodeList = new List<Option>();
        private List<Option> __eventCodeList = new List<Option>();
        private bool __hasPermission = true;

        #region constuctor

        public VouDtlLstEnquiryViewModel() {

        }

        #endregion constuctor

        #region public function

        public override void Set_ViewModel() {
            this.TitleName = Lang.typeVOUDTLLSTENQUIRY_Core;
            FunctionCd = ViewModelCode.VOUDTLLSTENQUIRY;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadParamData();
            //Run_Base_Command(CommandLst.SearchCommand); 这个已經放到LoadParamData()裡面了
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            // UcPagerVM.PageNum = 1;
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            //_spvm.UcCompanyVM.SelectedCompany.wCompNo = 0;
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList == null ? null : _spvm.UcList1VM.ItemList.FirstOrDefault();
            _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList == null ? null : _spvm.UcList2VM.ItemList.FirstOrDefault();
            _spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList == null ? null : _spvm.UcList3VM.ItemList.FirstOrDefault();
            _spvm.wText1 = "";
            _spvm.UcCompanyVM.wCompNo = 0;
            _spvm.UcCompanyVM.SelectedLocation = _spvm.UcCompanyVM.LocationResult == null ? null : _spvm.UcCompanyVM.LocationResult.FirstOrDefault();
            _spvm.UcDateVM.wYear = DateTime.UtcNow.AddHours(8).Year.ToString();
            _spvm.UcDateVM.wMonth = DateTime.UtcNow.AddHours(8).Month.ToString("00");
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_ExportCommand() {
            ExportData();
            base.Run_ExportCommand();
        }


        #endregion public function

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel();
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Company, pCompIsShowAllLocation = true, pCompIsShowCurrCode = false, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList1, pUcList_ItemListName = Lang.wDept, pUcList_ItemList = __deptList, pUcList_ShowType = UcListShowType.ComboBox, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList2, pUcList_ItemListName = Lang.txtAccountCode, pUcList_ItemList = __accountCodeList, pSeq = 3, pUcList_ShowType = UcListShowType.ComboBox, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList3, pUcList_ItemListName = Lang.txtEventCode, pSeq = 4, pUcList_ItemList = __eventCodeList, pUcList_ShowType = UcListShowType.ComboBox, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text1, pText_Text = Lang.wVouId, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Date, pDateIsShowYearMth = true, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcDateVM.wYear = DateTime.UtcNow.AddHours(8).Year.ToString();
                    //註冊週期改變事件
                    _spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                    _spvm.UcDateVM.wMonth = DateTime.UtcNow.AddHours(8).Month.ToString("00");
                    if (_spvm.UcCompanyVM != null) {
                        _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                        _spvm.UcCompanyVM.wLocation = string.Empty;
                        if (_spvm.UcCompanyVM.LocationResult != null && _spvm.UcCompanyVM.LocationResult.Count() > 0) {
                            _spvm.UcCompanyVM.SelectedLocation = _spvm.UcCompanyVM.LocationResult.FirstOrDefault();
                        }
                        _spvm.UcCompanyVM.IsCompanyAllGrp = true;
                        _spvm.UcCompanyVM.wCompNo = -1;
                    }
                }
                return _spvm;
            }
        }

        private ObservableCollection<VouValuesModel> _VouTotal;
        public ObservableCollection<VouValuesModel> VouTotal {
            get {
                return _VouTotal;
            }
            set { Set(() => VouTotal, ref _VouTotal, value); }
        }

        private ObservableCollection<GetVouDtlListResult> _VouLst;
        public ObservableCollection<GetVouDtlListResult> VouLst {
            get {
                return _VouLst;
            }
            set {
                Set(() => VouLst, ref _VouLst, value);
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

        #endregion getter and setter

        #region iCommand

        private ICommand editGrid;
        public ICommand EditGrid {
            get {
                if (editGrid == null) {
                    editGrid = new RelayCommand<object>(OnEditGrid);
                }
                return editGrid;
            }
        }

        #endregion

        #region private function
        private async void LoadParamData() {

            //Role
            GetRoleProgDtlListRt _rt = new GetRoleProgDtlListRt { pRoleCd = LoginInfo.wRoleCd, pProgCd = "ACCOUNTING", pType = ENUM_ROLE_PROG_DTL_TYPE.ACCOUNTING_DEPT.ToString() };
            GetRoleProgDtlListRp _rpRoleProgDtl = await __repository.GetRoleProgDtlList(_rt);

            if (_rpRoleProgDtl.msg == "OK") {

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _rpRoleProgDtl.msg);
            }

            //Dept
            GetGlDeptListRp _rpDept = await __repository.GetGlDeptListAsync(new GetGlDeptListRt() { });
            if (_rpDept.msg == "OK") {
                if (_rpDept.wRecordCount > 0) {
                    __deptList = new List<Option>();
                    foreach (GetRoleProgDtlListResult item in _rpRoleProgDtl.wLst) {
                        if (!string.IsNullOrEmpty(item.wValue)) {
                            GetGlDeptListResult _dept = JsonConvert.DeserializeObject<GetGlDeptListResult>(item.wValue);
                            __deptList.Add(new Option { Key = _dept.wDeptCode, Title = _dept.wDeptName });
                        }
                    }
                    foreach (GetGlDeptListResult item in _rpDept.wLst) {
                        if (!__deptList.Where(s => s.Key == item.wDeptCode).Any()) {
                            __hasAllPermission = false;
                        }
                    }
                    __deptList.Insert(0, new Option { Key = null, Title = Lang.global_txtAll });
                    _spvm.UcList1VM.ItemList = __deptList;
                    _spvm.RefreshLayout();

                } else {
                    //由此來決定是否有權限
                    __hasPermission = false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _rpDept.msg);
            }
            LoadAcctCode();
            LoadEventCode();
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }


        private void UcDateVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    LoadAcctCode();
                    break;
            }
        }

        private async void LoadAcctCode() {
            GetCOAOptionsRt _rt = new GetCOAOptionsRt { pYearMth = (_spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : string.Empty };
            GetCOAOptionsRp _rp = await __repository.GetCOAOptions(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    List<GetCOAOptionsResult> _result = _rp.wLst.ToList();
                    List<Option> _option = new List<Option>();
                    for (int i = 0; i < _result.Count; i++) {
                        _option.Add(new Option { Key = _result[i].wAcctCode, Title = _result[i].wAcctNo + " - " + _result[i].wAcctName });
                    }
                    _option.Insert(0, new Option { Key = null, Title = Lang.global_txtAll });
                    __accountCodeList = _option;
                    _spvm.UcList2VM.ItemList = __accountCodeList;
                    _spvm.RefreshLayout();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
            }
        }

        private async void LoadEventCode() {
            GetVouDtlEventCodeRt _rt = new GetVouDtlEventCodeRt() { pEventCode = "" };
            GetVouDtlEventCodeRp _rp = await __repository.GetVouDtlEventCode(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null) {
                    List<GetVouDtlEventCodeResult> _result = _rp.wLst.ToList();
                    List<Option> _option = new List<Option>();
                    if (_result != null && _result.Count > 0) {
                        for (int i = 0; i < _result.Count; i++) {
                            _option.Add(new Option { Key = _result[i].wEventCodeType, Title = _result[i].wEventCode });
                        }
                    }
                    _option.Insert(0, new Option { Key = "", Title = Lang.global_txtAll });
                    __eventCodeList = _option;
                    _spvm.UcList3VM.ItemList = __eventCodeList;
                    _spvm.RefreshLayout();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private async void LoadData() {
            //if (!__hasPermission) {
            //    ShowMessage(DialogType.Information, Lang.txtWithOutAccountingRole);
            //    return;
            //}
            IsBusy = true;
            try {
                string _accCode = (_spvm.UcList2VM != null && _spvm.UcList2VM.SelectedValue != null) ? _spvm.UcList2VM.SelectedValue : "";
                int _compNo = (_spvm.UcCompanyVM != null && _spvm.UcCompanyVM.SelectedCompany != null) ? _spvm.UcCompanyVM.SelectedCompany.wCompNo : 0;
                string _deptCode = (_spvm.UcList1VM != null && _spvm.UcList1VM.SelectedValue != null) ? _spvm.UcList1VM.SelectedValue : "Empty";
                string _eventCode = (_spvm.UcList3VM != null && _spvm.UcList3VM.SelectedValue != null) ? _spvm.UcList3VM.SelectedValue : "";
                string _locationGrp = (_spvm.UcCompanyVM != null && _spvm.UcCompanyVM.SelectedLocation != null) ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : "";
                int _vouId = -1;
                if (!Int32.TryParse(_spvm.wText1, out _vouId)) {
                    _vouId = -1;
                }


                GetVouDtlListRt _rt = new GetVouDtlListRt {
                    pVouId = _vouId,
                    pDeptCode = _deptCode,
                    bMainCompNo = _compNo,
                    pAccCode = _accCode,
                    pYearMth = (_spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : string.Empty,
                    pEventCode = _eventCode,
                    pLocationGrp = _locationGrp,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bSort = _UcPagerVM.SortParam
                };
                GetVouDtlListRp _rp = await __repository.GetVouDtlList(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<Option> _currLst = (_spvm.UcList1VM != null) ? _spvm.UcList1VM.ItemList : null;
                        List<GetVouDtlListResult> _vouDtlLst = new List<GetVouDtlListResult>();
                        var _compLst = (_spvm.UcCompanyVM != null) ? _spvm.UcCompanyVM.CompanyResult : null;
                        foreach (GetVouDtlListResult _v in _rp.wLst.ToList()) {
                            if (_currLst.Where(w => w.Key == _v.wDeptCode || ((_spvm.UcList1VM == null || _spvm.UcList1VM.SelectedValue == null) && _v.wDeptCode == "")).Any()) {
                                _vouDtlLst.Add(_v);
                            }
                        }

                        foreach (GetVouDtlListResult _vd in _vouDtlLst) {
                            _vd.wCompName = _compLst.Any(a => a.wCompNo == _vd.wCompNo) ? _compLst.Where(w => w.wCompNo == _vd.wCompNo).FirstOrDefault().wCName : "";
                        }
                        //dgVouLst.ItemsSource = _vouDtlLst;
                        VouLst = new ObservableCollection<GetVouDtlListResult>(_vouDtlLst);
                        var _lst = _rp.wLst.GroupBy(x => x.wCurrCode).Select(s => new {
                            wCurrCode = s.Key,
                            wVouAmtC = s.Sum(x => x.wBalType == 'C' && x.wIsAutoGen != "Y" ? x.wVouAmt : 0),
                            wVouAmtD = s.Sum(x => x.wBalType == 'D' && x.wIsAutoGen != "Y" ? x.wVouAmt : 0)
                        });

                        List<VouValuesModel> _valuesLst = new List<VouValuesModel>();
                        foreach (var _lstVal in _lst) {
                            VouValuesModel _val = new VouValuesModel { wCurrCode = _lstVal.wCurrCode, wVouAmtC = _lstVal.wVouAmtC ?? 0, wVouAmtD = _lstVal.wVouAmtD ?? 0 };
                            _valuesLst.Add(_val);
                        }
                        //dgVoucherSum.ItemsSource = _valuesLst;
                        VouTotal = new ObservableCollection<VouValuesModel>(_valuesLst);

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (VouLst != null)
                            VouLst.Clear();
                        if (VouTotal != null)
                            VouTotal.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void OnEditGrid(object pData) {
            GetVouDtlListResult _vwd = pData as GetVouDtlListResult;
            if (_vwd == null) {
                return;
            }
            GetGlVouImageListRt _rt = new GetGlVouImageListRt {
                pVouId = _vwd.wVouId,
                pVouDtlId = _vwd.wVouDtlId
            };
            GetGlVouImageListRp _rp = await __repository.GetGlVouImageList(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    CreatePopup(typeof(View.Popup.ActionVouImageView),
                    "",
                    new ModelBase { bData = _rp.wLst.ToList(), bActionType = ActionType.NONE },
                    true);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
            }

        }

        private void ExportData() {
            //if (!__hasPermission) {
            //    ShowMessage(DialogType.Information, Lang.txtWithOutAccountingRole);
            //    return;
            //}

            string _accCode = _spvm.UcList2VM.SelectedValue ?? "";
            int _compNo = _spvm.UcCompanyVM.SelectedCompany == null ? -1 : _spvm.UcCompanyVM.SelectedCompany.wCompNo;
            string _deptCode = _spvm.UcList1VM.SelectedValue ?? "Empty";
            string _vouId = _spvm.wText1;
            string _locationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : "";

            string strExtend = string.Format("pReport={0}&pAccCode={1}&pCompNo={2}&pDeptCode={3}&pVouId={4}&pYearMth={5}&pLocationGrp={6}&pRoleCd={7}&pRoleProgType={8}"
                                                , "rVouDtlLst", _accCode, _compNo, _deptCode, _vouId
                                                , _spvm.UcDateVM.wYearMth, _locationGrp, LoginInfo.wRoleCd, ENUM_ROLE_PROG_DTL_TYPE.ACCOUNTING_DEPT.ToString());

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