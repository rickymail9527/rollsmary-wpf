using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Operate.ViewModel.UserControls;

namespace RollsMary.Operate.View.UserControls {
    /// <summary>
    /// Interaction logic for UcOpPhotoEnlargeView.xaml
    /// </summary>
    public partial class UcOpPhotoEnlargeView : Base.View.BaseCore {
        public UcOpPhotoEnlargeView() {
            if (!SimpleIoc.Default.IsRegistered<UcOpPhotoEnlargeViewModel>()) {
                SimpleIoc.Default.Register<UcOpPhotoEnlargeViewModel>();
            }
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(UcOpPhotoEnlargeViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<UcOpPhotoEnlargeViewModel>(Key);
            ((UcOpPhotoEnlargeViewModel)this.DataContext).TypeKey = Key;
            InitializeComponent();
        }
    }
}
