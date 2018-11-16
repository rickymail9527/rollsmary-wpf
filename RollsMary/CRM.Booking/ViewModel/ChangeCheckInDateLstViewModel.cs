using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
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
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    internal class ChangeCheckInDateLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _ucPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChangeCheckInDateLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        #endregion PRIVATE VARIABLES

        #region CONSTRUCTOR
        public ChangeCheckInDateLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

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
                    __ucPagerVM = new UcPagerViewModel {
                        PageSize = 100,
                        PageNum = 1
                    };
                    __ucPagerVM.PropertyChanged += _ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetHotelChangeCheckInListResult> __hotelChangeCheckInDateData;
        public ObservableCollection<GetHotelChangeCheckInListResult> HotelChangeCheckInDateData {
            get { return __hotelChangeCheckInDateData; }
            set { Set(() => HotelChangeCheckInDateData, ref __hotelChangeCheckInDateData, value); }
        }

        private ObservableCollection<Option> __actionList;
        public ObservableCollection<Option> ActionList {
            get { return __actionList; }
            set { Set(() => ActionList, ref __actionList, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editDetail;
        public ICommand EditDetail {
            get { return __editDetail ?? (__editDetail = new RelayCommand<object>((param) => EditDetails(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHANGECHECKINDATELST;
            ModuleTitle = "CHANGECHECKINDATELST";
            TitleName = Lang.typeCHANGECHECKINDATELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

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
            SearchPanelVM?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENTS
        private async void _ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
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

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            this.ActionList = await Task.Factory.StartNew(() => Helper.Utils.GetLookupList("HOTEL_BOOKING_ACTION", true, false));
            this.SearchPanelVM = this.GetSearchPanelVM();
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelChangeCheckInDateData = new ObservableCollection<GetHotelChangeCheckInListResult>(list);
                    UcPagerVM.RecordCount = HotelChangeCheckInDateData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelChangeCheckInDateData?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private GetHotelChangeCheckInListRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetHotelChangeCheckInListRt() {
                pAction = string.IsNullOrWhiteSpace(SearchPanelVM.UcList1VM.Key) ? "" : SearchPanelVM.UcList1VM.Key,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelChangeCheckInList(_rt);
        }

        private GetHotelChangeCheckInListResult[] LoadDataCallback(GetHotelChangeCheckInListRp _rp) {
            GetHotelChangeCheckInListResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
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
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = this.LoadDataCallback(await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue)));
            if (list?.Length > 0)
                ExportToExcel.ExportFromListView<GetHotelChangeCheckInListResult>(pListView as ListView, list);

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private async void EditDetails(object pRecord) {
            GetHotelChangeCheckInListResult result = pRecord as GetHotelChangeCheckInListResult;
            ModelBase _param = new ModelBase() { bRowID = result.wRoomBookingRid, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CHANGECHECKINDATEDTL };
            CreatePopup(typeof(ChangeCheckinDateDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void SendSMS(object pRecord) {
            try {
                GetHotelChangeCheckInListResult result = pRecord as GetHotelChangeCheckInListResult;
                // Send SMS
                RollsMary.Share.Models.SMS.SetSMSPreviewModel _smsPreviewModel = new RollsMary.Share.Models.SMS.SetSMSPreviewModel();
                // Assume Counter to get Key and Early Check In as Default Action

                // SMS ==> Early Check -in, Early Check-out, Late Check-in and Extend
                // wAction == "ECI" || wAction == "ECO" || wAction == "LC" || wAction == "EX")

                string _action = string.Empty;
                _action = result.wAction;

                if (_action != "C" && _action != "RF") {
                    if (result.wGetKeyMethod == "1") {       // Service Department Code
                        _smsPreviewModel.pExtNo = "SMS_CRM_HOTELCHANGE_COUNTERCOLLECTKEY_" + _action;
                    } else if (result.wGetKeyMethod == "2") {  // Hotel Front Desk Code
                        _smsPreviewModel.pExtNo = "SMS_CRM_HOTELCHANGE_HOTELCOLLECTKEY_" + _action;
                    }

                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                        bData = _smsPreviewModel,
                        bPageActionType = SMSTemplateType.SMS_CRM_HOTELCHANGE,
                        bRowID = result.RowID,
                        bRefNo = "SMS_CRM_HOTELCHANGE"
                    }, true);
                } else {
                    CreatePopup(typeof(Share.View.Popup.PopupCRMSMSPreviewView), "", new ModelBase() {
                        bPageActionType = result.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
                        bRowID = result.wRoomBookingRid,
                        bRefNo = "SMS_CRM_ROOMBOOKING"
                    }, true);
                }

                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Change Check In Date Booking", ex.Message));
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.UcList1,
                   pUcList_ItemListName = Lang.wAction,
                   pVisibility = true,
                   pSeq = 1,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = ActionList.ToList(),
                   pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            return _spvm;
        }
        #endregion PRIVATE FUNCTIONS
    }
}