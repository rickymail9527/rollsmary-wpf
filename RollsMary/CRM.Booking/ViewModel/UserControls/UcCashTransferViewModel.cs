using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.UserControls {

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

        private IBookingRepository __repository;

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
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        public async Task LoadData() {
            if (BookingRid > 0) {
                try {
                    var _rt = new GetCashTransferLst_UserControlRt() {
                        pBookingRid = BookingRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Factory.StartNew(() => __repository.GetCashTransferLst_UserControl(_rt));
                    if (_rp.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            CashTransferLst_UserControlData = new DataList<GetCashTransferLst_UserControlResult>(_rp.wLst);
                        } else {
                            CashTransferLst_UserControlData?.Clear();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                }
            }
            #endregion ASYNC CALLS
        }
    }
}