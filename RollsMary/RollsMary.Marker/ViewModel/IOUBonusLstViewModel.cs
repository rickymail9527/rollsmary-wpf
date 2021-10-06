using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;


namespace RollsMary.Marker.ViewModel {
    /// <summary>
    /// 月結貸款配置管理
    /// </summary>
    public class IOUBonusLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUBonusLstViewModel>(TypeKey);
        }

        #region private properties
        private IMarkerRepository _repository;
        private string __sortingParam = string.Empty;
        private LastDataGridSortingModel __lastSorting = new LastDataGridSortingModel();
        #endregion

        #region Constructor
        public IOUBonusLstViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 單號碼，狀態，類型，顯示天數
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.global_txtRefNo, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.IOUBonusStatusOptLst.Options, pUcList_ItemListName = Lang.wStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.IOUTranConditionTypeOptLst.Options, pUcList_ItemListName = Lang.global_txtTypeCode });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 5, pText_Text = Lang.wNumNormalMDay, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetIOUBonusWorkListResult> _IOUBonusWorkListResult;
        public ObservableCollection<GetIOUBonusWorkListResult> IOUBonusWorkListResult {
            get { return _IOUBonusWorkListResult; }
            set { Set(() => IOUBonusWorkListResult, ref _IOUBonusWorkListResult, value); }
        }

        private GetIOUBonusWorkListResult _SelectedIOUBonusWorkListResult;
        public GetIOUBonusWorkListResult SelectedIOUBonusWorkListResult {
            get {
                if (_SelectedIOUBonusWorkListResult == null) {
                    _SelectedIOUBonusWorkListResult = new GetIOUBonusWorkListResult();
                }
                return _SelectedIOUBonusWorkListResult;
            }
            set { Set(() => SelectedIOUBonusWorkListResult, ref _SelectedIOUBonusWorkListResult, value); }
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

        private Visibility _IsSpStatusCVisibility;
        public Visibility IsSpStatusCVisibility {
            get { return _IsSpStatusCVisibility; }
            set { Set(() => IsSpStatusCVisibility, ref _IsSpStatusCVisibility, value); }
        }

        private Visibility _IsSpDiffAmtVisibility;
        public Visibility IsSpDiffAmtVisibility {
            get { return _IsSpDiffAmtVisibility; }
            set { Set(() => IsSpDiffAmtVisibility, ref _IsSpDiffAmtVisibility, value); }
        }

        private Visibility _IsBrdEditFormVisibility = Visibility.Collapsed;
        public Visibility IsBrdEditFormVisibility {
            get { return _IsBrdEditFormVisibility; }
            set { Set(() => IsBrdEditFormVisibility, ref _IsBrdEditFormVisibility, value); }
        }

        private Visibility __VisNameColumn = Visibility.Collapsed;

        public Visibility VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        private bool _IsCIOUROllingEnabled;
        public bool IsCIOUROllingEnabled {
            get { return _IsCIOUROllingEnabled; }
            set { Set(() => IsCIOUROllingEnabled, ref _IsCIOUROllingEnabled, value); }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                //Load when using control
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM.wAgentCodeText = Lang.global_txtAgent;
                }
                return __ucAgentCdVM;
            }
        }

        private UcCfIOUBonusDtlViewModel _UcCfIOUBonusDtlVM;
        public UcCfIOUBonusDtlViewModel UcCfIOUBonusDtlVM {
            get {
                if (_UcCfIOUBonusDtlVM == null) {
                    _UcCfIOUBonusDtlVM = new UcCfIOUBonusDtlViewModel() { };
                }
                return _UcCfIOUBonusDtlVM;
            }
            set { Set(() => UcCfIOUBonusDtlVM, ref _UcCfIOUBonusDtlVM, value); }
        }


        #endregion

        #region ICommand
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetIOUBonusWorkListResult>(OnEditCommand);
                }
                return _editGrid;
            }
        }

        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    _SelectionChangedCommand = new RelayCommand<GetIOUBonusWorkListResult>(SelectionChangedData);
                }
                return _SelectionChangedCommand;
            }
        }

        private ICommand _NumPartialPercentage_ValueChangedCommand;
        public ICommand NumPartialPercentage_ValueChangedCommand {
            get {
                if (_NumPartialPercentage_ValueChangedCommand == null) {
                    _NumPartialPercentage_ValueChangedCommand = new RelayCommand<object>((param) => NumPartialPercentage_ValueChangedData(param));
                }
                return _NumPartialPercentage_ValueChangedCommand;
            }
        }

        private ICommand _NumDiffAmt_ValueChangedCommand;
        public ICommand NumDiffAmt_ValueChangedCommand {
            get {
                if (_NumDiffAmt_ValueChangedCommand == null) {
                    _NumDiffAmt_ValueChangedCommand = new RelayCommand<object>((param) => NumDiffAmt_ValueChangedData(param));
                }
                return _NumDiffAmt_ValueChangedCommand;
            }
        }

        private ICommand _lbEditStatus_SelectionChanged;
        public ICommand lbEditStatus_SelectionChanged {
            get {
                if (_lbEditStatus_SelectionChanged == null) {
                    _lbEditStatus_SelectionChanged = new RelayCommand<object>((param) => lbEditStatus_SelectionChangedData(param));
                }
                return _lbEditStatus_SelectionChanged;
            }
        }

        private ICommand _DataGridSortingCommand;
        public ICommand DataGridSortingCommand {
            get {
                if (_DataGridSortingCommand == null) {
                    _DataGridSortingCommand = new RelayCommand<DataGridSortingEventArgs>((param) => OnDataGridSortingCommand(param));
                }
                return _DataGridSortingCommand;
            }
        }


        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.IOUBONUSLST;
            //@@ModuleTitle = Lang.typeIOUBONUSLST_Core;
            TitleName = Lang.typeIOUBONUSLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (CheckCommand_Enable(CommandLst.SaveCommand) == true) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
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
            IsBrdEditFormVisibility = Visibility.Collapsed;
            if (CheckCommand_Enable(CommandLst.SaveCommand) == true) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Validation()) {
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_AddCommand();
        }

        public override void Run_ListViewExportCommand(object pDataGridView) {
            base.Run_DataGridViewExportCommand(pDataGridView);
        }
        #endregion

        #region private function
        private async void LoadData() {
            try {

                IsBusy = true;
                GetIOUBonusWorkListRt _rt = new GetIOUBonusWorkListRt() { };
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                //_rt.pa = _spvm.UcAgentCodeVM.wAgentCName;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pStatus = _spvm.UcList1VM.SelectedItem != null ? _spvm.UcList1VM.SelectedItem.Key : "";
                _rt.pNormalMDay = _spvm.wText2 != "" ? Convert.ToInt32(_spvm.wText2) : 0;
                _rt.pConditionType = _spvm.UcList2VM.SelectedItem != null ? _spvm.UcList2VM.SelectedItem.Key : "";
                _rt.pIOURefNos = _spvm.wText1;
                _rt.bSort = __lastSorting.SortingParam;
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                GetIOUBonusWorkListRp _c = await _repository.GetIOUBonusWorkList(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        IOUBonusWorkListResult = new ObservableCollection<GetIOUBonusWorkListResult>(_c.wLst);
                        _UcPagerVM.RecordCount = IOUBonusWorkListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (IOUBonusWorkListResult != null) {
                            IOUBonusWorkListResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }
        private bool Validation() {
            string _status = (SelectedIOUBonusWorkListResult != null) ? (SelectedIOUBonusWorkListResult.wStatus ?? ' ').ToString() : string.Empty;
            return DoValidation(new Dictionary<string, bool>() {
                { string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAgentCode),(_status!="A")&&string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)},
                { string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wStatus),SelectedIOUBonusWorkListResult!=null&&SelectedIOUBonusWorkListResult.wStatus==null }
            });
        }
        private async void SaveData() {
            SelectedIOUBonusWorkListResult.wHoldAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            SelectedIOUBonusWorkListResult.wHoldAgentCode = UcAgentCdVM.wAgentCode;
            SelectedIOUBonusWorkListResult.wUpdBy = base.UpdateUserRid ?? 0;

            SetIOUBonusWorkListRt _rt = new SetIOUBonusWorkListRt();
            _rt.pData = SelectedIOUBonusWorkListResult;
            _rt.bUserLineGrp = LoginInfo.wLineGrp;
            SetIOUBonusWorkListRp _rtn = await _repository.SetIOUBonusWorkList(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                IsBrdEditFormVisibility = Visibility.Collapsed;
                if (CheckCommand_Enable(CommandLst.SaveCommand) == true) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                }

                //保存成功之後需要重新加載一下
                LoadData();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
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

        private void OnEditCommand(GetIOUBonusWorkListResult item) {
            //這裡得確定是否需要EDIT權限
            //Check_ActionCodeProcess("EDIT", new EditMarkerMessage() { Data=item, ActionType = ActionType.EDIT});
            SelectedIOUBonusWorkListResult = item;
            UcAgentCdVM.wAgentCodeIn = item.wHoldAgentCodeIn;
            //UcAgentCdVM.GetAgentCommand.Execute(null);
            //完成時間是null的話要給最小值1990，完成月份為null的話要給最小值1
            if (SelectedIOUBonusWorkListResult.wCompleteYear == null) {
                SelectedIOUBonusWorkListResult.wCompleteYear = "1990";
            }
            if (SelectedIOUBonusWorkListResult.wCompleteMonth == null) {
                SelectedIOUBonusWorkListResult.wCompleteMonth = "1";
            }
            if (string.IsNullOrEmpty(SelectedIOUBonusWorkListResult.wStatus.ToString())) {
                SelectedIOUBonusWorkListResult.wStatus = 'A';
            }
            string _dataYearMonth = SelectedIOUBonusWorkListResult.wPeriodCodeIn.Split("_".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)[1];
            if (AddYearMonth(SelectedIOUBonusWorkListResult.wLastSettleYearMth, 1) != _dataYearMonth) {
                IsCIOUROllingEnabled = false;
            }
            IsBrdEditFormVisibility = Visibility.Visible;
            if (CheckCommand_Enable(CommandLst.SaveCommand) == false) {
                Set_CommandEnable(CommandLst.SaveCommand, true);
            }
        }

        private void SelectionChangedData(GetIOUBonusWorkListResult item) {
            try {
                if (item != null && !string.IsNullOrEmpty(item.wTranNo)) {
                    UcCfIOUBonusDtlVM.TranNo = item.wTranNo;
                    UcCfIOUBonusDtlVM.LoadData();
                    RaisePropertyChanged("UcCfIOUBonusDtlVM");
                }
            } catch {
                throw;
            }
        }

        private void OnDataGridSortingCommand(DataGridSortingEventArgs e) {
            e.Handled = true;
            List<string> _checkColumn = new List<string> { "wRollAgentCName" };

            if (e != null) {

                if (_checkColumn.Contains(e.Column.SortMemberPath)) {
                    if (VisNameColumn == Visibility.Collapsed) {
                        Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUBONUSLST, bType = "VisNameColumn" }, ViewModelCode.IOUBONUSLST);
                        return;
                    }
                }

               
                if (Func.OnDataGridSorting(e, __lastSorting, FunctionCd, "GetIOUBonusWorkList")) {
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                }
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.UcList2VM.SelectedItem = null;
            _spvm.wText2 = Convert.ToString(3);
            IsBrdEditFormVisibility = Visibility.Collapsed;
            SelectedIOUBonusWorkListResult = null;
        }

        private string AddYearMonth(string YearMth, int NoOfMonth) {
            if (YearMth != null) {
                DateTime _currentSettleDt = (new DateTime(Convert.ToInt32(YearMth.Substring(0, 4)), Convert.ToInt32(YearMth.Substring(4, 2)), 1)).AddMonths(NoOfMonth);
                return _currentSettleDt.ToString(ConstantString.STR_DATE_YEARMTH);
            } else {
                return string.Empty;
            }
        }

        private void NumPartialPercentage_ValueChangedData(object pData) {
            if (SelectedIOUBonusWorkListResult != null) {
                SelectedIOUBonusWorkListResult.wShareRolling = RoundRight(((SelectedIOUBonusWorkListResult.wRollS ?? 0) * (SelectedIOUBonusWorkListResult.wPartialPercentage / 100)), 0);
                SelectedIOUBonusWorkListResult.wIOURolling = RoundRight(((SelectedIOUBonusWorkListResult.wRollI ?? 0) * (SelectedIOUBonusWorkListResult.wPartialPercentage / 100)), 0);
                SelectedIOUBonusWorkListResult.wCIOURolling = RoundRight(((SelectedIOUBonusWorkListResult.wRollCI ?? 0) * (SelectedIOUBonusWorkListResult.wPartialPercentage / 100)), 0);
                SelectedIOUBonusWorkListResult.wMIOURolling = RoundRight(((SelectedIOUBonusWorkListResult.wRollMI ?? 0) * (SelectedIOUBonusWorkListResult.wPartialPercentage / 100)), 0);
            }
        }
        private void NumDiffAmt_ValueChangedData(object pData) {
            if (pData is string) {

                //SelectedIOUBonusWorkListResult.wIOUBonusAmt = 0;
                //SelectedIOUBonusWorkListResult.wIOUBonusAmtImmediate = 0;
            }
        }

        private void lbEditStatus_SelectionChangedData(object pData) {
            if (SelectedIOUBonusWorkListResult != null) {
                switch (SelectedIOUBonusWorkListResult.wStatus) {
                    case 'C':
                        IsSpStatusCVisibility = Visibility.Visible;
                        IsSpDiffAmtVisibility = Visibility.Visible;
                        break;
                    case 'I':
                        IsSpStatusCVisibility = Visibility.Visible;
                        IsSpDiffAmtVisibility = Visibility.Collapsed;
                        break;
                    case 'A':
                    case 'P':
                        IsSpStatusCVisibility = Visibility.Collapsed;
                        IsSpDiffAmtVisibility = Visibility.Visible;
                        break;
                    case 'H':
                        IsSpStatusCVisibility = Visibility.Visible;
                        IsSpDiffAmtVisibility = Visibility.Visible;
                        break;
                }

                if (IsSpStatusCVisibility == Visibility.Visible && string.IsNullOrEmpty(SelectedIOUBonusWorkListResult.wCompleteYearMth)) {
                    SelectedIOUBonusWorkListResult.wCompleteYear = (LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8)).Year.ToString();
                    SelectedIOUBonusWorkListResult.wCompleteMonth = (LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8)).Month.ToString("00");
                }
            }
        }

        private decimal RoundRight(decimal? NumberToRound, int DecimalPlaces) {
            decimal decTemp = Decimal.Round((NumberToRound ?? 0), DecimalPlaces);
            string strNumber = (NumberToRound ?? 0).ToString();
            if (strNumber.Contains(".")) {
                strNumber = strNumber.Split('.')[1];
                if (strNumber.Length > DecimalPlaces) {
                    strNumber = strNumber.Substring(DecimalPlaces, 1);
                    if (strNumber == "5") {
                        decimal decAddOn = (decimal)(5 / (decimal)(Math.Pow(10, DecimalPlaces + 1)));
                        decTemp = Decimal.Round((NumberToRound ?? 0) + decAddOn, DecimalPlaces);
                    }
                }
            }
            return decTemp;
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.IOUBONUSLST) {
                if (pParam.bType == "VisNameColumn") {
                    VisNameColumn = Visibility.Visible;
                    return;
                }
            }
        }



        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    // Core View
        //    CreatePageSettleItemSetOther(pParam);
        //}

        //private void CreatePageSettleItemSetOther(ModelBase pParam) {
        //    GetIOUBonusWorkListResult _data = pParam.bData as GetIOUBonusWorkListResult;

        //    CreatePopup_AgentSummary(_data.wAgentCodeIn);

        //}
        #endregion

    }
}
