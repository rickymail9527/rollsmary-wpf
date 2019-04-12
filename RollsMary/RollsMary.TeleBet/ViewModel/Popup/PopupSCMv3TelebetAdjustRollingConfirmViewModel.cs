using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelebetAdjustRollingConfirmViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelebetAdjustRollingConfirmViewModel>(TypeKey);
        }

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public PopupSCMv3TelebetAdjustRollingConfirmViewModel() {
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETADJUSTROLLINGCONFIRM;
            TitleName = Lang.typeSCMV3TELEBETADJUSTROLLING_Core + Lang.SettleSetConfirm;
        }

        public override void Preload() {

            if (ParamIn is SCMv3TelebetAdjustRollingConfirmModel) {
                SCMv3TelebetAdjustRollingConfirm = (SCMv3TelebetAdjustRollingConfirmModel)ParamIn;
            }

            base.Preload();
        }

        private SCMv3TelebetAdjustRollingConfirmModel __SCMv3TelebetAdjustRollingConfirm;
        public SCMv3TelebetAdjustRollingConfirmModel SCMv3TelebetAdjustRollingConfirm {
            get {
                if (__SCMv3TelebetAdjustRollingConfirm == null) {
                    __SCMv3TelebetAdjustRollingConfirm = new SCMv3TelebetAdjustRollingConfirmModel();
                }
                return __SCMv3TelebetAdjustRollingConfirm;
            }
            set { Set(() => SCMv3TelebetAdjustRollingConfirm, ref __SCMv3TelebetAdjustRollingConfirm, value); }
        }

        #region ICommand

        private ICommand _SubmitCommand;
        public ICommand SubmitCommand {
            get {
                if (_SubmitCommand == null) {

                    _SubmitCommand = new RelayCommand(() => PopupClose(true));

                }
                return _SubmitCommand;
            }
        }

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {

                    _CancelCommand = new RelayCommand(() => PopupClose(false));

                }
                return _CancelCommand;
            }
        }
        #endregion RelayCommand
    }
}
