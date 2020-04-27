using CRM.Marketing.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Marketing.ViewModel {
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
                SimpleIoc.Default.Register<IMarketingRepository, MarketingRepository>();
                SimpleIoc.Default.Register<ContactTranLstViewModel>();
                SimpleIoc.Default.Register<ContactTranDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventLstViewModel>();
                SimpleIoc.Default.Register<CorpEventDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventAgentDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventGuestDtlViewModel>();
                SimpleIoc.Default.Register<ContactTranParticipantDtlViewModel>();
                SimpleIoc.Default.Register<ContactTranUsrDtlViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<GiftDtlViewModel>();
                SimpleIoc.Default.Register<PreferenceOptionsLstViewModel>();
                SimpleIoc.Default.Register<PreferenceOptionsDtlViewModel>();
                SimpleIoc.Default.Register<AgentPreferenceLstViewModel>();
                SimpleIoc.Default.Register<PromotionSMSAgentLstViewModel>();
                SimpleIoc.Default.Register<PromotionSMSAgentPreviewViewModel>();
                SimpleIoc.Default.Register<OtherContactViewModel>();
            } else {
                SimpleIoc.Default.Register<IMarketingRepository, MarketingRepository>();
                SimpleIoc.Default.Register<ContactTranLstViewModel>();
                SimpleIoc.Default.Register<ContactTranDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventLstViewModel>();
                SimpleIoc.Default.Register<CorpEventDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventAgentDtlViewModel>();
                SimpleIoc.Default.Register<CorpEventGuestDtlViewModel>();
                SimpleIoc.Default.Register<ContactTranParticipantDtlViewModel>();
                SimpleIoc.Default.Register<ContactTranUsrDtlViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<GiftDtlViewModel>();
                SimpleIoc.Default.Register<PreferenceOptionsLstViewModel>();
                SimpleIoc.Default.Register<PreferenceOptionsDtlViewModel>();
                SimpleIoc.Default.Register<AgentPreferenceLstViewModel>();
                SimpleIoc.Default.Register<PromotionSMSAgentLstViewModel>();
                SimpleIoc.Default.Register<PromotionSMSAgentPreviewViewModel>();
                SimpleIoc.Default.Register<OtherContactViewModel>();
            }
        }
        #region Contact Tran
        internal static ContactTranLstViewModel ContactTranLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ContactTranLstViewModel>(pKey);
            ContactTranLstViewModel _vm = ServiceLocator.Current.GetInstance<ContactTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ContactTranDtlViewModel ContactTranDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ContactTranDtlViewModel>(pKey);
            ContactTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<ContactTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ContactTranParticipantDtlViewModel ContactTranParticipantDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ContactTranParticipantDtlViewModel>(pKey);
            ContactTranParticipantDtlViewModel _vm = ServiceLocator.Current.GetInstance<ContactTranParticipantDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ContactTranUsrDtlViewModel ContactTranUsrDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ContactTranUsrDtlViewModel>(pKey);
            ContactTranUsrDtlViewModel _vm = ServiceLocator.Current.GetInstance<ContactTranUsrDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 節目管理
        internal static CorpEventLstViewModel CorpEventLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<CorpEventLstViewModel>(pKey);
            CorpEventLstViewModel _vm = ServiceLocator.Current.GetInstance<CorpEventLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static CorpEventDtlViewModel CorpEventDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CorpEventDtlViewModel>(pKey);
            CorpEventDtlViewModel _vm = ServiceLocator.Current.GetInstance<CorpEventDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static CorpEventAgentDtlViewModel CorpEventAgentDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CorpEventAgentDtlViewModel>(pKey);
            CorpEventAgentDtlViewModel _vm = ServiceLocator.Current.GetInstance<CorpEventAgentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static CorpEventGuestDtlViewModel CorpEventGuestDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<CorpEventGuestDtlViewModel>(pKey);
            CorpEventGuestDtlViewModel _vm = ServiceLocator.Current.GetInstance<CorpEventGuestDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region "送禮/特批"
        internal static GiftLstViewModel GiftLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<GiftLstViewModel>(pKey);
            GiftLstViewModel _vm = ServiceLocator.Current.GetInstance<GiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static GiftDtlViewModel GiftDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<GiftLstViewModel>(pKey);
            GiftDtlViewModel _vm = ServiceLocator.Current.GetInstance<GiftDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region "喜好選項管理"
        internal static PreferenceOptionsLstViewModel PreferenceOptionsLstMain(string pKey) {
            string _key = Func.Get_RealKey<PreferenceOptionsLstViewModel>(pKey);
            PreferenceOptionsLstViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceOptionsLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PreferenceOptionsDtlViewModel PreferenceOptionsDtlMain(string pKey) {
            string _key = Func.Get_RealKey<PreferenceOptionsDtlViewModel>(pKey);
            PreferenceOptionsDtlViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceOptionsDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 客戶喜好調查表
        internal static AgentPreferenceLstViewModel AgentPreferenceLstMain(string pKey) {
            string _key = Func.Get_RealKey<AgentPreferenceLstViewModel>(pKey);
            AgentPreferenceLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentPreferenceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 推廣訊息
        internal static PromotionSMSAgentLstViewModel PromotionSMSAgentLstMain(string pKey) {
            string _key = Func.Get_RealKey<PromotionSMSAgentLstViewModel>(pKey);
            PromotionSMSAgentLstViewModel _vm = ServiceLocator.Current.GetInstance<PromotionSMSAgentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PromotionSMSAgentPreviewViewModel PromotionSMSAgentPreviewMain(string pKey) {
            string _key = Func.Get_RealKey<PromotionSMSAgentPreviewViewModel>(pKey);
            PromotionSMSAgentPreviewViewModel _vm = ServiceLocator.Current.GetInstance<PromotionSMSAgentPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 其他部門接觸
        internal static OtherContactViewModel OtherContactMain(string pKey) {
            string _key = Func.Get_RealKey<OtherContactViewModel>(pKey);
            OtherContactViewModel _vm = ServiceLocator.Current.GetInstance<OtherContactViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IMarketingRepository>();
            SimpleIoc.Default.Unregister<ContactTranLstViewModel>();
            SimpleIoc.Default.Unregister<ContactTranDtlViewModel>();
            SimpleIoc.Default.Unregister<CorpEventLstViewModel>();
            SimpleIoc.Default.Unregister<CorpEventDtlViewModel>();
            SimpleIoc.Default.Unregister<CorpEventAgentDtlViewModel>();
            SimpleIoc.Default.Unregister<CorpEventGuestDtlViewModel>();
            SimpleIoc.Default.Unregister<CorpEventGuestDtlViewModel>();
            SimpleIoc.Default.Unregister<ContactTranParticipantDtlViewModel>();
            SimpleIoc.Default.Unregister<ContactTranUsrDtlViewModel>();
            SimpleIoc.Default.Unregister<GiftLstViewModel>();
            SimpleIoc.Default.Unregister<GiftDtlViewModel>();
            SimpleIoc.Default.Unregister<PreferenceOptionsLstViewModel>();
            SimpleIoc.Default.Unregister<PreferenceOptionsDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentPreferenceLstViewModel>();
            SimpleIoc.Default.Unregister<PromotionSMSAgentLstViewModel>();
            SimpleIoc.Default.Unregister<PromotionSMSAgentPreviewViewModel>();
            SimpleIoc.Default.Unregister<OtherContactViewModel>();
        }
    }
}