using System.Runtime.Serialization;
using System;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.Settlement.SettlementService {

    public partial class GetSettleTranComplexLstResult {
        private Visibility _wPrintVisibility = Visibility.Visible;
        public Visibility wPrintVisibility {
            get {
                return _wPrintVisibility;
            }
            set {
                _wPrintVisibility = value;
                RaisePropertyChanged("wPrintVisibility");
            }
        }

        private Visibility _wReprintVisibility = Visibility.Visible;
        public Visibility wReprintVisibility {
            get {
                return _wReprintVisibility;
            }
            set {
                _wReprintVisibility = value;
                RaisePropertyChanged("wReprintVisibility");
            }
        }

        private Visibility _wCancelVisibility = Visibility.Visible;
        public Visibility wCancelVisibility {
            get {
                return _wCancelVisibility;
            }
            set {
                _wCancelVisibility = value;
                RaisePropertyChanged("wCancelVisibility");
            }
        }

        private Visibility _wCentralCageAuthVisibility = Visibility.Visible;
        public Visibility wCentralCageAuthVisibility {
            get {
                return _wCentralCageAuthVisibility;
            }
            set {
                _wCentralCageAuthVisibility = value;
                RaisePropertyChanged("wCentralCageAuthVisibility");
            }
        }

        private bool _wPrintEnabled = true;
        public bool wPrintEnabled {
            get {
                return _wPrintEnabled;
            }
            set {
                _wPrintEnabled = value;
                RaisePropertyChanged("wPrintEnabled");
            }
        }

        private bool _wCancelEnabled = true;
        public bool wCancelEnabled {
            get {
                return _wCancelEnabled;
            }
            set {
                _wCancelEnabled = value;
                RaisePropertyChanged("wCancelEnabled");
            }
        }

        private string _CommissionCutOff10KText;
        public string wCommissionCutOff10KText {
            get {
                return _CommissionCutOff10KText;
            }
            set {
                _CommissionCutOff10KText = value;
                RaisePropertyChanged("wCommissionCutOff10KText");
            }
        }

        //private string __IsCentralUpdByVisable = "N";
        //public string IsCentralUpdByVisable { get { return __IsCentralUpdByVisable; } set { __IsCentralUpdByVisable = value; RaisePropertyChanged("IsCentralUpdByVisable"); } }

        //private string __IsCentralAuthVisable = "N";
        //public string IsCentralAuthVisable { get { return __IsCentralAuthVisable; } set { __IsCentralAuthVisable = value; RaisePropertyChanged("IsCentralAuthVisable"); } }
        
    }
}