using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Helper;
using CRM.Share.Model;
using CRM.Share.View;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
using System.Windows.Controls;

namespace CRM.Master.ViewModel {
    public sealed class WorkLogLstViewModel : MvvmObserver {

        #region Private Property
        private DateTime? __fromDateKey = DateTime.MinValue;
        private DateTime? __toDateKey = DateTime.MaxValue;
        private IMasterRepository repository;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private List<MultipleSelection<string>> __taskSheetStatusXMLKeys;
        private string __deptCdKey = string.Empty;
        private string __relatedAgentCodeInKey = string.Empty;
        #endregion

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WorkLogLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Data Binding
        private ObservableCollection<GetTaskSheetLstResult> workLogList;
        public ObservableCollection<GetTaskSheetLstResult> WorkLogList {
            get { return workLogList ?? (workLogList = new ObservableCollection<GetTaskSheetLstResult>()); }
            set { this.SetValue(ref workLogList, value); }
        }

        private DataList<Option> __departmentLst;
        public DataList<Option> DepartmentLst {
            get { return __departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        private ObservableCollection<Option> __taskSheetStatusLst;
        public ObservableCollection<Option> TaskSheetStatusLst {
            get { return __taskSheetStatusLst; }
            set {
                Set(() => TaskSheetStatusLst, ref __taskSheetStatusLst, value);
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

        #region UC
        //Search Condition DataContext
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

                    LoadDepartment();
                    LoadServiceCounter();
                    LoadTaskSheetStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDeptCd",
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = DepartmentLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDepartment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCounterRidXML",
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryServiceCounterName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDate",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 3,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryWorkLogDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRelateAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 4,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pTaskSheetStatusXML",
                            pControl = SearchControl.UcList3,
                            pUcList_ItemListName = Lang.txtQueryTaskSheetStatus,
                            pVisibility = true,
                            pSeq = 5,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TaskSheetStatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList4,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 6,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }

                return __spvm;
            }
        }

        //PageBar DataContext
        private UcPagerViewModel pageBarDataContext;
        public UcPagerViewModel PageBarDataContext {
            get {
                if (pageBarDataContext == null) {
                    pageBarDataContext = new UcPagerViewModel { PageNum = 1 };
                    pageBarDataContext.PropertyChanged += (sender, e) => {
                        //while the page property changed, load new work log
                        switch (e.PropertyName) {
                            case "PageNum":
                            case "PageSize":
                            case "SortParam":
                                this.LoadWorkLog();
                                break;
                        }
                    };
                }
                return pageBarDataContext;
            }
        }
        #endregion

        #region Public Function 

        public WorkLogLstViewModel(IMasterRepository repositoryRepository) {
            this.repository = repositoryRepository;

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);

            Messenger.Default.Unregister(ViewModelCode.WORK_LOGBOOK);
            Messenger.Default.Register<ModelBase>(ViewModelCode.WORK_LOGBOOK, ViewModelCode.WORK_LOGBOOK, this.ShowRelatedView);
        }

        public override void Preload() {
            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList4VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList4VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult));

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

            this.LoadWorkLog();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.WORK_LOGBOOK;
            ModuleTitle = "WORK_LOGBOOK";
            this.TitleName = Lang.typeCRM_UCTASKSHEETLST_Core;

            base.Set_ViewModel();
        }

        public override void Run_AddCommand() {
            ModelBase param = new TaskSheetModel() { bData = null, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            if (CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.WORK_LOGBOOK, param, true, ActionType.INSERT))
                this.LoadWorkLog();

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            this.LoadWorkLog();
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);

            pageBarDataContext.PageNum = 1;
            //LoadWorkLog(); This command is run inside PageBarDataContext Property Changed.
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;
                GetFilterResult(false);

                var _rt = new GetRptTaskSheetRt {
                    pDeptCd = __deptCdKey,
                    pCounterRid = string.Join(",", __counterRidXMLKeys.Select(item => item.SelectionItem)),
                    pAgentCodeIn = __relatedAgentCodeInKey,
                    pFromDate = __fromDateKey,
                    pToDate = __toDateKey,
                    pTaskSheetStatus = string.Join(",", __taskSheetStatusXMLKeys.Select(item => item.SelectionItem)),
                    pLangCd = LoginInfo.wUsrSysLang,
                };
                var _rp = await Task.Factory.StartNew(() => this.repository.GetRptTaskSheet(_rt));

                if (_rp.msg == "OK") {
                    if (_rp.pData == null || _rp.pData.Length == 0) {
                        throw new CustomException(Lang.global_msgNoRecord);
                    }
                    Open_Files(_rp.pData, FunctionCd, ExportFileType.EXCEL, 0);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public async void EditWorkLog(GetTaskSheetLstResult log) {
            if (log == null) return;

            var booking = await this.LoadRelated(log);

            ModelBase param = new ModelBase() { bData = booking, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = log.RowID };
            if (CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.WORK_LOGBOOK, param, true, ActionType.UPDATE))
                this.LoadWorkLog();
        }
        #endregion

        #region Private Function

        private async void LoadWorkLog() {
            try {
                this.IsBusy = true;

                GetWorkLogRt rt = new GetWorkLogRt {
                    pDeptCd = __deptCdKey,
                    pCounterRidXML = __counterRidXMLKeys.ToArray(),
                    pRelatedAgentCodeIn = __relatedAgentCodeInKey,
                    pFromDate = __fromDateKey,
                    pToDate = __toDateKey,
                    pTaskSheetStatusXML = __taskSheetStatusXMLKeys.ToArray(),
                    pSort = SortedCustomQueryColumn,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = this.PageBarDataContext.PageSize,
                    bPageNum = this.PageBarDataContext.PageNum,
                };

                var result = await this.repository.GetWorkLogAsync(rt);

                if (result?.msg == "OK") {
                    if (result.wLst != null) {
                        this.WorkLogList = new ObservableCollection<GetTaskSheetLstResult>(result.wLst);

                        this.PageBarDataContext.RecordCount = result.wLst.FirstOrDefault()?.wRecordCount ?? 0;

                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    }
                } else {
                    this.ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + result.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        private async Task<GetTaskSheetLstResult[]> LoadWorkLog(int pageNum, int pageSize) {
            var request = new GetWorkLogRt() {
                pDeptCd = __deptCdKey,
                pCounterRidXML = __counterRidXMLKeys.ToArray(),
                pRelatedAgentCodeIn = __relatedAgentCodeInKey,
                pFromDate = __fromDateKey,
                pToDate = __toDateKey,
                pTaskSheetStatusXML = __taskSheetStatusXMLKeys.ToArray(),
                pSort = null,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = pageSize,
                bPageNum = pageNum,
            };

            try {
                var response = await repository.GetWorkLogAsync(request);

                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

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

        //get task sheet related info
        private async Task<TaskSheetRelatedModel> LoadRelated(GetTaskSheetLstResult log) {
            TaskSheetRelatedModel refItem = null;
            if (log.wRelatedRid.HasValue && log.wRelatedRid.Value > 0) {
                //get the task sheet related booking
                switch (log.wRelatedType?.ToLower()) {
                    case "ebooking":
                        refItem = await this.LoadRelatedBooking(log.wRelatedRid.Value);
                        break;
                    case "ebookingroom":
                        refItem = await this.LoadRelatedBookingRoom(log.wRelatedRid.Value);
                        break;
                    case "ebookingadditionexpense":
                        refItem = await this.LoadRelatedBookingAdditionExpense(log.wRelatedRid.Value);
                        break;
                    case "ecomplaint":
                        refItem = await this.LoadRelatedComplaint(log.wRelatedRid.Value);
                        break;
                    case "ehotelrequestdtl":
                        refItem = await this.LoadRelatedHotelRequest(log.wRelatedRid.Value, log.wRelatedRidByNo);
                        break;
                    default:
                        break;
                }
            }

            return refItem;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedBooking(long refRowId) {
            var request = new GetBookingRt {
                pBookingId = refRowId,
                bLangCd = LoginInfo.wUsrSysLang
            };
            var response = await this.repository.GetBookingAsync(request);
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.RowID,
                        RefNo = item.wRefNo,
                        RefType = item.wBookingType
                    };
                }
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedComplaint(long refRowId) {
            var request = new GetComplaintRt() {
                pRowID = refRowId
            };
            var response = await Task.Factory.StartNew(() => this.repository.GetComplaint(request));
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.RowID,
                        RefNo = item.wRefNo,
                        RefType = "complaint"
                    };
                }
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedBookingRoom(long refRowId) {
            var request = new GetRoomBookingRefNoByRidRt() {
                pBookingRoomRid = refRowId,
                bLangCd = LoginInfo.wUsrSysLang
            };
            var response = await this.repository.GetRoomBookingRefNoByRidAsync(request);
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.RowID,
                        RefNo = item.wRefNo,
                        RefType = "ebookingroom"
                    };
                }
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedBookingAdditionExpense(long refRowId) {
            var request = new GetAdditionalExpensesByRowIdRt {
                pRowId = refRowId,
                bLangCd = LoginInfo.wUsrSysLang
            };
            var response = await this.repository.GetAdditionalExpensesByRowIdAsync(request);
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.wBookingRefRid,
                        RefNo = item.wRefNo,
                        RefType = "additionalexpenses"
                    };
                }
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedHotelRequest(long refRowId, string refNo) {
            var request = new GetHotelRequestDtlByRidRt {
                pRowId = refRowId
            };

            var response = await Task.Factory.StartNew(() => this.repository.GetHotelRequestDtlByRid(request));
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.wHotelRequestRid,
                        RefNo = refNo,
                        RefType = "ehotelrequestdtl"
                    };
                }
            }

            return null;
        }

        private void ShowRelatedView(ModelBase model) {
            if (model != null && model.bActionType == ActionType.UPDATE && model.bFunctionCd == ViewModelCode.WORK_LOGBOOK && model.bData != null) {
                var refItem = model.bData as TaskSheetRelatedModel;
                if (refItem != null)
                    this.ShowRelatedView(refItem.RefRowId, refItem.RefNo, refItem.RefType);
            }
        }

        private async void ShowRelatedView(long rowId, string refNo, string refType) {
            switch (refType?.ToLower()) {
                //其他消費 RefNo like 'D%'
                case "additionalexpenses": {
                        var request = new GetAdditionalExpenseRt() {
                            pwBookingId = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = this.repository.GetAdditionalExpense(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", item, item.wBookingRefRid > 0 ? item.wBookingRefRid : item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //機票預訂  RefNo like 'A%'
                case "airticket": {
                        var request = new GetBookingAirTicketRt() {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang

                        };
                        var response = await this.repository.GetBookingAirTicketAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //流動登機  RefNo like 'C%'
                case "chk_in_svc": {
                        var request = new GetCheckInServiceRt() {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetCheckInServiceAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //船票訂務  RefNo like 'F%'
                case "ferry": {
                        var request = new GetBookingFerryRt() {
                            pBookingRefRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingFerryAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //直升機票預訂  RefNo like 'L%'
                case "heli": {
                        var request = new GetBookingHeliRt {
                            pBookingRefRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingHeliAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //酒店預訂  RefNo like 'H%'
                case "hotel": {
                        var request = new GetBookingHotelByBookingRidRt() {
                            pLangCd = LoginInfo.wUsrSysLang,
                            pBookingRid = rowId
                        };
                        var response = await this.repository.GetBookingHotelByBookingRidAsync(request);

                        var booking = response.wLst?.FirstOrDefault();
                        var hotelRequest = booking == null ? null : new {
                            RowID = booking.RowID,
                            wBookingRowID = booking.wBookingRid,
                            wNumberOfRoom = booking.wQuantity,
                            wStatus = booking.wBookingStatus
                        };
                        if (booking != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.HotelBookingDtlView", hotelRequest, booking.RowID, "WorkLogLst");
                    }
                    break;
                //警察開路預訂  RefNo like 'E%'
                case "leading_service": {
                        var request = new GetBookingLeadingRt() {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingLeadingAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //機場貴賓服務  RefNo like 'U%'
                case "pickup_service": {
                        var request = new GetBookingPickUpRt {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingPickUpAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //私人飛機預訂  RefNo like 'P%'
                case "pp": {
                        var request = new GetBookingPrivatePlaneRt {
                            pBookingRid = rowId,
                            pLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingPrivatePlaneAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //餐廳預訂  RefNo like 'R'
                case "restaurant": {
                        var request = new GetBookingRestaurantRt {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang,
                            pLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingRestaurantAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingRestaurantDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //表演門票預訂  RefNo like 'S%'
                case "showticket": {
                        var request = new GetShowTicketBookingLstRt {
                            pBookingRefRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingShowTicketAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketInfoDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //導遊預訂  RefNo like 'G%'
                case "tour": {
                        var request = new GetBookingTourGuideRt {
                            pBookingRid = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingTourGuideAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //旅遊套票  RefNo like 'K%'
                case "travel_package": {
                        var request = new GetBookingTravelPackageRt {
                            pwBookingStatus = null,
                            pwBookingId = rowId
                        };
                        var response = await this.repository.GetBookingTravelPackageAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //簽證  RefNo like 'V%'
                case "visa": {
                        var request = new GetBookingVisaRt {
                            pBookingStatus = string.Empty,
                            pBookingRid = rowId,
                            pwLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetBookingVisaAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", item, item.wBookingRid, "WorkLogLst");
                    }
                    break;
                //投訴管理  RefNo  like 'CAS%'
                case "complaint": {
                        var request = new GetComplaintRt() {
                            pRowID = rowId
                        };
                        var response = await this.repository.GetComplaintAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Other.dll", "CRM.Other.View.ComplaintDtlView", new { RowID = item.RowID }, item.RowID, "WorkLogLst");
                    }
                    break;
                //房間預訂
                case "ebookingroom": {
                        //var request = new GetRoomBookingDetailsRt() {
                        //    pRoomBookingRID = rowId,
                        //    bLangCd = LoginInfo.wUsrSysLang
                        //};
                        //var response = await this.repository.GetRoomBookingDetailsAsync(request);
                        //var item = response.wLst?.FirstOrDefault();
                        //if (item != null)
                        //this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", item, item.RowID, "WorkLogLst");
                        this.TryShowRelatedView("OK", "CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", rowId, rowId, "WorkLogLst");
                    }
                    break;
                //酒店查詢
                case "ehotelrequestdtl": {
                        //var request = new GetHotelBookingRequestRt {
                        //    pHotelRequestRid = rowId,
                        //    bLangCd = LoginInfo.wUsrSysLang
                        //};
                        //var response = await Task.Factory.StartNew(() => this.repository.GetHotelBookingRequest(request));
                        //var item = response.wLst?.FirstOrDefault();
                        //if (item != null)
                        //    this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.HotelBookingRequestAssignView", item, item.RowID, "WorkLogLst");
                        this.TryShowRelatedView("OK", "CRM.Booking.dll", "CRM.Booking.View.HotelBookingRequestAssignView", rowId, rowId, "WorkLogLst");
                    }
                    break;
                default:
                    break;
            }
        }

        private void TryShowRelatedView(string msg, string assemblyName, string className, object data, long? rowId, object pageActionType = null) {
            if (msg == "OK") {
                if (data != null && rowId.HasValue && (rowId.Value == -1 || rowId.Value > 0)) {
                    ModelBase _param = new ModelBase() { bData = data, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId.Value, bPageActionType = pageActionType };
                    CreatePopup(assemblyName, className, "", _param, true, _param.bActionType);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Information, msg);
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

        private void LoadTaskSheetStatus() {
            IsBusy = true;
            try {
                TaskSheetStatusLst = Helper.Utils.GetLookupList("TASKSHEET_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __taskSheetStatusXMLKeys = new List<MultipleSelection<string>>();
            __relatedAgentCodeInKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __toDateKey = null;
            __fromDateKey = null;
            __deptCdKey = null;

            if (!pIsInit) {
                __deptCdKey = __spvm.UcList1VM.Key;
                __relatedAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDateKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null)
                    __toDateKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                __spvm.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList3VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __taskSheetStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                LoadWorkLog();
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
                foreach (Option _item in __spvm.UcList4VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList4VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList4VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList4VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList4VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
        #endregion

        #region 匯出全部
        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadWorkLog(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetTaskSheetLstResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion
    }
}
