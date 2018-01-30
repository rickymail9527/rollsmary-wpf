using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Share.ViewModel.UserControls {

    public class UcDebitDateViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDebitDateViewModel>(TypeKey);
            /**************************************************************/
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDEBITDATE;
            ModuleTitle = "Uc Debit Date";
            IsEnable = true;
            wDebitDate = RollsMary.Share.Utils.Now;
            wExpenseDateTime = RollsMary.Share.Utils.Now;
            LoadCancelReasonDropDown(true);
        }

        #region "getters and setters"

        private string _status;
        public string Status {
            get { return _status; }
            set {
                Set(() => Status, ref _status, value);
                LoadCancelReasonDropDown(false);
            }
        }

        private DateTime? _wExpenseDateTime;
        public DateTime? wExpenseDateTime {
            get { return _wExpenseDateTime; }
            set { Set(() => wExpenseDateTime, ref _wExpenseDateTime, value); }
        }

        private DateTime? _wDebitDate;
        public DateTime? wDebitDate {
            get { return _wDebitDate; }
            set { Set(() => wDebitDate, ref _wDebitDate, value); }
        }

        private DateTime? _wCancelDate;
        public DateTime? wCancelDate {
            get { return _wCancelDate; }
            set { Set(() => wCancelDate, ref _wCancelDate, value); }
        }

        private DateTime? _wCancelDebitDate;
        public DateTime? wCancelDebitDate {
            get { return _wCancelDebitDate; }
            set { Set(() => wCancelDebitDate, ref _wCancelDebitDate, value); }
        }

        private string _wCancelReason;
        public string wCancelReason {
            get { return _wCancelReason; }
            set {
                Set(() => wCancelReason, ref _wCancelReason, value);
                IsOtherReasonVisible = (value == "05");
            }
        }

        private bool _isCancelVisible;
        public bool IsCancelVisible {
            get { return _isCancelVisible; }
            set {
                Set(() => IsCancelVisible, ref _isCancelVisible, value);
                RaisePropertyChanged("IsCancelReasonVisible");
            }
        }

        private bool __isOtherReasonVisible;
        public bool IsOtherReasonVisible {
            get { return __isOtherReasonVisible; }
            set { Set(() => IsOtherReasonVisible, ref __isOtherReasonVisible, value); }
        }

        private string __wOtherReason;
        public string wOtherReason {
            get { return __wOtherReason; }
            set { Set(() => wOtherReason, ref __wOtherReason, value); }
        }

        //when it is true text wBookingDate will replace txtDebitDate
        // and txtDateAndTime will replace txtExpenseDateTime
        private bool __isRestaurant;
        public bool IsRestaurant {
            get { return __isRestaurant; }
            set { Set(() => IsRestaurant, ref __isRestaurant, value); }
        }

        private bool _isCancelDateTimeEnable;
        public bool IsCancelDateTimeEnable {
            get { return _isCancelDateTimeEnable; }
            set { this.Set(() => IsCancelDateTimeEnable, ref _isCancelDateTimeEnable, value); }
        }

        private bool _isCancelDebitVisible;
        public bool IsCancelDebitVisible {
            get { return _isCancelDebitVisible; }
            set {
                Set(() => IsCancelDebitVisible, ref _isCancelDebitVisible, value);
                RaisePropertyChanged("IsCancelReasonVisible");
            }
        }

        public bool IsCancelReasonVisible {
            get { return _isCancelDebitVisible || _isCancelVisible; }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isDebitDateEnable = true;

        public bool IsDebitDateEnable {
            get { return __isDebitDateEnable; }
            set { Set(() => IsDebitDateEnable, ref __isDebitDateEnable, value); }
        }

        private bool __isCancelReasonEnable = false;
        public bool IsCancelReasonEnable {
            get { return __isCancelReasonEnable; }
            set { Set(() => IsCancelReasonEnable, ref __isCancelReasonEnable, value); }
        }

        private bool __isExpenseDateEnable = true;
        public bool IsExpenseDateEnable {
            get { return __isExpenseDateEnable; }
            set { Set(() => IsExpenseDateEnable, ref __isExpenseDateEnable, value); }
        }

        private List<Option> __unQualifiedReasonLst;
        public List<Option> UnQualifiedReasonLst {
            get { return __unQualifiedReasonLst; }
            set { Set(() => UnQualifiedReasonLst, ref __unQualifiedReasonLst, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private bool __isEnableCancelDebitDate = true;
        public bool IsEnableCancelDebitDate {
            get { return __isEnableCancelDebitDate; }
            set { Set(() => IsEnableCancelDebitDate, ref __isEnableCancelDebitDate, value); }
        }
        #endregion "getters and setters"

        #region private methods

        private async void LoadCancelReasonDropDown(bool isAsync) {
            if (isAsync)
                UnQualifiedReasonLst = await Task.Factory.StartNew(() => this.LoadCancelReasonDropDown());
            else
                UnQualifiedReasonLst = this.LoadCancelReasonDropDown();
        }

        private List<Option> LoadCancelReasonDropDown() {
            string reasonTypeName = "UNQUALIFIED_REASON";
            switch (Status?.Trim().ToUpper()) {
                case "UQ":
                    reasonTypeName = "UNQUALIFIED_REASON";
                    break;

                case "CL":
                case "RF":
                case "R":
                    reasonTypeName = "CANCEL_REASON";
                    break;
            }
            var _unQualifiedReasonLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (SysInfo.mCRMDBLookup?.Count > 0) {
                _unQualifiedReasonLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == reasonTypeName).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode }));
            }

            return _unQualifiedReasonLst;
        }
        #endregion private methods

        public bool ValidateCancelStatus(string pStatus, string pBookingType) {
            if (!string.IsNullOrEmpty(pStatus) && ((pStatus.ToLower().Equals("cl")) || (pStatus.ToLower().Equals("rf")) || (pStatus.ToLower().Equals("r")))) {
                if (wCancelDate == null || wCancelDate == DateTime.MinValue) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(pBookingType, " " + Lang.CancelDate)));
                    return false;
                } else if (((pStatus.ToLower().Equals("rf")) || (pStatus.ToLower().Equals("r"))) && (wCancelDebitDate == null || wCancelDebitDate == DateTime.MinValue)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(pBookingType, " " + Lang.CancelDebitDate)));
                    return false;
                } else if (string.IsNullOrWhiteSpace(wCancelReason)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(pBookingType, " " + Lang.wCancelReason)));
                    return false;
                } else if (IsOtherReasonVisible && (string.IsNullOrWhiteSpace(wOtherReason))) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(pBookingType, " " + Lang.wOtherReason)));
                    return false;
                }
            }
            return true;
        }

        public bool CheckChange(DateTime wDate, DateTime debitDate) {
            if (wExpenseDateTime != wDate || wDebitDate != debitDate) {
                return true;
            }
            return false;
        }
    }
}