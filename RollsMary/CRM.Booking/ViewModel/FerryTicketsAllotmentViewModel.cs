using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// CRM > 票務管理 > 船票紀錄
    /// </summary>
    public class FerryTicketsAllotmentViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (__spvm != null)
                __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketsAllotmentViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository _repository;
        private long? __routeRidKey;
        private string __initialsTktKey;
        private string __statusKey;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private string __ticketNoKey;
        private string __ticketTypeKey;
        #endregion

        #region Constructor
        public FerryTicketsAllotmentViewModel(IBookingRepository pRepository) {
            _repository = pRepository;
            TicketAllotmentLst = new List<GetAllotmentsofFerryRecordResult>();
        }
        #endregion

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetAllotmentsofFerryRecordResult(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDDTL };
            CreatePopup(typeof(FerryTicketsAllotmentDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetAllotmentsofFerryRecordResult _rec = pRecord as GetAllotmentsofFerryRecordResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDLST, bRowID = (pRecord as GetAllotmentsofFerryRecordResult).RowID };
            //CreatePage(typeof(TicketDtlView).Module.Name, typeof(TicketDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(FerryTicketsAllotmentDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();

        }

        private ICommand __removeTicketAllotment;
        public ICommand removeTicketAllotment {
            get {
                if (__removeTicketAllotment == null)
                    __removeTicketAllotment = new RelayCommand<object>((param) => RemoveTicketAllotment(param));
                return __removeTicketAllotment;
            }
        }

        private void RemoveTicketAllotment(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetAllotmentsofFerryRecordResult pRecord) {
            IsBusy = true;
            try {
                GetAllotmentsofFerryRecordResult _rec = pRecord;
                List<SetAllotmentsofFerryRecordResult> list = new List<SetAllotmentsofFerryRecordResult>();
                list.Add(
                    new SetAllotmentsofFerryRecordResult {
                        RowID = _rec.RowID,
                        wAllotmentStatus = _rec.wAllotmentStatusCode,
                        wStatus = _rec.wStatus
                    });
                SetAllotmentsofFerryRecordRt rt = new SetAllotmentsofFerryRecordRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                _repository.SetAllotmentsofFerryRecord(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentsofFerryRecordResult);
        }
        #endregion

        private ICommand _isSelect;
        public ICommand isSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }

        }

        private void SelectedData(object pRecord) {
            //ModelBase _param = new ModelBase();
            //_param.bData = pRecord;
            //ParamOut = _param;

            GetAllotmentsofFerryRecordResult result = (GetAllotmentsofFerryRecordResult)pRecord;
            if (TicketAllotmentLst.Contains(result) == false) {
                TicketAllotmentLst.Add(result);
            } else if (TicketAllotmentLst.Contains(result) == true) {
                TicketAllotmentLst.Remove(result);
            }

        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetAllotmentsofFerryRecordResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        private ICommand _selectAllCommand;
        public ICommand selectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand<object>((param) => SelectAllCommand(param));
                }
                return _selectAllCommand;
            }
        }

        private bool _isAllSelected;
        public bool IsAllSelected {
            get { return this._isAllSelected; }
            set {
                Set(() => IsAllSelected, ref _isAllSelected, value);
                RaisePropertyChanged("IsAllSelected");
            }
        }

        private void SelectAllCommand(object pRecord) {
            lvData = new ObservableCollection<GetAllotmentsofFerryRecordResult>(lvData.Select(p => { p.wIsSelected = IsAllSelected; return p; }).ToList());
            if (IsAllSelected) {
                foreach (GetAllotmentsofFerryRecordResult gr in lvData) {
                    if (TicketAllotmentLst.Contains(gr) == false) {
                        TicketAllotmentLst.Add(gr);
                    }
                }
            } else {
                TicketAllotmentLst.Clear();
            }
        }

        #endregion

        #region Data Binding
        private ObservableCollection<GetAllotmentsofFerryRecordResult> __lvData;
        public ObservableCollection<GetAllotmentsofFerryRecordResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private List<GetAllotmentsofFerryRecordResult> __ticketAllotmentLst;
        public List<GetAllotmentsofFerryRecordResult> TicketAllotmentLst {
            get { return __ticketAllotmentLst; }
            set { Set(() => TicketAllotmentLst, ref __ticketAllotmentLst, value); }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> _counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return this._counterLst; }
            set {
                Set(() => CounterLst, ref _counterLst, value);
                RaisePropertyChanged("CounterLst");
            }
        }

        private ObservableCollection<Option> __compLineGrpLst;
        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CounterLst, ref __compLineGrpLst, value);
                RaisePropertyChanged("CompLineGrpLst");
            }
        }

        private DataList<Option> __routeLst;
        public DataList<Option> RouteLst {
            get { return __routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private DataList<Option> __ticketTypeLst;
        public DataList<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get {
                return __wHeaderTitle;
            }
            set {
                Set(() => wHeaderTitle, ref __wHeaderTitle, value);
            }
        }

        private bool _isVisibleCnt;
        public bool IsVisibleCnt {
            get {
                return _isVisibleCnt;
            }
            set {
                Set(() => IsVisibleCnt, ref _isVisibleCnt, value);
                this.IsHiddenCnt = !value;
            }
        }

        private bool _isHiddenCnt;
        public bool IsHiddenCnt {
            get {
                return _isHiddenCnt;
            }
            set {
                Set(() => IsHiddenCnt, ref _isHiddenCnt, value);
            }

        }

        private bool __isSelectedItem;
        public bool IsSelectedItem {
            get {
                return __isSelectedItem;
            }
            set {
                Set(() => IsSelectedItem, ref __isSelectedItem, value);
            }
        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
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
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDLST;
            ModuleTitle = "ALLOTMENTOFFERRYRECORDLST";
            TitleName = Lang.typeALLOTMENTOFFERRYRECORDLST_Core;
            wHeaderTitle = TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if ((ParamIn.bPageActionType ?? "").ToString() == "BookingPageGridList") {
                IsVisibleCnt = true;
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.SearchCommand, false);
                Set_CommandEnable(CommandLst.ResetCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.SaveCommand, false);
            } else {
                IsVisibleCnt = false;
                //Set_CommandEnable(CommandLst.AddCommand, true);
                //Set_CommandEnable(CommandLst.SearchCommand, true);
                //Set_CommandEnable(CommandLst.ResetCommand, true);
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList5VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList5VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult));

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

            if (IsVisibleCnt) {
                _UcPagerVM.PageSize = 20;
            }
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                lvData = new ObservableCollection<GetAllotmentsofFerryRecordResult>(list);
                GetRoute();
                if (IsVisibleCnt == true) {
                    string _ticketType = (ParamIn.bData as GetAllotmentsofFerryRecordResult).wTicketTypeCode;
                    lvData = new ObservableCollection<GetAllotmentsofFerryRecordResult>(lvData.Where(p => p.wTicketTypeCode == _ticketType));
                }
                _UcPagerVM.RecordCount = lvData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (lvData != null)
                    lvData.Clear();

                _UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetAllotmentsofFerryRecordResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetAllotmentsofFerryRecordRt() {
                pRouteRid = __routeRidKey,
                pTicketType = __ticketTypeKey,
                pIsVisibleCnt = IsVisibleCnt,
                pCounterRidXML = __counterRidXMLKeys.ToArray(),
                pTicketNo = __ticketNoKey,
                pInitialsTkt = __initialsTktKey,
                bSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                pStatus = __statusKey,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await Task.Factory.StartNew(() => _repository.GetAllotmentsofFerryRecord(request));
                if (response.msg == "OK") {
                    if (response.wLst?.Length > 0) {
                        var list = response.wLst;

                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCounterCName_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wCounterCName|") == 0) {
                                list = list.OrderBy(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentTicketNo_DESC|") == 0) { //wAllotmentTicketNo
                                list = list.OrderByDescending(s => s.wAllotmentTicketNo).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentTicketNo|") == 0) {
                                list = list.OrderBy(s => s.wAllotmentTicketNo).ToArray();
                            } else if (_sort.IndexOf("|wValidDate_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wValidDate).ToArray();
                            } else if (_sort.IndexOf("|wValidDate|") == 0) {
                                list = list.OrderBy(s => s.wValidDate).ToArray();
                            } else if (_sort.IndexOf("|wTicketTypeCode_DESC|") == 0) { //wTicketTypeCode
                                list = list.OrderByDescending(s => s.wTicketTypeCode).ToArray();
                            } else if (_sort.IndexOf("|wTicketTypeCode|") == 0) {
                                list = list.OrderBy(s => s.wTicketTypeCode).ToArray();
                            } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wRoute|") == 0) {
                                list = list.OrderBy(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wFerryClassCode_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wFerryClassCode).ToArray();
                            } else if (_sort.IndexOf("|wFerryClassCode|") == 0) {
                                list = list.OrderBy(s => s.wFerryClassCode).ToArray();
                            } else if (_sort.IndexOf("|wPrice_DESC|") == 0) { //wAmount
                                list = list.OrderByDescending(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wPrice|") == 0) {
                                list = list.OrderBy(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentStatusCode_DESC|") == 0) { //wStatus
                                list = list.OrderByDescending(s => s.wAllotmentStatusCode).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentStatusCode|") == 0) {
                                list = list.OrderBy(s => s.wAllotmentStatusCode).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                            //else if (_sort.IndexOf("|wSeqNo_DESC|") == 0)
                            //{ //wSeqNo
                            //    _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            //}
                            //else if (_sort.IndexOf("|wSeqNo|") == 0)
                            //{
                            //    _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            //}
                        }

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("FERRY_TICKET_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRouteData() {
            DataList<Option> _routeList = new DataList<Option>();
            var _u = _repository.GetRoute(new BookingService.GetRouteRt { bPageSize = int.MaxValue, bLangCd = LoginInfo.wUsrSysLang, pStatus = "A", pVehicle = "FERRY", bIp = LoginInfo.wCurrentIp });
            _routeList.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wLst?.Length > 0) {
                foreach (var result in _u.wLst) {
                    if (result.wIsTwoWay == 'Y')
                        _routeList.Add(new Option { Title = result.wRouteFromCode + " - " + result.wRouteFrom + "<->" + result.wRouteToCode + " - " + result.wRouteTo, Key = result.RowID.ToString() });
                    else
                        _routeList.Add(new Option { Title = result.wRouteFromCode + " - " + result.wRouteFrom + "->" + result.wRouteToCode + " - " + result.wRouteTo, Key = result.RowID.ToString() });
                }
                RouteLst = _routeList;
            }
        }

        public void LoadCounterList() {
            ObservableCollection<Option> list = new ObservableCollection<Option>();
            list.Add(new Option { Title = string.Empty, Key = "0" });
            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel result in SysInfo.mServiceCounter)
                    list.Add(new Option { Title = result.wCode + '-' + result.wName, Key = result.RowID.ToString() });
            }

            CounterLst = list;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult), "", 0, (sender as Option).Key);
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

        private void GetFilterResult(bool pIsInit) {
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __initialsTktKey = null;
            __routeRidKey = null;
            __statusKey = null;
            __ticketNoKey = null;
            __ticketTypeKey = null;

            if (!pIsInit) {
                __initialsTktKey = __spvm.wText1;
                __routeRidKey = long.Parse(__spvm.UcList1VM.Key);
                __statusKey = __spvm.UcList3VM.Key;
                __ticketNoKey = __spvm.wText2;
                __ticketTypeKey = __spvm.UcList2VM.Key;

                __spvm.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }

        private void GetRoute() {
            try {
                string _routeFromName = "";
                string _routeToName = "";
                string _symbol = "";

                if (lvData != null && lvData.Count > 0 && SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (GetAllotmentsofFerryRecordResult _item in lvData) {
                        _routeFromName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteFrom).Select(obj => obj.wTitle).FirstOrDefault();
                        _routeToName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteTo).Select(obj => obj.wTitle).FirstOrDefault();

                        if (_item.wIsTwoWay == 'Y')
                            _symbol = "<->";
                        else if (_item.wIsTwoWay == 'N')
                            _symbol = "->";

                        _item.wRoute = _item.wRouteFrom + ' ' + _routeFromName + _symbol + _item.wRouteTo + ' ' + _routeToName;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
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

                    LoadStatus();
                    LoadCounterList();
                    LoadRouteData();
                    TicketTypeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryTicketType));

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRouteRid",
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wRoute,
                            pUcList_ItemList = RouteLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketType",
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wFerryTicketType,
                            pUcList_ItemList = TicketTypeLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatus",
                            pControl = SearchControl.UcList3,
                            pVisibility = true,
                            pSeq = 3,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wStatus,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox,
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCounterRidXML",
                            pControl = SearchControl.UcList4,
                            pVisibility = true,
                            pSeq = 4,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wRoomAllotmentServiceCounter,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pInitialsTkt",
                            pControl = SearchControl.Text1,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wFirstAlphabetoftheTktAllotment,
                            pIsEnable = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketNo",
                            pControl = SearchControl.Text2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wTicketNo,
                            pIsEnable = true
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList5,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 7,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });
                }
                return __spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    // _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }
        #endregion
    }
}
