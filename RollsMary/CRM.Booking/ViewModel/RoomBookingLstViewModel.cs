using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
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
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class RoomBookingLstViewModel : ViewModelBase {
        #region CLEANUP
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomBookingLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __callCustomer = ' ';
        private char? __hasClientGetKey = ' ';
        private char? __hasStaffGetKey = ' ';
        private char? __isCleaning = ' ';
        private char? __isConnectedRoom = ' ';
        private char? __isConsigned = ' ';
        private char? __isExtension = ' ';
        private char? __noteRemark = ' ';
        private char? __quickCollectKey = ' ';
        private char? __roomSMSSent = ' ';
        private char? __sameFloor = ' ';
        private char? __warmReminderSMS = ' ';
        private DateTime? __checkOutDtKey = DateTime.MinValue;
        private DateTime? __fromDtKey = DateTime.MinValue;
        private DateTime? __toDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        private string __assBookerTel = string.Empty;
        private string __confirmationNo = string.Empty;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __getKeyMethodKey = string.Empty;
        private string __getKeyPassCodeKey = string.Empty;
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private string __roomNoKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        //Search Panel Binding
        private DataList<Option> __followUpDeptCodeLst;

        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set {
                Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value);
            }
        }

        private DataList<Option> __getKeyLst;
        public DataList<Option> GetKeyLst {
            get { return __getKeyLst; }
            set {
                Set(() => GetKeyLst, ref __getKeyLst, value);
            }
        }

        private DataList<Option> __hintsLst;
        public DataList<Option> HintsLst {
            get { return __hintsLst; }
            set {
                Set(() => HintsLst, ref __hintsLst, value);
            }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private DataList<Option> __keyMethodLst;
        public DataList<Option> KeyMethodLst {
            get { return __keyMethodLst; }
            set {
                Set(() => KeyMethodLst, ref __keyMethodLst, value);
            }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set {
                Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value);
            }
        }

        private DataList<Option> __roomLst;
        public DataList<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        private ICommand __editRoomRoomBookingRecord;
        public ICommand editRoomRoomBookingRecord {
            get {
                if (__editRoomRoomBookingRecord == null) {
                    __editRoomRoomBookingRecord = new RelayCommand<object>((param) => EditRoomRoomBooking(param));
                }
                return __editRoomRoomBookingRecord;
            }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get {
                if (__sendSMS == null)
                    __sendSMS = new RelayCommand<object>((param) => SendSMS(param));

                return __sendSMS;
            }
        }

        private List<GetRoomBookingDetailsResult> __getRoomBookingLst;
        public List<GetRoomBookingDetailsResult> GetRoomBookingLst {
            get { return __getRoomBookingLst; }
            set { Set(() => GetRoomBookingLst, ref __getRoomBookingLst, value); }
        }

        private ObservableCollection<GetRoomBookingDetailsResult> __roomBookingDetailsResult;
        public ObservableCollection<GetRoomBookingDetailsResult> RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult; }
            set { Set(() => RoomBookingDetailsResult, ref __roomBookingDetailsResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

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

                    LoadServiceCounter();
                    LoadHotel();
                    LoadDepartment();
                    LoadRoom();
                    LoadKeyMethod();
                    LoadGetKey();
                    LoadHints();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRefNo",
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryRefNo
                        });

                    //Used by check-in & check-out
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromDt",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 2,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryStartDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCheckOutDt",
                            pControl = SearchControl.Date,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryEndDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList1,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRid",
                            pControl = SearchControl.UcList2,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst.ToList(),
                            pUcList_ItemListName = Lang.wHotel,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 6,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitAgentCodeIn",
                            pControl = SearchControl.AgentCode2,
                            pSeq = 7,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqDeptCode",
                            pControl = SearchControl.UcList3,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ReqDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryReqDepartment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFollowUpDeptCode",
                            pControl = SearchControl.UcList4,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pAssBookerTel",
                            pControl = SearchControl.Text2,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryAsstBookerTel
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRoomRid",
                            pControl = SearchControl.UcList5,
                            pSeq = 11,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RoomLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHotelRoomName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pOrderNo",
                            pControl = SearchControl.Text3,
                            pSeq = 12,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryOrderNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pConfirmationNo",
                            pControl = SearchControl.Text4,
                            pSeq = 13,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryConfirmationNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRoomNo",
                            pControl = SearchControl.Text5,
                            pSeq = 14,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryRoomNo
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pGetKeyPasscode",
                            pControl = SearchControl.Text7,
                            pSeq = 15,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryGetKeyPasscode
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pGetKeyMethod",
                            pControl = SearchControl.UcList6,
                            pSeq = 16,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = KeyMethodLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryGetKeyMethod,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHasStaffGetKey",
                            pControl = SearchControl.UcList7,
                            pSeq = 17,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = GetKeyLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHasStaffGetKey,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHasClientGetKey",
                            pControl = SearchControl.UcList8,
                            pSeq = 18,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = GetKeyLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHasClientGetKey,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pName = "pIsExtension",
                           pControl = SearchControl.UcList9,
                           pVisibility = true,
                           pSeq = 19,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = HintsLst.ToList(),
                           pUcList_ItemListName = Lang.txtQueryIsExtension,
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                           pUcList_ShowType = UcListShowType.ListBox
                       });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatusXML",
                            pControl = SearchControl.UcList10,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 20,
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
                            pControl = SearchControl.UcList11,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 21,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcAgentCodeVM.IsPopup = false;
                    __spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    __spvm.UcAgentCodeVM2.IsPopup = false;
                    __spvm.UcAgentCodeVM2.IsShowAgentRemark = false;
                }
                return __spvm;
            }
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        #region Custom Query
        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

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

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region PRIVATE FUNCTIONS
        private void EditRoomRoomBooking(object pRecord) {
            GetRoomBookingDetailsResult result = pRecord as GetRoomBookingDetailsResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
            GetFilterResult(false);
            LoadRoomDetails();
        }

        private void GetFilterResult(bool pIsInit) {
            __assBookerTel = null;
            __callCustomer = null;
            __checkOutDtKey = null;
            __confirmationNo = null;
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __followUpDeptCodeKey = null;
            __fromDtKey = null;
            __getKeyMethodKey = null;
            __getKeyPassCodeKey = null;
            __hasClientGetKey = null;
            __hasStaffGetKey = null;
            __hotelRidKey = null;
            __isCleaning = null;
            __isConnectedRoom = null;
            __isConsigned = null;
            __isExtension = null;
            __noteRemark = null;
            __orderNoKey = null;
            __quickCollectKey = null;
            __refNoKey = "";
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __roomNoKey = null;
            __roomRidKey = null;
            __roomSMSSent = null;
            __sameFloor = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __toDtKey = null;
            __warmReminderSMS = null;

            if (!pIsInit) {
                __refNoKey = __spvm.wText1;
                __assBookerTel = __spvm.wText2;
                __confirmationNo = __spvm.wText4;
                __debitAgentCodeInKey = __spvm.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = __spvm.UcList4VM.Key;
                __getKeyMethodKey = __spvm.UcList6VM.Key;
                __getKeyPassCodeKey = __spvm.wText7;
                __hasClientGetKey = Char.Parse(__spvm.UcList8VM.Key);
                __hasStaffGetKey = Char.Parse(__spvm.UcList7VM.Key);
                __hotelRidKey = long.Parse(__spvm.UcList2VM.Key);
                __orderNoKey = __spvm.wText3;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = __spvm.UcList3VM.Key;
                __roomNoKey = __spvm.wText5;
                __roomRidKey = long.Parse(__spvm.UcList5VM.Key);

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromDtKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null) {
                    if (__spvm.UcDateTimePeriodVM.wFmDate.Value.Date == __spvm.UcDateTimePeriodVM.wToDate.Value.Date)
                        __toDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
                    else
                        __toDtKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date;
                }

                if (__spvm.UcDateVM.wDate != null)
                    __checkOutDtKey = __spvm.UcDateVM.wDate.Value.Date;

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                __spvm.UcList10VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                __callCustomer = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wCallCustomer").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isCleaning = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wIsCleaning").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isConnectedRoom = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wIsConnectedRoom").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isConsigned = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wIsConsigned").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isExtension = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "IsExtension").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __noteRemark = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wNoteRemark").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __quickCollectKey = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wQuickCollectKey").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __roomSMSSent = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wRoomSMSSent").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __sameFloor = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wSameFloor").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __warmReminderSMS = __spvm.UcList9VM.ItemList.Where(obj => obj.Key == "wWarmReminderSMS").FirstOrDefault().IsSelected ? 'Y' : ' ';
            }
        }

        private void LoadDepartment() {
            try {
                DataList<Option> _departmentLst = new DataList<Option>();
                _departmentLst.Add(new Option { Title = string.Empty, Key = string.Empty });

                if (DepartmentLst.OptionsForRealDept != null && DepartmentLst.OptionsForRealDept.Count > 0) {
                    foreach (Option _result in DepartmentLst.OptionsForRealDept.ToList())
                        _departmentLst.Add(new Option { Title = _result.Key.Trim() + " - " + _result.Title.Trim(), Key = _result.Key.ToString() });
                }

                ReqDeptCodeLst = _departmentLst;
                FollowUpDeptCodeLst = _departmentLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadGetKey() {
            try {
                DataList<Option> _getKeyLst = new DataList<Option>();
                _getKeyLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _getKeyLst.Add(_result);
                }

                GetKeyLst = _getKeyLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadHints() {
            try {
                DataList<Option> _hintsLst = new DataList<Option>();

                if (CRMRoomHintsLst.Options != null && CRMRoomHintsLst.Options.Count() > 0) {
                    _hintsLst = new DataList<Option>(CRMRoomHintsLst.Options);
                }

                HintsLst = _hintsLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();
                _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelListRp _u = __repository.GetHotelList(new GetHotelListRt { pIsLoadBaseHotel = '0', bLangCd = LoginInfo.wUsrSysLang, pBookingRid = null, bPageNum = 1, bPageSize = int.MaxValue });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetHotelListResult _result in _u.wLst) {
                        _hotelLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                HotelLst = _hotelLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadKeyMethod() {
            try {
                DataList<Option> _keyMethodLst = new DataList<Option>(Helper.Utils.GetLookupList("GET_KEY_METHOD", true));

                KeyMethodLst = _keyMethodLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRoom() {
            try {
                DataList<Option> _roomLst = new DataList<Option>();
                _roomLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRoomRt _rt = new GetHotelRoomRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };

                GetHotelRoomRp _u = __repository.GetHotelRoom(_rt);
                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetHotelRoom_BookingResult _result in _u.wLst)
                        _roomLst.Add(new Option { Title = _result.wCode + " - " + _result.wName.Trim(), Key = _result.RowID.ToString() });
                }

                RoomLst = _roomLst;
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

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("ROOM_BOOKING_STATUS", false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList11VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList11VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList11VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetRoomBookingDetailsResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadRoomDetails(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList11VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList11VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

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
        #endregion Custom Query

        private void SendSMS(object pRecord) {
            try {
                GetRoomBookingDetailsResult result = pRecord as GetRoomBookingDetailsResult;

                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = result.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
                    bRowID = result.RowID,
                    bRefNo = "SMS_CRM_ROOMBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion PRIVATE FUNCTIONS

        #region OVERRIDE FUNCTIONS
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList11VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList11VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetRoomBookingDetailsResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadRoomDetails();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetRoomBookingDetailsResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadRoomDetails();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            //LoadRoomDetails(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMBOOKINGLST;
            ModuleTitle = "ROOMBOOKINGLST";
            TitleName = Lang.typeROOMBOOKINGLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region CONSTRUCTOR
        public RoomBookingLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            GetRoomBookingLst = new List<GetRoomBookingDetailsResult>();
        }
        #endregion CONSTRUCTOR

        #region ASYNC CALLS
        private async void LoadRoomDetails() {
            this.IsBusy = true;

            var list = await this.LoadRoomDetails(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                string _sort = __UcPagerVM.SortParam ?? "";
                if (!string.IsNullOrEmpty(_sort)) {
                    if (_sort.IndexOf("|wwDayOfStay_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wDayOfStay).ToArray();
                    } else if (_sort.IndexOf("|wDayOfStay|") == 0) {
                        list = list.OrderBy(s => s.wDayOfStay).ToArray();
                    } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wStartDate).ToArray();
                    } else if (_sort.IndexOf("|wStartDate|") == 0) {
                        list = list.OrderBy(s => s.wStartDate).ToArray();
                    } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wStatus).ToArray();
                    } else if (_sort.IndexOf("|wStatus|") == 0) {
                        list = list.OrderBy(s => s.wStatus).ToArray();
                    } else if (_sort.IndexOf("|wBedType_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wBedType).ToArray();
                    } else if (_sort.IndexOf("|wBedType|") == 0) {
                        list = list.OrderBy(s => s.wBedType).ToArray();
                    } else if (_sort.IndexOf("|wCrtDt_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                    } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                        list = list.OrderBy(s => s.wCrtDt).ToArray();
                    }
                }
                RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingDetailsResult>(list);
                __UcPagerVM.RecordCount = RoomBookingDetailsResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (RoomBookingDetailsResult != null)
                    RoomBookingDetailsResult.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetRoomBookingDetailsResult[]> LoadRoomDetails(int pageNum, int pageSize) {
            GetRoomBookingDetailsRt request = new GetRoomBookingDetailsRt() {
                pOrderNo = __orderNoKey,
                pFromDt = __fromDtKey,
                pToDt = __toDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pHotelRid = __hotelRidKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pAssBookerTel = __assBookerTel,
                pRoomRid = __roomRidKey,
                pRoomNo = __roomNoKey,
                pGetKeyMethod = __getKeyMethodKey,
                pHasClientGetKey = __hasClientGetKey,
                pGetKeyPasscode = __getKeyPassCodeKey,
                pCheckOutDt = __checkOutDtKey,
                pHotelBookingRID = null,
                pRoomBookingRID = null,
                pTravelPkgRid = null,
                pRefNo = __refNoKey,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pConfirmationNo = __confirmationNo,
                pIsExtension = __isExtension,
                pIsConsigned = __isConsigned,
                pCallCustomer = __callCustomer,
                pQuickCollectKey = __quickCollectKey,
                pIsCleaning = __isCleaning,
                pNoteRemark = __noteRemark,
                pWarmReminderSMS = __warmReminderSMS,
                pIsConnectedRoom = __isConnectedRoom,
                pRoomSMSSent = __roomSMSSent,
                pSameFloor = __sameFloor,
                pHasStaffGetKey = __hasStaffGetKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetRoomBookingDetailsAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        RollsMary.Share.Helper.Converters.CRMRoomHintsConverter _converter = new RollsMary.Share.Helper.Converters.CRMRoomHintsConverter();
                        response.wLst.Foreach(x => {
                            x.wHotelRoomCodeAndName = x.wHotelRoomCode + x.wHotelRoomName;
                            x.wHints = _converter.Convert(x.wIsExtension, null, "IsExtension", null).ToString() +
                              _converter.Convert(x.wIsConsigned, null, "wIsConsigned", null).ToString() +
                              _converter.Convert(x.wCallCustomer, null, "wCallCustomer", null).ToString() +
                              _converter.Convert(x.wQuickCollectKey, null, "wQuickCollectKey", null).ToString() +
                              _converter.Convert(x.wIsCleaning, null, "wIsCleaning", null).ToString() +
                              _converter.Convert(x.wNoteRemark, null, "wNoteRemark", null).ToString() +
                              _converter.Convert(x.wWarmReminderSMS, null, "wWarmReminderSMS", null).ToString() +
                              _converter.Convert(x.wIsConnectedRoom, null, "wIsConnectedRoom", null).ToString() +
                              _converter.Convert(x.wRoomSMSSent, null, "wRoomSMSSent", null).ToString() +
                              _converter.Convert(x.wSameFloor, null, "wSameFloor", null).ToString();
                        });
                        return response.wLst;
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

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadRoomDetails(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetRoomBookingDetailsResult>(pListView as ListView, list);
            }

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region EVENTS
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadRoomDetails();
                    break;
            }
        }
        #endregion EVENTS
    }
}