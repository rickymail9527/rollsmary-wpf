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
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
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
    public class FerryTicketPriceLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketPriceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private char? __isSpecialPeriodKey = ' ';
        private char? __statusKey1 = ' ';
        private DateTime? __endDateKey;
        private DateTime? __startDateKey;
        private IBookingRepository __repository;
        private long? __ferryRouteIdKey = 0;
        private long? __heliRouteIdKey = 0;
        private string __classCdKey = string.Empty;
        private string __ticketTypeKey = string.Empty;
        #endregion private properties

        public const string FERRYTICKETPRICE = "FERRYTICKETPRICE";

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

        private bool __isFerry = false;
        public bool IsFerry {
            get { return this.__isFerry; }
            set {
                Set(() => IsFerry, ref __isFerry, value);
                RaisePropertyChanged("IsFerry");
            }
        }

        public FerryTicketPriceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting           
            FunctionCd = ViewModelCode.TICKETPRICINGLST;
            ModuleTitle = "TICKETPRICINGLST";
            TitleName = Lang.typeTICKETPRICINGLST_Core;
            wHeaderTitle = TitleName;
            base.Set_ViewModel();

        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bFunctionCd == FERRYTICKETPRICE) {
                VehicleType = "FERRY"; // Ferry code
                IsFerry = true;
            } else {
                SetDataForHeli();
            }

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList6VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList6VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTicketPricingResult));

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

            // Hide the filters of HELICOPTERTICKETPRICELST
            if (IsFerry) {
                __spvm.SearchPanelModel.Where(q => q.pSeq == 2 || q.pSeq == 5 || q.pSeq == 8).Foreach(q => q.pVisibility = false);
                __spvm.RefreshLayout();
            } else { // Hide the filters of FERRYTICKETPRICE
                __spvm.SearchPanelModel.Where(q => q.pSeq == 4 || q.pSeq == 6 || q.pSeq == 7).Foreach(q => q.pVisibility = false);
                __spvm.RefreshLayout();
            }

            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetTicketPricingResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Command
        public override void Run_ResetCommand() {
            __spvm?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTicketPricingResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            // Hide the filters of HELICOPTERTICKETPRICELST
            if (IsFerry) {
                __spvm.SearchPanelModel.Where(q => q.pSeq == 2 || q.pSeq == 5 || q.pSeq == 8).Foreach(q => q.pVisibility = false);
                __spvm.RefreshLayout();
            } else { // Hide the filters of FERRYTICKETPRICE
                __spvm.SearchPanelModel.Where(q => q.pSeq == 4 || q.pSeq == 6 || q.pSeq == 7).Foreach(q => q.pVisibility = false);
                __spvm.RefreshLayout();
            }

            if (IsFerry)
                Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            // SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            //__spvm.UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            string bFunctionCdType = ViewModelCode.TICKETPRICINGDTL;

            if (ParamIn.bFunctionCd != FERRYTICKETPRICE) {
                bFunctionCdType = ViewModelCode.HELICOPTERTICKETPRICEDTL;
            }

            ModelBase _param = new ModelBase() { bData = new GetTicketPricingResult(), bActionType = ActionType.INSERT, bFunctionCd = bFunctionCdType };
            CreatePopup(typeof(FerryTicketPriceDtlView), "", _param, true, ActionType.INSERT);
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
            GetTicketPricingResult _rec = pRecord as GetTicketPricingResult;
            string bFunctionCdType = ViewModelCode.TICKETPRICINGDTL;

            if (ParamIn.bFunctionCd != FERRYTICKETPRICE) {
                bFunctionCdType = ViewModelCode.HELICOPTERTICKETPRICEDTL;
            }

            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = bFunctionCdType, bRowID = (pRecord as GetTicketPricingResult).RowID };
            //CreatePage(typeof(FerryTicketPriceDtlView).Module.Name, typeof(FerryTicketPriceDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(FerryTicketPriceDtlView), "", _param, true, ActionType.UPDATE);
            GetFilterResult(false);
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
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, string.IsNullOrEmpty(FunctionCd) ? "TICKETPRICINGLST" : FunctionCd);
            }
        }

        private void OnDeleteData(GetTicketPricingResult pRecord) {
            IsBusy = true;
            try {
                GetTicketPricingResult _rec = pRecord;
                List<SetTicketPricingResult> list = new List<SetTicketPricingResult>();
                list.Add(
                    new SetTicketPricingResult {
                        RowID = _rec.RowID,
                        wStatus = _rec.wStatus,
                        wIsSpecialPeriod = _rec.wIsSpecialPeriod
                    });
                SetTicketPricingRt rt = new SetTicketPricingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                __repository.SetTicketPricing(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Price Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            GetFilterResult(false);
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetTicketPricingResult);
        }
        #endregion
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetTicketPricingResult> __lvData;
        public ObservableCollection<GetTicketPricingResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private DataList<Option> __isSpecialPeriodLst;
        public DataList<Option> IsSpecialPeriodLst {
            get { return __isSpecialPeriodLst; }
            set {
                Set(() => IsSpecialPeriodLst, ref __isSpecialPeriodLst, value);
            }
        }

        private DataList<Option> __ferryRouteLst;
        public DataList<Option> FerryRouteLst {
            get { return __ferryRouteLst; }
            set {
                Set(() => FerryRouteLst, ref __ferryRouteLst, value);
            }
        }
        private DataList<Option> __heliRouteLst;
        public DataList<Option> HeliRouteLst {
            get { return __heliRouteLst; }
            set {
                Set(() => HeliRouteLst, ref __heliRouteLst, value);
            }
        }

        private DataList<Option> __ticketTypeLst;
        public DataList<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set {
                Set(() => ClassCdLst, ref __classCdLst, value);
            }
        }

        private string __VehicleType;
        public string VehicleType {
            get { return this.__VehicleType; }
            set {
                Set(() => VehicleType, ref __VehicleType, value);
                RaisePropertyChanged("VehicleType");
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle { get { return __wHeaderTitle; } set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); } }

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
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                lvData = new ObservableCollection<GetTicketPricingResult>(list);
                GetRoute();
                __UcPagerVM.RecordCount = lvData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                __UcPagerVM.RecordCount = 0;
                if (lvData != null)
                    lvData.Clear();

                __UcPagerVM.RecordCount = 0;
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            this.IsBusy = false;
        }

        private async Task<GetTicketPricingResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetTicketPricingRt() {
                pStartDate = __startDateKey,
                pEndDate = __endDateKey,
                pIsSpecialPeriod = __isSpecialPeriodKey,
                pRouteId = VehicleType == "HELI" ? __heliRouteIdKey : __ferryRouteIdKey,
                pTicketType = __ticketTypeKey,
                pClassCd = __classCdKey,
                pVehicleType = VehicleType,
                pStatus = __statusKey1,
                bSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await Task.Factory.StartNew(() => __repository.GetTicketPricing(request));
                if (response.msg == "OK") {
                    if (response.wLst?.Length > 0) {
                        var list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wClassCd_DESC|") == 0) {//wClassCd
                                list = list.OrderByDescending(s => s.wClassCd).ToArray();
                            } else if (_sort.IndexOf("|wClassCd|") == 0) {
                                list = list.OrderBy(s => s.wClassCd).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wIssueLocation
                                list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                list = list.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wRouteId_DESC|") == 0) { //wTicketNo
                                list = list.OrderByDescending(s => s.wRouteId).ToArray();
                            } else if (_sort.IndexOf("|wRouteId|") == 0) {
                                list = list.OrderBy(s => s.wRouteId).ToArray();
                            } else if (_sort.IndexOf("|wCost_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wCost|") == 0) {
                                list = list.OrderBy(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wPrice_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wPrice|") == 0) {
                                list = list.OrderBy(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wStartDt_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wStartDt).ToArray();
                            } else if (_sort.IndexOf("|wStartDt|") == 0) {
                                list = list.OrderBy(s => s.wStartDt).ToArray();
                            } else if (_sort.IndexOf("|wEndDt_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wEndDt).ToArray();
                            } else if (_sort.IndexOf("|wEndDt|") == 0) {
                                list = list.OrderBy(s => s.wEndDt).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wAmount
                                list = list.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                list = list.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName).ToArray();
                            }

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
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetDataForHeli() {
            VehicleType = "HELI"; // Helicopter code
            IsFerry = false;

            FunctionCd = ViewModelCode.HELICOPTERTICKETPRICELST;
            ModuleTitle = "HELICOPTERTICKETPRICELST";
            TitleName = Lang.typeHELICOPTERTICKETPRICELST_Core;
            wHeaderTitle = TitleName;
        }

        private void LoadIsSpecialPeriod() {
            try {
                DataList<Option> _isSpecialPeriodLst = new DataList<Option>();
                _isSpecialPeriodLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _isSpecialPeriodLst.Add(_result);
                }

                IsSpecialPeriodLst = _isSpecialPeriodLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRoute() {
            try {
                DataList<Option> _helirouteLst = new DataList<Option>();
                DataList<Option> _ferryrouteLst = new DataList<Option>();
                _helirouteLst.Add(new Option { Title = string.Empty, Key = "0" });
                _ferryrouteLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetRouteRp _u = __repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, bLangCd = LoginInfo.wUsrSysLang, pStatus = "A", bIp = LoginInfo.wCurrentIp });

                if (_u.msg.Equals("OK") && _u.wLst?.Length > 0) {
                    var _heliRouteLst = _u.wLst.Where(obj => obj.wVehicle == "HELI");
                    if (_heliRouteLst.Any()) {
                        foreach (var result in _heliRouteLst.ToList())
                            _helirouteLst.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + " -> " + result.wRouteTo, Key = result.RowID.ToString() });
                    }


                    var _ferryRouteLst = _u.wLst.Where(obj => obj.wVehicle == "FERRY");
                    if (_ferryRouteLst.Any()) {
                        foreach (GetRoute_BookingResult result in _ferryRouteLst.ToList()) {
                            if (result.wIsTwoWay == 'Y')
                                _ferryrouteLst.Add(new Option { Title = result.wRouteFromCode + "<->" + result.wRouteToCode + ", " + result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                            else
                                _ferryrouteLst.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                        }
                    }


                }
                HeliRouteLst = _helirouteLst;
                FerryRouteLst = _ferryrouteLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadTicketType() {
            try {
                DataList<Option> _ticketTypeLst = new DataList<Option>();
                _ticketTypeLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryTicketType).Where(obj => obj.Key != "CO"));
                TicketTypeLst = _ticketTypeLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadClassCd() {
            try {
                ClassCdLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryClass, true));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __isSpecialPeriodKey = null;
            __statusKey1 = null;
            __startDateKey = null;
            __endDateKey = null;
            __ferryRouteIdKey = null;
            __heliRouteIdKey = null;
            __classCdKey = null;
            __ticketTypeKey = null;

            if (!pIsInit) {
                __isSpecialPeriodKey = char.Parse(__spvm.UcList1VM.Key);
                __ferryRouteIdKey = long.Parse(__spvm.UcList2VM.Key);
                __heliRouteIdKey = long.Parse(__spvm.UcList7VM.Key);
                __ticketTypeKey = __spvm.UcList3VM.Key;
                __classCdKey = __spvm.UcList4VM.Key;
                __statusKey1 = char.Parse(__spvm.UcList5VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __startDateKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __endDateKey = __spvm.UcDate2VM.wDate.Value.Date;
            }
        }

        private void GetRoute() {
            try {
                string _routeFromName = "";
                string _routeToName = "";
                string _symbol = "";

                if (lvData != null && lvData.Count > 0 && SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (GetTicketPricingResult _item in lvData) {
                        if (VehicleType == "HELI") {
                            _routeFromName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "HELICOPTER_ROUTE_LOCATION" && obj.wCode == _item.wRouteFrom).Select(obj => obj.wTitle).FirstOrDefault();
                            _routeToName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "HELICOPTER_ROUTE_LOCATION" && obj.wCode == _item.wRouteTo).Select(obj => obj.wTitle).FirstOrDefault();
                            _symbol = " to ";
                        } else if (VehicleType == "FERRY") {
                            _routeFromName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteFrom).Select(obj => obj.wTitle).FirstOrDefault();
                            _routeToName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteTo).Select(obj => obj.wTitle).FirstOrDefault();

                            if (_item.wIsTwoWay == 'Y')
                                _symbol = "<->";
                            else if (_item.wIsTwoWay == 'N')
                                _symbol = "->";
                        }

                        _item.wRoute = _item.wRouteFrom + ' ' + _routeFromName + _symbol + _item.wRouteTo + ' ' + _routeToName;
                    }
                }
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTicketPricingResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                // Hide the filters of HELICOPTERTICKETPRICELST
                if (IsFerry) {
                    __spvm.SearchPanelModel.Where(q => q.pSeq == 2 || q.pSeq == 5 || q.pSeq == 8).Foreach(q => q.pVisibility = false);
                    __spvm.RefreshLayout();
                } else { // Hide the filters of FERRYTICKETPRICE
                    __spvm.SearchPanelModel.Where(q => q.pSeq == 4 || q.pSeq == 6 || q.pSeq == 7).Foreach(q => q.pVisibility = false);
                    __spvm.RefreshLayout();
                }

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

                    LoadIsSpecialPeriod();
                    LoadRoute();
                    LoadTicketType();
                    LoadClassCd();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDate",
                            pControl = SearchControl.Date,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryStartDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pEndDate",
                            pControl = SearchControl.Date2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryEndDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsSpecialPeriod",
                            pControl = SearchControl.UcList1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsSpecialPeriodLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsSpecialPeriod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                    //船票的航線
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRouteId",
                            pControl = SearchControl.UcList2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FerryRouteLst.ToList(),
                            pUcList_ItemListName = Lang.wRoute,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                    //直升機的航線
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRouteId",
                            pControl = SearchControl.UcList7,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HeliRouteLst.ToList(),
                            pUcList_ItemListName = Lang.wRoute,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Function HELICOPTERTICKETPRICELST hides this filter by Custom Query
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTicketType",
                            pControl = SearchControl.UcList3,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtFerryTicketType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Function HELICOPTERTICKETPRICELST hides this filter by Custom Query
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pClassCd",
                            pControl = SearchControl.UcList4,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ClassCdLst.ToList(),
                            pUcList_ItemListName = Lang.wFerryClass,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatus",
                            pControl = SearchControl.UcList5,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 8,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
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
                }

                return __spvm;
            }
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
                        LoadData();
                    }

                    break;
            }
        }

        #endregion
    }
}
