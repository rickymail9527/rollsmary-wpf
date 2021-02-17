using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupActionByViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupActionByViewModel>(TypeKey);
        }

        protected string __LabelActionCode1st = "";
        protected string __LabelActionCode2nd = "";
        protected string __LabelPassedIVR = "";
        protected Visibility __Check_ActionCode2nd;

        protected RelayCommand<object> __SubmitCommand;
        protected RelayCommand __CancelCommand;
        protected RelayCommand<object> __MoveNextCommand;
        protected Brush __actionColor;

        /// <summary>
        /// Initializes a new instance of the PopupActionByViewModel class.
        /// </summary>
        public PopupActionByViewModel() {
        }

        public override void Preload() {
            if (IsPopup) {
                Check_ActionCode2nd = ((Model.ActionByModel)ParamIn).IsCheckActionCode2nd == true ? Visibility.Visible : Visibility.Collapsed;
                LabelActionCode1st = ((Model.ActionByModel)ParamIn).pCheckAuth ? Lang.global_txtAuthActionCode : Lang.global_txtActionCode;
                LabelActionCode2nd = ((Model.ActionByModel)ParamIn).pCheckAuth ? Lang.global_txtAuthActionCodePw : Lang.global_txtActionCodePw;
                LabelPassedIVR = ((Model.ActionByModel)ParamIn).pIVRStatus == IVRStatus.PASSED ? Lang.txtInfoIVRAuthSuccess : ((Model.ActionByModel)ParamIn).pIVRStatus == IVRStatus.BYPASS ? Lang.txtInfoIVRAuthByPass : "";
                ActionColor = ((Model.ActionByModel)ParamIn).pCheckAuth ? Brushes.Yellow : Brushes.Green;
                ParamOut = ParamIn;

                if (((Model.ActionByModel)ParamIn).pIsStoreOutCheck) {
                    ActionColor = Brushes.Red;
                    LabelActionCode1st = Lang.txtStoreOutCheck;
                    LabelActionCode2nd = Lang.txtStoreOutCheckPw;
                } else if (((Model.ActionByModel)ParamIn).ActionType == "PLACE_UPDATE") {
                    LabelActionCode1st = Lang.action_PLACE_UPDATE_type;
                }

                RaisePropertyChanged("VisPassedIVR");
            }
            base.Preload();
        }

        #region RelayCommand

        public RelayCommand<object> SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand<object>((param) => Set_ActionCode(param))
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

        public RelayCommand<object> MoveNextCommand {
            get {
                return __MoveNextCommand ??
                       (__MoveNextCommand =
                           new RelayCommand<object>((param) => MoveNext(param))
                       );
            }
        }

        #endregion RelayCommand

        #region Binding

        public string LabelActionCode1st { get { return __LabelActionCode1st; } private set { Set(() => LabelActionCode1st, ref __LabelActionCode1st, value); } }

        public string LabelActionCode2nd { get { return __LabelActionCode2nd; } private set { Set(() => LabelActionCode2nd, ref __LabelActionCode2nd, value); } }

        public Visibility Check_ActionCode2nd { get { return __Check_ActionCode2nd; } private set { Set(() => Check_ActionCode2nd, ref __Check_ActionCode2nd, value); } }

        public string LabelPassedIVR { get { return __LabelPassedIVR; } private set { Set(() => LabelPassedIVR, ref __LabelPassedIVR, value); } }

        public Visibility VisPassedIVR { get { return LabelPassedIVR == "" ? Visibility.Collapsed : Visibility.Visible; } }

        public Brush ActionColor {
            get { return __actionColor; }
            set {
                Set(() => ActionColor, ref __actionColor, value);
            }
        }

        #endregion Label

        #region Execute

        private void Set_ActionCode(object pActionCode) {
            if (Check_ActionCode(pActionCode)) {
                ((Model.ActionByModel)ParamOut).ActionCode1st = ((PasswordBox)((object[])pActionCode)[0]).Password;
                ((Model.ActionByModel)ParamOut).ActionCode2nd = ((PasswordBox)((object[])pActionCode)[1]).Password;
                PopupClose(true);
            }
        }

        private bool Check_ActionCode(object pActionCode) {
            if (((PasswordBox)((object[])pActionCode)[0]).Password == "") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissActionCode);
                return false;
            }
            if (((Model.ActionByModel)ParamIn).IsCheckActionCode2nd == true) {
                if (((PasswordBox)((object[])pActionCode)[1]).Password == "") {
                    ShowMessage(DialogType.Caution, Lang.global_msgMissActionCodePW);
                    return false;
                }
            }
            return true;
        }

        public override void MoveNext(object pActionCode) {
            if (__Check_ActionCode2nd == Visibility.Visible) {
                base.MoveNext();
            } else {
                Set_ActionCode(pActionCode);
            }
        }

        #endregion Execute


    }
}