using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.View;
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
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class HotelBookingRequestLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingRequestLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __isAgentHotelKey = ' ';
        private char? __isRejectedKey = ' ';
        private DateTime? __crtDtKey;
        private DateTime? __fromStartDateKey = DateTime.MinValue;
        private DateTime? __startDateKey;
        private DateTime? __toStartDateKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private Int32? __numberOfRoomKey = 0;
        private List<MultipleSelection<long>> __reqCounterRidXMLKeys;
        private List<MultipleSelection<string>> __statusXMLKeys;
        private string __hotelRequestKey = string.Empty;
        private string __regionKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __taskTypeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private bool _isAllSelected;
        public bool IsAllSelected {
            get { return this._isAllSelected; }
            set {
                Set(() => IsAllSelected, ref _isAllSelected, value);
                RaisePropertyChanged("IsAllSelected");
            }
        }

        private DataList<Option> __hotelRequestLst;
        public DataList<Option> HotelRequestLst {
            get { return __hotelRequestLst; }
            set {
                Set(() => HotelRequestLst, ref __hotelRequestLst, value);
            }
        }

        private DataList<Option> __isAgentHotelLst;
        public DataList<Option> IsAgentHotelLst {
            get { return __isAgentHotelLst; }
            set {
                Set(() => IsAgentHotelLst, ref __isAgentHotelLst, value);
            }
        }

        private DataList<Option> __isRejctedLst;
        public DataList<Option> IsRejectedLst {
            get { return __isRejctedLst; }
            set {
                Set(() => IsRejectedLst, ref __isRejctedLst, value);
            }
        }

        private DataList<Option> __regionLst;
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private DataList<Option> __reqCounterLst;
        public DataList<Option> ReqCounterLst {
            get { return __reqCounterLst; }
            set {
                Set(() => ReqCounterLst, ref __reqCounterLst, value);
            }
        }

        private ICommand __acceptCommand;
        public ICommand acceptCommand {
            get {
                if (__acceptCommand == null) {
                    __acceptCommand = new RelayCommand<object>((param) => AcceptCommand(param));
                }
                return __acceptCommand;
            }
        }

        private ICommand __assignRoomData;
        public ICommand assignRoomData {
            get {
                if (__assignRoomData == null) {
                    __assignRoomData = new RelayCommand<object>((param) => AssignRoomData(param));
                }
                return __assignRoomData;
            }
        }

        private ICommand __editHotelBookingRequest;
        public ICommand editHotelBookingRequest {
            get {
                if (__editHotelBookingRequest == null) {
                    __editHotelBookingRequest = new RelayCommand<object>((param) => EditHotelBookingRequest(param));
                }
                return __editHotelBookingRequest;
            }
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

        private ICommand _isSelect;
        public ICommand isSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }
        }

        private ICommand _rejectCommand;
        public ICommand RejectCommand {
            get { return _rejectCommand ?? (_rejectCommand = new RelayCommand<object>((param) => RejectAssignRoom(param))); }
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

        private List<GetHotelBookingRequestResult> __getHotelBookingRequestLst;
        public List<GetHotelBookingRequestResult> GetHotelBookingRequestLst {
            get { return __getHotelBookingRequestLst; }
            set { Set(() => GetHotelBookingRequestLst, ref __getHotelBookingRequestLst, value); }
        }

        private ObservableCollection<GetHotelBookingRequestResult> __hotelBookingRequestResultData;
        public ObservableCollection<GetHotelBookingRequestResult> HotelBookingRequestResultData {
            get { return __hotelBookingRequestResultData; }
            set { Set(() => HotelBookingRequestResultData, ref __hotelBookingRequestResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __taskTypeLst;
        public ObservableCollection<Option> TaskTypeLst {
            get { return this.__taskTypeLst; }
            set {
                Set(() => TaskTypeLst, ref __taskTypeLst, value);
                RaisePropertyChanged("TaskTypeLst");
            }
        }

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

                    LoadReqCounter();
                    LoadRegion();
                    LoadYesOrNo();
                    LoadHotelRequest();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pCrtDt",
                            pControl = SearchControl.Date,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryCrtDt,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqCounterRidXML",
                            pControl = SearchControl.UcList1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ReqCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRequestedServiceCounter,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pReqAgentCodeIn",
                            pControl = SearchControl.AgentCode,
                            pSeq = 3,
                            pVisibility = true,
                            pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRegion",
                            pControl = SearchControl.UcList2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RegionLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryRegion,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsRejected",
                            pControl = SearchControl.UcList3,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsRejectedLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsRejected,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRequest",
                            pControl = SearchControl.UcList4,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelRequestLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHotelRequest,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pNumberOfRoom",
                            pControl = SearchControl.Text1,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtQueryNumberOfRoom
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStartDate",
                            pControl = SearchControl.Date2,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.txtQueryFromStartDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pFromStartDate",
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 9,
                            pVisibility = true,
                            pDatePeriod_txtDatePeriod = Lang.txtQueryStartDate,
                            pDatePeriod_IsShowDateShift = false,
                            pDatePeriod_IsShowTime = false
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pIsAgentHotel",
                            pControl = SearchControl.UcList5,
                            pSeq = 10,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = IsAgentHotelLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryIsAgentHotel,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList6,
                            pUcList_ItemListName = Lang.wTaskType,
                            pVisibility = true,
                            pSeq = 11,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TaskTypeLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pStatusXML",
                            pControl = SearchControl.UcList7,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 12,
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
                            pControl = SearchControl.UcList8,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 13,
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
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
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

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region CONSTRUCTOR
        public HotelBookingRequestLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            GetHotelBookingRequestLst = new List<GetHotelBookingRequestResult>();
        }
        #endregion CONSTRUCTOR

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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList8VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList8VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult));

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

            LoadHotelData();
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELREQUESTDTL };
            CreatePopup(typeof(HotelRequestDtlView), "", _param, true, ActionType.INSERT);
            LoadHotelData();
            base.Run_AddCommand();

            LoadHotelData();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            LoadHotelData();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            __UcPagerVM.PageNum = 1;
            //LoadHotelData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELREQUESTLST;
            ModuleTitle = "HOTELREQUESTLST";
            TitleName = Lang.typeHOTELREQUESTLST_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        private async void LoadHotelData() {
            this.IsBusy = true;

            var list = await this.LoadHotelData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                string _sort = __UcPagerVM.SortParam ?? "";
                if (!string.IsNullOrEmpty(_sort)) {
                    if (_sort.IndexOf("|wRequestNo_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wRequestNo).ToArray();
                    } else if (_sort.IndexOf("|wRequestNo|") == 0) {
                        list = list.OrderBy(s => s.wRequestNo).ToArray();
                    } else if (_sort.IndexOf("|wRegion_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wRegion).ToArray();
                    } else if (_sort.IndexOf("|wRegion|") == 0) {
                        list = list.OrderBy(s => s.wRegion).ToArray();
                    } else if (_sort.IndexOf("|wNumberOfRoom_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wNumberOfRoom).ToArray();
                    } else if (_sort.IndexOf("|wNumberOfRoom|") == 0) {
                        list = list.OrderBy(s => s.wNumberOfRoom).ToArray();
                    } else if (_sort.IndexOf("|wwDayOfStay_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wDayOfStay).ToArray();
                    } else if (_sort.IndexOf("|wDayOfStay|") == 0) {
                        list = list.OrderBy(s => s.wDayOfStay).ToArray();
                    } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wStartDate).ToArray();
                    } else if (_sort.IndexOf("|wStartDate|") == 0) {
                        list = list.OrderBy(s => s.wStartDate).ToArray();
                    } else if (_sort.IndexOf("wEndDate_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wEndDate).ToArray();
                    } else if (_sort.IndexOf("|wEndDate|") == 0) {
                        list = list.OrderBy(s => s.wEndDate).ToArray();
                    } else
                    if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wStatus).ToArray();
                    } else if (_sort.IndexOf("|wStatus|") == 0) {
                        list = list.OrderBy(s => s.wStatus).ToArray();
                    } else if (_sort.IndexOf("|wIsAgentHotel_DESC|") == 0) {
                        list = list.OrderByDescending(s => s.wIsAgentHotel).ToArray();
                    } else if (_sort.IndexOf("|wIsAgentHotel|") == 0) {
                        list = list.OrderBy(s => s.wIsAgentHotel).ToArray();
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
                HotelBookingRequestResultData = new ObservableCollection<GetHotelBookingRequestResult>(list);
                __UcPagerVM.RecordCount = HotelBookingRequestResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (HotelBookingRequestResultData != null)
                    HotelBookingRequestResultData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetHotelBookingRequestResult[]> LoadHotelData(int pageNum, int pageSize) {
            GetHotelBookingRequestDtlRt request = new GetHotelBookingRequestDtlRt() {
                pCrtDt = __crtDtKey,
                pReqCounterRidXML = __reqCounterRidXMLKeys.ToArray(),
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pRegion = __regionKey,
                pIsRejected = __isRejectedKey,
                pHotelRequest = __hotelRequestKey,
                pNumberOfRoom = __numberOfRoomKey,
                pStartDate = __startDateKey,
                pFromStartDate = __fromStartDateKey,
                pToStartDate = __toStartDateKey,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pIsAgentHotel = __isAgentHotelKey,
                pStatusXML = __statusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                pTaskType = __taskTypeKey,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetHotelBookingRequestDtlAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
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

        private async void RejectAssignRoom(object pRecord) {
            if (GetHotelBookingRequestLst?.Any(x => x.wIsSelected == true) == true) {
                var request = new GetHotelRequestDtlLstRt {
                    pHotelRequestRids = string.Join(",", GetHotelBookingRequestLst.Select(item => item.RowID)),
                    bLangCd = LoginInfo.wUsrSysLang
                };
                //獲取選中查詢的所有查詢結果
                var result = await Task.Factory.StartNew(() => this.__repository.GetHotelRequestDtlLst(request));
                if (result.msg != "OK") {
                    ShowMessage(DialogType.Error, result.msg);
                } else {
                    var lst = new List<Share.ShareService.GetTaskSheetResult>();
                    if (result.wLst?.Any() == true) {
                        lst.AddRange(result.wLst.Where(item => item.wServiceCounter == LoginInfo.wServiceCounterRid).Select(item => new Share.ShareService.GetTaskSheetResult {
                            wRelatedRid = item.RowID,
                            wRelatedType = "eHotelRequestDtl",
                            wRelateAgentCodeIn = GetHotelBookingRequestLst.FirstOrDefault(x => x.RowID == item.wHotelRequestRid)?.wAgentCodeIn
                        }));
                    }
                    ModelBase _param = new ModelBase() {
                        bRowID = LoginInfo.wUserRid ?? 0,
                        bActionType = ActionType.INSERT,
                        bData = lst,
                        bPageActionType = "eHotelRequestDtl",
                        bType = "Lst"
                    };
                    CreatePopup(typeof(TaskSheetDtlView), "", _param, true, ActionType.INSERT);
                    if (_param != null && _param.bType == "1") {
                        //if (MessageBox.Show(Lang.wRejectSelection, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                        int invalidRecordCounter = 0;
                        if (GetHotelBookingRequestLst.Count > 0) {
                            StringBuilder _hotelRids = new StringBuilder();

                            ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt();
                            rt.pResult = new ActionHotelRequestResult();
                            List<SetHotelBookingRequestDtlResult> setHotelBookingRequestDtlResultList = new List<SetHotelBookingRequestDtlResult>();
                            List<string> requestRefNoLst = new List<string>();
                            foreach (var hotelRequestDtl in GetHotelBookingRequestLst.Where(x => x.wIsSelected == true && x.wIsEligibleForReject == true)) {
                                SetHotelBookingRequestDtlResult currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                    //拒絕登錄場館下的所有酒店派房，不需要傳RowID，通過wServiceCounterRid + wHotelRequestRid 全部拒絕
                                    //RowID = hotelRequestDtl.wRequestRID,
                                    wHotelRequestRid = hotelRequestDtl.RowID,
                                    wIsReject = 'Y',
                                    wUpdBy = base.UpdateUserRid ?? 0,
                                    wUpdDt = DateTime.Now,
                                };

                                bool _isLocked = CheckIsLockEnabled(hotelRequestDtl.RowID);
                                mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
                                string serviceCounterId = _item.wValue;

                                var isLoginAsCentralServiceCounter = (LoginInfo.wServiceCounterRid.ToString() == serviceCounterId) ? true : false;
                                //Central service counter can reject any of the request.
                                if (isLoginAsCentralServiceCounter) {
                                    setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                } else {
                                    //Check whether hotel exists for login service counter:
                                    GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                                        pHotelRequestId = hotelRequestDtl.RowID,
                                        bPageSize = int.MaxValue
                                    };
                                    GetAssignedHotelBookingDetailsRp _u = __repository.GetAssignedHotelBookingDetails(_rt);
                                    ObservableCollection<GetAssignedHotelBookingDetailsResult> AssignedHotelBookingDetails = null;
                                    if (_u.msg == "OK") {
                                        if (_u.wRecordCount > 0) {
                                            GetAssignedHotelBookingDetailsResult[] _lst = _u.wLst;
                                            AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_lst);
                                        }
                                    }

                                    var isHotelAvailableForSC = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid).Count();
                                    //var approvedQuantity = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid && x.QtyApproved > 0).Count();
                                    if (_isLocked || isHotelAvailableForSC == 0) {
                                        requestRefNoLst.Add(hotelRequestDtl.wRequestNo);
                                        invalidRecordCounter++;
                                    } else {
                                        setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                    }
                                }
                            }

                            if (invalidRecordCounter > 0) {
                                ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarningForReject + "(" + string.Join(",", requestRefNoLst) + ")");
                            }

                            SetHotelBookingRequestResult setHotelBookingRequestResult = new SetHotelBookingRequestResult() {
                                RowID = 0,
                                wHotelCodeSCV = string.Empty,
                                wApprovalAgentCodeIn = string.Empty,
                                wAssBookerTel = string.Empty,
                                wAsstBooker = string.Empty,
                                wBedType = string.Empty,
                                wCrtBy = 0,
                                wCrtDt = DateTime.Now,
                                wDayOfStay = 0,
                                wDebitAgentCodeIn = string.Empty,
                                wDebitCounterRid = 0,
                                wDebitCustomerRid = 0,
                                wEndDate = DateTime.Now,
                                wIsAgentHotel = 'N',
                                //wIsLock = 'N',
                                wLockCounterRid = 0,
                                wNumberOfRoom = 0,
                                wRegion = string.Empty,
                                wRemark = string.Empty,
                                wReqAgentCodeIn = string.Empty,
                                wReqCounterRid = 0,
                                wReqCustomerRid = 0,
                                wReqDepartment = string.Empty,
                                wRequestNo = string.Empty,
                                wReqUserRid = 0,
                                //wSeqNo = 0,
                                wStartDate = DateTime.Now,
                                wStatus = string.Empty,
                                wUpdBy = 0,
                                wUpdDt = DateTime.Now,
                                wCounterRid = LoginInfo.wServiceCounterRid
                            };
                            rt.pResult.pSetHotelBookingRequestResult = setHotelBookingRequestResult;
                            rt.pResult.pSetHotelBookingRequestDtlResult = setHotelBookingRequestDtlResultList.ToArray<SetHotelBookingRequestDtlResult>();
                            rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                            rt.bMainCompNo = LoginInfo.wCompMainNo;
                            __repository.ActionHotelBookingRequest(rt, ActionType.DELETE);

                            LoadHotelData();
                            GetHotelBookingRequestLst = new List<GetHotelBookingRequestResult>();
                            invalidRecordCounter = 0;
                            IsAllSelected = false;
                        }
                    }
                }
            } else
                MessageBox.Show(Lang.statusPlsSelect, Lang.global_btnSelect, MessageBoxButton.OK);
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadHotelData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetHotelBookingRequestResult>(pListView as ListView, list);
            }
            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region EVENTS
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadHotelData();
                    break;
            }
        }
        #endregion EVENTS

        #region PRIVATE FUNCTIONS
        private void AcceptCommand(object pRecord) {
            if (GetHotelBookingRequestLst.Where(x => x.wIsSelected == true) != null && GetHotelBookingRequestLst.Where(x => x.wIsSelected == true).Count() > 0) {
                if (MessageBox.Show(Lang.wAcceptSelection, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                    int invalidRecordCounter = 0;
                    if (GetHotelBookingRequestLst.Count > 0) {
                        StringBuilder _hotelRids = new StringBuilder();
                        ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt();
                        rt.pResult = new ActionHotelRequestResult();
                        List<SetHotelBookingRequestDtlResult> setHotelBookingRequestDtlResultList = new List<SetHotelBookingRequestDtlResult>();
                        List<string> requestRefNoLst = new List<string>();
                        foreach (var hotelRequestDtl in GetHotelBookingRequestLst.Where(x => x.wIsSelected == true && x.wIsEligibleForReject == true)) {
                            SetHotelBookingRequestDtlResult currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                //RowID = hotelRequestDtl.wRequestRID.GetValueOrDefault(-1),
                                //RowID = hotelRequestDtl.wRequestRID,
                                wHotelRequestRid = hotelRequestDtl.RowID,
                                wIsReject = 'N',
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = DateTime.Now,
                            };

                            bool _isLocked = CheckIsLockEnabled(hotelRequestDtl.RowID);
                            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
                            string serviceCounterId = _item.wValue;

                            var isLoginAsCentralServiceCounter = (LoginInfo.wServiceCounterRid.ToString() == serviceCounterId) ? true : false;
                            //Central service counter can reject any of the request.
                            if (isLoginAsCentralServiceCounter) {
                                setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                            } else {
                                //Check whether hotel exists for login service counter:
                                GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                                    pHotelRequestId = hotelRequestDtl.RowID,
                                    bPageSize = int.MaxValue
                                };
                                GetAssignedHotelBookingDetailsRp _u = __repository.GetAssignedHotelBookingDetails(_rt);
                                ObservableCollection<GetAssignedHotelBookingDetailsResult> AssignedHotelBookingDetails = null;
                                if (_u.msg == "OK") {
                                    if (_u.wRecordCount > 0) {
                                        GetAssignedHotelBookingDetailsResult[] _lst = _u.wLst;
                                        AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_lst);
                                    }
                                }

                                var isHotelAvailableForSC = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid).Count();
                                //var approvedQuantity = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid && x.QtyApproved > 0).Count();
                                if (_isLocked || isHotelAvailableForSC == 0) {
                                    requestRefNoLst.Add(hotelRequestDtl.wRequestNo);
                                    invalidRecordCounter++;
                                } else {
                                    setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                }
                            }
                        }
                        if (invalidRecordCounter > 0) {
                            ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarningForAccept + "(" + string.Join(",", requestRefNoLst) + ")");
                        }

                        SetHotelBookingRequestResult setHotelBookingRequestResult = new SetHotelBookingRequestResult() {
                            RowID = 0,
                            wHotelCodeSCV = string.Empty,
                            wApprovalAgentCodeIn = string.Empty,
                            wAssBookerTel = string.Empty,
                            wAsstBooker = string.Empty,
                            wBedType = string.Empty,
                            wCrtBy = 0,
                            wCrtDt = DateTime.Now,
                            wDayOfStay = 0,
                            wDebitAgentCodeIn = string.Empty,
                            wDebitCounterRid = 0,
                            wDebitCustomerRid = 0,
                            wEndDate = DateTime.Now,
                            wIsAgentHotel = 'N',
                            //wIsLock = 'N',
                            wLockCounterRid = 0,
                            wNumberOfRoom = 0,
                            wRegion = string.Empty,
                            wRemark = string.Empty,
                            wReqAgentCodeIn = string.Empty,
                            wReqCounterRid = 0,
                            wReqCustomerRid = 0,
                            wReqDepartment = string.Empty,
                            wRequestNo = string.Empty,
                            wReqUserRid = 0,
                            //wSeqNo = 0,
                            wStartDate = DateTime.Now,
                            wStatus = string.Empty,
                            wUpdBy = 0,
                            wUpdDt = DateTime.Now,
                            wCounterRid = LoginInfo.wServiceCounterRid
                        };
                        rt.pResult.pSetHotelBookingRequestResult = setHotelBookingRequestResult;
                        rt.pResult.pSetHotelBookingRequestDtlResult = setHotelBookingRequestDtlResultList.ToArray<SetHotelBookingRequestDtlResult>();
                        rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                        rt.bMainCompNo = LoginInfo.wCompMainNo;
                        __repository.ActionHotelBookingRequest(rt, ActionType.DELETE);

                        LoadHotelData();
                        GetHotelBookingRequestLst = new List<GetHotelBookingRequestResult>();
                        invalidRecordCounter = 0;
                        IsAllSelected = false;
                    }
                }
            } else {
                MessageBox.Show(Lang.statusPlsSelect, Lang.global_btnSelect, MessageBoxButton.OK);
            }
        }

        private void AssignRoomData(object pRecord) {
            GetHotelBookingRequestResult result = pRecord as GetHotelBookingRequestResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTLST };
            CreatePopup(typeof(HotelBookingRequestAssignView), "", _param, true, ActionType.UPDATE);
            LoadHotelData();
        }

        private bool CheckIsLockEnabled(long hotelRequestId) {
            GetLockServiceCounterForHotelRequestRt _rt = new GetLockServiceCounterForHotelRequestRt() {
                wHotelRequestRid = hotelRequestId,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue
            };
            GetLockServiceCounterForHotelRequestRp _u = __repository.GetLockServiceCounterForHotelRequest(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    return (_u.wLst[0].wLockCounterRid != 0 && _u.wLst[0].wLockCounterRid != LoginInfo.wServiceCounterRid);
                    //return (_u.wLst[0].wLockCounterRid != 0);
                }
            }
            return false;
        }

        private void EditData(object pRecord) {
            GetHotelBookingRequestResult result = pRecord as GetHotelBookingRequestResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTLST };
            CreatePopup(typeof(HotelRequestDtlView), "", _param, true, ActionType.UPDATE);
            LoadHotelData();
        }

        private void EditHotelBookingRequest(object pRecord) {
        }

        private void GetFilterResult(bool pIsInit) {
            __crtDtKey = null;
            __fromStartDateKey = null;
            __hotelRequestKey = null;
            __isAgentHotelKey = null;
            __isRejectedKey = null;
            __numberOfRoomKey = null;
            __regionKey = null;
            __reqAgentCodeInKey = null;
            __reqCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __startDateKey = null;
            __statusXMLKeys = new List<MultipleSelection<string>>();
            __taskTypeKey = null;
            __toStartDateKey = null;

            if (!pIsInit) {
                int _val;
                __reqAgentCodeInKey = __spvm.UcAgentCodeVM.wAgentCodeIn;
                __regionKey = __spvm.UcList2VM.Key;
                __isAgentHotelKey = Char.Parse(__spvm.UcList5VM.Key);
                __isRejectedKey = Char.Parse(__spvm.UcList3VM.Key);
                __taskTypeKey = __spvm.UcList6VM.Key;

                if (__spvm.UcDateVM.wDate != null)
                    __crtDtKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wFmDate != null)
                    __fromStartDateKey = __spvm.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (__spvm.UcDateTimePeriodVM.wToDate != null) {
                    if (__spvm.UcDateTimePeriodVM.wFmDate.Value.Date == __spvm.UcDateTimePeriodVM.wToDate.Value.Date)
                        __toStartDateKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
                    else
                        __toStartDateKey = __spvm.UcDateTimePeriodVM.wToDate.Value.Date;
                }

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __reqCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                if (!string.IsNullOrEmpty(__spvm.UcList4VM.Key))
                    __hotelRequestKey = __spvm.UcList4VM.Key + ",";

                if (Int32.TryParse(__spvm.wText1, out _val))
                    __numberOfRoomKey = _val;

                if (__spvm.UcDate2VM.wDate != null)
                    __startDateKey = __spvm.UcDate2VM.wDate.Value.Date;

                __spvm.UcList7VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __statusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }

        private void LoadHotelRequest() {
            try {
                DataList<Option> _hotelRequestLst = new DataList<Option>();
                _hotelRequestLst.Add(new Option { Title = string.Empty, Key = string.Empty });
                GetHotelListRp _u = __repository.GetHotelList(new GetHotelListRt { pIsLoadBaseHotel = '0', bLangCd = LoginInfo.wUsrSysLang, pBookingRid = null, bPageNum = 1, bPageSize = int.MaxValue });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetHotelListResult _result in _u.wLst) {
                        if (_result.wIsBase == '1')
                            _hotelRequestLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.wCode });
                    }
                }

                HotelRequestLst = _hotelRequestLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRegion() {
            try {
                DataList<Option> _regionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", true, true));

                RegionLst = _regionLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadReqCounter() {
            try {
                DataList<Option> _reqCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _reqCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ReqCounterLst = _reqCounterLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false);
                TaskTypeLst = Helper.Utils.GetLookupList("HOTEL_REQUEST_TASK_TYPE");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadYesOrNo() {
            try {
                DataList<Option> _yesOrNotLst = new DataList<Option>();
                _yesOrNotLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _yesOrNotLst.Add(_result);
                }

                IsRejectedLst = _yesOrNotLst;
                IsAgentHotelLst = _yesOrNotLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void SelectAllCommand(object pRecord) {
            if (IsAllSelected) {
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == true).ToList().ForEach(x => x.wIsSelected = true);
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == false).ToList().ForEach(x => x.wIsSelected = false);
                IsAllSelected = true;
                GetHotelBookingRequestLst = HotelBookingRequestResultData.ToList();
            } else {
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == true).ToList().ForEach(x => x.wIsSelected = false);
                IsAllSelected = false;
                GetHotelBookingRequestLst.Clear();
            }
        }

        #region Custom Query
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList8VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList8VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList8VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                __UcPagerVM.PageNum = 1;
                //LoadHotelData(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList8VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList8VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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

        private void SelectedData(object pRecord) {
            GetHotelBookingRequestResult result = (GetHotelBookingRequestResult)pRecord;
            if (GetHotelBookingRequestLst.Contains(result) == false) {
                GetHotelBookingRequestLst.Add(result);
            } else if (GetHotelBookingRequestLst.Contains(result) == true) {
                GetHotelBookingRequestLst.Remove(result);
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}