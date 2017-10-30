using RollsMary.Place.Model;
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

        private string _wAgentDisplay;
        public string wAgentDisplay {
            get { return _wAgentDisplay; }
            set {
                Set(() => wAgentDisplay, ref _wAgentDisplay, value);
            }
        }

        public override void Preload() {
            if (ParamIn is NewCustomerTravelModel) {
                NewCustomerTravelModel _pr = new NewCustomerTravelModel();
                _pr = (NewCustomerTravelModel)ParamIn;

                wAgentDisplay = _pr.pAgentDisplay;


            }


        }
    }
}
