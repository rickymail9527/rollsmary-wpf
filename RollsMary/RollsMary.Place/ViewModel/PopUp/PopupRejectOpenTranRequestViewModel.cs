using RollsMary.Base.ViewModel;
using RollsMary.Place.PlaceService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Place.ViewModel.PopUp {
    public class PopupRejectOpenTranRequestViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRejectOpenTranRequestViewModel>(TypeKey);
        }

        private GetOpenTranRequestLstResult __openTranRequestData;
        public GetOpenTranRequestLstResult OpenTranRequestData {
            get { return __openTranRequestData; }
            set {
                Set(() => OpenTranRequestData, ref __openTranRequestData, value);
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPREJECTOPENTRANREQUEST;
            TitleName = Lang.typePopupRejectOpenTranRequest_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bData != null && ParamIn.bData is GetOpenTranRequestLstResult) {
                OpenTranRequestData = ParamIn.bData as GetOpenTranRequestLstResult;
            }

            base.Preload();
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            Run_CloseCommand(true);
        }
    }
}
