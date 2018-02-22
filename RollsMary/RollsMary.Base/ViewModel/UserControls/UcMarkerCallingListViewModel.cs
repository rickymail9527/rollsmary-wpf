namespace RollsMary.Base.ViewModel.UserControls {

    public class UcMarkerCallingListViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMarkerCallingListViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {

        }




    }
}