using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        /// <summary>
        /// Function for show message
        /// </summary>
        public void ShowMessage(DialogType pDialogType, string pMessage, int pTimeOutSec = 6, bool pPopupCloseMsg = false, string pTitle = "") {

            if (!pMessage.Contains("SecurityNegotiationException")) {
                Messenger.Default.Send(new DialogMessage {
                    dialogType = pDialogType,
                    Message = pMessage,
                    Title = pTitle,
                    timeoutInMilliseconds = pTimeOutSec * 1000,
                    PopupCloseMsg = pPopupCloseMsg
                });
            }

        }

        public void LogFatal(string pMsg) {
            // Config not auto load when start
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            _Log.Fatal(pMsg);
        }

        public bool ShowDialogMessage(string pMessage, DialogType pDialogType) {
            return CreatePopup(typeof(View.Popup.PopupMessageView), "Pop_Message", new Model.MessageModel() { pMessage = pMessage, dialogType = pDialogType }, false);
        }

        public bool ShowDialogMessage_WithAction(string pMessage, DialogType pDialogType, string pFunctionCode, string pActionType, string pAgentCodeIn) {
            return CreatePopup(typeof(View.Popup.PopupMessage_WithActionView), "Pop_Message", new Model.MessageModel() { pMessage = pMessage, dialogType = pDialogType, pFunctionCode = pFunctionCode, pActionType = pActionType, bAgentCodeIn = pAgentCodeIn }, false);
        }

        public bool ShowDialogMessage_QRCode(Share.Models.SUNAppQRCodeDtlModel pMessage, string pErrMsg, string pErrType, DialogType pDialogType) {
            return CreatePopup(typeof(View.Popup.PopupMessageQRCodeView), "Pop_Message", new Model.MessageModel() { bData = pMessage, pMessage = pErrMsg, bType = pErrType, dialogType = pDialogType }, false);
        }

        public bool ShowDialogMessage_QRCodeV2(Share.Models.SUNAppQRCodeModel pMessage, string pErrMsg, string pErrType, DialogType pDialogType) {
            return CreatePopup(typeof(View.Popup.PopupMessageQRCodeV2View), "Pop_Message", new Model.MessageModel() { bData = pMessage, pMessage = pErrMsg, bType = pErrType, dialogType = pDialogType }, false);
        }
    }
}