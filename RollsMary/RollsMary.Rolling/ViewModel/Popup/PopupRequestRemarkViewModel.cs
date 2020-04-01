using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Windows;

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

        private long? __UpdatedUserRID;
        public long? UpdatedUserRID {
            get { return __UpdatedUserRID; }
            set {
                Set(() => UpdatedUserRID, ref __UpdatedUserRID, value);
            }
        }

        private string __Tel;
        public string Tel {
            get { return __Tel; }
            set {
                Set(() => Tel, ref __Tel, value);
                if (!string.IsNullOrEmpty(Tel)) {
                    VisTel = Visibility.Visible;
                } else {
                    VisTel = Visibility.Collapsed;
                }
            }
        }

        private Visibility __VisTel = Visibility.Collapsed;
        public Visibility VisTel {
            get { return __VisTel; }
            set {
                Set(() => VisTel, ref __VisTel, value);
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
                    Tel = _rt.pTel;
                }
            }
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(Remark)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            _rt.pResponseRemark = Remark;
            UpdatedUserRID = UpdateUserRid;
            if (_rt.pRecStatus == "W") {
                _rt.pUpdBy = UpdateUserRid ?? 0;
            }
            if (_rt.pAction == "R") {
                Check_ActionCodeProcess("REJECTREQUEST", new ModelBase(), "POPUPPITREQUESTREMARK");
            } else {
                Save_Data(_rt);
                base.Run_SaveCommand();
            }
        }

        private async void Save_Data(SetPitRequestCageActionRt pRt) {
            if (pRt.pRecStatus == "W") {
                pRt.pUpdBy = UpdatedUserRID ?? 0;
            }
            if (pRt.pUpdBy == UpdatedUserRID) {
                if (UpdatedUserRID != UpdateAuthRid) {
                    string _rtn = await _repository.SetPitRequestCageAction(pRt);
                    if (_rtn == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                    }
                } else {
                    ShowMessage(DialogType.WarningConfirm, Lang.global_msgConflictAuth);
                }

            } else {
                ShowMessage(DialogType.Error, Lang.msgErrorNotInitialFollower);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "REJECTREQUEST") {
                Save_Data(_rt);
                base.Run_SaveCommand();
            }
        }
        #endregion
    }
}
