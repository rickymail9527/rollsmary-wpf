using GalaSoft.MvvmLight.Messaging;
using RollsMary.Models.Helper;
using System;

namespace RollsMary.Models {

    public static class AppMessages {

        private enum MessageTypes {
            IsBusyMsg,
            MappingUri,
            StatusChangeMsg,
            WindowChangeMsg,
            PopupWindow,
            CancelChanges,
            ChangeScreen,
            PleaseConfirm,

            // Edit
            ParamObj,

            Refresh
        }

        public static class IsBusyMessage {

            public static void Send(bool isBusy) {
                Messenger.Default.Send<bool>(isBusy, MessageTypes.IsBusyMsg);
            }

            public static void Register(object recipient, Action<bool> action) {
                Messenger.Default.Register<bool>(recipient, MessageTypes.IsBusyMsg, action);
            }
        }

        public static class NavigationMessage {

            public static void Send(Uri mappingUri) {
                Messenger.Default.Send<Uri>(mappingUri, MessageTypes.MappingUri);
            }

            public static void Register(object recipient, Action<Uri> action) {
                Messenger.Default.Register<Uri>(recipient, MessageTypes.MappingUri, action);
            }
        }

        public static class PleaseConfirmMessage {

            public static void Send(DialogMessage dialogMessage) {
                Messenger.Default.Send<DialogMessage>(dialogMessage, MessageTypes.PleaseConfirm);
            }

            public static void Register(object recipient, Action<DialogMessage> action) {
                Messenger.Default.Register<DialogMessage>(recipient, MessageTypes.PleaseConfirm, action);
            }
        }

        public static class WindowChangeMessage {

            public static void Send(WindowChangeType msg) {
                Messenger.Default.Send<WindowChangeType>(msg, MessageTypes.WindowChangeMsg);
            }

            public static void Register(object recipient, Action<WindowChangeType> action) {
                Messenger.Default.Register<WindowChangeType>(recipient, MessageTypes.WindowChangeMsg, action);
            }
        }

        public static class StatusMessage {

            public static void Send(StatusChangeMessage msg) {
                Messenger.Default.Send<StatusChangeMessage>(msg, MessageTypes.StatusChangeMsg);
            }

            public static void Register(object recipient, Action<StatusChangeMessage> action) {
                Messenger.Default.Register<StatusChangeMessage>(recipient, MessageTypes.StatusChangeMsg, action);
            }
        }

        public static class CancelChangesMessage {

            public static void Send() {
                Messenger.Default.Send<Boolean>(true, MessageTypes.CancelChanges);
            }

            public static void Register(object recipient, Action<Boolean> action) {
                Messenger.Default.Register<Boolean>(recipient, MessageTypes.CancelChanges, action);
            }
        }

        public static class ChangeScreenMessage {

            public static void Send(string screenName) {
                Messenger.Default.Send<string>(screenName, MessageTypes.ChangeScreen);
            }

            public static void Register(object recipient, Action<string> action) {
                Messenger.Default.Register<string>(recipient, MessageTypes.ChangeScreen, action);
            }
        }

        public static class PopupWindowMessage {

            public static void Send(TriggerPopupMessage obj) {
                Messenger.Default.Send<TriggerPopupMessage>(obj, MessageTypes.PopupWindow);
            }

            public static void Register(object recipient, Action<TriggerPopupMessage> action) {
                Messenger.Default.Register<TriggerPopupMessage>(recipient, MessageTypes.PopupWindow, action);
            }
        }

        public static class ParamObjMessage {

            public static void Send<T>(T obj) {
                Messenger.Default.Send<T>(obj, MessageTypes.ParamObj);
            }

            public static void Register<T>(object recipient, Action<T> action) {
                Messenger.Default.Register(recipient, MessageTypes.ParamObj, action);
            }
        }

        public static class RefreshMessage {

            public static void Send<T>(T obj) {
                Messenger.Default.Send<T>(obj, MessageTypes.Refresh);
            }

            public static void Register<T>(object recipient, Action<T> action) {
                Messenger.Default.Register(recipient, MessageTypes.Refresh, action);
            }
        }
    }
}