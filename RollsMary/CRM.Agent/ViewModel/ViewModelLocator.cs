using CRM.Agent.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;
namespace CRM.Agent.ViewModel {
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
                SimpleIoc.Default.Register<IAgentRepository, AgentRepository>();               
                SimpleIoc.Default.Register<AccountRelationshipsAnalysisLstViewModel>();
                SimpleIoc.Default.Register<AccountRelationshipsAnalysisDtlViewModel>();                
                SimpleIoc.Default.Register<AlterationOfShareLstViewModel>();
                SimpleIoc.Default.Register<AlterationOfShareDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IAgentRepository, AgentRepository>();               
                SimpleIoc.Default.Register<AccountRelationshipsAnalysisLstViewModel>();
                SimpleIoc.Default.Register<AccountRelationshipsAnalysisDtlViewModel>();               
                SimpleIoc.Default.Register<AlterationOfShareLstViewModel>();
                SimpleIoc.Default.Register<AlterationOfShareDtlViewModel>();
            }

        }
       
        #region Account Relationshipsnalysis

        internal static AccountRelationshipsAnalysisLstViewModel AccountRelationshipsAnalysisLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AccountRelationshipsAnalysisLstViewModel>(pKey);
            AccountRelationshipsAnalysisLstViewModel _vm = ServiceLocator.Current.GetInstance<AccountRelationshipsAnalysisLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static AccountRelationshipsAnalysisDtlViewModel AccountRelationshipsAnalysisDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<AccountRelationshipsAnalysisDtlViewModel>(pKey);
            AccountRelationshipsAnalysisDtlViewModel _vm = ServiceLocator.Current.GetInstance<AccountRelationshipsAnalysisDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion
      
        #region Alteration Of Share
        internal static AlterationOfShareLstViewModel AlterationOfShareLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AlterationOfShareLstViewModel>(pKey);
            AlterationOfShareLstViewModel _vm = ServiceLocator.Current.GetInstance<AlterationOfShareLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static AlterationOfShareDtlViewModel AlterationOfShareDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<AlterationOfShareDtlViewModel>(pKey);
            AlterationOfShareDtlViewModel _vm = ServiceLocator.Current.GetInstance<AlterationOfShareDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IAgentRepository>();           
            SimpleIoc.Default.Unregister<AccountRelationshipsAnalysisLstViewModel>();
            SimpleIoc.Default.Unregister<AccountRelationshipsAnalysisDtlViewModel>();           
            SimpleIoc.Default.Unregister<AlterationOfShareLstViewModel>();
            SimpleIoc.Default.Unregister<AlterationOfShareDtlViewModel>();
        }
    }
}
