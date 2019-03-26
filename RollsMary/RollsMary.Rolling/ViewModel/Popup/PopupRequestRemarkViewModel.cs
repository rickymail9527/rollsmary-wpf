using RollsMary.Rolling.Service;
using RollsMary.Rolling.RollingService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRequestRemarkViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRequestRemarkViewModel>(TypeKey);
        }

        private IRollingRepository _repository;
        private string __remark;
        private SetPitRequestCageActionRt _rt;

        public PopupRequestRemarkViewModel(IRollingRepository repository) {
            _repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPITREQUESTREMARK;

            ModuleTitle = Lang.typePOPUPPITREQUESTREMARK_Core;
            TitleName = Lang.typePOPUPPITREQUESTREMARK_Core;

            base.Set_ViewModel();
        }


        #region getter and setter
        private string __Remark;
        public string Remark {
            get { return __Remark; }
            set {
                Set(() => Remark, ref __Remark, value);
            }
        }
        #endregion getter and setter

        

        #region public function
        public override void Preload() {
            base.Preload();
            if (ParamIn != null) {
                if (ParamIn.bData is SetPitRequestCageActionRt) {
                    _rt = ParamIn.bData as SetPitRequestCageActionRt;
                    Remark = _rt.pResponseRemark;
                }
            }
        }
        
        public override void Run_SaveCommand() {
            _rt.pResponseRemark = Remark;
            Save_Data(_rt);
            base.Run_SaveCommand();
        }

        private async void Save_Data(SetPitRequestCageActionRt pRt) {
            string _rtn = await _repository.SetPitRequestCageAction(pRt);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
            }
        }
        #endregion
    }
}
