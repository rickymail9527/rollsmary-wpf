using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using GalaSoft.MvvmLight.Command;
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
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    internal class HotelAllotmentDailyRecordLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelAllotmentDailyRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public HotelAllotmentDailyRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELALLOTMENTDAILYRECORDLST;
            ModuleTitle = "HOTELALLOTMENTDAILYRECORDLST";
            TitleName = Lang.typeHOTELALLOTMENTDAILYRECORDLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            //LoadHotelAllotmentDailyRecordData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadHotelAllotmentDailyRecordData();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadHotelAllotmentDailyRecordData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = HotelAllotmentDailyRecordResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(HotelAllotmentDailyRecordDtlView), "", _param, true, ActionType.INSERT);
            LoadHotelAllotmentDailyRecordData();
            base.Run_AddCommand();
        }

        #endregion

        #region Command

        #region EditHotelAllotmentDailyRecord
        private ICommand __editHotelAllotmentDailyRecord;
        public ICommand editHotelAllotmentDailyRecord {
            get {
                if (__editHotelAllotmentDailyRecord == null) {
                    __editHotelAllotmentDailyRecord = new RelayCommand<object>((param) => EditHotelAllotmentDailyRecord(param));
                }
                return __editHotelAllotmentDailyRecord;
            }
        }

        private void EditHotelAllotmentDailyRecord(object pRecord) {

            GetHotelAllotmentDailyRecordResult _result = pRecord as GetHotelAllotmentDailyRecordResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(HotelAllotmentDailyRecordDtlView), "", _param, true, ActionType.UPDATE);
            LoadHotelAllotmentDailyRecordData();
        }

        #endregion

        #region RemoveHotelAllotmentDailyRecord
        private ICommand __removeHotelAllotmentDailyRecord;
        public ICommand removeHotelAllotmentDailyRecord {
            get {
                if (__removeHotelAllotmentDailyRecord == null)
                    __removeHotelAllotmentDailyRecord = new RelayCommand<object>((param) => RemoveHotelAllotmentDailyRecord(param));
                return __removeHotelAllotmentDailyRecord;
            }
        }

        private void RemoveHotelAllotmentDailyRecord(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetHotelAllotmentDailyRecordResult pRecord) {
            IsBusy = true;
            try {
                GetHotelAllotmentDailyRecordResult result = pRecord;
                List<SetRoomAllotmentDailyRecordResult> list = new List<SetRoomAllotmentDailyRecordResult>();
                list.Add(
                    new SetRoomAllotmentDailyRecordResult {
                        RowId = result.RowID,
                        //wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wStatus = 'T',
                        wIsCustomized = '0'
                    });
                SetRoomAllotmentDailyRecordRt rt = new SetRoomAllotmentDailyRecordRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                __repository.SetRoomAllotmentDailyRecord(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadHotelAllotmentDailyRecordData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetHotelAllotmentDailyRecordResult);
        }
        #endregion
        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetHotelAllotmentDailyRecordResult> __HotelAllotmentDailyRecordResult;
        public ObservableCollection<GetHotelAllotmentDailyRecordResult> HotelAllotmentDailyRecordResult {
            get { return __HotelAllotmentDailyRecordResult; }
            set { Set(() => HotelAllotmentDailyRecordResult, ref __HotelAllotmentDailyRecordResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        #endregion

        #region Function
        private async void LoadHotelAllotmentDailyRecordData() {
            IsBusy = true;
            try {
                GetHotelAllotmentDailyRecordRt _rt = new GetHotelAllotmentDailyRecordRt() {
                    pStatus = ' ',//Convert.ToChar(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "" : __spvm.UcList1VM.Key),
                    bPageNum = 1,//__UcPagerVM.PageNum,
                    bPageSize = 999,//__UcPagerVM.PageSize
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelAllotmentDailyRecordRp _u = await Task.Factory.StartNew(() => __repository.GetHotelAllotmentDailyRecord(_rt));
                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        GetHotelAllotmentDailyRecordResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {

                            if (_sort.IndexOf("|wName_DESC|") == 0) {//wHotelName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            }
                            if (_sort.IndexOf("|wDate_DESC|") == 0) {//wDate
                                _lst = _lst.OrderByDescending(s => s.wDate).ToArray();
                            } else if (_sort.IndexOf("|wDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDate).ToArray();
                            }
                            if (_sort.IndexOf("|wStatus_DESC|") == 0) {//wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            }
                            if (_sort.IndexOf("|wCrtDt_DESC|") == 0) {//wCrtDt
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                            }
                            //if (_sort.IndexOf("|wCrtBy_DESC|") == 0) {//wCrtBy
                            //    _lst = _lst.OrderByDescending(s => s.wCrtBy).ToArray();
                            //} else if (_sort.IndexOf("|wCrtBy|") == 0) {
                            //    _lst = _lst.OrderBy(s => s.wCrtBy).ToArray();
                            //}
                            //if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {//wUpdDt
                            //    _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            //} else if (_sort.IndexOf("|wUpdDt|") == 0) {
                            //    _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            //}
                            //if (_sort.IndexOf("|wUpdBy_DESC|") == 0) {//wUpdBy
                            //    _lst = _lst.OrderByDescending(s => s.wUpdBy).ToArray();
                            //} else if (_sort.IndexOf("|wUpdBy|") == 0) {
                            //    _lst = _lst.OrderBy(s => s.wUpdBy).ToArray();
                            //}
                            if (_sort.IndexOf("|wAllotmentQty_DESC|") == 0) {//wAllotmentQty
                                _lst = _lst.OrderByDescending(s => s.wAllotmentQty).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentQty|") == 0) {
                                _lst = _lst.OrderBy(s => s.wAllotmentQty).ToArray();
                            }
                            if (_sort.IndexOf("|wBookedQty_DESC|") == 0) {//wBookedQty
                                _lst = _lst.OrderByDescending(s => s.wBookedQty).ToArray();
                            } else if (_sort.IndexOf("|wBookedQty|") == 0) {
                                _lst = _lst.OrderBy(s => s.wBookedQty).ToArray();
                            }
                            if (_sort.IndexOf("|wExtraQty_DESC|") == 0) {//wExtraQty
                                _lst = _lst.OrderByDescending(s => s.wExtraQty).ToArray();
                            } else if (_sort.IndexOf("|wExtraQty|") == 0) {
                                _lst = _lst.OrderBy(s => s.wExtraQty).ToArray();
                            }
                            if (_sort.IndexOf("|wRoomsLeft_DESC|") == 0) {//wRoomsLeft
                                _lst = _lst.OrderByDescending(s => s.wRoomsLeft).ToArray();
                            } else if (_sort.IndexOf("|wRoomsLeft|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRoomsLeft).ToArray();
                            }
                        }
                        HotelAllotmentDailyRecordResult = new ObservableCollection<GetHotelAllotmentDailyRecordResult>(_lst);
                        __UcPagerVM.RecordCount = HotelAllotmentDailyRecordResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (HotelAllotmentDailyRecordResult != null)
                            HotelAllotmentDailyRecordResult.Clear();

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

        #endregion


        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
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
                    LoadHotelAllotmentDailyRecordData();
                    break;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        #endregion
    }
}