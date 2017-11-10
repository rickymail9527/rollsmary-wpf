using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {

    public class UcCashTransferViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCashTransferViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private DataList<GetCashTransferLst_UserControlResult> __cashTransferLst_UserControlData;
        public DataList<GetCashTransferLst_UserControlResult> CashTransferLst_UserControlData {
            get { return __cashTransferLst_UserControlData; }
            set { Set(() => CashTransferLst_UserControlData, ref __cashTransferLst_UserControlData, value); }
        }

        private ICommand __addCashTransferCmd;
        public ICommand AddCashTransferCmd {
            get { return __addCashTransferCmd; }
            set { Set(() => AddCashTransferCmd, ref __addCashTransferCmd, value); }
        }

        private ICommand __editCashTransferCmd;
        public ICommand EditCashTransferCmd {
            get { return __editCashTransferCmd; }
            set { Set(() => EditCashTransferCmd, ref __editCashTransferCmd, value); }
        }

        private long? __bookingRid;
        public long? BookingRid {
            get { return __bookingRid; }
            set { Set(() => BookingRid, ref __bookingRid, value); }
        }
        #endregion PROPERTY

        #region CONSTRUCOTR
        public UcCashTransferViewModel() {
            __repository = new BookingRepository();
        }
        #endregion CONSTRUCOTR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCCASHTRANSFER;
            TitleName = Lang.txtUcCashTransfer;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region EVENTS
        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        #endregion EVENTS

        #region ASYNC CALLS
        public async void LoadData() {
            IsBusy = true;
            try {
                GetCashTransferLst_UserControlRt _rt = new GetCashTransferLst_UserControlRt() {
                    pBookingRid = BookingRid,
                    pLangCd = LoginInfo.wUsrSysLang
                };

                GetCashTransferLst_UserControlRp _u = await __repository.GetCashTransferLst_UserControlAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        List<GetCashTransferLst_UserControlResult> _lst = _u.wLst.ToList();

                        CashTransferLst_UserControlData = new DataList<GetCashTransferLst_UserControlResult>(_lst);
                    } else {
                        if (CashTransferLst_UserControlData != null)
                            CashTransferLst_UserControlData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion ASYNC CALLS
    }
}