using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupCentroidPersonCheckViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCentroidPersonCheckViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        private GetCentroidPersonCheckHTMLRt __pRt = new GetCentroidPersonCheckHTMLRt();

        public PopupCentroidPersonCheckViewModel() {
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPCENTROIDPERSONCHECK;
            ModuleTitle = Lang.global_txtCentroidPersonCheck;
            TitleName = Lang.global_txtCentroidPersonCheck;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __pRt = new GetCentroidPersonCheckHTMLRt() {
                    pAgentCode = ((CentroidPersonCheckModel)ParamIn).AgentCode,
                    pAgentName = ((CentroidPersonCheckModel)ParamIn).AgentName,
                    pBirthDate = ((CentroidPersonCheckModel)ParamIn).Birthdate,
                    pIDType = ((CentroidPersonCheckModel)ParamIn).IDType,
                    pIDNo = ((CentroidPersonCheckModel)ParamIn).IDNo,
                    pMode = GetCentroidPersonCheckHTMLRt.PersonCheckMode.SIMPLE,
                    pJunketCode = ((CentroidPersonCheckModel)ParamIn).JunketCode
                };
                Load_Data(__pRt);
            }
            base.Preload();
        }

        #region Data Binding

        private string __centroidHTML;

        //= "<html><head><title>test by jay</title></head><script>alert('Hello, World!');</ script><body><div id=\"test\">test centroid content <img src=\"https://scontent-hkg3-1.xx.fbcdn.net/v/t1.0-9/13344496_10154108887795479_4096867080429452370_n.jpg?oh=4825ecf9af0c2e4d23766e5b96bf584c&oe=57C907C7\" /></div></body></html>";
        public string CentroidHTML {
            get { return __centroidHTML; }
            set { Set(() => CentroidHTML, ref __centroidHTML, value); }
        }

        #endregion Data Binding

        #region Function

        private async void Load_Data(GetCentroidPersonCheckHTMLRt pRt) {
            GetCentroidPersonCheckHTMLRp _rtn = await __repository.GetCentroidPersonCheckHTMLAsync(pRt);

            if (!string.IsNullOrEmpty(_rtn.wHTMLStr)) {
                CentroidHTML = _rtn.wHTMLStr;
            } else {
                _rtn.wHTMLStr = string.Empty;
                ShowMessage(DialogType.Error, Lang.global_msgErrRecordNotFound + " " + _rtn.msg);
            }
        }

        #endregion Function


    }
}