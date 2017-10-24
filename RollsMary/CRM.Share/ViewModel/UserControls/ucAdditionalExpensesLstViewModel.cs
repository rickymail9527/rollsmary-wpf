using CRM.Share.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Windows.Input;

namespace CRM.Share.ViewModel.UserControls {

    /// <summary>
    /// CRM > ucAdditionalExpensesLstViewModel
    /// </summary>
    public class ucAdditionalExpensesLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ucAdditionalExpensesLstViewModel>(TypeKey);
            /**************************************************************/
        }

        //public ucAdditionalExpensesLstViewModel() {
        //}

        #region private properties

        private bool __isEnableAddAdditionalExpBtn = true;

        public bool IsEnableAddAdditionalExpBtn {
            get { return this.__isEnableAddAdditionalExpBtn; }
            set {
                Set(() => IsEnableAddAdditionalExpBtn, ref __isEnableAddAdditionalExpBtn, value);
                RaisePropertyChanged("IsEnableAddAdditionalExpBtn");
            }
        }

        private bool __isEnableDeleteAdditionalExpBtn = true;

        public bool IsEnableDeleteAdditionalExpBtn {
            get { return this.__isEnableDeleteAdditionalExpBtn; }
            set {
                Set(() => IsEnableDeleteAdditionalExpBtn, ref __isEnableDeleteAdditionalExpBtn, value);
                RaisePropertyChanged("IsEnableDeleteAdditionalExpBtn");
            }
        }

        private bool __isEnableEditAdditionalExpBtn = true;

        public bool IsEnableEditAdditionalExpBtn {
            get { return this.__isEnableEditAdditionalExpBtn; }
            set {
                Set(() => IsEnableEditAdditionalExpBtn, ref __isEnableEditAdditionalExpBtn, value);
                RaisePropertyChanged("IsEnableEditAdditionalExpBtn");
            }
        }

        private bool __isVisibleAddAdditionalExpBtn = true;

        public bool IsVisibleAddAdditionalExpBtn {
            get { return this.__isVisibleAddAdditionalExpBtn; }
            set {
                Set(() => IsVisibleAddAdditionalExpBtn, ref __isVisibleAddAdditionalExpBtn, value);
                RaisePropertyChanged("IsVisibleAddAdditionalExpBtn");
            }
        }

        private bool __isVisibleDeleteAdditionalExpBtn = true;

        public bool IsVisibleDeleteAdditionalExpBtn {
            get { return this.__isVisibleDeleteAdditionalExpBtn; }
            set {
                Set(() => IsVisibleDeleteAdditionalExpBtn, ref __isVisibleDeleteAdditionalExpBtn, value);
                RaisePropertyChanged("IsVisibleDeleteAdditionalExpBtn");
            }
        }

        private bool __isVisibleEditAdditionalExpBtn = true;

        public bool IsVisibleEditAdditionalExpBtn {
            get { return this.__isVisibleEditAdditionalExpBtn; }
            set {
                Set(() => IsVisibleEditAdditionalExpBtn, ref __isVisibleEditAdditionalExpBtn, value);
                RaisePropertyChanged("IsVisibleEditAdditionalExpBtn");
            }
        }

        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADDITIONALEXPENSELST;
            ModuleTitle = "Additional Expenses";
            base.Set_ViewModel();
        }

        #region Data Binding

        private AdditionalExpensesModel __additionalExpensesDtl;

        public AdditionalExpensesModel AdditionalExpensesDtl {
            get {
                if (__additionalExpensesDtl == null) {
                    __additionalExpensesDtl = new AdditionalExpensesModel();
                }
                return __additionalExpensesDtl;
            }
            set {
                Set(() => AdditionalExpensesDtl, ref __additionalExpensesDtl, value);
            }
        }

        private List<AdditionalExpensesDetails> __additionalExpensesList;

        public List<AdditionalExpensesDetails> AdditionalExpensesList {
            get { return __additionalExpensesList; }
            set { Set(() => AdditionalExpensesList, ref __additionalExpensesList, value); }
        }

        private string __wOtherExpText;

        public string wOtherExpText {
            get { return __wOtherExpText; }
            set { Set(() => wOtherExpText, ref __wOtherExpText, value); }
        }

        private bool __isEnable = true;

        public bool IsEnable {
            get { return this.__isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        #endregion Data Binding

        #region Commands

        private ICommand __addAdditonalExpensesCmd;

        public ICommand AddAdditonalExpensesCmd {
            get { return __addAdditonalExpensesCmd; }
            set { Set(() => AddAdditonalExpensesCmd, ref __addAdditonalExpensesCmd, value); }
        }

        private ICommand __editAdditionalExpCmd;

        public ICommand EditAdditionalExpCmd {
            get { return __editAdditionalExpCmd; }
            set { Set(() => EditAdditionalExpCmd, ref __editAdditionalExpCmd, value); }
        }

        private ICommand __deleteAdditionalExpCmd;

        public ICommand DeleteAdditionalExpCmd {
            get { return __deleteAdditionalExpCmd; }
            set { Set(() => DeleteAdditionalExpCmd, ref __deleteAdditionalExpCmd, value); }
        }

        #endregion Commands
    }
}