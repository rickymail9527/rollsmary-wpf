using RollsMary.Base.ViewModel;
using RollsMary.Place.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Windows.Forms.Integration;

namespace RollsMary.Place.ViewModel {
    public class EditRouteMachineBettingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            if (_winFormsBrowser != null) {
                _winFormsBrowser.Dispose();
            }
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
            LoadData();

            base.Preload();
        }

        private string __EditRouteMachineBettingUrl;
        public string EditRouteMachineBettingUrl {
            get { return __EditRouteMachineBettingUrl; }
            set { Set(() => EditRouteMachineBettingUrl, ref __EditRouteMachineBettingUrl, value); }
        }

        private WindowsFormsHost __EditRouteMachineBettingHost;
        public WindowsFormsHost EditRouteMachineBettingHost {
            get { return __EditRouteMachineBettingHost; }
            set { Set(() => EditRouteMachineBettingHost, ref __EditRouteMachineBettingHost, value); }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;

        private void LoadData() {
            if (ParamIn != null && ParamIn is EditRouteMachineBettingModel) {
                EditRouteMachineBettingModel _model = ParamIn as EditRouteMachineBettingModel;

                string _isNewDb = SysInfo.GetLoginInfoSysParam("IS_NEWDB_EDIT_ROUTE_MACHINE_BETTING", "");
                string _url = SysInfo.GetLoginInfoSysParam("EDIT_ROUTE_MACHINE_BETTING_URL", "");

                if (_isNewDb == "Y") {
                    //新db:http://192.150.65.27/?admissionId=232123&actionCd=ny23
                    EditRouteMachineBettingUrl = _url + "?admissionId=" + (_model.AdmissionID ?? 0).ToString() + "&maryPassCd=" + _model.ActionCd;
                } else {
                    //舊db:http://192.150.65.27/?sessionId=232123&actionCd=ny23
                    EditRouteMachineBettingUrl = _url + "?admissionId=" + (_model.AdmissionID ?? 0).ToString() + "&maryPassCd=" + _model.ActionCd;
                }

                if (!string.IsNullOrEmpty(EditRouteMachineBettingUrl)) {
                    _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(EditRouteMachineBettingUrl);

                    EditRouteMachineBettingHost = new WindowsFormsHost() { Child = _winFormsBrowser };
                }
            }
        }
    }
}
