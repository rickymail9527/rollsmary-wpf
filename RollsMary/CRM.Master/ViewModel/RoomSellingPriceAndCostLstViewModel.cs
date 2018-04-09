using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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
    public class RoomSellingPriceAndCostLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomSellingPriceAndCostLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private long? __hotelRidKey;
        private long? __hotelRoomRidKey;
        private char? __isSpecialDateKey;
        private string __currCodeKey;
        private DateTime? __startDateKey;
        private DateTime? __endDateKey;
        private char? __statusKey;
        private DateTime? __crtDtKey;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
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

        public RoomSellingPriceAndCostLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTLST;
            ModuleTitle = "ROOMSELLINGPRICEANDCOSTLST";
            TitleName = Lang.typeROOMSELLINGPRICEANDCOSTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList6VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList6VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult));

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

            //LoadHotelRoomPriceData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadHotelRoomPriceData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadHotelRoomPriceData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            ModelBase _param = new ModelBase() { bData = HotelRoomPriceResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region Command

        #region EditHotelCommand
        private ICommand __editHotelRoomPrice;
        public ICommand editHotelRoomPrice {
            get {
                if (__editHotelRoomPrice == null) {
                    __editHotelRoomPrice = new RelayCommand<object>((param) => EditHotelRoomPrice(param));
                }
                return __editHotelRoomPrice;
            }
        }
        private void EditHotelRoomPrice(object pRecord) {
            GetHotelRoomPricingResult _result = pRecord as GetHotelRoomPricingResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), "", _param, true, ActionType.UPDATE);
            LoadHotelRoomPriceData();
        }
        #endregion

        #region RemoveHotelRoomPriceCommand
        private ICommand __removeHotelRoomPrice;
        public ICommand removeHotelRoomPrice {
            get {
                if (__removeHotelRoomPrice == null)
                    __removeHotelRoomPrice = new RelayCommand<object>((param) => RemoveHotelRoomPrice(param));
                return __removeHotelRoomPrice;
            }
        }

        private void RemoveHotelRoomPrice(object pRecord) {

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetHotelRoomPricingResult pRecord) {
            IsBusy = true;
            try {
                GetHotelRoomPricingResult result = pRecord;
                List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
                list.Add(
                    new SetHotelRoomPricingResult {
                        RowID = result.RowID,
                        wHotelRoomRid = result.wHotelRoomRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStatus = result.wStatus
                    });
                SetHotelRoomPricingRt rt = new SetHotelRoomPricingRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotelRoomPricing(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "HotelRoomPrice Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadHotelRoomPriceData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetHotelRoomPricingResult);
        }
        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetHotelRoomPricingResult> __HotelRoomPriceResultData;
        public ObservableCollection<GetHotelRoomPricingResult> HotelRoomPriceResultData {
            get { return __HotelRoomPriceResultData; }
            set { Set(() => HotelRoomPriceResultData, ref __HotelRoomPriceResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private DataList<Option> __roomLst;
        public DataList<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private DataList<Option> __isSpecialDateLst;
        public DataList<Option> IsSpecialDateLst {
            get { return __isSpecialDateLst; }
            set { Set(() => IsSpecialDateLst, ref __isSpecialDateLst, value); }
        }

        private DataList<Option> __currCodeLst;
        public DataList<Option> CurrCodeLst {
            get { return __currCodeLst; }
            set { Set(() => CurrCodeLst, ref __currCodeLst, value); }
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

        #region Function
        private async void LoadHotelRoomPriceData() {
            IsBusy = true;
            try {
                GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                    pHotelRid = __hotelRidKey,
                    pHotelRoomRid = __hotelRoomRidKey,
                    pIsSpecialDate = __isSpecialDateKey,
                    pCurrCode = __currCodeKey,
                    pStartDate = __startDateKey,
                    pEndDate = __endDateKey,
                    pwStatus = __statusKey,
                    pCrtDt = __crtDtKey,
                    pSort = SortedCustomQueryColumn,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelRoomPricingRp _u = await __repository.GetHotelRoomPricingAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetHotelRoomPricingResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wHotelRoomName_DESC|") == 0) {//wHotelRoomName
                                _lst = _lst.OrderByDescending(s => s.wHotelRoomName).ToArray();
                            } else if (_sort.IndexOf("|wHotelRoomName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHotelRoomName).ToArray();
                            } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                                                                               // _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                // _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment_DESC|") == 0) { //wHasAllotment
                                                                                     //   _lst = _lst.OrderByDescending(s => s.wHasAllotment).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment|") == 0) {
                                //   _lst = _lst.OrderBy(s => s.wHasAllotment).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                                                            //    _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                //   _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wHotelRoomName_DESC|") == 0) {//wHotelRoomName
                                _lst = _lst.OrderByDescending(s => s.wHotelRoomName).ToArray();
                            } else if (_sort.IndexOf("|wHotelRoomName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHotelRoomName).ToArray();
                            } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) {//wCurrency
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrency|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                                                               //  _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                // _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCreateDate
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                            }
                        }
                        HotelRoomPriceResultData = new ObservableCollection<GetHotelRoomPricingResult>(_lst);
                        __UcPagerVM.RecordCount = HotelRoomPriceResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (HotelRoomPriceResultData != null)
                            HotelRoomPriceResultData.Clear();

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

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();
                List<MultipleSelection<long>> _counterLst = new List<MultipleSelection<long>>() { new MultipleSelection<long>() { SelectionItem = LoginInfo.wServiceCounterRid } };
                GetAllotmentHotelRp _u = __repository.GetAllotmentHotel(new GetAllotmentHotelRt { pCounterRidXML = _counterLst.ToArray(), bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
                _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    var _hotelList = _u.wLst.Select(q => new { q.wHotelRid, q.wHotelCode, q.wHotelName }).Distinct().OrderBy(q => q.wHotelCode).ToList();
                    foreach (var _result in _hotelList) {
                        _hotelLst.Add(new Option { Title = _result.wHotelCode + " - " + _result.wHotelName, Key = _result.wHotelRid.ToString() });
                    }
                }

                HotelLst = _hotelLst;

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRoom() {
            try {
                DataList<Option> _roomLst = new DataList<Option>();
                _roomLst.Add(new Option() { Title = string.Empty, Key = "0" });

                if (__hotelRidKey != 0) {
                    GetHotelRoomRp _u = __repository.GetHotelRoom(new GetHotelRoomRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = Int32.MaxValue, bIp = LoginInfo.wCurrentIp });

                    if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                        foreach (GetHotelRoom_MasterResult _result in _u.wLst.Where(q => q.wHotelRid == __hotelRidKey).ToList()) {
                            _roomLst.Add(new Option { Title = _result.wHotelEname + " - " + _result.wName, Key = _result.RowID.ToString() });
                        }
                    }
                }

                RoomLst = _roomLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadIsSpecialDate() {
            try {
                DataList<Option> _isSpecialDateLst = new DataList<Option>();
                _isSpecialDateLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _isSpecialDateLst.Add(_result);
                }

                IsSpecialDateLst = _isSpecialDateLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadCurrCode() {
            try {
                DataList<Option> _currCodeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.Currency));
                CurrCodeLst = _currCodeLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult), "", 0, (sender as Option).Key);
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
                foreach (Option _item in __spvm.UcList6VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList6VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList6VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList6VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList6VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void GetFilterResult(bool pIsInit) {
            __crtDtKey = null;
            __currCodeKey = null;
            __endDateKey = null;
            __hotelRidKey = null;
            __hotelRoomRidKey = null;
            __isSpecialDateKey = null;
            __startDateKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __currCodeKey = __spvm.UcList4VM.Key;
                __hotelRidKey = long.Parse(__spvm.UcList1VM.Key);
                __hotelRoomRidKey = long.Parse(__spvm.UcList2VM.Key);
                __isSpecialDateKey = char.Parse(__spvm.UcList3VM.Key);
                __statusKey = char.Parse(__spvm.UcList5VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __startDateKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __endDateKey = __spvm.UcDate2VM.wDate.Value.Date;

                if (__spvm.UcDate3VM.wDate != null)
                    __crtDtKey = __spvm.UcDate3VM.wDate.Value.Date;
            }
        }

        #endregion

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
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

                    LoadHotel();
                    LoadRoom();
                    LoadIsSpecialDate();
                    LoadCurrCode();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRid",
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHotelName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRoomRid",
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RoomLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRoomName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsSepcialDate",
                            pControl = SearchControl.UcList3,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsSpecialDateLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsSpecialDate,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCurrCode",
                            pControl = SearchControl.UcList4,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = CurrCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryCurrCode,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDate",
                            pControl = SearchControl.Date,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryStartDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEndDate",
                            pControl = SearchControl.Date2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryEndDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pwStatus",
                           pControl = SearchControl.UcList5,
                           pSeq = 7,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_ItemListName = Lang.txtQueryStatus,
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCrtDt",
                            pControl = SearchControl.Date3,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryCrtDt,
                            pDateIsShowDate = true
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList6,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 9,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                }
                return __spvm;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __hotelRidKey = long.Parse(__spvm.UcList1VM.Key ?? "0");
            LoadRoom();
            __spvm.UcList2VM.ItemList = RoomLst.ToList();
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
                        LoadHotelRoomPriceData();
                    }

                    break;
            }
        }


        #endregion
    }
}






