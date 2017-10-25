using RollsMary.Share.Global.Constants;

namespace RollsMary.Place.ViewModel.PopUp {
    public class PopUpCustomerAddTravelModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceCustDtlViewModelV2>(TypeKey);
            /************************************************/
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POP_CUSTOMERADDTRAVEL;

            base.Set_ViewModel();
        }
    }
}
