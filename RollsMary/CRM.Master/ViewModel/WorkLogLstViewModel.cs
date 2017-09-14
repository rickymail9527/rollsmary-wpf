using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Model;
using CRM.Share.View;
using GalaSoft.MvvmLight.Messaging;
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
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public sealed class WorkLogLstViewModel : MvvmObserver {
        private IMasterRepository repository;
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WorkLogLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private ObservableCollection<GetTaskSheetLstResult> workLogList;
        public ObservableCollection<GetTaskSheetLstResult> WorkLogList {
            get { return workLogList ?? (workLogList = new ObservableCollection<GetTaskSheetLstResult>()); }
            set { this.SetValue(ref workLogList, value); }
        }

        //Search Condition DataContext
        private SearchPanelViewModel searchDataContext;
        public SearchPanelViewModel SearchDataContext {
            get {
                if (searchDataContext == null) {
                    searchDataContext = new SearchPanelViewModel(this.FunctionCd);
                    searchDataContext.SearchPanelModel = new List<SearchPanelModel> {
                        //department
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wDepartment,
                            pVisibility = true,
                            pSeq = 1,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(new Option[] { new Option { Key = " ", Title = string.Empty } }.Union(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode)),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        },
                        //date from 
                        new SearchPanelModel {
                           pControl = SearchControl.Date,
                           pUcList_ItemListName = Lang.wDateFrom,
                           pDate_DateText = Lang.wDateFrom,
                           pVisibility = true,
                           pSeq = 4,
                           pParentPanel = ParentPanel.NormalPanel,
                           pDateIsShowDate = true
                       },
                        //date to
                        new SearchPanelModel {
                            pControl = SearchControl.Date2,
                            pUcList_ItemListName = Lang.wDateTo,
                            pDate_DateText = Lang.wDateTo,
                            pVisibility = true,
                            pSeq = 5,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDateIsShowDate = true
                        }
                    };
                }

                return searchDataContext;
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

        public WorkLogLstViewModel(IMasterRepository repositoryRepository) {
            this.repository = repositoryRepository;

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);

            Messenger.Default.Unregister(ViewModelCode.WORK_LOGBOOK);
            Messenger.Default.Register<ModelBase>(ViewModelCode.WORK_LOGBOOK, ViewModelCode.WORK_LOGBOOK, this.ShowRelatedView);
        }

        public override void Preload() {
            this.LoadWorkLog();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.WORK_LOGBOOK;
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
            this.SearchDataContext.Reset();
            this.SearchDataContext.UcDateVM.wDate = null;
            this.SearchDataContext.UcDate2VM.wDate = null;

            this.Run_Base_Command(CommandLst.SearchCommand);
            this.LoadWorkLog();
        }

        public override void Run_SearchCommand() {
            this.PageBarDataContext.PageNum = 1;

            this.LoadWorkLog();
        }

        public async void EditWorkLog(GetTaskSheetLstResult log) {
            if (log == null) return;

            var booking = await this.LoadRelated(log);

            ModelBase param = new ModelBase() { bData = booking, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = log.RowID };
            if (CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.WORK_LOGBOOK, param, true, ActionType.UPDATE))
                this.LoadWorkLog();
        }

        private async void LoadWorkLog() {
            try {
                this.IsBusy = true;

                GetWorkLogRt rt = new GetWorkLogRt {
                    CompanyNo = LoginInfo.wCompNo,
                    DepartmentCode = this.SearchDataContext.UcList1VM.Key,
                    bLangCd = LoginInfo.wUsrSysLang,
                    DateFrom = this.SearchDataContext.UcDateVM.wDate,
                    DateTo = this.SearchDataContext.UcDate2VM.wDate,
                    bPageNum = this.PageBarDataContext.PageNum,
                    bPageSize = this.PageBarDataContext.PageSize
                };

                var result = await this.repository.GetWorkLogAsync(rt);

                if (result?.msg == "OK") {
                    if (result.wLst != null) {
                        this.WorkLogList = new ObservableCollection<GetTaskSheetLstResult>(result.wLst);

                        this.PageBarDataContext.RecordCount = result.wLst.FirstOrDefault()?.wRecordCount ?? 0;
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

        //get task sheet related info
        private async Task<TaskSheetRelatedModel> LoadRelated(GetTaskSheetLstResult log) {
            TaskSheetRelatedModel refItem = null;
            if (log.wRelatedRid.HasValue && log.wRelatedRid.Value > 0) {
                //get the task sheet related booking
                switch (log.wRelatedType.ToLower()) {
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
            var request = new GetRoomBookingDetailsRt() {
                pRoomBookingRID = refRowId,
                bLangCd = LoginInfo.wUsrSysLang
            };
            var response = await this.repository.GetRoomBookingDetailsAsync(request);
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new TaskSheetRelatedModel {
                        RefRowId = item.RowID,
                        RefNo = item.wBookingNo,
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
                case "ebookingroom": {
                        var request = new GetRoomBookingDetailsRt() {
                            pRoomBookingRID = rowId,
                            bLangCd = LoginInfo.wUsrSysLang
                        };
                        var response = await this.repository.GetRoomBookingDetailsAsync(request);
                        var item = response.wLst?.FirstOrDefault();
                        if (item != null)
                            this.TryShowRelatedView(response.msg, "CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", item, item.RowID, "WorkLogLst");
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
    }
}
