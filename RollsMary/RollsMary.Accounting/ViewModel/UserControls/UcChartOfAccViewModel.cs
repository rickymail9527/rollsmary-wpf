using RollsMary.Accounting.AccountingService;

namespace RollsMary.Accounting.ViewModel.UserControls {
    public class UcChartOfAccViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcChartOfAccViewModel>(TypeKey);
        }

        #region properties
        #endregion

        #region Constructor
        public UcChartOfAccViewModel() {

        }
        #endregion

        #region Getter and Setter
        private bool _FixedAssetsIsChecked;
        public bool FixedAssetsIsChecked {
            get { return _FixedAssetsIsChecked; }
            set {
                Set(() => FixedAssetsIsChecked, ref _FixedAssetsIsChecked, value);
            }
        }

        private bool _CurrentAssetsIsChecked;
        public bool CurrentAssetsIsChecked {
            get { return _CurrentAssetsIsChecked; }
            set {
                Set(() => CurrentAssetsIsChecked, ref _CurrentAssetsIsChecked, value);
            }
        }

        private bool _CurrentLibIsChecked;
        public bool CurrentLibIsChecked {
            get { return _CurrentLibIsChecked; }
            set {
                Set(() => CurrentLibIsChecked, ref _CurrentLibIsChecked, value);
            }
        }

        private bool _CapitalIsChecked;
        public bool CapitalIsChecked {
            get { return _CapitalIsChecked; }
            set {
                Set(() => CapitalIsChecked, ref _CapitalIsChecked, value);
            }
        }

        private bool _ManufacturingAccIsChecked;
        public bool ManufacturingAccIsChecked {
            get { return _ManufacturingAccIsChecked; }
            set {
                Set(() => ManufacturingAccIsChecked, ref _ManufacturingAccIsChecked, value);
            }
        }

        private bool _TradingAccountIsChecked;
        public bool TradingAccountIsChecked {
            get { return _TradingAccountIsChecked; }
            set {
                Set(() => TradingAccountIsChecked, ref _TradingAccountIsChecked, value);
            }
        }

        private bool _GeneralExpenseIsChecked;
        public bool GeneralExpenseIsChecked {
            get { return _GeneralExpenseIsChecked; }
            set {
                Set(() => GeneralExpenseIsChecked, ref _GeneralExpenseIsChecked, value);
            }
        }

        private bool _ProvisionForTaxationIsChecked;
        public bool ProvisionForTaxationIsChecked {
            get { return _ProvisionForTaxationIsChecked; }
            set {
                Set(() => ProvisionForTaxationIsChecked, ref _ProvisionForTaxationIsChecked, value);
            }
        }

        //private bool _CreditIsChecked;
        //public bool CreditIsChecked {
        //    get { return _CreditIsChecked; }
        //    set {
        //        Set(() => CreditIsChecked, ref _CreditIsChecked, value);
        //    }
        //}

        //private bool _DebitIsChecked;
        //public bool DebitIsChecked {
        //    get { return _DebitIsChecked; }
        //    set {
        //        Set(() => DebitIsChecked, ref _DebitIsChecked, value);
        //    }
        //}

        private GetGlCoaLstResult _GlCoaResult;
        public GetGlCoaLstResult GlCoaResult {
            get {
                if (_GlCoaResult == null) {
                    _GlCoaResult = new GetGlCoaLstResult();
                }
                return _GlCoaResult;
            }
            set {
                Set(() => GlCoaResult, ref _GlCoaResult, value);
                SetData();
            }
        }

        private bool _AccCodeIsEnabled = false;
        public bool AccCodeIsEnabled {
            get { return _AccCodeIsEnabled; }
            set {
                Set(() => AccCodeIsEnabled, ref _AccCodeIsEnabled, value);
            }
        }
        #endregion

        #region Command
        #endregion

        #region public function
        public override void Set_ViewModel() {
            base.Set_ViewModel();
        }
        #endregion

        #region private function
        public void SetData() {
            if (GlCoaResult != null) {
                FixedAssetsIsChecked = GlCoaResult.wAcctGrp == "1";
                CurrentAssetsIsChecked = GlCoaResult.wAcctGrp == "2";
                CurrentLibIsChecked = GlCoaResult.wAcctGrp == "3";
                CapitalIsChecked = GlCoaResult.wAcctGrp == "4";
                ManufacturingAccIsChecked = GlCoaResult.wAcctGrp == "5";
                TradingAccountIsChecked = GlCoaResult.wAcctGrp == "6";
                GeneralExpenseIsChecked = GlCoaResult.wAcctGrp == "7";
                ProvisionForTaxationIsChecked = GlCoaResult.wAcctGrp == "8";

                //CreditIsChecked = GlCoaResult.wNormBal== 'C';
                //DebitIsChecked = GlCoaResult.wNormBal== 'D';
            }
        }

        public void SetAcctGrp() {
            if (GlCoaResult != null) {
                GlCoaResult.wAcctGrp = ((FixedAssetsIsChecked == true) ? 1
                                              : (CurrentAssetsIsChecked == true) ? 2
                                              : (CurrentLibIsChecked == true) ? 3
                                              : (CapitalIsChecked == true) ? 4
                                              : (ManufacturingAccIsChecked == true) ? 5
                                              : (TradingAccountIsChecked == true) ? 6
                                              : (GeneralExpenseIsChecked == true) ? 7
                                              : (ProvisionForTaxationIsChecked == true) ? 8 : 1
                                              ).ToString();
            }
        }

        //public void SetNormBal() {
        //    GlCoaResult.wNormBal = (CreditIsChecked == true) ? 'C' : (DebitIsChecked == true) ? 'D' : ' ';
        //}
        #endregion
    }
}
