using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupModifyBenefitsViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupModifyBenefitsViewModel>(TypeKey);
        }

        #region private properties
        private IBaseRepository __repository;
        #endregion private properties

        #region Constructor
        public PopupModifyBenefitsViewModel(IBaseRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Command
        private ICommand _ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (_ConfirmCommand == null) {
                    _ConfirmCommand = new RelayCommand(() => OnConfirmCommand());
                }
                return _ConfirmCommand;
            }
        }


        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand(() => OnCancelCommand());
                }
                return _CancelCommand;
            }
        }

        private ICommand _CompleteExchangeCommand;
        public ICommand CompleteExchangeCommand {
            get {
                if (_CompleteExchangeCommand == null) {
                    _CompleteExchangeCommand = new RelayCommand(() => OnCompleteExchangeCommand());
                }
                return _CompleteExchangeCommand;
            }
        }


        private ICommand _CancelExchangeCommand;
        public ICommand CancelExchangeCommand {
            get {
                if (_CancelExchangeCommand == null) {
                    _CancelExchangeCommand = new RelayCommand(() => OnCancelExchangeCommand());
                }
                return _CancelExchangeCommand;
            }
        }
        #endregion

        #region getters and setters

        private bool __IsShowUse = false;
        public bool IsShowUse { get { return __IsShowUse; } set { Set(() => IsShowUse, ref __IsShowUse, value); } }

        private bool __IsShowExchange = false;
        public bool IsShowExchange { get { return __IsShowExchange; } set { Set(() => IsShowExchange, ref __IsShowExchange, value); } }

        private string __benefitTypeName = string.Empty;
        public string BenefitTypeName { get { return __benefitTypeName; } set { Set(() => BenefitTypeName, ref __benefitTypeName, value); } }

        private CallModifyBenefitsRt _CallModifyBenefitsRequest;
        public CallModifyBenefitsRt CallModifyBenefitsRequest {
            get {
                if (_CallModifyBenefitsRequest == null) {
                    _CallModifyBenefitsRequest = new CallModifyBenefitsRt() {
                        pAgentCodeIn = string.Empty,
                        pId = 0,
                        pStatus = string.Empty,
                        pUsrRID = 0,
                        pRemark = string.Empty
                    };
                }
                return _CallModifyBenefitsRequest;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPMODIFYBENEFITS;
            //ModuleTitle = Lang.typePOPUPMODIFYBENEFITS_Core;
            //TitleName = Lang.typePOPUPMODIFYBENEFITS_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn.bType == "count_unused") {
                    IsShowUse = true;
                    BenefitTypeName = Lang.txtExchangeBenefit + '"' + ParamIn.bMsg + '"'; 
                } else if (ParamIn.bType == "count_exchanging") {
                    IsShowExchange = true;
                }

                CallModifyBenefitsRequest.pAgentCodeIn = ParamIn.bAgentCodeIn;
                CallModifyBenefitsRequest.pId = ParamIn.bRowID;
            }
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam != null) {
                SaveData(pParam.bType);
            }
        }
        #endregion

        #region private function
        private void OnConfirmCommand() {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bType = "use" }, ViewModelCode.POPUPMODIFYBENEFITS);
        }

        private void OnCancelCommand() {
            base.Run_CloseCommand();
        }

        private void OnCompleteExchangeCommand() {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bType = "complete" }, ViewModelCode.POPUPMODIFYBENEFITS);
        }

        private void OnCancelExchangeCommand() {
            if (string.IsNullOrEmpty(CallModifyBenefitsRequest.pRemark)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wRemark);
                return;
            } else {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bType = "cancel" }, ViewModelCode.POPUPMODIFYBENEFITS);
            }
        }

        private async void SaveData(string pStatus) {
            try {
                IsBusy = true;

                CallModifyBenefitsRequest.pStatus = pStatus;
                CallModifyBenefitsRequest.pUsrRID = base.UpdateUserRid ?? 0;

                CallModifyBenefitsRp _rp = await __repository.CallModifyBenefitsAsync(CallModifyBenefitsRequest);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
