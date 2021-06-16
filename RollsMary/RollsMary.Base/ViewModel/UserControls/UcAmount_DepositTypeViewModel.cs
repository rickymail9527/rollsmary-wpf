using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAmount_DepositTypeViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAmount_DepositTypeViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAMOUNT;
            ModuleTitle = "Uc Amount Deposit";
        }

        #region Binding
        

        private decimal wFxRate_Default 
        {
            get {
                if (!SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Any()) {
                    return 0;
                }

                return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0;

            }
        }

        private decimal _wFxRate = 0;
        public decimal wFxRate {
            get { return _wFxRate == 0 ? wFxRate_Default : _wFxRate; }
            set {
                Set(() => wFxRate, ref _wFxRate, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmountHKD_Win");
                RaisePropertyChanged("wAmountHKD_CashCC");
                RaisePropertyChanged("wAmountHKD_Cheque");
                RaisePropertyChanged("wAmountHKD_RemittanceTran");
                RaisePropertyChanged("wAmountHKD_Commission");

            }
        }

        private string _wCurrCode = "HKD";
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);

                RaisePropertyChanged("VisFxRate");
                RaisePropertyChanged("VisAmountHKD");
                RaisePropertyChanged("VisAmountHKD_Win");
                RaisePropertyChanged("wFxRate");
            }
        }

        public string wCurrCodeCName { get { return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault(); } }

        private string _wTxtCurrCode = Lang.global_txtCurrCode;
        public string wTxtCurrCode { get { return _wTxtCurrCode; } set { Set(() => wTxtCurrCode, ref _wTxtCurrCode, value); } }


        private string _wTxtFxRate = Lang.txtHKDFxRate;
        public string wTxtFxRate { get { return _wTxtFxRate; } set { Set(() => wTxtFxRate, ref _wTxtFxRate, value); } }
        
        //前後數
        private bool _IsShowDepositType_Old = false;
        public bool IsShowDepositType_Old {
            get { return _IsShowDepositType_Old; }
            set {
                Set(() => IsShowDepositType_Old, ref _IsShowDepositType_Old, value);
            }
        }
        

        public bool VisFxRate { get { return wCurrCode != "HKD" ; } }

        public bool VisAmountHKD { get { return wCurrCode != "HKD"; } }

        public bool VisDICJ { get { return !LoginInfo.wIsDICJ; } }
        

        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;

                int _wCompNo = LoginInfo.wCompNo;
                _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
                if (!_rtn.Where(q => wCurrCode.Contains(q.wCurrCode)).Any() && !string.IsNullOrEmpty(wCurrCode)) {
                    if (_rtn.Any()) {
                        wCurrCode = _rtn.FirstOrDefault().wCurrCode;
                    }
                }

                return _rtn;
            }
        }


        private string _wTxtAmountHKD = Lang.global_txtAmountHKD;
        public string wTxtAmountHKD { get { return _wTxtAmountHKD; } set { Set(() => wTxtAmountHKD, ref _wTxtAmountHKD, value); } }


        #region CASH

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_Old;
        public decimal wAmount_Old {
            get { return _wAmount_Old; }
            set {
                Set(() => wAmount_Old, ref _wAmount_Old, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD { get { return (wAmount + wAmount_Old) * wFxRate; } set { } }


        private string _wTxtAmount = Lang.txtCash;
        public string wTxtAmount { get { return _wTxtAmount; } set { Set(() => wTxtAmount, ref _wTxtAmount, value); } }

        #endregion

        #region Win

        private decimal _wAmount_Win;
        public decimal wAmount_Win {
            get { return _wAmount_Win; }
            set {
                Set(() => wAmount_Win, ref _wAmount_Win, value);
                RaisePropertyChanged("wAmountHKD_Win");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_Win_Old;
        public decimal wAmount_Win_Old {
            get { return _wAmount_Win_Old; }
            set {
                Set(() => wAmount_Win_Old, ref _wAmount_Win_Old, value);
                RaisePropertyChanged("wAmountHKD_Win");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Win { get { return (wAmount_Win + wAmount_Win_Old) * wFxRate; } set { } }

        private string _wTxtAmount_Win = Lang.typeChip_Win + Lang.global_txtAmount;
        public string wTxtAmount_Win { get { return _wTxtAmount_Win; } set { Set(() => wTxtAmount_Win, ref _wTxtAmount_Win, value); } }


        #endregion

        #region CashChip 

        private decimal _wAmount_CashChip;
        public decimal wAmount_CashChip {
            get { return _wAmount_CashChip; }
            set {
                Set(() => wAmount_CashChip, ref _wAmount_CashChip, value);
                RaisePropertyChanged("wAmountHKD_CashChip");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_CashChip_Old;
        public decimal wAmount_CashChip_Old {
            get { return _wAmount_CashChip_Old; }
            set {
                Set(() => wAmount_CashChip_Old, ref _wAmount_CashChip_Old, value);
                RaisePropertyChanged("wAmountHKD_CashChip");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_CashChip { get { return (wAmount_CashChip + wAmount_CashChip_Old) * wFxRate; } set { } }

        private string _wTxtAmount_CashChip = Lang.txtCashTypeCC + Lang.global_txtAmount;
        public string wTxtAmount_CashChip { get { return _wTxtAmount_CashChip; } set { Set(() => wTxtAmount_CashChip, ref _wTxtAmount_CashChip, value); } }

        #endregion

        #region Cheque

        private decimal _wAmount_Cheque;
        public decimal wAmount_Cheque {
            get { return _wAmount_Cheque; }
            set {
                Set(() => wAmount_Cheque, ref _wAmount_Cheque, value);
                RaisePropertyChanged("wAmountHKD_Cheque");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_Cheque_Old;
        public decimal wAmount_Cheque_Old {
            get { return _wAmount_Cheque_Old; }
            set {
                Set(() => wAmount_Cheque_Old, ref _wAmount_Cheque_Old, value);
                RaisePropertyChanged("wAmountHKD_Cheque");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Cheque { get { return (wAmount_Cheque + wAmount_Cheque_Old) * wFxRate; } set { } }

        private string _wTxtAmount_Cheque = Lang.txtCashierCheck + Lang.global_txtAmount;
        public string wTxtAmount_Cheque { get { return _wTxtAmount_Cheque; } set { Set(() => wTxtAmount_Cheque, ref _wTxtAmount_Cheque, value); } }

        #endregion

        #region RemittanceTran

        private decimal _wAmount_RemittanceTran;
        public decimal wAmount_RemittanceTran {
            get { return _wAmount_RemittanceTran; }
            set {
                Set(() => wAmount_RemittanceTran, ref _wAmount_RemittanceTran, value);
                RaisePropertyChanged("wAmountHKD_RemittanceTran");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_RemittanceTran_Old;
        public decimal wAmount_RemittanceTran_Old {
            get { return _wAmount_RemittanceTran_Old; }
            set {
                Set(() => wAmount_RemittanceTran_Old, ref _wAmount_RemittanceTran_Old, value);
                RaisePropertyChanged("wAmountHKD_RemittanceTran");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_RemittanceTran { get { return (wAmount_RemittanceTran + wAmount_RemittanceTran_Old) * wFxRate; } set { } }

        private string _wTxtAmount_RemittanceTran = Lang.txtRemittanceTran + Lang.global_txtAmount;
        public string wTxtAmount_RemittanceTran { get { return _wTxtAmount_RemittanceTran; } set { Set(() => wTxtAmount_RemittanceTran, ref _wTxtAmount_RemittanceTran, value); } }

        #endregion

        #region Commission

        private decimal _wAmount_Commission;
        public decimal wAmount_Commission {
            get { return _wAmount_Commission; }
            set {
                Set(() => wAmount_Commission, ref _wAmount_Commission, value);
                RaisePropertyChanged("wAmountHKD_Commission");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        private decimal _wAmount_Commission_Old;
        public decimal wAmount_Commission_Old {
            get { return _wAmount_Commission_Old; }
            set {
                Set(() => wAmount_Commission_Old, ref _wAmount_Commission_Old, value);
                RaisePropertyChanged("wAmountHKD_Commission");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Commission { get { return (wAmount_Commission + wAmount_Commission_Old) * wFxRate; } set { } }

        private string _wTxtAmount_Commission = Lang.txtCommission + Lang.global_txtAmount;
        public string wTxtAmount_Commission { get { return _wTxtAmount_Commission; } set { Set(() => wTxtAmount_Commission, ref _wTxtAmount_Commission, value); } }

        #endregion


        public decimal wAmount_Ttl {
            get { return wAmount + wAmount_Win + wAmount_CashChip + wAmount_Cheque + wAmount_Commission + wAmount_RemittanceTran +
                    wAmount_Old + wAmount_Win_Old + wAmount_CashChip_Old + wAmount_Cheque_Old + wAmount_Commission_Old + wAmount_RemittanceTran_Old; }
        }

        public decimal wAmountHKD_Ttl { get { return wAmount_Ttl * wFxRate; } set { } }
        #endregion

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemValue = wAmount.ToString() };
        }
    }


}
