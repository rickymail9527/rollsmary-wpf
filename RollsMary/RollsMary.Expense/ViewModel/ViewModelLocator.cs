using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Expense.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Service.IExpenseRepository, Service.ExpenseRepository>();

                SimpleIoc.Default.Register<Popup.HotelRoomPrintoutPreviewViewModel>();
                SimpleIoc.Default.Register<ExpTranCardDtlViewModel>();
                SimpleIoc.Default.Register<ExpTranCardLstViewModel>();
                SimpleIoc.Default.Register<ExpTranLstViewModel>();
                SimpleIoc.Default.Register<ExpTranOtherLstViewModel>();
                SimpleIoc.Default.Register<ExpTranOtherDtlViewModel>();
                SimpleIoc.Default.Register<AgentCardLstViewModel>();
                SimpleIoc.Default.Register<AgentCardDtlViewModel>();
                SimpleIoc.Default.Register<AgentCardCashTranViewModel>();
                SimpleIoc.Default.Register<AgentCardCreditTranViewModel>();
                SimpleIoc.Default.Register<SetCreditViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardLstViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardDtlViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardApplyLstViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardCreditViewModel>();
                SimpleIoc.Default.Register<ExpTranSunPosLstViewModel>();
                SimpleIoc.Default.Register<ExpTranSunPosDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<Service.IExpenseRepository, Service.ExpenseRepository>();

                SimpleIoc.Default.Register<Popup.HotelRoomPrintoutPreviewViewModel>();
                SimpleIoc.Default.Register<ExpTranCardDtlViewModel>();
                SimpleIoc.Default.Register<ExpTranCardLstViewModel>();
                SimpleIoc.Default.Register<ExpTranLstViewModel>();
                SimpleIoc.Default.Register<ExpTranOtherLstViewModel>();
                SimpleIoc.Default.Register<ExpTranOtherDtlViewModel>();
                SimpleIoc.Default.Register<AgentCardLstViewModel>();
                SimpleIoc.Default.Register<AgentCardDtlViewModel>();
                SimpleIoc.Default.Register<AgentCardCashTranViewModel>();
                SimpleIoc.Default.Register<AgentCardCreditTranViewModel>();
                SimpleIoc.Default.Register<SetCreditViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardLstViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardDtlViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardApplyLstViewModel>();
                SimpleIoc.Default.Register<BTMVisaCardCreditViewModel>();
                SimpleIoc.Default.Register<ExpTranSunPosLstViewModel>();
                SimpleIoc.Default.Register<ExpTranSunPosDtlViewModel>();
            }


        }


        public static Popup.HotelRoomPrintoutPreviewViewModel HotelRoomPrintoutPreview(string pKey) {
            string _key = Func.Get_RealKey<Popup.HotelRoomPrintoutPreviewViewModel>(pKey);
            Popup.HotelRoomPrintoutPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.HotelRoomPrintoutPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpTranCardDtlViewModel ExpTranCardDtl(string pKey) {
            string _key = Func.Get_RealKey<ExpTranCardDtlViewModel>(pKey);
            ExpTranCardDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranCardDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ExpTranCardLstViewModel ExpTranCardLst(string pKey) {
            string _key = Func.Get_RealKey<ExpTranCardLstViewModel>(pKey);
            ExpTranCardLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranCardLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ExpTranLstViewModel ExpTranLst(string pKey) {
            string _key = Func.Get_RealKey<ExpTranLstViewModel>(pKey);
            ExpTranLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpTranOtherLstViewModel ExpTranOtherLst(string pKey) {
            string _key = Func.Get_RealKey<ExpTranOtherLstViewModel>(pKey);
            ExpTranOtherLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranOtherLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpTranOtherDtlViewModel ExpTranOtherDtl(string pKey) {
            string _key = Func.Get_RealKey<ExpTranOtherDtlViewModel>(pKey);
            ExpTranOtherDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranOtherDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentCardLstViewModel AgentCardLst(string pKey) {
            string _key = Func.Get_RealKey<AgentCardLstViewModel>(pKey);
            AgentCardLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentCardLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static AgentCardDtlViewModel AgentCardDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentCardDtlViewModel>(pKey);
            AgentCardDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentCardDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentCardCashTranViewModel AgentCardCashTran(string pKey) {
            string _key = Func.Get_RealKey<AgentCardCashTranViewModel>(pKey);
            AgentCardCashTranViewModel _vm = ServiceLocator.Current.GetInstance<AgentCardCashTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentCardCreditTranViewModel AgentCardCreditTran(string pKey) {
            string _key = Func.Get_RealKey<AgentCardCreditTranViewModel>(pKey);
            AgentCardCreditTranViewModel _vm = ServiceLocator.Current.GetInstance<AgentCardCreditTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SetCreditViewModel SetCredit(string pKey) {
            string _key = Func.Get_RealKey<SetCreditViewModel>(pKey);
            SetCreditViewModel _vm = ServiceLocator.Current.GetInstance<SetCreditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BTMVisaCardLstViewModel BTMVisaCardLst(string pKey) {
            string _key = Func.Get_RealKey<BTMVisaCardLstViewModel>(pKey);
            BTMVisaCardLstViewModel _vm = ServiceLocator.Current.GetInstance<BTMVisaCardLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BTMVisaCardDtlViewModel BTMVisaCardDtl(string pKey) {
            string _key = Func.Get_RealKey<BTMVisaCardDtlViewModel>(pKey);
            BTMVisaCardDtlViewModel _vm = ServiceLocator.Current.GetInstance<BTMVisaCardDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BTMVisaCardApplyLstViewModel BTMVisaCardApplyLst(string pKey) {
            string _key = Func.Get_RealKey<BTMVisaCardApplyLstViewModel>(pKey);
            BTMVisaCardApplyLstViewModel _vm = ServiceLocator.Current.GetInstance<BTMVisaCardApplyLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BTMVisaCardCreditViewModel BTMVisaCardCredit(string pKey) {
            string _key = Func.Get_RealKey<BTMVisaCardCreditViewModel>(pKey);
            BTMVisaCardCreditViewModel _vm = ServiceLocator.Current.GetInstance<BTMVisaCardCreditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpTranSunPosLstViewModel ExpTranSunPosLst(string pKey) {
            string _key = Func.Get_RealKey<ExpTranSunPosLstViewModel>(pKey);
            ExpTranSunPosLstViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranSunPosLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ExpTranSunPosDtlViewModel ExpTranSunPosDtl(string pKey) {
            string _key = Func.Get_RealKey<ExpTranSunPosDtlViewModel>(pKey);
            ExpTranSunPosDtlViewModel _vm = ServiceLocator.Current.GetInstance<ExpTranSunPosDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {

            SimpleIoc.Default.Unregister<Service.IExpenseRepository>();

            SimpleIoc.Default.Unregister<Popup.HotelRoomPrintoutPreviewViewModel>();
            SimpleIoc.Default.Unregister<ExpTranCardDtlViewModel>();
            SimpleIoc.Default.Unregister<ExpTranCardLstViewModel>();
            SimpleIoc.Default.Unregister<ExpTranLstViewModel>();
            SimpleIoc.Default.Unregister<ExpTranOtherLstViewModel>();
            SimpleIoc.Default.Unregister<ExpTranOtherDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentCardLstViewModel>();
            SimpleIoc.Default.Unregister<AgentCardDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentCardCashTranViewModel>();
            SimpleIoc.Default.Unregister<AgentCardCreditTranViewModel>();
            SimpleIoc.Default.Unregister<SetCreditViewModel>();
            SimpleIoc.Default.Unregister<BTMVisaCardLstViewModel>();
            SimpleIoc.Default.Unregister<BTMVisaCardDtlViewModel>();
            SimpleIoc.Default.Unregister<BTMVisaCardApplyLstViewModel>();
            SimpleIoc.Default.Unregister<BTMVisaCardCreditViewModel>();
            SimpleIoc.Default.Unregister<ExpTranSunPosLstViewModel>();
            SimpleIoc.Default.Unregister<ExpTranSunPosDtlViewModel>();
        }
    }
}
