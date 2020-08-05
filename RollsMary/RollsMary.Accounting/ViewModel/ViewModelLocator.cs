/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Accounting.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Accounting.ViewModel.Popup;
using RollsMary.Share.Global;

namespace RollsMary.Accounting.ViewModel {
    /// <summary>
    /// This class contains static references to all the view models in the
    /// application and provides an entry point for the bindings.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Accounting.Service.IAccountingRepository, Accounting.Service.AccountingRepository>();
                SimpleIoc.Default.Register<ChartOfAccViewModel>();
                SimpleIoc.Default.Register<ChartOfAccDtlViewModel>();
                SimpleIoc.Default.Register<DepartmentLstViewModel>();
                SimpleIoc.Default.Register<DepartmentDtlViewModel>();
                SimpleIoc.Default.Register<VouDtlLstEnquiryViewModel>();
                SimpleIoc.Default.Register<ActionVouImageViewModel>();
                SimpleIoc.Default.Register<VouLstViewModel>();
                SimpleIoc.Default.Register<VouDtlViewModel>();
                SimpleIoc.Default.Register<FxRateLstViewModel>();
                SimpleIoc.Default.Register<FxRateDtlViewModel>();
                SimpleIoc.Default.Register<CompExpShareLstViewModel>();
                SimpleIoc.Default.Register<CompExpShareDtlViewModel>();
                SimpleIoc.Default.Register<BalanceSheetViewModel>();
                SimpleIoc.Default.Register<ProfitAndLossViewModel>();
                SimpleIoc.Default.Register<ProfitAndLossStandardViewModel>();
                SimpleIoc.Default.Register<ActionVouDtlViewModel>();
                SimpleIoc.Default.Register<MiscLstViewModel>();
                SimpleIoc.Default.Register<MiscDtlViewModel>();
                SimpleIoc.Default.Register<CompSalaryLstViewModel>();
                SimpleIoc.Default.Register<CompSalaryDtlViewModel>();
                SimpleIoc.Default.Register<IncomeLstViewModel>();
                SimpleIoc.Default.Register<IncomeDtlViewModel>();
                SimpleIoc.Default.Register<IncomeDividendLstViewModel>();
                SimpleIoc.Default.Register<IncomeDividendDtlViewModel>();
                SimpleIoc.Default.Register<SupportCompLstViewModel>();
                SimpleIoc.Default.Register<SupportCompDtlViewModel>();
                SimpleIoc.Default.Register<BonusRateSetLstViewModel>();
                SimpleIoc.Default.Register<BonusRateSetDtlViewModel>();
                SimpleIoc.Default.Register<ExpLstViewModel>();
                SimpleIoc.Default.Register<ExpDtlViewModel>();
                SimpleIoc.Default.Register<BonusAchievementRateSetLstViewModel>();
                SimpleIoc.Default.Register<BonusAchievementRateSetDtlViewModel>();
                SimpleIoc.Default.Register<SUNERPCefAgentDividendViewModel>();
            } else {
                SimpleIoc.Default.Register<Accounting.Service.IAccountingRepository, Accounting.Service.AccountingRepository>();
                SimpleIoc.Default.Register<ChartOfAccViewModel>();
                SimpleIoc.Default.Register<ChartOfAccDtlViewModel>();
                SimpleIoc.Default.Register<Service.IAccountingRepository, Service.AccountingRepository>();
                SimpleIoc.Default.Register<DepartmentLstViewModel>();
                SimpleIoc.Default.Register<DepartmentDtlViewModel>();
                SimpleIoc.Default.Register<VouDtlLstEnquiryViewModel>();
                SimpleIoc.Default.Register<ActionVouImageViewModel>();
                SimpleIoc.Default.Register<VouLstViewModel>();
                SimpleIoc.Default.Register<VouDtlViewModel>();
                SimpleIoc.Default.Register<FxRateLstViewModel>();
                SimpleIoc.Default.Register<FxRateDtlViewModel>();
                SimpleIoc.Default.Register<CompExpShareLstViewModel>();
                SimpleIoc.Default.Register<CompExpShareDtlViewModel>();
                SimpleIoc.Default.Register<BalanceSheetViewModel>();
                SimpleIoc.Default.Register<ProfitAndLossViewModel>();
                SimpleIoc.Default.Register<ProfitAndLossStandardViewModel>();
                SimpleIoc.Default.Register<ActionVouDtlViewModel>();
                SimpleIoc.Default.Register<MiscLstViewModel>();
                SimpleIoc.Default.Register<MiscDtlViewModel>();
                SimpleIoc.Default.Register<CompSalaryLstViewModel>();
                SimpleIoc.Default.Register<CompSalaryDtlViewModel>();
                SimpleIoc.Default.Register<IncomeLstViewModel>();
                SimpleIoc.Default.Register<IncomeDtlViewModel>();
                SimpleIoc.Default.Register<IncomeDividendLstViewModel>();
                SimpleIoc.Default.Register<IncomeDividendDtlViewModel>();
                SimpleIoc.Default.Register<SupportCompLstViewModel>();
                SimpleIoc.Default.Register<SupportCompDtlViewModel>();
                SimpleIoc.Default.Register<BonusRateSetLstViewModel>();
                SimpleIoc.Default.Register<BonusRateSetDtlViewModel>();
                SimpleIoc.Default.Register<ExpLstViewModel>();
                SimpleIoc.Default.Register<ExpDtlViewModel>();
                SimpleIoc.Default.Register<BonusAchievementRateSetLstViewModel>();
                SimpleIoc.Default.Register<BonusAchievementRateSetDtlViewModel>();
                SimpleIoc.Default.Register<SUNERPCefAgentDividendViewModel>();
            }
        }

        public static ChartOfAccViewModel ChartOfAcc(string pKey) {
            string _key = Func.Get_RealKey<ChartOfAccViewModel>(pKey);
            ChartOfAccViewModel _vm = ServiceLocator.Current.GetInstance<ChartOfAccViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ChartOfAccDtlViewModel ChartOfAccDtl(string pKey) {
            string _key = Func.Get_RealKey<ChartOfAccDtlViewModel>(pKey);
            ChartOfAccDtlViewModel _vm = ServiceLocator.Current.GetInstance<ChartOfAccDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static DepartmentLstViewModel DepartmentLst(string pKey) {
            string _key = Func.Get_RealKey<DepartmentLstViewModel>(pKey);
            DepartmentLstViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DepartmentDtlViewModel DepartmentDtl(string pKey) {
            string _key = Func.Get_RealKey<DepartmentDtlViewModel>(pKey);
            DepartmentDtlViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static FxRateLstViewModel FxRateLst(string pKey) {
            string _key = Func.Get_RealKey<FxRateLstViewModel>(pKey);
            FxRateLstViewModel _vm = ServiceLocator.Current.GetInstance<FxRateLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static VouDtlLstEnquiryViewModel VouDtlLstEnquiry(string pKey) {
            string _key = Func.Get_RealKey<VouDtlLstEnquiryViewModel>(pKey);
            VouDtlLstEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<VouDtlLstEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ActionVouImageViewModel ActionVouImage(string pKey) {
            string _key = Func.Get_RealKey<ActionVouImageViewModel>(pKey);
            ActionVouImageViewModel _vm = ServiceLocator.Current.GetInstance<ActionVouImageViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static VouLstViewModel VouLst(string pKey) {
            string _key = Func.Get_RealKey<VouLstViewModel>(pKey);
            VouLstViewModel _vm = ServiceLocator.Current.GetInstance<VouLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static VouDtlViewModel VouDtl(string pKey) {
            string _key = Func.Get_RealKey<VouDtlViewModel>(pKey);
            VouDtlViewModel _vm = ServiceLocator.Current.GetInstance<VouDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static FxRateDtlViewModel FxRateDtl(string pKey) {
            string _key = Func.Get_RealKey<FxRateDtlViewModel>(pKey);
            FxRateDtlViewModel _vm = ServiceLocator.Current.GetInstance<FxRateDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompExpShareLstViewModel CompExpShareLst(string pKey) {
            string _key = Func.Get_RealKey<CompExpShareLstViewModel>(pKey);
            CompExpShareLstViewModel _vm = ServiceLocator.Current.GetInstance<CompExpShareLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompExpShareDtlViewModel CompExpShareDtl(string pKey) {
            string _key = Func.Get_RealKey<CompExpShareDtlViewModel>(pKey);
            CompExpShareDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompExpShareDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BalanceSheetViewModel BalanceSheet(string pKey) {
            string _key = Func.Get_RealKey<BalanceSheetViewModel>(pKey);
            BalanceSheetViewModel _vm = ServiceLocator.Current.GetInstance<BalanceSheetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ProfitAndLossViewModel ProfitAndLoss(string pKey) {
            string _key = Func.Get_RealKey<ProfitAndLossViewModel>(pKey);
            ProfitAndLossViewModel _vm = ServiceLocator.Current.GetInstance<ProfitAndLossViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ProfitAndLossStandardViewModel ProfitAndLossStandard(string pKey) {
            string _key = Func.Get_RealKey<ProfitAndLossStandardViewModel>(pKey);
            ProfitAndLossStandardViewModel _vm = ServiceLocator.Current.GetInstance<ProfitAndLossStandardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ActionVouDtlViewModel ActionVouDtl(string pKey) {
            string _key = Func.Get_RealKey<ActionVouDtlViewModel>(pKey);
            ActionVouDtlViewModel _vm = ServiceLocator.Current.GetInstance<ActionVouDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MiscLstViewModel MiscLst(string pKey) {
            string _key = Func.Get_RealKey<MiscLstViewModel>(pKey);
            MiscLstViewModel _vm = ServiceLocator.Current.GetInstance<MiscLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MiscDtlViewModel MiscDtl(string pKey) {
            string _key = Func.Get_RealKey<MiscDtlViewModel>(pKey);
            MiscDtlViewModel _vm = ServiceLocator.Current.GetInstance<MiscDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompSalaryLstViewModel CompSalaryLst(string pKey) {
            string _key = Func.Get_RealKey<CompSalaryLstViewModel>(pKey);
            CompSalaryLstViewModel _vm = ServiceLocator.Current.GetInstance<CompSalaryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompSalaryDtlViewModel CompSalaryDtl(string pKey) {
            string _key = Func.Get_RealKey<CompSalaryDtlViewModel>(pKey);
            CompSalaryDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompSalaryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static IncomeLstViewModel IncomeLst(string pKey) {
            string _key = Func.Get_RealKey<IncomeLstViewModel>(pKey);
            IncomeLstViewModel _vm = ServiceLocator.Current.GetInstance<IncomeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static IncomeDtlViewModel IncomeDtl(string pKey) {
            string _key = Func.Get_RealKey<IncomeDtlViewModel>(pKey);
            IncomeDtlViewModel _vm = ServiceLocator.Current.GetInstance<IncomeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static IncomeDividendLstViewModel IncomeDividendLst(string pKey) {
            string _key = Func.Get_RealKey<IncomeDividendLstViewModel>(pKey);
            IncomeDividendLstViewModel _vm = ServiceLocator.Current.GetInstance<IncomeDividendLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static IncomeDividendDtlViewModel IncomeDividendDtl(string pKey) {
            string _key = Func.Get_RealKey<IncomeDividendDtlViewModel>(pKey);
            IncomeDividendDtlViewModel _vm = ServiceLocator.Current.GetInstance<IncomeDividendDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SupportCompLstViewModel SupportCompLst(string pKey) {
            string _key = Func.Get_RealKey<SupportCompLstViewModel>(pKey);
            SupportCompLstViewModel _vm = ServiceLocator.Current.GetInstance<SupportCompLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SupportCompDtlViewModel SupportCompDtl(string pKey) {
            string _key = Func.Get_RealKey<SupportCompDtlViewModel>(pKey);
            SupportCompDtlViewModel _vm = ServiceLocator.Current.GetInstance<SupportCompDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BonusRateSetLstViewModel BonusRateSetLst(string pKey) {
            string _key = Func.Get_RealKey<BonusRateSetLstViewModel>(pKey);
            BonusRateSetLstViewModel _vm = ServiceLocator.Current.GetInstance<BonusRateSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BonusRateSetDtlViewModel BonusRateSetDtl(string pKey) {
            string _key = Func.Get_RealKey<BonusRateSetDtlViewModel>(pKey);
            BonusRateSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<BonusRateSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusAchievementRateSetLstViewModel BonusAchievementRateSetLst(string pKey) {
            string _key = Func.Get_RealKey<BonusAchievementRateSetLstViewModel>(pKey);
            BonusAchievementRateSetLstViewModel _vm = ServiceLocator.Current.GetInstance<BonusAchievementRateSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BonusAchievementRateSetDtlViewModel BonusAchievementRateSetDtl(string pKey) {
            string _key = Func.Get_RealKey<BonusAchievementRateSetDtlViewModel>(pKey);
            BonusAchievementRateSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<BonusAchievementRateSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ExpLstViewModel ExpLst(string pKey) {
            string _key = Func.Get_RealKey<ExpLstViewModel>(pKey);
            ExpLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpDtlViewModel ExpDtl(string pKey) {
            string _key = Func.Get_RealKey<ExpDtlViewModel>(pKey);
            ExpDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SUNERPCefAgentDividendViewModel SUNERPCefAgentDividend(string pKey)
        {
            string _key = Func.Get_RealKey<SUNERPCefAgentDividendViewModel>(pKey);
            SUNERPCefAgentDividendViewModel _vm = ServiceLocator.Current.GetInstance<SUNERPCefAgentDividendViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Accounting.Service.IAccountingRepository>();
            SimpleIoc.Default.Unregister<ChartOfAccViewModel>();
            SimpleIoc.Default.Unregister<ChartOfAccDtlViewModel>();
            SimpleIoc.Default.Unregister<Service.IAccountingRepository>();
            SimpleIoc.Default.Unregister<DepartmentLstViewModel>();
            SimpleIoc.Default.Unregister<DepartmentDtlViewModel>();
            SimpleIoc.Default.Unregister<VouDtlLstEnquiryViewModel>();
            SimpleIoc.Default.Unregister<ActionVouImageViewModel>();
            SimpleIoc.Default.Unregister<VouLstViewModel>();
            SimpleIoc.Default.Unregister<VouDtlViewModel>();
            SimpleIoc.Default.Unregister<FxRateLstViewModel>();
            SimpleIoc.Default.Unregister<FxRateDtlViewModel>();
            SimpleIoc.Default.Unregister<CompExpShareLstViewModel>();
            SimpleIoc.Default.Unregister<CompExpShareDtlViewModel>();
            SimpleIoc.Default.Unregister<BalanceSheetViewModel>();
            SimpleIoc.Default.Unregister<ProfitAndLossViewModel>();
            SimpleIoc.Default.Unregister<ProfitAndLossStandardViewModel>();
            SimpleIoc.Default.Unregister<ActionVouDtlViewModel>();
            SimpleIoc.Default.Unregister<MiscLstViewModel>();
            SimpleIoc.Default.Unregister<MiscDtlViewModel>();
            SimpleIoc.Default.Unregister<CompSalaryLstViewModel>();
            SimpleIoc.Default.Unregister<CompSalaryDtlViewModel>();
            SimpleIoc.Default.Unregister<IncomeLstViewModel>();
            SimpleIoc.Default.Unregister<IncomeDtlViewModel>();
            SimpleIoc.Default.Unregister<IncomeDividendLstViewModel>();
            SimpleIoc.Default.Unregister<IncomeDividendDtlViewModel>();
            SimpleIoc.Default.Unregister<SupportCompLstViewModel>();
            SimpleIoc.Default.Unregister<SupportCompDtlViewModel>();
            SimpleIoc.Default.Unregister<BonusRateSetLstViewModel>();
            SimpleIoc.Default.Unregister<BonusRateSetDtlViewModel>();
            SimpleIoc.Default.Unregister<ExpLstViewModel>();
            SimpleIoc.Default.Unregister<ExpDtlViewModel>();
            SimpleIoc.Default.Unregister<BonusAchievementRateSetLstViewModel>();
            SimpleIoc.Default.Unregister<BonusAchievementRateSetDtlViewModel>();
            SimpleIoc.Default.Unregister<SUNERPCefAgentDividendViewModel>();
        }
    }
}