using CRM.Share.Model;
using CRM.Share.Provider;
using CRM.Share.Service;
using CRM.Share.ShareService;
using CRM.Share.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;

namespace CRM.Share.ViewModel {

    /// <summary>
    /// CRM > 其他 > 工作日誌管理
    /// </summary>
    public class TaskSheetDtlViewModel : ViewModelBase, INotifyPropertyChanged {
        #region CLEANUP
        public override void Cleanup() {
            this.PropertyChanged -= TaskTypeList_PropertyChanged;

            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= UcUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
                __ucUserVM = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskSheetDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IShareRepository __repository;
        private GetTaskSheetResult __oldTaskSheetResult;
        private GetTaskSheetTypeLst_ShareResult[] __taskSheetTypeLst;
        private UcUserViewModel UcUserVM_FollowByCopy;
        private bool __isFirstLoad = true;
        #endregion

        #region PROPERTY
        #region 相关订务
        private long __refRowId;
        public long RefRowId {
            get { return __refRowId; }
            set { Set(() => RefRowId, ref __refRowId, value); }
        }

        private string __refType;
        public string RefType {
            get { return __refType; }
            set { Set(() => RefType, ref __refType, value); }
        }

        private string __refNo;
        public string RefNo {
            get { return __refNo; }
            set { Set(() => RefNo, ref __refNo, value); }
        }
        #endregion

        private UcUserViewModel __ucUserVM;
        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += UcUserVM_PropertyChanged;
                }

                return __ucUserVM;
            }
        }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.IncludeTerminate = "I";
                }
                return __ucAgentVM;
            }
        }

        private GetTaskSheetResult __taskSheetResult = new GetTaskSheetResult();

        public GetTaskSheetResult TaskSheetResult {
            get { return __taskSheetResult; }
            set {
                Set(() => TaskSheetResult, ref __taskSheetResult, value);
                TaskSheetResult.PropertyChanged += TaskTypeList_PropertyChanged;
            }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst ?? (__departmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept)); }
        }

        private ObservableCollection<Option> __companyLst;
        public ObservableCollection<Option> CompanyLst {
            get { return __companyLst; }
            set { Set(() => CompanyLst, ref __companyLst, value); }
        }

        private ObservableCollection<Option> __serviceCountLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCountLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCountLst, value);
                this.ServiceCounterProvider = new ServiceCounterSuggestionProvider(value);
            }
        }

        private ServiceCounterSuggestionProvider __serviceCounterProvider;
        public ServiceCounterSuggestionProvider ServiceCounterProvider {
            get { return __serviceCounterProvider; }
            set { Set(() => ServiceCounterProvider, ref __serviceCounterProvider, value); }
        }

        private ObservableCollection<Option> __taskTypeLst;
        public ObservableCollection<Option> TaskTypeLst {
            get { return __taskTypeLst; }
            set {
                Set(() => TaskTypeLst, ref __taskTypeLst, value);
                this.TypeProvider = new TypeChangeSuggestionProvider(value);
            }
        }

        private TypeChangeSuggestionProvider __typeProvider;
        public TypeChangeSuggestionProvider TypeProvider {
            get { return __typeProvider; }
            set { Set(() => TypeProvider, ref __typeProvider, value); }
        }

        private ObservableCollection<Option> __subTaskTypeLst;
        public ObservableCollection<Option> SubTaskTypeLst {
            get { return __subTaskTypeLst; }
            set {
                Set(() => SubTaskTypeLst, ref __subTaskTypeLst, value);
                this.SubTypeProvider = new TypeChangeSuggestionProvider(value);
            }
        }

        private TypeChangeSuggestionProvider __subTypeProvider;
        public TypeChangeSuggestionProvider SubTypeProvider {
            get { return __subTypeProvider; }
            set { Set(() => SubTypeProvider, ref __subTypeProvider, value); }
        }

        private ObservableCollection<Option> __taskSheetStatusLst;
        public ObservableCollection<Option> TaskSheetStatusLst {
            get { return __taskSheetStatusLst; }
            set { Set(() => TaskSheetStatusLst, ref __taskSheetStatusLst, value); }
        }

        private ObservableCollection<GetTaskSheetUsrLstResult> __taskSheetUsrLst;
        public ObservableCollection<GetTaskSheetUsrLstResult> TaskSheetUsrLst {
            get { return __taskSheetUsrLst; }
            set { Set(() => TaskSheetUsrLst, ref __taskSheetUsrLst, value); }
        }

        private string __selectedServiceCounter;
        public string selectedServiceCounter {
            get { return __selectedServiceCounter; }
            set { Set(() => selectedServiceCounter, ref __selectedServiceCounter, value); }
        }

        private Option __selectedServiceStrCounter;
        public Option SelectedServiceStrCounter {
            get { return __selectedServiceStrCounter; }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                selectedServiceCounter = value?.Key ?? string.Empty;
            }
        }

        private string __serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return __serviceStrCounterName; }
            set { Set(() => ServiceStrCounterName, ref __serviceStrCounterName, value); }
        }

        private bool __isServiceCounterEnable = true;
        public bool IsServiceCounterEnable {
            get { return __isServiceCounterEnable; }
            set { Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value); }
        }

        private bool __isDepartmentEnable;
        public bool IsDepartmentEnable {
            get { return __isDepartmentEnable; }
            set { Set(() => IsDepartmentEnable, ref __isDepartmentEnable, value); }
        }

        private Option __selectedType;
        public Option SelectedType {
            get { return __selectedType; }
            set {
                Set(() => SelectedType, ref __selectedType, value);
                if (TaskSheetResult != null)
                    TaskSheetResult.wTaskType = value?.Key ?? string.Empty;

                if (!__isFirstLoad && string.IsNullOrEmpty(TaskSheetResult?.wTaskType))//类别改变副类也应该清空
                    SelectedSubType = null;
            }
        }

        private string __typeName;
        public string TypeName {
            get { return __typeName; }
            set { Set(() => TypeName, ref __typeName, value); }
        }

        private Option __selectedSubType;
        public Option SelectedSubType {
            get { return __selectedSubType; }
            set {
                Set(() => SelectedSubType, ref __selectedSubType, value);
                if (TaskSheetResult != null)
                    TaskSheetResult.wSubTaskType = value?.Key ?? string.Empty;
            }
        }

        private string __subTypeName;
        public string SubTypeName {
            get { return __subTypeName; }
            set { Set(() => SubTypeName, ref __subTypeName, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }

        private Visibility __isShow = Visibility.Visible;
        public Visibility IsShow {
            get { return __isShow; }
            set { Set(() => IsShow, ref __isShow, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addFollowStaffCommand;
        public ICommand AddFollowStaffCommand {
            get { return __addFollowStaffCommand ?? (__addFollowStaffCommand = new RelayCommand<object>((param) => AddTaskSheetFollowStaff(param))); }
        }

        private ICommand __editFollowStaffCommand;
        public ICommand EditFollowStaffCommand {
            get { return __editFollowStaffCommand ?? (__editFollowStaffCommand = new RelayCommand<object>((param) => EditTaskSheetFollowStaff(param))); }
        }

        private ICommand __removeFollowStaffCommand;
        public ICommand RemoveFollowStaffCommand {
            get { return __removeFollowStaffCommand ?? (__removeFollowStaffCommand = new RelayCommand<object>((param) => RemoveTaskSheetFollowStaff(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public TaskSheetDtlViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region EVENTS
        public void TaskSheetView_Loaded(object sender, RoutedEventArgs e) {
            var view = sender as DependencyObject;
            if (view != null)
                Window.GetWindow(view)?.SetBinding(Window.TitleProperty, new Binding { Path = new PropertyPath("TitleName"), Source = this });
        }

        #region 相关订务
        public void ShowRelatedBooking() {
            this.TryShowRelatedView(this.RefRowId, this.RefNo, this.RefType);
        }

        private async Task LoadRelated(GetTaskSheetResult log) {
            TaskSheetRelatedModel refItem = null;
            if (log?.wRelatedRid > 0) {
                //get the task sheet related booking
                switch (log.wRelatedType?.ToLower()) {
                    case "ebooking":
                        refItem = await this.LoadRelatedBooking(log.wRelatedRid.Value);
                        break;
                    case "ebookingroom":
                        refItem = await this.LoadRelatedBookingRoom(log.wRelatedRid.Value);
                        break;
                    case "ecomplaint":
                        refItem = await this.LoadRelatedComplaint(log.wRelatedRid.Value);
                        break;
                    case "ehotelrequestdtl":
                        refItem = await this.LoadRelatedHotelRequest(log.wRelatedRid.Value);
                        break;
                    case "epurchase":
                        refItem = await this.LoadRelatedPurchase(log.wRelatedRid.Value);
                        break;
                    case "estocksales":
                        refItem = await this.LoadRelatedStockSales(log.wRelatedRid.Value);
                        break;
                    default:
                        break;
                }
            }

            if (refItem != null && refItem.RefRowId > 0 && !string.IsNullOrWhiteSpace(refItem.RefType) && !string.IsNullOrWhiteSpace(refItem.RefNo)) {
                this.RefRowId = refItem.RefRowId;
                this.RefType = refItem.RefType;
                this.RefNo = refItem.RefNo;
            }
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedBooking(long pBookingRid) {
            var _rt = new GetBooking_ShareRt {
                pBookingRid = pBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetBooking(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.RowID,
                    RefNo = item.wRefNo,
                    RefType = item.wBookingType
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedComplaint(long pComplaintRid) {
            var _rt = new GetComplaintForShareRt() {
                pComplaintRid = pComplaintRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetComplaintForShare(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.RowID,
                    RefNo = item.wRefNo,
                    RefType = "complaint"
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedBookingRoom(long pBookingRoomRid) {
            var _rt = new GetRoomBookingRefNoForShareRt() {
                pBookingRoomRid = pBookingRoomRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetRoomBookingRefNoForShare(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.wBookingRoomRid,
                    RefNo = item.wRefNo,
                    RefType = "ebookingroom"
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedHotelRequest(long pHotelRequestDtlRid) {
            var _rt = new GetHotelRequestNoForShareRt {
                pHotelRequestDtlRid = pHotelRequestDtlRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Factory.StartNew(() => __repository.GetHotelRequestNoForShare(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.wHotelRequestRid,
                    RefNo = item.wRequestNo,
                    RefType = "ehotelrequestdtl"
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedPurchase(long pPurchaseRid) {
            var _rt = new GetPurchaseLotNoForShareRt {
                pPurchaseRid = pPurchaseRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetPurchaseLotNoForShare(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.wPurchaseRid,
                    RefNo = $"{item.wLotNo}-{item.wBatchNo}",
                    RefType = "epurchase"
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private async Task<TaskSheetRelatedModel> LoadRelatedStockSales(long pStockSalesRid) {
            var _rt = new GetStockSalesRefNoForShareRt {
                pStockSalesRid = pStockSalesRid,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = await Task.Run(() => __repository.GetStockSalesRefNoForShare(_rt));
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var item = _rp.wLst.FirstOrDefault();
                return new TaskSheetRelatedModel {
                    RefRowId = item.wStockSalesRid,
                    RefNo = item.wRefNo,
                    RefType = "estocksales"
                };
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return null;
        }

        private void TryShowRelatedView(long refRowId, string refNo, string refType) {
            switch (refType?.ToLower()) {
                //其他消費 RefNo like 'D%'
                case "additionalexpenses":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", refRowId);
                    break;
                //機票預訂  RefNo like 'A%'
                case "airticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", refRowId);
                    break;
                //流動登機  RefNo like 'C%'
                case "chk_in_svc":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", refRowId);
                    break;
                //船票訂務  RefNo like 'F%'
                case "ferry":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", refRowId);
                    break;
                //直升機票預訂  RefNo like 'L%'
                case "heli":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", refRowId);
                    break;
                //酒店預訂  RefNo like 'H%'
                case "hotel":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.HotelBookingDtlView", refRowId);
                    break;
                //警察開路預訂  RefNo like 'E%'
                case "leading_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", refRowId);
                    break;
                //機場貴賓服務  RefNo like 'U%'
                case "pickup_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", refRowId);
                    break;
                //私人飛機預訂  RefNo like 'P%'
                case "pp":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", refRowId);
                    break;
                //餐廳預訂  RefNo like 'R'
                case "restaurant":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingRestaurantDtlView", refRowId);
                    break;
                //表演門票預訂  RefNo like 'S%'
                case "showticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketDtlView", refRowId);
                    break;
                //導遊預訂  RefNo like 'G%'
                case "tour":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", refRowId);
                    break;
                //旅遊套票  RefNo like 'K%'
                case "travel_package":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", refRowId);
                    break;
                //簽證  RefNo like 'V%'
                case "visa":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", refRowId);
                    break;
                //投訴管理  RefNo  like 'CAS%'
                case "complaint":
                    this.TryShowRelatedView("CRM.Other.dll", "CRM.Other.View.ComplaintDtlView", refRowId);
                    break;
                //房間預訂 eBookingRoom.RowID
                case "ebookingroom":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", refRowId);
                    break;
                //酒店查詢
                case "ehotelrequestdtl":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.HotelBookingRequestAssignView", refRowId);
                    break;
                //採購
                case "epurchase":
                    this.TryShowRelatedView("CRM.Inventory.dll", "CRM.Inventory.View.PurchaseDtlView", refRowId);
                    break;
                //銷售
                case "estocksales":
                    this.TryShowRelatedView("CRM.Inventory.dll", "CRM.Inventory.View.StockSalesDtlView", refRowId);
                    break;
                default:
                    break;
            }
        }

        private void TryShowRelatedView(string assemblyName, string className, long rowId) {
            if (rowId > 0) {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId };
                CreatePopup(assemblyName, className, "", _param, true, _param.bActionType);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }
        #endregion
        #endregion

        #region override functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_TASKSHEETDTL;
            ModuleTitle = "CRM_TASKSHEETDTL";
            TitleName = Lang.typeCRM_TASKSHEETDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            try {
                this.IsBusy = true;

                this.RefNo = null;

                UcAgentVM.wIsEnabled = true;
                UcAgentVM.wAgentCodeText = Lang.txtRequestAccount;
                UcAgentVM.IsPopup = false;
                UcAgentVM.IsShowAgentRemark = false;
                TitleName = Lang.typeCRM_TASKSHEETDTL_Core;

                await this.LoadDropDownData();


                if (ParamIn.bActionType == ActionType.UPDATE) {
                    bool hasError = await this.LoadData(ParamIn.bRowID, ParamIn.bFunctionCd == ViewModelCode.WORK_LOGBOOK);

                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

                    IsServiceCounterEnable = false;
                    IsDepartmentEnable = false;

                    //show the related booking information
                    if (ParamIn.bFunctionCd == ViewModelCode.WORK_LOGBOOK) {
                        if (this.RefType == "eHotelRequestDtl")
                            TitleName = Lang.wAssignRemark;
                    } else {
                        if (ParamIn.bPageActionType?.ToString() == "eHotelRequestDtl")
                            TitleName = Lang.wAssignRemark;
                    }
                } else {
                    if (ParamIn.bPageActionType?.ToString() == "eHotelRequestDtl") {
                        //从查询列表进入
                        if (ParamIn.bType?.ToString() == "Lst") {
                            IsShow = Visibility.Collapsed;
                        }

                        if (ParamIn.bType?.ToString() == "Edit") {
                            UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                        }

                        TitleName = Lang.wAssignRemark;
                        //从酒店查询-- 拒绝派房 进入
                        IsServiceCounterEnable = true;
                        IsDepartmentEnable = true;
                        TaskSheetResult = new GetTaskSheetResult();
                        TaskSheetResult.wCompNo = LoginInfo.wCompNo;
                        TaskSheetResult.wDeptCd = LoginInfo.wDept;
                        UcUserVM.SetUsrData((long)LoginInfo.wUserRid);
                        TaskSheetResult.wUsrRid = (long)LoginInfo.wUserRid;
                        TaskSheetResult.wDate = DateTime.Now.Date;
                        TaskSheetResult.wStatus = 'A';
                        TaskSheetResult.wTaskSheetStatus = "C";
                        TaskSheetResult.wRelatedType = "eHotelRequestDtl";
                        TaskSheetResult.wTaskType = "030";

                        SelectedServiceStrCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
                    } else {
                        IsServiceCounterEnable = true;
                        IsDepartmentEnable = true;
                        TaskSheetResult = new GetTaskSheetResult();
                        TaskSheetResult.wCompNo = LoginInfo.wCompNo;
                        TaskSheetResult.wDeptCd = LoginInfo.wDept;
                        UcUserVM.SetUsrData((long)LoginInfo.wUserRid);
                        TaskSheetResult.wUsrRid = (long)LoginInfo.wUserRid;
                        TaskSheetResult.wDate = DateTime.Now.Date;
                        TaskSheetResult.wStatus = 'A';
                        TaskSheetResult.wTaskSheetStatus = "P";
                        TaskSheetResult.wRelatedRid = ParamIn.bRowID;
                        TaskSheetResult.wRelatedType = ((TaskSheetModel)ParamIn).pRelatedType;
                        if (new[] { "eBooking", "ePurchase", "eStockSales" }.Contains(TaskSheetResult.wRelatedType)) {
                            UcAgentVM.wAgentCodeIn = ((TaskSheetModel)ParamIn).pRelateAgentCodeIn;
                        } else {
                            UcAgentVM.wAgentCodeIn = string.Empty;
                        }

                        SelectedServiceStrCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
                    }
                }

                TaskSheetResult.PropertyChanged += TaskTypeList_PropertyChanged;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                base.PopupClose();
            } finally {
                this.IsBusy = false;
                __isFirstLoad = false;

                // 刪除前一個Popup的ActionCode權限，否則會用到前一個，Save時不用輸入行動碼也可以保存
                base.PopupAuthorized(null);
            }
        }

        public override bool Before_SaveCommand() {
            SetTaskSheet();
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrEmpty(selectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (TaskSheetResult.wCompNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCRMPlace)));
                return false;
            } else if (string.IsNullOrWhiteSpace(TaskSheetResult.wDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDept)));
                return false;
            } else if (TaskSheetResult.wDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtDateOption)));
                return false;
            } else if (TaskSheetResult.wStatus == default(char) || TaskSheetResult.wStatus == ' ') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStatus)));
                return false;
            } else if (UcUserVM.UsrData == null || UcUserVM.UsrData.RowID == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStaff)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (!this.IsBusy)
                this.SaveResults();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty)
                IsDirty = CompareChanges();
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion override functions

        #region PROPERTY CHANGED EVENTS
        private void TaskTypeList_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTaskType":
                    LoadSubTaskType(TaskSheetResult.wTaskType);
                    break;

                case "wDeptCd":
                    LoadTaskType();

                    if (UcUserVM_FollowByCopy == null)
                        UcUserVM_FollowByCopy = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM);
                    if (TaskSheetResult?.wDeptCd != null && TaskSheetResult.wDeptCd != "") {
                        UcUserVM.UsrDataFullLst = UcUserVM_FollowByCopy.UsrDataFullLst.Where(x => x.wDept == TaskSheetResult.wDeptCd).ToList();
                    } else {
                        UcUserVM.UsrDataFullLst = UcUserVM_FollowByCopy.UsrDataFullLst;
                    }

                    if (!__isFirstLoad)
                        UcUserVM.SetUsrData(0);

                    break;
            }
        }

        private void UcUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            //if (e.PropertyName == "wDeptCd") {
            //    if (DepartmentLst?.Any(q => q.Key == UcUserVM.wDeptCd) == true) {
            //        //TaskSheetResult.wDeptCd = UcUserVM.wDeptCd;
            //    } else {
            //        TaskSheetResult.wDeptCd = LoginInfo.wDept;
            //    }
            //}
        }
        #endregion

        #region ASYNC CALL
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _serviceCountLst = null;
                ObservableCollection<Option> _companyLst = null;
                ObservableCollection<Option> _taskSheetStatusLst = null;
                UcUserViewModel _ucUserVM_FollowByCopy = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _serviceCountLst = this.LoadServiceCounter(),
                        () => _companyLst = this.LoadCompany(),
                        () => _taskSheetStatusLst = this.LoadTaskSheetStatus(),
                        () => this.LoadTaskTypeLst(),
                        () => _ucUserVM_FollowByCopy = (UcUserViewModel)RollsMary.Share.Utils.CloneObject(UcUserVM));
                });

                ServiceCounterLst = _serviceCountLst;
                CompanyLst = _companyLst;
                TaskSheetStatusLst = _taskSheetStatusLst;
                UcUserVM_FollowByCopy = _ucUserVM_FollowByCopy;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCountLst = new ObservableCollection<Option>();
            _serviceCountLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wName.Trim(), Key = item.RowID.ToString() }));

            return _serviceCountLst;
        }

        private ObservableCollection<Option> LoadCompany() {
            var _companyLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };
            _companyLst.AddRange(SysInfo.UcCompany?.Select(item => new Option { Title = string.Compare(LoginInfo.wUsrSysLang, "en-gb", true) == 0 ? item.wEName : item.wCName, Key = item.wCompNo.ToString() }));

            return _companyLst;
        }

        private ObservableCollection<Option> LoadTaskSheetStatus() {
            var _taskSheetStatusLst = new ObservableCollection<Option>();
            _taskSheetStatusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "TASKSHEET_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _taskSheetStatusLst;
        }

        private void LoadTaskTypeLst() {
            var _rt = new GetTaskSheetTypeLst_ShareRt() {
                pDepartmentCode = string.Empty,
                pParentCode = "L", // 取全部
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetTaskSheetTypeLst(_rt);
            this.__taskSheetTypeLst = _rp.wLst;
        }

        private async Task<bool> LoadData(long pTaskSheetRid, bool pLoadRelated) {
            bool hasError = false;

            if (pTaskSheetRid > 0) {
                try {
                    GetTaskSheet_ShareRp _taskSheetRp = null;
                    GetTaskSheetUsrLstRp _staffRp = null;

                    await Task.Factory.StartNew(() => {
                        Parallel.Invoke(
                            () => _taskSheetRp = this.LoadTaskSheet(pTaskSheetRid),
                            () => _staffRp = this.LoadFollowStaff(pTaskSheetRid));
                    });

                    if (!hasError)
                        hasError = LoadTaskSheetCallback(_taskSheetRp);

                    if (!hasError)
                        LoadFollowStaffCallback(_staffRp);

                    if (!hasError && pLoadRelated)
                        await LoadRelated(TaskSheetResult);
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingTour, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtBookingNoError, pTaskSheetRid));
            }

            return hasError;
        }

        private GetTaskSheet_ShareRp LoadTaskSheet(long pTaskSheetRid) {
            var _rt = new GetTaskSheet_ShareRt() {
                pRowID = pTaskSheetRid,
                bIp = LoginInfo.wCurrentIp
            };

            return pTaskSheetRid <= 0 ? null : __repository.GetTaskSheet(_rt);
        }

        private bool LoadTaskSheetCallback(GetTaskSheet_ShareRp _rp) {
            bool hasError = true;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null) {
                        __oldTaskSheetResult = new GetTaskSheetResult();
                        Utils.CopyClassProperties(_rp.wLst, ref __oldTaskSheetResult);

                        TaskSheetResult = _rp.wLst;

                        if (__isFirstLoad && UcUserVM_FollowByCopy != null) {
                            if (TaskSheetResult?.wDeptCd != null && TaskSheetResult.wDeptCd != "") {
                                UcUserVM.UsrDataFullLst = UcUserVM_FollowByCopy.UsrDataFullLst.Where(x => x.wDept == TaskSheetResult.wDeptCd).ToList();
                            } else {
                                UcUserVM.UsrDataFullLst = UcUserVM_FollowByCopy.UsrDataFullLst;
                            }
                        }
                        UcUserVM.SetUsrData(TaskSheetResult.wUsrRid);
                        UcAgentVM.wAgentCodeIn = TaskSheetResult.wRelateAgentCodeIn;

                        SelectedServiceStrCounter = this.ServiceCounterLst?.FirstOrDefault(item => item.Key == TaskSheetResult.wCounterRid.ToString());

                        IsActive = TaskSheetResult.wStatus == 'A';

                        LoadTaskType();
                        LoadSubTaskType(TaskSheetResult.wTaskType);

                        hasError = false;
                    } else {
                        TaskSheetResult = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }

            return hasError;
        }

        private GetTaskSheetUsrLstRp LoadFollowStaff(long pTaskSheetRid) {
            var _rt = new GetTaskSheetUsrLstRt() {
                pTaskSheetRid = pTaskSheetRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return pTaskSheetRid <= 0 ? null : __repository.GetTaskSheetUsrLst(_rt);
        }

        private void LoadFollowStaffCallback(GetTaskSheetUsrLstRp _rp) {
            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0)
                        TaskSheetUsrLst = new ObservableCollection<GetTaskSheetUsrLstResult>(_rp.wLst);
                    else
                        TaskSheetUsrLst = new ObservableCollection<GetTaskSheetUsrLstResult>();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "GetTaskSheetUsrLst", _rp.msg));
                }
            }
        }

        private async void LoadTaskType() {
            if ((this.__taskSheetTypeLst?.Length ?? 0) <= 0) {
                await Task.Factory.StartNew(() => this.LoadTaskTypeLst());
            }

            if (this.__taskSheetTypeLst?.Length > 0) {
                string __departmentCd = TaskSheetResult?.wDeptCd ?? LoginInfo.wDept;

                var _list = this.__taskSheetTypeLst.Where(item => item.wDepartmentCode == __departmentCd && (item.wParentCode == "" || item.wParentCode == null) && item.wStatus == 'A');
                var _taskTypeList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };
                _taskTypeList.AddRange(_list.Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

                TaskTypeLst = _taskTypeList;

                if (!string.IsNullOrEmpty(TaskSheetResult?.wTaskType) && TaskTypeLst?.Count > 0)
                    SelectedType = this.__taskSheetTypeLst.Where(item => item.wCode == TaskSheetResult.wTaskType).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }).FirstOrDefault();
            }
        }

        private async void LoadSubTaskType(string pParentCd) {
            if (string.IsNullOrWhiteSpace(pParentCd))
                SubTaskTypeLst = new ObservableCollection<Option>();
            else {
                if ((this.__taskSheetTypeLst?.Length ?? 0) <= 0) {
                    await Task.Factory.StartNew(() => this.LoadTaskTypeLst());
                }

                if (this.__taskSheetTypeLst?.Length > 0) {
                    string __departmentCd = TaskSheetResult?.wDeptCd ?? LoginInfo.wDept;

                    var _list = this.__taskSheetTypeLst.Where(item => item.wDepartmentCode == __departmentCd && item.wParentCode == pParentCd && item.wStatus == 'A');
                    var _taskTypeList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };
                    _taskTypeList.AddRange(_list.Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));

                    SubTaskTypeLst = _taskTypeList;

                    if (!string.IsNullOrEmpty(TaskSheetResult?.wSubTaskType) && SubTaskTypeLst?.Count > 0)
                        SelectedSubType = this.__taskSheetTypeLst.Where(item => item.wCode == TaskSheetResult.wSubTaskType).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }).FirstOrDefault();
                }
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void SaveResults() {
            try {
                this.IsBusy = true;

                if (ParamIn.bActionType == ActionType.INSERT && ParamIn.bPageActionType?.ToString() == "eHotelRequestDtl") {
                    TaskSheetResult.wCrtBy = base.UpdateUserRid ?? 0;
                    TaskSheetResult.wUpdBy = base.UpdateUserRid ?? 0;
                    TaskSheetResult.wUpdDt = Utils.Now;
                    TaskSheetResult.wFollowUpBy = base.UpdateUserRid ?? 0;
                    TaskSheetResult.wFollowUpDt = DateTime.UtcNow.AddHours(8);
                    TaskSheetResult.wUsrRid = UcUserVM.UsrData?.RowID ?? 0;
                    TaskSheetResult.wRelateAgentCodeIn = UcAgentVM.wAgentCodeIn ?? string.Empty;
                    TaskSheetResult.wHasDoc = 'N';

                    var _rt = new SetTaskSheet_ShareRt {
                        bIp = LoginInfo.wCurrentIp,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    var lst = ParamIn.bData as List<GetTaskSheetResult>;
                    var _lst = new GetTaskSheetResult[lst.Count()];
                    for (int i = 0; i < lst.Count(); i++) {
                        GetTaskSheetResult tmp = new GetTaskSheetResult();
                        Utils.CopyClassProperties(TaskSheetResult, ref tmp);
                        tmp.wRelatedRid = lst[i].wRelatedRid;
                        tmp.wRelateAgentCodeIn = lst[i].wRelateAgentCodeIn;
                        _lst[i] = tmp;
                    }
                    _rt.pData = _lst;

                    var _rp = await Task.Factory.StartNew(() => __repository.SetTaskSheet(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                        ParamIn.bType = "0";
                    } else {
                        ParamIn.bActionType = ActionType.UPDATE;
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        this.LoadTaskSheetCallback(await Task.Factory.StartNew(() => LoadTaskSheet(_rp.wLst.FirstOrDefault().RowID)));
                    }

                    ParamIn.bType = "1";
                } else {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        TaskSheetResult.wCrtBy = base.UpdateUserRid ?? 0;
                        TaskSheetResult.wFollowUpBy = base.UpdateUserRid ?? 0;
                        TaskSheetResult.wFollowUpDt = DateTime.UtcNow.AddHours(8);
                    }

                    TaskSheetResult.wUpdBy = base.UpdateUserRid ?? 0;
                    TaskSheetResult.wUpdDt = Utils.Now;
                    TaskSheetResult.wUsrRid = UcUserVM.UsrData?.RowID ?? 0;
                    TaskSheetResult.wRelateAgentCodeIn = UcAgentVM.wAgentCodeIn ?? string.Empty;
                    TaskSheetResult.wHasDoc = 'N';

                    var _rt = new SetTaskSheet_ShareRt {
                        pData = new[] { TaskSheetResult },
                        bIp = LoginInfo.wCurrentIp,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    var _rp = await Task.Factory.StartNew(() => __repository.SetTaskSheet(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        if (_rp.wLst?.Length > 0) {
                            ParamIn.bActionType = ActionType.UPDATE;

                            TaskSheetResult.RowID = _rp.wLst.FirstOrDefault().RowID;

                            this.LoadTaskSheetCallback(await Task.Factory.StartNew(() => LoadTaskSheet(TaskSheetResult.RowID)));
                        }
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        this.IsDirty = false;
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Task Sheet Details", ParamIn.bActionType.ToString(), e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private void SetTaskSheet() {
            if (!string.IsNullOrEmpty(selectedServiceCounter)) {
                TaskSheetResult.wCounterRid = Convert.ToInt64(selectedServiceCounter);
                TaskSheetResult.wCompNo = SysInfo.mServiceCounter.Where(x => x.RowID == TaskSheetResult.wCounterRid).FirstOrDefault().wRollexCompNo;
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wRelateAgentCodeIn)) {
                TaskSheetResult.wRelateAgentCodeIn = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wRelatedType)) {
                TaskSheetResult.wRelatedType = "";
            }
            if (TaskSheetResult.wRelatedRid == null) {
                TaskSheetResult.wRelatedRid = 0;
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wTaskType)) {
                TaskSheetResult.wTaskType = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wSubTaskType)) {
                TaskSheetResult.wSubTaskType = "";
            }
            if (TaskSheetResult.wIsInhouse == default(char)) {
                TaskSheetResult.wIsInhouse = 'N';
            }
            if (TaskSheetResult.wHasDoc == default(char)) {
                TaskSheetResult.wHasDoc = 'N';
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wContent)) {
                TaskSheetResult.wContent = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wRemark)) {
                TaskSheetResult.wRemark = "";
            }
            if (string.IsNullOrWhiteSpace(TaskSheetResult.wRelateAgentCodeIn)) {
                TaskSheetResult.wRelateAgentCodeIn = "";
            }
        }

        private bool ValidateAutoComplete() {
            //服務櫃檯
            if (SelectedServiceStrCounter == null) {
                ServiceCounterSuggestionProvider _serviceCounterLst = new ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && _serviceCounterLst.ServiceCounterLst != null) {
                    if (_serviceCounterLst.ServiceCounterLst.Where(obj => obj.Title == ServiceStrCounterName).ToList().Count == 0) {
                        ServiceStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceStrCounter = _serviceCounterLst.ServiceCounterLst.Where(dl => dl.Title == ServiceStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && (_serviceCounterLst.ServiceCounterLst == null)) {
                    ServiceStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                    return false;
                }
            }
            //類別
            if (SelectedType == null) {
                if (!string.IsNullOrWhiteSpace(TypeName) && TaskTypeLst != null && TaskTypeLst.Count > 0) {
                    if (TaskTypeLst.Where(obj => obj.Title == TypeName).ToList().Count == 0) {
                        TypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtType)));
                        return false;
                    } else {
                        SelectedType = this.__taskSheetTypeLst.Where(item => (item.wCode + " - " + item.wTitle) == TypeName).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TypeName) && (TaskTypeLst == null || TaskTypeLst.Count == 0)) {
                    TypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtType)));
                    return false;
                }
            }
            //副類別
            if (SelectedSubType == null) {
                if (!string.IsNullOrWhiteSpace(SubTypeName) && SubTaskTypeLst != null && SubTaskTypeLst.Count > 0) {
                    if (SubTaskTypeLst.Where(obj => obj.Title == SubTypeName).ToList().Count == 0) {
                        SubTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtSubType)));
                        return false;
                    } else {
                        SelectedSubType = this.__taskSheetTypeLst.Where(item => (item.wCode + " - " + item.wTitle) == SubTypeName).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(SubTypeName) && (SubTaskTypeLst == null || SubTaskTypeLst.Count == 0)) {
                    SubTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtSubType)));
                    return false;
                }
            }
            return true;
        }

        private bool CompareChanges() {
            if (__oldTaskSheetResult == null)
                return true;
            if (__oldTaskSheetResult.wDate != TaskSheetResult.wDate)
                return true;
            if (__oldTaskSheetResult.wTaskType != TaskSheetResult.wTaskType)
                return true;
            if (__oldTaskSheetResult.wSubTaskType != TaskSheetResult.wSubTaskType)
                return true;
            if (__oldTaskSheetResult.wIsInhouse != TaskSheetResult.wIsInhouse)
                return true;
            if (__oldTaskSheetResult.wContent != TaskSheetResult.wContent)
                return true;
            if (__oldTaskSheetResult.wRemark != TaskSheetResult.wRemark)
                return true;
            if (__oldTaskSheetResult.wTaskSheetStatus != TaskSheetResult.wTaskSheetStatus)
                return true;
            if (__oldTaskSheetResult.wStatus != TaskSheetResult.wStatus)
                return true;
            if (__oldTaskSheetResult.wRelateAgentCodeIn != TaskSheetResult.wRelateAgentCodeIn)
                return true;
            if (__oldTaskSheetResult.wUsrRid != TaskSheetResult.wUsrRid)
                return true;

            return false;
        }

        #region 相关员工
        private async void AddTaskSheetFollowStaff(object pRecord) {
            if (TaskSheetResult?.RowID > 0) {
                var result = new GetTaskSheetUsrLstResult() { wTaskSheetRid = TaskSheetResult.RowID };
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT };
                CreatePopup(typeof(TaskSheetFollowDtlView), "", _param, true, ActionType.INSERT);

                this.LoadFollowStaffCallback(await Task.Factory.StartNew(() => LoadFollowStaff(TaskSheetResult.RowID)));
            } else {
                ShowMessage(DialogType.Caution, Lang.msg_saveHotelBookingFirst);
            }
        }

        private async void EditTaskSheetFollowStaff(object pRecord) {
            GetTaskSheetUsrLstResult result = pRecord as GetTaskSheetUsrLstResult;
            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE };
            CreatePopup(typeof(TaskSheetFollowDtlView), "", _param, true, ActionType.UPDATE);

            this.LoadFollowStaffCallback(await Task.Factory.StartNew(() => LoadFollowStaff(TaskSheetResult.RowID)));
        }

        public async void RemoveTaskSheetFollowStaff(object pRecord) {
            try {
                var result = pRecord as GetTaskSheetUsrLstResult;

                var _rt = new SetTaskSheetUsr_ShareRt() {
                    pData = new[] { new GetTaskSheetUsrLstResult { RowID = result.RowID, wStatus = result.wStatus } },
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetTaskSheetUsr(_rt, ActionType.DELETE));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);

                    this.LoadFollowStaffCallback(await Task.Factory.StartNew(() => LoadFollowStaff(TaskSheetResult.RowID)));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), ex.Message));
            }
        }
        #endregion
        #endregion
    }
}