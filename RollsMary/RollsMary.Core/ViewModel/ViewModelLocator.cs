using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;

using Microsoft.Practices.ServiceLocation;
using RollsMary.Core.ViewModel.UserControls;
using RollsMary.Share.Global;
using System.Collections.Generic;

namespace RollsMary.Core.ViewModel {

    public class ViewModelLocator {

        static ViewModelLocator() {
            try {
                ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

                if (ViewModelBase.IsInDesignModeStatic) {
                    //Add design data later
                    SimpleIoc.Default.Register<ISignalRHubService, DesignSignalRHubService>();
                    SimpleIoc.Default.Register<List<ISignalRHubService>>(() => new List<ISignalRHubService>() { new DesignSignalRHubService() });
                    SimpleIoc.Default.Register<Service.ICoreRepository, Service.CoreRepository>();
                    //SimpleIoc.Default.Register<MainViewModel>();
                    SimpleIoc.Default.Register<AgentNavigateHistoryViewModel>();
                    SimpleIoc.Default.Register<NavigateHistoryViewModel>();
                    SimpleIoc.Default.Register<ShiftCutViewModel>();
                    SimpleIoc.Default.Register<LoginViewModel>();
                    SimpleIoc.Default.Register<NavigationBarViewModel>();
                    SimpleIoc.Default.Register<ChangeCompViewModel>();
                    SimpleIoc.Default.Register<ProfileViewModel>();
                    SimpleIoc.Default.Register<TelExtViewModel>();
                    SimpleIoc.Default.Register<CiscoBarMessageViewModel>();
                    SimpleIoc.Default.Register<DeptNotificationLstViewModel>();
                } else {
                    SimpleIoc.Default.Register<ISignalRHubService, SignalRHubService>();
                    SimpleIoc.Default.Register<List<ISignalRHubService>>(() => new List<ISignalRHubService>() { new RollsMarySignalRHubService(), new SiteSignalRHubService() });
                    SimpleIoc.Default.Register<Service.ICoreRepository, Service.CoreRepository>();
                    //SimpleIoc.Default.Register<MainViewModel>();
                    SimpleIoc.Default.Register<AgentNavigateHistoryViewModel>();
                    SimpleIoc.Default.Register<NavigateHistoryViewModel>();
                    SimpleIoc.Default.Register<ShiftCutViewModel>();
                    SimpleIoc.Default.Register<LoginViewModel>();
                    SimpleIoc.Default.Register<NavigationBarViewModel>();
                    SimpleIoc.Default.Register<ChangeCompViewModel>();
                    SimpleIoc.Default.Register<ProfileViewModel>();
                    SimpleIoc.Default.Register<TelExtViewModel>();
                    SimpleIoc.Default.Register<CiscoBarMessageViewModel>();
                    SimpleIoc.Default.Register<DeptNotificationLstViewModel>();
                }
            } catch (System.Exception _ex) {
                throw _ex;
            }
        }

        public static MainViewModel Main {
            get {
                if (SimpleIoc.Default.IsRegistered<MainViewModel>()) {
                    ServiceLocator.Current.GetInstance<MainViewModel>().Cleanup();
                    SimpleIoc.Default.Unregister<MainViewModel>();
                }

                SimpleIoc.Default.Register<MainViewModel>();
                //ResetMain();
                return ServiceLocator.Current.GetInstance<MainViewModel>();
            }
        }

        public static AgentNavigateHistoryViewModel AgentNavigateHistory(string pKey) {
            string _key = Func.Get_RealKey<AgentNavigateHistoryViewModel>(pKey);
            return ServiceLocator.Current.GetInstance<AgentNavigateHistoryViewModel>(_key);
        }

        public static NavigateHistoryViewModel NavigateHistory(string pKey) {
            string _key = Func.Get_RealKey<NavigateHistoryViewModel>(pKey);
            return ServiceLocator.Current.GetInstance<NavigateHistoryViewModel>(_key);
        }

        public static NavigationBarViewModel NavigationBar(string pKey) {
            string _key = Func.Get_RealKey<NavigationBarViewModel>(pKey);
            return ServiceLocator.Current.GetInstance<NavigationBarViewModel>(_key);
        }

        public static ShiftCutViewModel ShiftCut(string pKey) {
            string _key = Func.Get_RealKey<ShiftCutViewModel>(pKey);
            return ServiceLocator.Current.GetInstance<ShiftCutViewModel>(_key);
        }

        public static DeptNotificationLstViewModel DeptNotificationLst(string pKey) {
            string _key = Func.Get_RealKey<DeptNotificationLstViewModel>(pKey);
            return ServiceLocator.Current.GetInstance<DeptNotificationLstViewModel>(_key);
        }

        public static LoginViewModel Login {
            get {
                return ServiceLocator.Current.GetInstance<LoginViewModel>();
            }
        }

        public static ChangeCompViewModel ChangeComp {
            get { return ServiceLocator.Current.GetInstance<ChangeCompViewModel>(); }
        }

        public static ProfileViewModel Profile {
            get { return ServiceLocator.Current.GetInstance<ProfileViewModel>(); }
        }

        public static TelExtViewModel TelExt {
            get { return ServiceLocator.Current.GetInstance<TelExtViewModel>(); }
        }

        public static CiscoBarMessageViewModel CiscoBarMessage {
            get { return ServiceLocator.Current.GetInstance<CiscoBarMessageViewModel>(); }
        }

        public static void ResetMain() {
            if (SimpleIoc.Default.IsRegistered<MainViewModel>()) {
                //if (ServiceLocator.Current.GetInstance<MainViewModel>() != null) {
                //    ServiceLocator.Current.GetInstance<MainViewModel>().Cleanup();
                SimpleIoc.Default.Unregister<MainViewModel>();
                //}
            }
            //else
            SimpleIoc.Default.Register<MainViewModel>();
        }

        public static void ResetLogin() {
            if (SimpleIoc.Default.IsRegistered<LoginViewModel>())
                SimpleIoc.Default.Unregister<LoginViewModel>();
            SimpleIoc.Default.Register<LoginViewModel>();
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<SignalRHubService>();
            SimpleIoc.Default.Unregister<MainViewModel>();
            SimpleIoc.Default.Unregister<AgentNavigateHistoryViewModel>();
            SimpleIoc.Default.Unregister<NavigateHistoryViewModel>();
            SimpleIoc.Default.Unregister<ShiftCutViewModel>();
            SimpleIoc.Default.Unregister<LoginViewModel>();
            SimpleIoc.Default.Unregister<ChangeCompViewModel>();
            SimpleIoc.Default.Unregister<ProfileViewModel>();
            SimpleIoc.Default.Unregister<DeptNotificationLstViewModel>();
        }
    }
}