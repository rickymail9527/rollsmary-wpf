using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.TeleBet.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupTelebetPointCalculatorViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTelebetPointCalculatorViewModel>(TypeKey);
        }

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;
        protected RelayCommand __RecalAmountLostFocusCommand;
        protected RelayCommand __RecalAmountActualLostFocusCommand;
        private string _LastestChange = "";


        /// <summary>
        /// Initializes a new instance of the PopupTelebetCustLogDtlViewModel class.
        /// </summary>
        public PopupTelebetPointCalculatorViewModel() {
            FunctionCd = ViewModelCode.TELEBEPOINTCALCULATOR;
            TitleName = Lang.txtTelebetPointCalculator;
        }

        public override void Preload() {
            CurrCode = "HKD";
            base.Preload();
        }


        private decimal _AmountActual = 0;
        public decimal AmountActual {
            /*
             get {
                 if (Ratio >= 0) {
                     _AmountActual= Amount * (100 - Ratio) / 100;
                 } else {
                     AmountActual= Amount;
                 }
             }*/
            get { return _AmountActual; }
            set {
                Set(() => AmountActual, ref _AmountActual, value);
            }
        }



        private decimal _Amount = 0;
        public decimal Amount {

            get { return _Amount; }
            set {
                Set(() => Amount, ref _Amount, value);


            }
        }



        private decimal _Ratio = 0;
        public decimal Ratio {
            get { return _Ratio; }
            set {
                Set(() => Ratio, ref _Ratio, value);

                switch (_LastestChange) {
                    case "AmountActual":
                        RecalAmount();
                        break;
                    case "Amount":
                        RecalAmountActual();
                        break;
                }


            }
        }


        private string _CurrCode = "";
        public string CurrCode {
            get { return _CurrCode; }
            set {
                Set(() => CurrCode, ref _CurrCode, value);


                if (LoginInfo.wLocation == "philippines") {
                    switch (CurrCode) {
                        case "HKD":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.HKDRatioOptionsPHL;
                            break;
                        case "PHP":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.PHPRatioOptionsPHL;
                            break;
                        case "KRW":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.KRWRatioOptionsPHL;
                            break;
                        case "UDC":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.USDRatioOptionsVNM;
                            break;
                    }
                } else {
                    switch (CurrCode) {
                        case "HKD":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.HKDRatioOptionsVNM;
                            break;
                        case "USD":
                            RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.USDRatioOptionsVNM;
                            break;
                    }
                }


            }
        }



        private List<Option> _RatioLst;
        public List<Option> RatioLst {

            get { return _RatioLst; }
            set {
                Set(() => RatioLst, ref _RatioLst, value);

                Ratio = 0M;
            }
        }

        public List<Option> CurrCodeLst {
            get {
                List<Option> _lst = new List<Option>();


                if (LoginInfo.wLocation == "philippines") {
                    _lst = Share.Global.OptionLst.TelebetRatioOptLst.CurrCodeOptionsForPHL;
                } else {
                    _lst = Share.Global.OptionLst.TelebetRatioOptLst.CurrCodeOptionsForVNM;
                }

                return _lst;

            }
        }



        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
        }

        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        public RelayCommand RecalAmountLostFocusCommand {
            get {
                return __RecalAmountLostFocusCommand ??
                       (__RecalAmountLostFocusCommand =
                           new RelayCommand(() => RecalAmount())
                       );
            }
        }

        public void RecalAmount() {

            _LastestChange = "AmountActual";
            if (Ratio >= 0) {
                Amount = AmountActual * (100 - Ratio) / 100;
            } else {
                Amount = AmountActual;
            }
        }



        public RelayCommand RecalAmountActualLostFocusCommand {
            get {
                return __RecalAmountActualLostFocusCommand ??
                       (__RecalAmountActualLostFocusCommand =
                           new RelayCommand(() => RecalAmountActual())
                       );
            }
        }

        public void RecalAmountActual() {
            _LastestChange = "Amount";
            if (Ratio >= 0) {
                AmountActual = Amount * 100 / (100 - Ratio);
            } else {
                AmountActual = Amount;
            }
        }




        #endregion RelayCommand




    }
}
