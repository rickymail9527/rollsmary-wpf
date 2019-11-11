using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Poker.ViewModel.Popup;
using RollsMary.Share.Global;

namespace RollsMary.Poker.ViewModel {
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
                //  SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                SimpleIoc.Default.Register<Service.IPokerRepository, Service.PokerRepository>();
                SimpleIoc.Default.Register<PokerLstViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PokerDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerAgentAddCapitalViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceAddCapitalViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerEndViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceBettingViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranEditViewModel>();
                SimpleIoc.Default.Register<PokerCentreDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerCentreConfirmViewModel>();
                SimpleIoc.Default.Register<PokerCommRateSetViewModel>();
                SimpleIoc.Default.Register<PokerRatioViewModel>();
                SimpleIoc.Default.Register<PokerAmtTypeViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranDetailViewModel>();
                SimpleIoc.Default.Register<PokerQueueLstManagementViewModel>();
                SimpleIoc.Default.Register<PokerQueueDtlViewModel>();
                SimpleIoc.Default.Register<PokerAgentRollLstViewModel>();
                SimpleIoc.Default.Register<PokerAgentRollManagementViewModel>();
                SimpleIoc.Default.Register<PokerRemarkViewModel>();
                SimpleIoc.Default.Register<PopupPokerSendSMSViewModel>();
                SimpleIoc.Default.Register<PokerSettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<PokerSettleItemSetDtlViewModel>();
                SimpleIoc.Default.Register<PokerLstV2ViewModel>();
                SimpleIoc.Default.Register<PokerDtlV2ViewModel>();
                SimpleIoc.Default.Register<PokerLevelViewModel>();
                SimpleIoc.Default.Register<PokerNewsDtlViewModel>();
                SimpleIoc.Default.Register<PokerNewsLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerNewsContentDtlViewModel>();
                SimpleIoc.Default.Register<PokerAgentLstViewModel>();
                SimpleIoc.Default.Register<PokerAgentDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerEventDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerTranViewModel>();
                SimpleIoc.Default.Register<PopupPokerAddCustViewModel>();
            } else {
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                //  SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                SimpleIoc.Default.Register<Service.IPokerRepository, Service.PokerRepository>();
                SimpleIoc.Default.Register<PokerLstViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PokerDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerAgentAddCapitalViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceAddCapitalViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerEndViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceBettingViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranEditViewModel>();
                SimpleIoc.Default.Register<PokerCentreDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerCentreConfirmViewModel>();
                SimpleIoc.Default.Register<PokerCommRateSetViewModel>();
                SimpleIoc.Default.Register<PokerRatioViewModel>();
                SimpleIoc.Default.Register<PokerAmtTypeViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranDetailViewModel>();
                SimpleIoc.Default.Register<PokerQueueLstManagementViewModel>();
                SimpleIoc.Default.Register<PokerQueueDtlViewModel>();
                SimpleIoc.Default.Register<PokerAgentRollLstViewModel>();
                SimpleIoc.Default.Register<PokerAgentRollManagementViewModel>();
                SimpleIoc.Default.Register<PokerRemarkViewModel>();
                SimpleIoc.Default.Register<PopupPokerSendSMSViewModel>();
                SimpleIoc.Default.Register<PokerSettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<PokerSettleItemSetDtlViewModel>();
                SimpleIoc.Default.Register<PokerLstV2ViewModel>();
                SimpleIoc.Default.Register<PokerDtlV2ViewModel>();
                SimpleIoc.Default.Register<PokerLevelViewModel>();
                SimpleIoc.Default.Register<PokerNewsDtlViewModel>();
                SimpleIoc.Default.Register<PokerNewsLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerNewsContentDtlViewModel>();
                SimpleIoc.Default.Register<PokerAgentLstViewModel>();
                SimpleIoc.Default.Register<PokerAgentDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerEventDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerTranViewModel>();
                SimpleIoc.Default.Register<PopupPokerAddCustViewModel>();
            }

        }

        public static PokerLstViewModel PokerLstView(string pKey) {


            string _key = Func.Get_RealKey<PokerLstViewModel>(pKey);

            PokerLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PokerDtlViewModel PokerDtlView(string pKey) {


            string _key = Func.Get_RealKey<PokerDtlViewModel>(pKey);

            PokerDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PopupPokerInsuranceTranDetailViewModel PopupPokerInsuranceTranDetailView(string pKey) {


            string _key = Func.Get_RealKey<PopupPokerInsuranceTranDetailViewModel>(pKey);

            PopupPokerInsuranceTranDetailViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceTranDetailViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static PopupPokerInsuranceTranEditViewModel PopupPokerInsuranceTranEditView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceTranEditViewModel>(pKey);
            PopupPokerInsuranceTranEditViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceTranEditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerInsuranceBettingViewModel PopupPokerInsuranceBettingView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceBettingViewModel>(pKey);
            PopupPokerInsuranceBettingViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceBettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerEndViewModel PopupPokerEndView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerEndViewModel>(pKey);
            PopupPokerEndViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerEndViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PokerApproveLstViewModel PokerApproveLstView(string pKey) {
            string _key = Func.Get_RealKey<PokerApproveLstViewModel>(pKey);

            PokerApproveLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerApproveLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerAgentRollLstViewModel PokerAgentRollLstView(string pKey) {
            string _key = Func.Get_RealKey<PokerAgentRollLstViewModel>(pKey);

            PokerAgentRollLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerAgentRollLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerAgentRollManagementViewModel PokerAgentRollManagementView(string pKey) {
            string _key = Func.Get_RealKey<PokerAgentRollManagementViewModel>(pKey);

            PokerAgentRollManagementViewModel _vm = ServiceLocator.Current.GetInstance<PokerAgentRollManagementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerAgentAddCapitalViewModel PopupPokerAgentAddCapitalView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerAgentAddCapitalViewModel>(pKey);
            PopupPokerAgentAddCapitalViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerAgentAddCapitalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerInsuranceAddCapitalViewModel PopupPokerInsuranceAddCapitalView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceAddCapitalViewModel>(pKey);
            PopupPokerInsuranceAddCapitalViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceAddCapitalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static PokerCentreDtlViewModel PokerCentreDtlViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerCentreDtlViewModel>(pKey);
            PokerCentreDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerCentreDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerCentreConfirmViewModel PopupPokerCentreConfirmViewModel(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerCentreConfirmViewModel>(pKey);
            PopupPokerCentreConfirmViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerCentreConfirmViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerCommRateSetViewModel PokerCommRateSetViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerCommRateSetViewModel>(pKey);
            PokerCommRateSetViewModel _vm = ServiceLocator.Current.GetInstance<PokerCommRateSetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerRatioViewModel PokerRatioViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerRatioViewModel>(pKey);
            PokerRatioViewModel _vm = ServiceLocator.Current.GetInstance<PokerRatioViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerAmtTypeViewModel PokerAmtTypeViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerAmtTypeViewModel>(pKey);
            PokerAmtTypeViewModel _vm = ServiceLocator.Current.GetInstance<PokerAmtTypeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerQueueLstManagementViewModel PokerQueueLstManagementViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerQueueLstManagementViewModel>(pKey);
            PokerQueueLstManagementViewModel _vm = ServiceLocator.Current.GetInstance<PokerQueueLstManagementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerQueueDtlViewModel PokerQueueDtlViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerQueueDtlViewModel>(pKey);
            PokerQueueDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerQueueDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerRemarkViewModel PlaceRemarkViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerRemarkViewModel>(pKey);
            PokerRemarkViewModel _vm = ServiceLocator.Current.GetInstance<PokerRemarkViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerSendSMSViewModel PopupPokerSendSMSViewModel(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerSendSMSViewModel>(pKey);
            PopupPokerSendSMSViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerSendSMSViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerSettleItemSetLstViewModel PokerSettleItemSetLst(string pKey) {
            string _key = Func.Get_RealKey<PokerSettleItemSetLstViewModel>(pKey);
            PokerSettleItemSetLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerSettleItemSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerSettleItemSetDtlViewModel PokerSettleItemSetDtl(string pKey) {
            string _key = Func.Get_RealKey<PokerSettleItemSetDtlViewModel>(pKey);
            PokerSettleItemSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerSettleItemSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PokerLstV2ViewModel PokerLstV2(string pKey) {
            string _key = Func.Get_RealKey<PokerLstV2ViewModel>(pKey);
            PokerLstV2ViewModel _vm = ServiceLocator.Current.GetInstance<PokerLstV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerDtlV2ViewModel PokerDtlV2(string pKey) {
            string _key = Func.Get_RealKey<PokerDtlV2ViewModel>(pKey);
            PokerDtlV2ViewModel _vm = ServiceLocator.Current.GetInstance<PokerDtlV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerLevelViewModel PokerLevel(string pKey) {
            string _key = Func.Get_RealKey<PokerLevelViewModel>(pKey);
            PokerLevelViewModel _vm = ServiceLocator.Current.GetInstance<PokerLevelViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PokerNewsDtlViewModel PokerNewsDtl(string pKey) {
            string _key = Func.Get_RealKey<PokerNewsDtlViewModel>(pKey);
            PokerNewsDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerNewsDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerNewsLstViewModel PokerNewsLst(string pKey) {
            string _key = Func.Get_RealKey<PokerNewsLstViewModel>(pKey);
            PokerNewsLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerNewsLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerNewsContentDtlViewModel PopupPokerNewsContentDtl(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerNewsContentDtlViewModel>(pKey);
            PopupPokerNewsContentDtlViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerNewsContentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PokerAgentLstViewModel PokerAgentLst(string pKey) {
            string _key = Func.Get_RealKey<PokerAgentLstViewModel>(pKey);
            PokerAgentLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerAgentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerAgentDtlViewModel PokerAgentDtl(string pKey) {
            string _key = Func.Get_RealKey<PokerAgentDtlViewModel>(pKey);
            PokerAgentDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerAgentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerEventDtlViewModel PopupPokerEventDtl(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerEventDtlViewModel>(pKey);
            PopupPokerEventDtlViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerEventDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PopupPokerTranViewModel PopupPokerTran(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerTranViewModel>(pKey);
            PopupPokerTranViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerAddCustViewModel PopupPokerAddCust(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerAddCustViewModel>(pKey);
            PopupPokerAddCustViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerAddCustViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IPokerRepository>();
            SimpleIoc.Default.Unregister<PokerLstViewModel>();
            SimpleIoc.Default.Unregister<PokerApproveLstViewModel>();
            SimpleIoc.Default.Unregister<PokerDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerAgentAddCapitalViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceAddCapitalViewModel>();
            SimpleIoc.Default.Unregister<PokerApproveLstViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerEndViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceBettingViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceTranEditViewModel>();
            SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerCentreConfirmViewModel>();
            SimpleIoc.Default.Unregister<PokerCommRateSetViewModel>();
            SimpleIoc.Default.Unregister<PokerRatioViewModel>();
            SimpleIoc.Default.Unregister<PokerAmtTypeViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceTranDetailViewModel>();
            SimpleIoc.Default.Unregister<PokerQueueLstManagementViewModel>();
            SimpleIoc.Default.Unregister<PokerQueueDtlViewModel>();
            SimpleIoc.Default.Unregister<PokerAgentRollManagementViewModel>();
            SimpleIoc.Default.Unregister<PokerRemarkViewModel>();
            SimpleIoc.Default.Register<PopupPokerSendSMSViewModel>();
            SimpleIoc.Default.Unregister<PokerSettleItemSetLstViewModel>();
            SimpleIoc.Default.Unregister<PokerSettleItemSetDtlViewModel>();
            SimpleIoc.Default.Unregister<PokerLstV2ViewModel>();
            SimpleIoc.Default.Unregister<PokerDtlV2ViewModel>();
            SimpleIoc.Default.Unregister<PokerLevelViewModel>();
            SimpleIoc.Default.Unregister<PokerNewsDtlViewModel>();
            SimpleIoc.Default.Unregister<PokerNewsLstViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerNewsContentDtlViewModel>();
            SimpleIoc.Default.Unregister<PokerAgentLstViewModel>();
            SimpleIoc.Default.Unregister<PokerAgentDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerEventDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerTranViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerAddCustViewModel>();
        }
    }
}
