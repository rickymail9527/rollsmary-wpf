using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;

using RollsMary.Base.ViewModel.UserControls;

namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcSUNERPPhotoEnlargeView.xaml
    /// </summary>
    public partial class UcSUNERPPhotoEnlargeView : BaseCore {
        public UcSUNERPPhotoEnlargeView() {
            if (!SimpleIoc.Default.IsRegistered<UcSUNERPPhotoEnlargeViewModel>()) {
                SimpleIoc.Default.Register<UcSUNERPPhotoEnlargeViewModel>();
            }
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(UcSUNERPPhotoEnlargeViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<UcSUNERPPhotoEnlargeViewModel>(Key);
            ((UcSUNERPPhotoEnlargeViewModel)this.DataContext).TypeKey = Key;
            InitializeComponent();
        }
    }
}
