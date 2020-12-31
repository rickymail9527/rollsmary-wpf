using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupMessageViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupMessageViewModel>(TypeKey);

        }

        protected string __wMessage = "";
        protected Brush __messageColor;

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;


        /// <summary>
        /// Initializes a new instance of the PopupMessageViewModel class.
        /// </summary>
        public PopupMessageViewModel() {

            FunctionCd = "Pop_Dialog_Message";
        }

        public override void Preload() {
            wMessage = ((MessageModel)ParamIn).pMessage;

            switch (((MessageModel)ParamIn).dialogType) {
                case DialogType.Caution:
                    MessageColor = Brushes.Yellow;
                    break;

                case DialogType.Error:
                case DialogType.Warning:
                case DialogType.WarningConfirm:
                    MessageColor = Brushes.Red;
                    VisIconWarning = true;
                    break;
                case DialogType.Confirm:
                    MessageColor = Brushes.Gray;
                    break;
            }

            RaisePropertyChanged("Vis_Cancel");

            base.Preload();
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

        #region Binding

        public string wMessage { get { return __wMessage; } private set { Set(() => wMessage, ref __wMessage, value); } }

        public Brush MessageColor {
            get { return __messageColor; }
            set {
                Set(() => MessageColor, ref __messageColor, value);
            }
        }

        private bool __VisIconWarning = false;
        public bool VisIconWarning {
            get { return __VisIconWarning; }
            set { Set(() => VisIconWarning, ref __VisIconWarning, value); }
        }

        #endregion

        #region Vis
        public bool Vis_Cancel {
            get { if (ParamIn == null) { return false; } else { return ((MessageModel)ParamIn).dialogType == DialogType.Confirm || ((MessageModel)ParamIn).dialogType == DialogType.WarningConfirm; } }
        }

        #endregion



    }
}