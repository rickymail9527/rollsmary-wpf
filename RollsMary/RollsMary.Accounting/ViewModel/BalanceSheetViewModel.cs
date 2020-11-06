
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
    public class BalanceSheetViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__spvm != null) {
                __spvm.PropertyChanged -= _spvm_PropertyChanged;
                __spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BalanceSheetViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository __repository;
        private int __SysPeriodRecordCount = 0;
        private string __OrgText = "";
        #endregion

        #region Constructor
        public BalanceSheetViewModel(IAccountingRepository repository) {
            __repository = repository;
        }
        #endregion

        #region getters and setters

        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    //在加載SearchPanel之前要先加載數據源
                    LoadFxMasterData();
                    LoadSysPeriodData();
                    CheckInitSearchPanel();

                    __spvm = new SearchPanelViewModel();
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //貨幣
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pUcList_ItemList = CurrCodeOptLst, pSeq = 3, pVisibility = true, pUcList_ItemListName = Lang.global_txtCurrCode, pUcList_ShowType = UcListShowType.ComboBox, pParentPanel = ParentPanel.NormalPanel });
                    //會計年度
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.txtAccountingYear, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //會計週期
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pUcList_ItemList = SysPeriodOptLst, pSeq = 6, pVisibility = true, pUcList_ItemListName = Lang.txtAccountingYearMth, pUcList_ShowType = UcListShowType.ComboBox, pParentPanel = ParentPanel.NormalPanel });

                    __spvm.PropertyChanged += _spvm_PropertyChanged;

                    SetInitSearchPanel();
                }
                return __spvm;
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

        //private GetFxMasterLstResult _SelectedFxMasterResult;
        //public GetFxMasterLstResult SelectedFxMasterResult {
        //    get { return _SelectedFxMasterResult; }
        //    set {
        //        Set(() => SelectedFxMasterResult, ref _SelectedFxMasterResult, value);
        //    }
        //}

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

        //private GetSysPeriodListResult _SelectedSysPeriodListResult;
        //public GetSysPeriodListResult SelectedSysPeriodListResult {
        //    get { return _SelectedSysPeriodListResult; }
        //    set {
        //        Set(() => SelectedSysPeriodListResult, ref _SelectedSysPeriodListResult, value);
        //    }
        //}

        //private int? _AcctNo;
        //public int? AcctNo {
        //    get { return _AcctNo; }
        //    set {
        //        Set(() => AcctNo, ref _AcctNo, value);
        //    }
        //}


        #endregion

        #region public funciton
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BALANCESHEET;
            ModuleTitle = Lang.typeBALANCESHEET_Core;
            TitleName = Lang.typeBALANCESHEET_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadFxMasterData();
            //LoadGetSysPeriodData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            ResetData();
            base.Run_ResetCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        #endregion

        #region private funtion
        private void LoadFxMasterData() {
            GetFxMasterLstRp _u = __repository.GetFxMasterLst();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    FxMasterLstResult = new ObservableCollection<GetFxMasterLstResult>(_u.wLst.Where(w => w.wCurrCode != "ALL" && w.wCurrCode != "MAIN2").OrderBy(q => q.wCurrCode));
                    CurrCodeOptLst = FxMasterLstResult.Select(x => new Option() { Key = x.wCurrCode, Title = x.wCurrDesc }).ToList();
                    //SelectedFxMasterResult = FxMasterLstResult.Where(w => w.wCurrCode == "MAIN").FirstOrDefault();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
            }
        }

        private void LoadSysPeriodData() {
            GetSysPeriodListRp _u = __repository.GetSysPeriodList();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    SysPeriodLstResult = new ObservableCollection<GetSysPeriodListResult>(_u.wLst.OrderBy(q => q.wPeriodCode).Where(w => w.wSysPeriod > 0).OrderBy(o => o.wSysPeriod));
                    //int _selectedIndex = (_u.wRecordCount >= DateTime.UtcNow.AddHours(8).Month) ? DateTime.UtcNow.AddHours(8).Month - 1 : 0;
                    //if (_selectedIndex >= 0 && _selectedIndex < SysPeriodLstResult.Count) {
                    //    SelectedSysPeriodListResult = SysPeriodLstResult[_selectedIndex];
                    //}
                    SysPeriodOptLst = SysPeriodLstResult.Select(x => new Option() { Key = x.wPeriodCode, Title = x.wSysPeriodDesc }).ToList();
                    __SysPeriodRecordCount = _u.wRecordCount ?? 0;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
            }
        }

        private void CheckInitSearchPanel() {
            if (FxMasterLstResult == null)
                FxMasterLstResult = new ObservableCollection<GetFxMasterLstResult>();
            if (CurrCodeOptLst == null)
                CurrCodeOptLst = new List<Option>();

            if (SysPeriodLstResult == null)
                SysPeriodLstResult = new ObservableCollection<GetSysPeriodListResult>();
            if (SysPeriodOptLst == null)
                SysPeriodOptLst = new List<Option>();
        }

        private void SetInitSearchPanel() {
            //貨幣
            __spvm.UcList1VM.SelectedItem = __spvm.UcList1VM.ItemList == null ? null : __spvm.UcList1VM.ItemList.Where(x => x.Key == "MAIN").FirstOrDefault();

            //會計週期
            int _selectedIndex = (__SysPeriodRecordCount >= Utils.Now.Month) ? (Utils.Now.Month - 1) : 0;
            if (_selectedIndex >= 0 && _selectedIndex < SysPeriodLstResult.Count) {
                GetSysPeriodListResult _selectedSysPeriodListResult = SysPeriodLstResult[_selectedIndex];
                __spvm.UcList2VM.SelectedItem = __spvm.UcList2VM.ItemList == null ? null : __spvm.UcList2VM.ItemList.Where(x => x.Key == _selectedSysPeriodListResult.wPeriodCode).FirstOrDefault();
            }
        }

        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wText1":
                    int _NewValue = -1;
                    if (int.TryParse(__spvm.wText1, out _NewValue)) {
                        if (_NewValue <= 0) {
                            __spvm.wText1 = "";
                        } else if (_NewValue > 2999) {
                            __spvm.wText1 = 2999.ToString();
                        }
                        __OrgText = __spvm.wText1;
                    } else {
                        __spvm.wText1 = __OrgText;
                    }

                    break;
            }
        }

        private void ResetData() {
            //_spvm.wText1 = null;
            //_spvm.UcList1VM.SelectedItem = null;
            __spvm.UcList2VM.SelectedItem = null;
        }

        private void ExcelReport() {
            DateTime? _pFDate = null;
            DateTime? _pTDate = null;
            string _pSysPeriodDesc = "";

            GetSysPeriodListResult _sp = new GetSysPeriodListResult();
            if (__spvm.UcList2VM.SelectedItem != null)
                _sp = SysPeriodLstResult.Where(x => x.wPeriodCode == __spvm.UcList2VM.SelectedItem.Key).FirstOrDefault();

            _pFDate = _sp.wDateStart;
            if (_pFDate != null && !string.IsNullOrEmpty(__spvm.wText1) && Convert.ToInt32(__spvm.wText1) > 2010) {
                _pFDate = _pFDate.Value.AddYears(_pFDate.Value.Year * -1 + Convert.ToInt32(__spvm.wText1));
            }

            _pTDate = _sp.wDateEnd;
            if (_pTDate != null && !string.IsNullOrEmpty(__spvm.wText1) && Convert.ToInt32(__spvm.wText1) > 2010) {
                _pTDate = _pTDate.Value.AddYears(_pTDate.Value.Year * -1 + Convert.ToInt32(__spvm.wText1));
            }

            _pSysPeriodDesc = _sp.wSysPeriodDesc;

            string strExtend = string.Format("pReport={0}&pDeptCode={1}&pFDate={2}&pTDate={3}&pAcctPeriodDesc={4}&pCompNo={5}&pCurrCode={6}&pCurrDesc={7}&pCompMainNo={8}&pLineGrp={9}",
               "RBALANCESHEETSTANDARDREPORT", "",//cbDept.SelectedValue,
               Utils.DateTimeToString(_pFDate, ConstantString.STR_DATETIME),
               Utils.DateTimeToString(_pTDate, ConstantString.STR_DATETIME),
               _pSysPeriodDesc,
               0,
               (__spvm.UcList1VM.SelectedItem == null) ? "" : __spvm.UcList1VM.SelectedItem.Key,
               (__spvm.UcList1VM.SelectedItem == null) ? "" : __spvm.UcList1VM.SelectedItem.Title,
               LoginInfo.wCompNo,
               LoginInfo.wLineGrp);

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
