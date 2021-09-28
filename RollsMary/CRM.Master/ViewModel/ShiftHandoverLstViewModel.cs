using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    class ShiftHandoverLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftHandoverLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #region constructor
        public ShiftHandoverLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region private properties
        private DateTime? __fromShiftDtKey = DateTime.MinValue;
        private DateTime? __toShiftDtKey = DateTime.MaxValue;
        private ICommand __removeShiftHandover;
        private ICommand _editShiftHandover;
        private IMasterRepository __repository;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private List<MultipleSelection<string>> __statusXMLKeys;
        private long? __shiftRidKey = 0;
        private ObservableCollection<GetShiftHandoverResult> __shiftHandoverResultData;
        private ObservableCollection<Option> __statusLst;
        private SearchPanelViewModel __spvm;
        private string __departmentKey = string.Empty;
        private UcPagerViewModel __UcPagerVM;
        #endregion private properties

        #region Public properties
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private DataList<Option> __departmentLst;
        public DataList<Option> DepartmentLst {
            get { return __departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }

        private DataList<Option> __shiftLst;
        public DataList<Option> ShiftLst {
            get { return __shiftLst; }
            set {
                Set(() => ShiftLst, ref __shiftLst, value);
            }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        public ICommand editShiftHandover {
            get {
                if (_editShiftHandover == null) {
                    _editShiftHandover = new RelayCommand<object>((param) => EditShiftHandover(param));
                }
                return _editShiftHandover;
            }
        }
        public ICommand removeShiftHandover {
            get {
                if (__removeShiftHandover == null)
                    __removeShiftHandover = new RelayCommand<object>((param) => RemoveShiftHandover(param));
                return __removeShiftHandover;
            }
        }
        public ObservableCollection<GetShiftHandoverResult> ShiftHandoverResultData {
            get { return __shiftHandoverResultData; }
            set { Set(() => ShiftHandoverResultData, ref __shiftHandoverResultData, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTHANDOVERLST;
            ModuleTitle = "SHIFTHANDOVERLST";
            TitleName = Lang.typeSHIFTHANDOVERLST_Core;
            base.Set_ViewModel();

        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList5VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList5VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShiftHandoverResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            Run_Base_Command(CommandLst.SearchCommand);
            //LoadShiftHandoverData();
            base.Preload();
        }
        #endregion

        #region private Function
        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadShiftHandoverData() {
            IsBusy = true;
            try {
                GetShiftHandoverRt _rt = new GetShiftHandoverRt() {
                    pFromShiftDt = __fromShiftDtKey,
                    pToShiftDt = __toShiftDtKey,
                    pDepartment = __departmentKey,
                    pShiftRid = __shiftRidKey,
                    pCounterRidXML = __counterRidXMLKeys.ToArray(),
                    pStatusXML = __statusXMLKeys.ToArray(),
                    pSort = SortedCustomQueryColumn,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetShiftHandoverRp _u = await __repository.GetShiftHandoverAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetShiftHandoverResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wUpdDtFrom_DESC|") == 0) {//wRouteFrom
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            }
                        }
                        ShiftHandoverResultData = new ObservableCollection<GetShiftHandoverResult>(_lst);
                        __UcPagerVM.RecordCount = ShiftHandoverResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (ShiftHandoverResultData != null)
                            ShiftHandoverResultData.Clear();
                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadDepartment() {
            try {
                DataList<Option> _departmentLst = new DataList<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
                _departmentLst.Insert(0, new Option { Title = string.Empty, Key = string.Empty });
                DepartmentLst = _departmentLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadServiceCounter() {
            try {
                DataList<Option> _serviceCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _serviceCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadShift() {
            try {
                DataList<Option> _shiftLst = new DataList<Option>();
                _shiftLst.Add(new Option { Title = string.Empty, Key = "0" });
                if (!string.IsNullOrEmpty(__departmentKey)) {
                    GetShiftPeriodByDepartmentRp _u = __repository.GetShiftPeriodByDepartment(new GetShiftPeriodByDepartmentRt { pwDepartment = __departmentKey, bIp = LoginInfo.wCurrentIp });

                    if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                        foreach (GetShiftPeriodByDepartmentResult _result in _u.wLst)
                            _shiftLst.Add(new Option { Title = _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                ShiftLst = _shiftLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __statusXMLKeys = new List<MultipleSelection<string>>();
            __fromShiftDtKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __toShiftDtKey = null;
            __departmentKey = null;
            __shiftRidKey = null;

            if (!pIsInit) {
                __departmentKey = __spvm.UcList1VM.Key;
                __shiftRidKey = long.Parse(__spvm.UcList2VM.Key ?? "0");


                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromShiftDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toShiftDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                __spvm.UcList3VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __statusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        #region Custom Query
        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShiftHandoverResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList5VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList5VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList5VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList5VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList5VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        #endregion

        #region Commands

        #region search
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadShiftHandoverData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region Add
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ShiftHandoverResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SHIFTHANDOVERDTL };
            CreatePopup(typeof(ShiftHandoverDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion

        #region EditShiftHandover
        private void EditShiftHandover(object pRecord) {
            GetShiftHandoverResult _result = pRecord as GetShiftHandoverResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SHIFTHANDOVERDTL };
            CreatePopup(typeof(ShiftHandoverDtlView), "", _param, true, ActionType.UPDATE);
            LoadShiftHandoverData();
        }
        #endregion

        #region Remove Command
        private void RemoveShiftHandover(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetShiftHandoverResult pRecord) {
            IsBusy = true;
            try {
                GetShiftHandoverResult result = pRecord;
                List<SetShiftHandoverDetailsResult> list = new List<SetShiftHandoverDetailsResult>();
                list.Add(
                    new SetShiftHandoverDetailsResult {
                        RowID = result.RowID,
                        wCounterRid = result.wCounterRid,
                        wShiftRid = result.wShiftRid,
                        wDepartment = result.wDepartment,
                        wRemark = string.IsNullOrEmpty(result.wRemark) ? "" : result.wRemark,
                        wShiftDt = result.wShiftDt,
                        wStatus = 'A',
                        wCrtBy = result.wCrtBy,
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetShiftHandoverDetailsRt rt = new SetShiftHandoverDetailsRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetShiftHandoverDetails(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Show Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadShiftHandoverData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetShiftHandoverResult);
        }
        #endregion


        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetShiftHandoverResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #endregion

        #region UC      
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadDepartment();
                    LoadShift();
                    LoadServiceCounter();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromShiftDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 1,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryShiftDt,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDepartment",
                            pControl = SearchControl.UcList1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = DepartmentLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDepartment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pShiftRid",
                            pControl = SearchControl.UcList2,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ShiftLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryShiftPeriod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCounterRidXML",
                            pControl = SearchControl.UcList3,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryServiceCounterName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pStatusXML",
                           pControl = SearchControl.UcList4,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 5,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                           pUcList_ShowType = UcListShowType.ListBox
                       });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList5,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 6,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    __spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                }
                return __spvm;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __departmentKey = __spvm.UcList1VM.Key;
            LoadShift();
            __spvm.UcList2VM.ItemList = ShiftLst.ToList();
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadShiftHandoverData();
                    }

                    break;
            }
        }

        #endregion
    }
}
