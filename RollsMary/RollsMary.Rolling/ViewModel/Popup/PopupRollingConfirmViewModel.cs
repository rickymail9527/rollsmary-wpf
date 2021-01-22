using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupRollingConfirmViewMode : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingConfirmViewMode>(TypeKey);
        }

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;


        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public PopupRollingConfirmViewMode() {
            FunctionCd = ViewModelCode.COUNTERROLLINGCONFIRM;
            TitleName = Lang.typeROLLING_Core + Lang.SettleSetConfirm;
        }

        public override void Preload() {

            RollingConfirmModel = (RollingConfirmModel)ParamIn;

            base.Preload();
        }

        private RollingConfirmModel __RollingConfirmModel = null;
        public RollingConfirmModel RollingConfirmModel {
            get { return __RollingConfirmModel; }
            set { Set(() => RollingConfirmModel, ref __RollingConfirmModel, value); }
        }

        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
        }

        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }


        #endregion RelayCommand




    }
}