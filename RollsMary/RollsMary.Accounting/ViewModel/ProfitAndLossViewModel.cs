using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Accounting.ViewModel {
    public class ProfitAndLossViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_spvm != null) {
                _spvm.PropertyChanged -= _spvm_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfitAndLossViewModel>(TypeKey);
        }

        #region private properties

        IAccountingRepository __repository;

        #endregion

        #region constructor

        public ProfitAndLossViewModel(IAccountingRepository repository) {
            __repository = repository;
        }

        #endregion

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    //在加載SearchPanel之前要先加載數據源
                    LoadFxMasterData();
                    LoadSysPeriodData();
                    LoadGlDeptData();
                    CheckInitSearchPanel();
                    _spvm = new SearchPanelViewModel();
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //地區和公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pCompIsShowDropDownComp = false, pCompIsShowComp = false, pCompIsShowCurrCode = false, pCompIsShowAllLocation = true, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //部門
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = GlDeptOptLst, pUcList_ItemListName = Lang.global_txtDept, pUcList_ShowType = UcListShowType.ComboBox });
                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pUcList_ItemList = CurrCodeOptLst, pSeq = 3, pVisibility = true, pUcList_ItemListName = Lang.global_txtCurrCode, pUcList_ShowType = UcListShowType.ComboBox, pParentPanel = ParentPanel.NormalPanel });
                    //結算貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pUcList_ItemList = SettleCurrCodeOptLst, pSeq = 4, pVisibility = true, pUcList_ItemListName = Lang.txtSettleCurrCode, pUcList_ShowType = UcListShowType.ComboBox, pParentPanel = ParentPanel.NormalPanel });
                    //會計年度
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.txtAccountingYear, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //會計週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList4, pUcList_ItemList = SysPeriodOptLst, pSeq = 6, pVisibility = true, pUcList_ItemListName = Lang.txtAccountingYearMth, pUcList_ShowType = UcListShowType.ComboBox, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    _spvm.UcCompanyVM.IsShowCage = true;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;

                    _spvm.PropertyChanged += _spvm_PropertyChanged;

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetFxMasterLstResult> _FxMasterLstResult;
        public ObservableCollection<GetFxMasterLstResult> FxMasterLstResult {
            get {
                return _FxMasterLstResult;
            }
            set {
                Set(() => FxMasterLstResult, ref _FxMasterLstResult, value);
            }
        }

        private List<Option> _CurrCodeOptLst;
        public List<Option> CurrCodeOptLst {
            get {
                return _CurrCodeOptLst;
            }
            set {
                Set(() => CurrCodeOptLst, ref _CurrCodeOptLst, value);
            }
        }

        private List<Option> _SettleCurrCodeOptLst;
        public List<Option> SettleCurrCodeOptLst {
            get {
                return _SettleCurrCodeOptLst;
            }
            set {
                Set(() => SettleCurrCodeOptLst, ref _SettleCurrCodeOptLst, value);
            }
        }

        private ObservableCollection<GetGlDeptListResult> _GlDeptLstResult;
        public ObservableCollection<GetGlDeptListResult> GlDeptLstResult {
            get {
                return _GlDeptLstResult;
            }
            set {
                Set(() => GlDeptLstResult, ref _GlDeptLstResult, value);
            }
        }

        private List<Option> _GlDeptOptLst;
        public List<Option> GlDeptOptLst {
            get {
                return _GlDeptOptLst;
            }
            set {
                Set(() => GlDeptOptLst, ref _GlDeptOptLst, value);
            }
        }

        private ObservableCollection<GetSysPeriodListResult> _SysPeriodLstResult;
        public ObservableCollection<GetSysPeriodListResult> SysPeriodLstResult {
            get {
                return _SysPeriodLstResult;
            }
            set {
                Set(() => SysPeriodLstResult, ref _SysPeriodLstResult, value);
            }
        }

        private List<Option> _SysPeriodOptLst;
        public List<Option> SysPeriodOptLst {
            get {
                return _SysPeriodOptLst;
            }
            set {
                Set(() => SysPeriodOptLst, ref _SysPeriodOptLst, value);
            }
        }

        private int SysPeriodRecordCount = 0;
        private string OrgText = "";
        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROFITANDLOSS;
            TitleName = Lang.typePROFITANDLOSS_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        public override bool Before_ExportCommand() {
            //if (_spvm.UcCompanyVM.wCompNo == 0 && _spvm.UcList1VM.SelectedValue == "") {
            //    ShowMessage(DialogType.Caution, Lang.msgDeptNoRequired);
            //    return false;
            //}

            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            OnExportData();
            base.Run_ExportCommand();
        }

        public override void Run_ResetCommand() {
            ResetData();
            base.Run_ResetCommand();
        }

        #endregion

        #region private function

        private void OnExportData() {
            DateTime? _pFDate = null;
            DateTime? _pTDate = null;
            string _pSysPeriodDesc = "";
            string _locationGrp = "";


            GetSysPeriodListResult _sp = new GetSysPeriodListResult();
            if (_spvm.UcList4VM.SelectedItem != null)
                _sp = SysPeriodLstResult.Where(x => x.wPeriodCode == _spvm.UcList4VM.SelectedItem.Key).FirstOrDefault();

            _pFDate = _sp.wDateStart;
            if (_pFDate != null && !string.IsNullOrEmpty(_spvm.wText1) && Convert.ToInt32(_spvm.wText1) > 2010) {
                _pFDate = _pFDate.Value.AddYears(_pFDate.Value.Year * -1 + Convert.ToInt32(_spvm.wText1));
            }

            _pTDate = _sp.wDateEnd;
            if (_pTDate != null && !string.IsNullOrEmpty(_spvm.wText1) && Convert.ToInt32(_spvm.wText1) > 2010) {
                _pTDate = _pTDate.Value.AddYears(_pTDate.Value.Year * -1 + Convert.ToInt32(_spvm.wText1));
            }

            _pSysPeriodDesc = _sp.wSysPeriodDesc;

            _locationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;

            string _yearMth = (!string.IsNullOrEmpty(_spvm.wText1) ? _spvm.wText1 : _sp.wDateStart.Value.Year.ToString()) + _sp.wDateStart.Value.Month.ToString().PadLeft(2, '0');

            string strExtend = string.Format("pReport={0}&pDeptCode={1}&pFDate={2}&pTDate={3}&pAcctPeriodDesc={4}&pCompNo={5}&pCurrCode={6}&pCurrDesc={7}&pLocationGrp={8}&pSettleCurrCode={9}&pYearMth={10}",
             "RPROFITANDLOSSREPORT", _spvm.UcList1VM.SelectedValue,
             Utils.DateTimeToString(_pFDate, ConstantString.STR_DATETIME),
             Utils.DateTimeToString(_pTDate, ConstantString.STR_DATETIME),
             _pSysPeriodDesc,
             _spvm.UcCompanyVM.wCompNo,
             (_spvm.UcList2VM.SelectedItem == null) ? "" : _spvm.UcList2VM.SelectedItem.Key,
             (_spvm.UcList2VM.SelectedItem == null) ? "" : _spvm.UcList2VM.SelectedItem.Title, _locationGrp,
             (_spvm.UcList3VM.SelectedItem == null) ? "" : _spvm.UcList3VM.SelectedItem.Key,
             _yearMth);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wText1":
                    int _NewValue = -1;
                    if (int.TryParse(_spvm.wText1, out _NewValue)) {
                        if (_NewValue <= 0) {
                            _spvm.wText1 = "";
                        } else if (_NewValue > 2999) {
                            _spvm.wText1 = 2999.ToString();
                        }
                        OrgText = _spvm.wText1;
                    } else {
                        _spvm.wText1 = OrgText;
                    }

                    break;
            }
        }

        private void LoadFxMasterData() {
            GetFxMasterLstRp _u = __repository.GetFxMasterLst();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    FxMasterLstResult = new ObservableCollection<GetFxMasterLstResult>(_u.wLst);
                    //貨幣
                    CurrCodeOptLst = FxMasterLstResult.Where(w => !w.wCurrCode.Contains("MAIN")).OrderBy(q => q.wCurrCode).Select(x => new Option() { Key = x.wCurrCode, Title = x.wCurrDesc }).ToList();

                    //結算貨幣
                    SettleCurrCodeOptLst = new List<Option>();
                    SettleCurrCodeOptLst.Add(new Option() { Key = "", Title = "" });
                    SettleCurrCodeOptLst.AddRange(FxMasterLstResult.Where(w => w.wCurrCode.Contains("MAIN")).OrderBy(q => q.wCurrCode).Select(x => new Option() { Key = x.wCurrCode, Title = x.wCurrDesc }).ToList());
                    //SelectedFxMasterResult = FxMasterLstResult.Where(w => w.wCurrCode == "MAIN").FirstOrDefault();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadSysPeriodData() {
            GetSysPeriodListRp _u = __repository.GetSysPeriodList();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    SysPeriodLstResult = new ObservableCollection<GetSysPeriodListResult>(_u.wLst.OrderBy(q => q.wPeriodCode).Where(w => w.wSysPeriod > 0).OrderBy(o => o.wSysPeriod));
                    SysPeriodOptLst = SysPeriodLstResult.Select(x => new Option() { Key = x.wPeriodCode, Title = x.wSysPeriodDesc }).ToList();
                    SysPeriodRecordCount = _u.wRecordCount ?? 0;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadGlDeptData() {
            GetGlDeptListRt _rt = new GetGlDeptListRt();
            GetGlDeptListRp _u = __repository.GetSyncGlDeptList(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GlDeptLstResult = new ObservableCollection<GetGlDeptListResult>(_u.wLst.OrderBy(q => q.wDeptCode));
                    GlDeptLstResult.Insert(0, new GetGlDeptListResult() { wDeptCode = "", wDeptName = Lang.txtSearchComboEmpty });

                    GlDeptOptLst = GlDeptLstResult.Select(x => new Option() { Key = x.wDeptCode, Title = x.wDeptName }).ToList();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void CheckInitSearchPanel() {
            if (FxMasterLstResult == null)
                FxMasterLstResult = new ObservableCollection<GetFxMasterLstResult>();
            if (CurrCodeOptLst == null)
                CurrCodeOptLst = new List<Option>();
            if (SettleCurrCodeOptLst == null)
                SettleCurrCodeOptLst = new List<Option>();

            if (SysPeriodLstResult == null)
                SysPeriodLstResult = new ObservableCollection<GetSysPeriodListResult>();
            if (SysPeriodOptLst == null)
                SysPeriodOptLst = new List<Option>();

            if (GlDeptLstResult == null)
                GlDeptLstResult = new ObservableCollection<GetGlDeptListResult>();
            if (GlDeptOptLst == null)
                GlDeptOptLst = new List<Option>();
        }

        private void SetInitSearchPanel() {
            //地區和公司
            _spvm.UcCompanyVM.SelectedLocation = _spvm.UcCompanyVM.LocationResult == null ? null : _spvm.UcCompanyVM.LocationResult.FirstOrDefault();
            _spvm.UcCompanyVM.SelectedCompany = _spvm.UcCompanyVM.CompanyResult == null ? null : _spvm.UcCompanyVM.CompanyResult.FirstOrDefault();

            //貨幣
            _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList == null ? null : _spvm.UcList2VM.ItemList.Where(x => x.Key == "ALL").FirstOrDefault();

            //結算貨幣
            _spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList == null ? null : _spvm.UcList3VM.ItemList.Where(x => x.Key == "MAIN").FirstOrDefault();

            //會計週期
            int _selectedIndex = (SysPeriodRecordCount >= DateTime.UtcNow.AddHours(8).Month) ? DateTime.UtcNow.AddHours(8).Month - 1 : 0;
            if (_selectedIndex >= 0 && _selectedIndex < SysPeriodLstResult.Count) {
                GetSysPeriodListResult _selectedSysPeriodListResult = SysPeriodLstResult[_selectedIndex];
                _spvm.UcList4VM.SelectedItem = _spvm.UcList4VM.ItemList == null ? null : _spvm.UcList4VM.ItemList.Where(x => x.Key == _selectedSysPeriodListResult.wPeriodCode).FirstOrDefault();
            }
        }

        private void ResetData() {
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.UcList4VM.SelectedItem = null;
            _spvm.Reset();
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
