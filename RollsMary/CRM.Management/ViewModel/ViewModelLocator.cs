using CRM.Management.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Management.ViewModel {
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
                SimpleIoc.Default.Register<IManagementRepository, ManagementRepository>();
                

            } else {
                SimpleIoc.Default.Register<IManagementRepository, ManagementRepository>();            

            }

        }
      

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IManagementRepository>();         
        }
    }
}
