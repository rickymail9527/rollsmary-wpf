using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDebitDateViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDebitDateViewModel>(TypeKey);
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDEBITDATE;
            ModuleTitle = "Uc Debit Date";
            IsEnable = true;
            wDebitDate = DateTime.Now;
            UcDateVM.wDate = DateTime.Now;
        }

        #region "getters and setters"     
        public DateTime? wExpenseDateTime {
            get { return _UcDateVM.wDateTime; }
        }

        private DateTime? _wDebitDate;
        public DateTime? wDebitDate {
            get { return _wDebitDate; }
            set { Set(() => wDebitDate, ref _wDebitDate, value); }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYear = false;
                    _UcDateVM.IsShowYearMth = false;
                    _UcDateVM.IsShowDateText = false;
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.IsShowTime = true;
                }
                return _UcDateVM;
            }
            set {
                Set(() => UcDateVM, ref _UcDateVM, value);
                //  wExpenseDateTime = _UcDateVM.wDate.Value.Date.Add(_UcDateVM.wTime.Value.TimeOfDay);

            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return this.__isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        #endregion "getters and setters"

    }
}