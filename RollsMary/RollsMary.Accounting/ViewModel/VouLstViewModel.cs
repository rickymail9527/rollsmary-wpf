using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class VouLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VouLstViewModel>(TypeKey);
        }
        #region private properties
        private IAccountingRepository _repository;
        private IBaseRepository _baseRepository;
        #endregion

        #region Constructor
        public VouLstViewModel(IAccountingRepository repository) {
            _repository = repository;
            _baseRepository = new BaseRepository();
        }
        #endregion

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //票單編號， 地區， 週期， 單號碼
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.wVouId, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pCompIsShowDropDownComp = false, pCompIsShowComp = false, pCompIsShowCurrCode = false, pCompIsShowAllLocation = false, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pDateIsShowYearMth = true, pDateIsShowDate = false, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pText_Text = Lang.global_txtRefNo, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    _spvm.UcCompanyVM.IsShowCage = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = false;
                    SetInitSearchPanel();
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

        private ObservableCollection<GetVouListResult> _VouListResult;
        public ObservableCollection<GetVouListResult> VouListResult {
            get { return _VouListResult; }
            set { Set(() => VouListResult, ref _VouListResult, value); }
        }

        private ObservableCollection<GetAccountingSummaryValuesResult> _AccountingSummaryValuesResult;
        public ObservableCollection<GetAccountingSummaryValuesResult> AccountingSummaryValuesResult {
            get { return _AccountingSummaryValuesResult; }
            set { Set(() => AccountingSummaryValuesResult, ref _AccountingSummaryValuesResult, value); }
        }

        //private ObservableCollection<VouValues> _VoucherSumResult;
        public ObservableCollection<VouValuesModel> VoucherSumResult {
            get {
                if (VouListResult != null)
                    return new ObservableCollection<VouValuesModel>(VouListResult.GroupBy(x => x.wCurrCode).Select(s => new VouValuesModel {
                        wCurrCode = s.Key,
                        wVouAmtC = s.Sum(x => x.wVouAmtC) ?? 0,
                        wVouAmtD = s.Sum(x => x.wVouAmtD) ?? 0
                    }));
                else
                    return null;
            }
        }

        private bool _IsSumBusy;
        public bool IsSumBusy { get { return _IsSumBusy; } set { Set(() => IsSumBusy, ref _IsSumBusy, value); } }

        private bool _ImportIsEnabled = true;
        public bool ImportIsEnabled {
            get {
                return _ImportIsEnabled;
            }
            set {
                Set(() => ImportIsEnabled, ref _ImportIsEnabled, value);
            }
        }

        #endregion

        #region Command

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

        private ICommand _ImportCommand;
        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImport);
                }
                return _ImportCommand;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOULST;
            ModuleTitle = Lang.typeVOULST_Core;
            TitleName = Lang.typeVOULST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_AddCommand() {
            GetVouListResult _gv = new GetVouListResult();
            DateTime _dt = DateTime.UtcNow.AddHours(8);
            if (string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth)) {
                int _yr = Int32.Parse(_spvm.UcDateVM.wYear);
                int _m = Int32.Parse(_spvm.UcDateVM.wMonth);

                if (_yr != _dt.Year
                   || _m != _dt.Month) {
                    _dt = _dt.AddDays((_dt.Day * -1) + 1);
                    _dt = _dt.AddMonths((_dt.Month * -1) + _m);
                    _dt = _dt.AddYears((_dt.Year * -1) + _yr);
                }
            }
            _gv.wVouDate = _dt;
            _gv.wLocationGrp = (_spvm.UcCompanyVM.SelectedLocation.wLocationGrp != null) ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : "";

            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bData = _gv };
            CreatePageVouDtl(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                //SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            //_UcPagerVM.PageNum = 1;
            base.Run_ResetCommand();
        }
        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            //_UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            //base.Base_ListViewExport<GetAgentRoveListResult>(pListView);
        }

        #endregion

        #region private function

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
            try {
                IsBusy = true;
                IsSumBusy = true;
                GetVouListRt _rt = new GetVouListRt() { };
                int _vouId = -1;
                if (!Int32.TryParse(_spvm.wText1, out _vouId)) {
                    _vouId = -1;
                }

                _rt.pVouId = _vouId;
                _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                _rt.pVouNo = _spvm.wText2;
                _rt.pLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                _rt.bSort = _UcPagerVM.SortParam;
                if (!_rt.bSort.Contains("|wVouId_DESC|") && !_rt.bSort.Contains("|wVouId|")) {
                    _rt.bSort += "wVouId_DESC|";
                }
                GetVouListRp _c = await _repository.GetVouList(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        VouListResult = new ObservableCollection<GetVouListResult>(_c.wLst);
                        RaisePropertyChanged("VoucherSumResult");
                        //_UcPagerVM.RecordCount = VouListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (VouListResult != null) {
                            VouListResult.Clear();
                            RaisePropertyChanged("VoucherSumResult");
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
                IsSumBusy = false;
            }
        }

        private async void OnImport() {
            try {
                ImportIsEnabled = false;
                IsBusy = true;
                IsSumBusy = true;
                GetAccountingSummaryValuesRt _rt = new GetAccountingSummaryValuesRt() { };
                _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                _rt.pCutOffDate = null;
                _rt.bDelayTime = Params.DelayTimeLong;
                GetAccountingSummaryValuesRp _c = await _baseRepository.GetAccountingSummaryValues(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AccountingSummaryValuesResult = new ObservableCollection<GetAccountingSummaryValuesResult>(_c.wLst);
                    }

                    Check_ActionCodeProcess("IMPORT", new EditGlVouMessage() { bRowID = -1, bActionType = ActionType.INSERT, bData = new GetVouListResult(), AccountingSummaryValuesResult = AccountingSummaryValuesResult });
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception) {

                throw;

            } finally {
                ImportIsEnabled = true;
                IsBusy = false;
                IsSumBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditGlVouMessage() { bRowID = ((GetVouListResult)pRecord).RowID, bActionType = ActionType.EDIT, bData = pRecord });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageVouDtl(pParam);
        }

        private void CreatePageVouDtl(ModelBase pParam) {

            CreatePage(typeof(VouDtlView).Module.Name, typeof(VouDtlView).FullName, ViewModelCode.VOUDTL, pParam, pParam.bActionType);

        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.SelectedLocation.wLocationGrp = LoginInfo.wCompLocationGrp;
            //_spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
        }
        #endregion
    }
}
