using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;

using RollsMary.Base.ViewModel.UserControls;

namespace RollsMary.Base.View.UserControls {

    /// <summary>
    /// Interaction logic for UcRole.xaml
    /// </summary>
    public partial class UcPhotoEnlargeView
        : BaseCore {

        public UcPhotoEnlargeView() {
            if (!SimpleIoc.Default.IsRegistered<UcPhotoEnlargeViewModel>()) {
                SimpleIoc.Default.Register<UcPhotoEnlargeViewModel>();
            }
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(UcPhotoEnlargeViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<UcPhotoEnlargeViewModel>(Key);
            ((UcPhotoEnlargeViewModel)this.DataContext).TypeKey = Key;
            InitializeComponent();
        }
    }
}