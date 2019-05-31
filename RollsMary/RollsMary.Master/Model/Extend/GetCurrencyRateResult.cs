using System.Windows;

namespace RollsMary.Master.MasterService {
    public partial class GetCurrencyRateResult {

      
        private Visibility __DeleteVisibility = Visibility.Visible;
        public Visibility DeleteVisibility {
            get { return __DeleteVisibility; }
            set {
                __DeleteVisibility = value;
                // RaisePropertyChanged("DeleteVisibility");
            }
        }

        //Date UC
        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM1;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM1 {
            get {
                //Load when using control
                if (_UcDateVM1 == null) {
                    _UcDateVM1 = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM1.IsShowYear = false;
                    _UcDateVM1.IsShowYearMth = false;
                    _UcDateVM1.IsShowDate = true;
                    _UcDateVM1.IsShowDateText = false;

                   // _UcDateVM1.IsEnable = false;

                    //_UcDateVM1.IsShowYear = false;
                    //_UcDateVM1.IsShowYearMth = true;
                    //_UcDateVM1.IsShowDate = true;
                    //_UcDateVM1.IsShowDateText = false;

                }
                return _UcDateVM1;
            }
            //set {
            //    _UcDateVM1 = value;

            //}
        }

        //YearMth UC
        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM2;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM2 {
            get {
                //Load when using control
                if (_UcDateVM2 == null) {
                    _UcDateVM2 = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM2.IsShowYear = false;
                    _UcDateVM2.IsShowYearMth = true;
                    _UcDateVM2.IsShowDate = false;
                    _UcDateVM2.IsShowYearMthText = false;
                    //_UcDateVM2.HasAllYearMthLst = true;
                    //_UcDateVM2.isShowComboYear = false;
                    //_UcDateVM2.IsEnable = false;

                }
                return _UcDateVM2;
            }
        }

        public bool IsDateChecked { get; set; }
        public bool IsYearMthChecked { get; set; }


        public bool IsDateEnabled { get; set; }
        public bool IsYearMthEnabled { get; set; }

    }
}
