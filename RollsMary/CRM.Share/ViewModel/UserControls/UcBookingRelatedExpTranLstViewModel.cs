using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;

namespace CRM.Share.ViewModel.UserControls {

    public class UcBookingRelatedExpTranLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcBookingRelatedExpTranLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Property

        private IShareRepository __repository;
        private DataList<GetBookingRelatedExpTranLstResult> __bookingRelatedExpTranData;
        private long __bookingRid = 0;
        private long __bookingRoomRid = 0;
        private string __langCd = "";
        private char __status = ' ';
        private bool __isVisible = true;

        #endregion Private Property

        #region Constructor

        public UcBookingRelatedExpTranLstViewModel() {
            __repository = new ShareRepository();
        }

        #endregion Constructor

        #region Public Property

        public DataList<GetBookingRelatedExpTranLstResult> BookingRelatedExpTranData {
            get { return __bookingRelatedExpTranData; }
            set { Set(() => BookingRelatedExpTranData, ref __bookingRelatedExpTranData, value); }
        }

        public long BookingRid {
            get { return __bookingRid; }
            set { Set(() => BookingRid, ref __bookingRid, value); }
        }

        public long BookingRoomRid {
            get { return __bookingRoomRid; }
            set { Set(() => BookingRoomRid, ref __bookingRoomRid, value); }
        }

        public string LangCd {
            get { return __langCd; }
            set { Set(() => LangCd, ref __langCd, value); }
        }

        public char Status {
            get { return __status; }
            set { Set(() => Status, ref __status, value); }
        }

        public bool IsVisible {
            get { return __isVisible; }
            set { Set(() => IsVisible, ref __isVisible, value); }
        }

        #endregion Public Property

        #region Function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCBOOKINGRELATEDEXPTRANLST;
            ModuleTitle = "UCBOOKINGRELATEDEXPTRANLST";
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public async void LoadData() {
            IsInitState = true;
            if (BookingRid <= 0) {
                BookingRelatedExpTranData = new DataList<GetBookingRelatedExpTranLstResult>();
            }

            IsBusy = true;
            try {
                GetBookingRelatedExpTranLstRt _rt = new GetBookingRelatedExpTranLstRt() {
                    pBookingRid = BookingRid,
                    pBookingRoomRid = BookingRoomRid,
                    pLangCd = LangCd,
                    pStatus = Status
                };
                GetBookingRelatedExpTranLstRp _u = await __repository.GetBookingRelatedExpTranLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetBookingRelatedExpTranLstResult[] _lst = _u.wLst;
                        BookingRelatedExpTranData = new DataList<GetBookingRelatedExpTranLstResult>(_lst);
                    } else {
                        if (BookingRelatedExpTranData != null)
                            BookingRelatedExpTranData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
                throw _ex;
            } finally {
                IsBusy = false;
                IsInitState = false;
            }
        }

        #endregion Function
    }
}