using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model;

namespace RollsMary.TeleBet.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupTelebetCustLogDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTelebetCustLogDtlViewModel>(TypeKey);
        }

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;


        /// <summary>
        /// Initializes a new instance of the PopupTelebetCustLogDtlViewModel class.
        /// </summary>
        public PopupTelebetCustLogDtlViewModel() {
            FunctionCd = ViewModelCode.TELEBETCUSTLOGDTL;
            TitleName = Lang.typeENQUIRY_Core;
        }

        public override void Preload() {

            TelebetCustLogDtlModel = (TelebetCustLogDtlModel)ParamIn;

            base.Preload();
        }

        private TelebetCustLogDtlModel __TelebetCustLogDtlModel = null;
        public TelebetCustLogDtlModel TelebetCustLogDtlModel {
            get { return __TelebetCustLogDtlModel; }
            set { Set(() => TelebetCustLogDtlModel, ref __TelebetCustLogDtlModel, value); }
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