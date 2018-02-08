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
    public class RoomAllotmentQuantityLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQuantityLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private char? __isSpecialDateKey = ' ';
        private char? __statusKey = ' ';
        private DateTime? __startDateKey;
        private IMasterRepository __repository;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private long? __allotmentGroupRidKey = 0;
        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public RoomAllotmentQuantityLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYLST;
            ModuleTitle = "ROOMALLOTMENTQTYLST";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYLST_Core;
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList7VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList7VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult));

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

            LoadRoomAllotmentQuantityData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadRoomAllotmentQuantityData();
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
            __UcPagerVM.PageNum = 1;
            //LoadRoomAllotmentQuantityData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        #endregion

        #region AddCommand
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = RoomAllotmentQuantityResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentQuantityData();
            base.Run_AddCommand();
        }
        #endregion

        #region ExportCommand
        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetAllotmentHotelResult>(pListView);
        }
        #endregion

        #region Edit and Remove Command

        #region EditRoomAllotmentQuantityCommand
        private ICommand __editRoomAllotmentQuantity;
        public ICommand editRoomAllotmentQuantity {
            get {
                if (__editRoomAllotmentQuantity == null) {
                    __editRoomAllotmentQuantity = new RelayCommand<object>((param) => EditRoomAllotmentQuantity(param));
                }
                return __editRoomAllotmentQuantity;
            }
        }
        private void EditRoomAllotmentQuantity(object pRecord) {
            GetAllotmentHotelResult _result = pRecord as GetAllotmentHotelResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentQuantityData();
        }
        #endregion

        #region RemoveRoomAllotmentQuantityCommand
        private ICommand __removeRoomAllotmentQuantity;
        public ICommand removeRoomAllotmentQuantity {
            get {
                if (__removeRoomAllotmentQuantity == null)
                    __removeRoomAllotmentQuantity = new RelayCommand<object>((param) => RemoveRoomAllotmentQuantity(param));
                return __removeRoomAllotmentQuantity;
            }
        }

        private void RemoveRoomAllotmentQuantity(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion


        private void OnDeleteData(GetAllotmentHotelResult pRecord) {
            IsBusy = true;

            try {
                GetAllotmentHotelResult result = pRecord;

                ActionAllotmentHotelSubRt actionResult = new ActionAllotmentHotelSubRt();
                actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                    RowID = result.RowID,
                    wHotelRid = result.wHotelRid,
                    wRoomRid = result.wRoomRid,
                    wIsSpecialDate = result.wIsSpecialDate,
                    wStartDate = result.wStartDt,
                    wEndDate = result.wEndDt,
                    wSeqNo = result.wSeqNo,
                    wStatus = 'T',
                    wCrtDt = DateTime.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wDepartment = result.wDepartment
                };

                actionResult.pAllotmentHotelDtlResults = (new List<SetAllotmentHotelDtlResult>()).ToArray();

                ParamIn.bActionType = ActionType.UPDATE;//中止操作，要这样设置 才会T掉eAllotmentHotelDaily表的相关数据，同时也check 是否可用做中止操作

                ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionAllotHotelRp _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "RoomAllotment Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadRoomAllotmentQuantityData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentHotelResult);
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
        private ObservableCollection<GetAllotmentHotelResult> __RoomAllotmentQuantityResultData;
        public ObservableCollection<GetAllotmentHotelResult> RoomAllotmentQuantityResultData {
            get { return __RoomAllotmentQuantityResultData; }
            set {
                Set(() => RoomAllotmentQuantityResultData, ref __RoomAllotmentQuantityResultData, value);
                RaisePropertyChanged("RoomAllotmentQuantityResultData");
            }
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

        private DataList<Option> __allotmentGroupLst;
        public DataList<Option> AllotmentGroupLst {
            get { return __allotmentGroupLst; }
            set { Set(() => AllotmentGroupLst, ref __allotmentGroupLst, value); }
        }

        private DataList<Option> __isSpecialDateLst;
        public DataList<Option> IsSpecialDateLst {
            get { return __isSpecialDateLst; }
            set { Set(() => IsSpecialDateLst, ref __isSpecialDateLst, value); }
        }

        private DataList<Option> __counterLst;
        public DataList<Option> CounterLst {
            get { return __counterLst; }
            set {
                Set(() => CounterLst, ref __counterLst, value);
            }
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
        private async void LoadRoomAllotmentQuantityData() {
            IsBusy = true;
            try {
                GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                    pHotelRid = __hotelRidKey,
                    pRoomRid = __roomRidKey,
                    pAllotmentGroupRid = __allotmentGroupRidKey,
                    pIsSpecialDate = __isSpecialDateKey,
                    pCounterRidXML = __counterRidXMLKeys.ToArray(),
                    pStartDate = __startDateKey,
                    pStatus = __statusKey,
                    pSort = SortedCustomQueryColumn,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAllotmentHotelRp _u = await __repository.GetAllotmentHotelAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAllotmentHotelResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtHotelName_DESC|") == 0) {//wHotelName
                                _lst = _lst.OrderByDescending(s => s.wHotelName).ToArray();
                            } else if (_sort.IndexOf("|txtHotelName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHotelName).ToArray();
                            } else if (_sort.IndexOf("|txtRoom_DESC|") == 0) {//wRoomName
                                _lst = _lst.OrderByDescending(s => s.wRoomName).ToArray();
                            } else if (_sort.IndexOf("|txtRoom|") == 0) {//
                                _lst = _lst.OrderBy(s => s.wRoomName).ToArray();
                            } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) { //wStartDate
                                _lst = _lst.OrderByDescending(s => s.wStartDt).ToArray();
                            } else if (_sort.IndexOf("|wStartDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStartDt).ToArray();
                            } else if (_sort.IndexOf("|wEndDate_DESC|") == 0) { //wEndDate
                                _lst = _lst.OrderByDescending(s => s.wEndDt).ToArray();
                            } else if (_sort.IndexOf("|wEndDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEndDt).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCrtDt
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdBy_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdBy).ToArray();
                            } else if (_sort.IndexOf("|wUpdBy|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdBy).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) { //wUpdDt
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            }

                        }

                        RoomAllotmentQuantityResultData = new ObservableCollection<GetAllotmentHotelResult>(_lst);
                        __UcPagerVM.RecordCount = RoomAllotmentQuantityResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (RoomAllotmentQuantityResultData != null)
                            RoomAllotmentQuantityResultData.Clear();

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

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();
                _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRp _u = __repository.GetHotel(new GetHotelRt { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    _u.wLst = _u.wLst.OrderBy(s => s.wHotelCode).ToArray();
                    foreach (GetHotel_MasterResult _result in _u.wLst) {
                        _hotelLst.Add(new Option { Title = _result.wHotelCode + " - " + _result.wName, Key = _result.RowID.ToString() });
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

        private void LoadAllotmentGroup() {
            try {
                DataList<Option> _allotmentGroupLst = new DataList<Option>();
                _allotmentGroupLst.Add(new Option() { Title = string.Empty, Key = "0" });
                GetRoomAllotmentRp _u = __repository.GetRoomAllotment(new GetRoomAllotmentRt() { pStatus = 'A', pwServiceCounterRid = LoginInfo.wServiceCounterRid, bPageNum = 1, bPageSize = 999, bIp = LoginInfo.wCurrentIp });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetRoomAllotment_MasterResult _result in _u.wLst) {
                        _allotmentGroupLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                AllotmentGroupLst = _allotmentGroupLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadCounter() {
            IsBusy = true;
            try {
                DataList<Option> _counterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _counterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                CounterLst = _counterLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadData(); This command is run inside __UcPagerVM Property Changed.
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
                foreach (Option _item in __spvm.UcList7VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList7VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList7VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList7VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        private void GetFilterResult(bool pIsInit) {
            __allotmentGroupRidKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __hotelRidKey = null;
            __isSpecialDateKey = null;
            __roomRidKey = null;
            __startDateKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __allotmentGroupRidKey = long.Parse(__spvm.UcList3VM.Key);
                __hotelRidKey = long.Parse(__spvm.UcList1VM.Key);
                __isSpecialDateKey = char.Parse(__spvm.UcList5VM.Key);
                __roomRidKey = long.Parse(__spvm.UcList2VM.Key);
                __statusKey = char.Parse(__spvm.UcList6VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __startDateKey = __spvm.UcDateVM.wDate.Value.Date;

                __spvm.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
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
                    LoadAllotmentGroup();
                    LoadCounter();
                    LoadIsSpecialDate();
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
                            pName = "pRoomRid",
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
                            pName = "pAllotmentGroupRid",
                            pControl = SearchControl.UcList3,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = AllotmentGroupLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRoomAllotmentName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCounterRidXML",
                            pControl = SearchControl.UcList4,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryCounterRidByName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsSepcialDate",
                            pControl = SearchControl.UcList5,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsSpecialDateLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsSpecialDate,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDate",
                            pControl = SearchControl.Date,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryStartDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pwStatus",
                           pControl = SearchControl.UcList6,
                           pSeq = 7,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_ItemListName = Lang.txtQueryStatus,
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList7,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 8,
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
                    LoadRoomAllotmentQuantityData();
                    break;
            }
        }

        #endregion
    }
}






