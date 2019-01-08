using RollsMary.Base.ViewModel;
using RollsMary.Place.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Place.ViewModel {
    public class EditRouteMachineBettingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EditRouteMachineBettingDtlViewModel>(TypeKey);
        }

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public EditRouteMachineBettingDtlViewModel() {
            FunctionCd = ViewModelCode.EDITROUTEMACHINEBETTINGDTL;
            TitleName = Lang.typeEDITROUTEMACHINEBETTINGDTL_Core;
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn is EditRouteMachineBettingModel) {
                EditRouteMachineBettingModel _model = ParamIn as EditRouteMachineBettingModel;

                string _isNewDb = SysInfo.GetLoginInfoSysParam("IS_NEWDB_EDIT_ROUTE_MACHINE_BETTING", "");
                string _url = SysInfo.GetLoginInfoSysParam("EDIT_ROUTE_MACHINE_BETTING_URL", "");

                if (_isNewDb == "Y") {
                    //新db:http://192.150.65.27/?admissionId=232123&actionCd=ny23
                    EditRouteMachineBettingUrl = _url + "?admissionId=" + (_model.AdmissionID ?? 0).ToString() + "&actionCd=" + _model.ActionCd;
                } else {
                    //舊db:http://192.150.65.27/?sessionId=232123&actionCd=ny23
                    EditRouteMachineBettingUrl = _url + "?sessionId=" + (_model.AdmissionID ?? 0).ToString() + "&actionCd=" + _model.ActionCd;
                }
            }

            base.Preload();
        }

        private string __EditRouteMachineBettingUrl;
        public string EditRouteMachineBettingUrl {
            get { return __EditRouteMachineBettingUrl; }
            set { Set(() => EditRouteMachineBettingUrl, ref __EditRouteMachineBettingUrl, value); }
        }
    }
}
