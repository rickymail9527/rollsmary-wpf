using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.OptionLst;
using GalaSoft.MvvmLight.Command;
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
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class ChangeCheckInDateLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChangeCheckInDateLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetHotelChangeCheckInListResult> __hotelChangeCheckInLst;
        public ObservableCollection<GetHotelChangeCheckInListResult> HotelChangeCheckInLst {
            get { return __hotelChangeCheckInLst; }
            set { Set(() => HotelChangeCheckInLst, ref __hotelChangeCheckInLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __paymentMethodLst;
        public ObservableCollection<Option> PaymentMethodLst {
            get { return __paymentMethodLst; }
            set { Set(() => PaymentMethodLst, ref __paymentMethodLst, value); }
        }

        private ObservableCollection<Option> __actionLst;
        public ObservableCollection<Option> ActionLst {
            get { return __actionLst; }
            set { Set(() => ActionLst, ref __actionLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editHotelChangeCheckInCommand;
        public ICommand EditHotelChangeCheckInCommand {
            get { return __editHotelChangeCheckInCommand ?? (__editHotelChangeCheckInCommand = new RelayCommand<GetHotelChangeCheckInListResult>(EditHotelChangeCheckIn)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetHotelChangeCheckInListResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ChangeCheckInDateLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CHANGECHECKINDATELST;
            ModuleTitle = "CHANGECHECKINDATELST";
            TitleName = Lang.typeCHANGECHECKINDATELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetHotelChangeCheckInListResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                CRM.Share.ShareService.GetHotelLstRp _hotelRp = null;
                ObservableCollection<Option> _paymentMethodLst = null;
                ObservableCollection<Option> _actionLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _hotelRp = this.LoadHotelData(),
                        () => _paymentMethodLst = LookupLst.Get("PAYMENT_TYPE_HOTEL", true, "", true),
                        () => _actionLst = LookupLst.Get("HOTEL_BOOKING_ACTION", true, "", false)
                    );
                });

                this.HotelLst = this.LoadHotelDataCallback(_hotelRp);
                this.PaymentMethodLst = _paymentMethodLst;
                this.ActionLst = _actionLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private CRM.Share.ShareService.GetHotelLstRp LoadHotelData() {
            return CRM.Share.Global.OptionLst.HotelLst.Get(false);
        }

        private ObservableCollection<Option> LoadHotelDataCallback(CRM.Share.ShareService.GetHotelLstRp _rp) {
            var _lst = new ObservableCollection<Option> { new Option { Key = "0", Title = string.Empty } };
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _lst.AddRange(_rp.wLst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString(), wDescr = result.wRegion }));
            }

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelChangeCheckInLst = new ObservableCollection<GetHotelChangeCheckInListResult>(list);
                    UcPagerVM.RecordCount = HotelChangeCheckInLst.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelChangeCheckInLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetHotelChangeCheckInListRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetHotelChangeCheckInListRt() {
                pRefNo = SearchPanelVM.wText1.IsNull(string.Empty),
                pOrderNo = SearchPanelVM.wText2.IsNull(string.Empty),
                pDebitAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn.IsNull(string.Empty),
                pStartDate = SearchPanelVM.UcDateTimePeriodVM.wFmDate?.Date,
                pEndDate = SearchPanelVM.UcDateTimePeriodVM.wToDate?.Date,
                pHotelRid = SearchPanelVM.SelectedAutoCompleteTB1?.Key.TryParse(default(long)),
                pPaymentMethod = SearchPanelVM.UcList2VM.Key.IsNull(string.Empty),
                pAction = SearchPanelVM.UcList1VM.Key.IsNull(string.Empty),
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelChangeCheckInList(_rt);
        }

        private GetHotelChangeCheckInListResult[] LoadDataCallback(GetHotelChangeCheckInListRp _rp) {
            GetHotelChangeCheckInListResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam.IsNull(string.Empty);
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("DebitAccount_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|DebitAccount|") == 0) {
                            list = list.OrderBy(s => s.wAgentCode_Display).ToArray();
                        } else if (_sort.IndexOf("|wName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wName|") == 0) {
                            list = list.OrderBy(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wBedType_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wBedType).ToArray();
                        } else if (_sort.IndexOf("|wBedType|") == 0) {
                            list = list.OrderBy(s => s.wBedType).ToArray();
                        } else if (_sort.IndexOf("|wRoomNo_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wRoomNo).ToArray();
                        } else if (_sort.IndexOf("|wRoomNo|") == 0) {
                            list = list.OrderBy(s => s.wRoomNo).ToArray();
                        } else if (_sort.IndexOf("|wReqStaff_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wReqStaff).ToArray();
                        } else if (_sort.IndexOf("|wReqStaff|") == 0) {
                            list = list.OrderBy(s => s.wReqStaff).ToArray();
                        } else if (_sort.IndexOf("|wAction_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wAction).ToArray();
                        } else if (_sort.IndexOf("|wAction|") == 0) {
                            list = list.OrderBy(s => s.wAction).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wAllotmentName).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentName|") == 0) {
                            list = list.OrderBy(s => s.wAllotmentName).ToArray();
                        } else if (_sort.IndexOf("|wNewStartDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wNewStartDate).ToArray();
                        } else if (_sort.IndexOf("|wNewStartDate|") == 0) {
                            list = list.OrderBy(s => s.wNewStartDate).ToArray();
                        } else if (_sort.IndexOf("|wNewEndDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wNewEndDate).ToArray();
                        } else if (_sort.IndexOf("|wNewEndDate|") == 0) {
                            list = list.OrderBy(s => s.wNewEndDate).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wOrderNo|") == 0) {
                            list = list.OrderBy(s => s.wOrderNo).ToArray();
                        } else if (_sort.IndexOf("|wPaymentMethod_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|wPaymentMethod|") == 0) {
                            list = list.OrderBy(s => s.wPaymentMethod).ToArray();
                        } else if (_sort.IndexOf("|wReqDepartment_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wReqDepartment).ToArray();
                        } else if (_sort.IndexOf("|wReqDepartment|") == 0) {
                            list = list.OrderBy(s => s.wReqDepartment).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wUpdDt).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                            list = list.OrderBy(s => s.wUpdDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditHotelChangeCheckIn(GetHotelChangeCheckInListResult result) {
            var _param = new ModelBase() {
                bRowID = result.wRoomBookingRid,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL
            };
            CreatePopup(typeof(ChangeCheckinDateDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void SendSMS(GetHotelChangeCheckInListResult result) {
            try {
                // Send SMS
                var _smsModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                // Assume Counter to get Key and Early Check In as Default Action

                // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                // wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX")
                string _action = result.wAction;
                if (_action != "C" && _action != "RF") {
                    if (result.wGetKeyMethod == "1") {       // Service Department Code
                        _smsModel.pExtNo = "SMS_CRM_HOTELCHANGE_COUNTERCOLLECTKEY_" + _action;
                    } else if (result.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                        _smsModel.pExtNo = "SMS_CRM_HOTELCHANGE_HOTELCOLLECTKEY_" + _action;
                    }

                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                        bData = _smsModel,
                        bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE,
                        bRowID = result.RowID,
                        bRefNo = "SMS_CRM_HOTELCHANGE"
                    }, true);
                } else {
                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                        bPageActionType = result.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
                        bRowID = result.wRoomBookingRid,
                        bRefNo = "SMS_CRM_ROOMBOOKING"
                    }, true);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Change Check In", e.Message));
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pVisibility = true,
                    pText_Text = Lang.wBookingRefNo,
                    pSeq = 1,
                    pParentPanel = ParentPanel.NormalPanel
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text2,
                    pVisibility = true,
                    pText_Text = Lang.wOrderNo,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.AgentCode,
                    pVisibility = true,
                    pAgentCode_Text = Lang.wDebitAgent,
                    pSeq = 3
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pDatePeriod_txtDatePeriod = Lang.wDate,
                    pVisibility = true,
                    pSeq = 4,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.AutoCompleteTextBox1,
                    pAutoComplete_Text = Lang.wHotel,
                    pVisibility = true,
                    pSeq = 5,
                    pParentPanel = ParentPanel.NormalPanel,
                    pAutoCompleteProvider = HotelLst.ToList()
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pUcList_ItemListName = Lang.wPaymentMethod,
                    pVisibility = true,
                    pSeq = 6,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PaymentMethodLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.UcList1,
                   pUcList_ItemListName = Lang.wAction,
                   pVisibility = true,
                   pSeq = 7,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = ActionLst.ToList(),
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            return _spvm;
        }
        #endregion
    }
}