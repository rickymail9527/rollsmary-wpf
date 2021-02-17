using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Store.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupMessageConfirmCashOutViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupMessageConfirmCashOutViewModel>(TypeKey);

        }

        protected string __wMessage = "";
        protected Brush __messageColor;

        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;


        /// <summary>
        /// Initializes a new instance of the PopupMessageConfirmCashOutViewModel class.
        /// </summary>
        public PopupMessageConfirmCashOutViewModel() {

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
                           new RelayCommand(() => OnSubmitCommand())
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

        public void OnSubmitCommand() {
            Check_ActionCodeProcess("CASHOUTLIMIT", new Share.Models.ModelBase() { }, "FINANCIAL_CENTRE");
           
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "FINANCIAL_CENTRE" && pActionType == "CASHOUTLIMIT") {
                ParamOut = new ModelBase() {
                    bFunctionCd = ViewModelCode.POPUPMESSAGECONFIRMCASHOUT,
                    bData = new Dictionary<string, long> { { "AuthRid", base.UpdateAuthRid ?? 0 } } };
                PopupClose(true);
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }




    }
}