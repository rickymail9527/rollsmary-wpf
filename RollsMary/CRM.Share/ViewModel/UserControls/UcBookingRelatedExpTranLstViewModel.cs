using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Threading.Tasks;

namespace CRM.Share.ViewModel.UserControls {

    public class UcBookingRelatedExpTranLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcBookingRelatedExpTranLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private IShareRepository __repository;

        #region Public Property
        private DataList<GetBookingRelatedExpTranLstResult> __bookingRelatedExpTranData;
        public DataList<GetBookingRelatedExpTranLstResult> BookingRelatedExpTranData {
            get { return __bookingRelatedExpTranData ?? (__bookingRelatedExpTranData = new DataList<GetBookingRelatedExpTranLstResult>()); }
            set { Set(() => BookingRelatedExpTranData, ref __bookingRelatedExpTranData, value); }
        }

        private long __bookingRid;
        public long BookingRid {
            get { return __bookingRid; }
            set { Set(() => BookingRid, ref __bookingRid, value); }
        }

        private long __bookingRoomRid;
        public long BookingRoomRid {
            get { return __bookingRoomRid; }
            set { Set(() => BookingRoomRid, ref __bookingRoomRid, value); }
        }

        private string __langCd = string.Empty;
        public string LangCd {
            get { return __langCd; }
            set { Set(() => LangCd, ref __langCd, value); }
        }

        private char __status = ' ';
        public char Status {
            get { return __status; }
            set { Set(() => Status, ref __status, value); }
        }

        private bool __isVisible = true;
        public bool IsVisible {
            get { return __isVisible; }
            set { Set(() => IsVisible, ref __isVisible, value); }
        }

        #endregion Public Property

        #region CONSTRUCTOR
        public UcBookingRelatedExpTranLstViewModel() {
            __repository = new ShareRepository();
        }
        #endregion CONSTRUCTOR

        #region Function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCBOOKINGRELATEDEXPTRANLST;
            ModuleTitle = "UCBOOKINGRELATEDEXPTRANLST";
        }

        public async void LoadData() {
            if (BookingRid > 0) {
                try {
                    var _rt = new GetBookingRelatedExpTranLstRt() {
                        pBookingRid = BookingRid,
                        pBookingRoomRid = BookingRoomRid,
                        pLangCd = LangCd,
                        pStatus = Status,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Factory.StartNew(() => __repository.GetBookingRelatedExpTranLst(_rt));
                    if (_rp.msg == "OK") {
                        if (_rp.wLst?.Length > 0)
                            this.BookingRelatedExpTranData = new DataList<GetBookingRelatedExpTranLstResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
                }
            }
        }
        #endregion Function
    }
}