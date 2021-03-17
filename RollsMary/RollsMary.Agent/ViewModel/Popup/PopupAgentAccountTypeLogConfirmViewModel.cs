using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentAccountTypeLogConfirmViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentAccountTypeLogConfirmViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public PopupAgentAccountTypeLogConfirmViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

     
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

        #endregion

        #region getters and setters
      

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPAGENTACCOUNTTYPELOG;
            base.Set_ViewModel();
        }


        #endregion

        #region private function
        private void OnConfirmCommand() {
            Run_CloseCommand(true);
        }

        private void OnCancelCommand() {
            base.Run_CloseCommand();
        }

        #endregion
    }
}
