using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.View;
using RollsMary.Base.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel.Popup {

    public class NotifyMessageViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<NotifyMessageViewModel>(TypeKey);
        }

        private BaseCore _currentNotification_;
        private CancellationTokenSource _ct_;

        private bool _isOpen;
        private bool _isMinOpen;
        private string _title_;
        private string _message_;
        private Brush _messageColor_;

        public NotifyMessageViewModel() {
            Messenger.Default.Register<DialogMessage>(this, message => {
                //OP#24422,2019-01-23 ,"所有UI" 加入保存失敗提示確認
                if (message.dialogType == DialogType.Error || message.dialogType == DialogType.Warning || message.dialogType == DialogType.PopupInfo) {
                    if (Thread.CurrentThread == Dispatcher.CurrentDispatcher.Thread) {
                        System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                            OnDialogMessageBox(message);
                        });
                    } else {
                        OnDialogMessageBox(message);
                    }
                } else {
                    if (Thread.CurrentThread == Dispatcher.CurrentDispatcher.Thread) {
                        System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                            OnDialogMessage(message);
                        });
                    } else {
                        OnDialogMessage(message);
                    }
                }
            });
        }

        private void OnDialogMessageBox(DialogMessage pMessage) {
            if (pMessage.Title == "") {
                pMessage.Title = Lang.msgErrorNotice;
            }
            NotifyMessageBoxViewModel NotifyMessageBoxData = new NotifyMessageBoxViewModel();
            if (pMessage.dialogType == DialogType.Error || pMessage.dialogType == DialogType.Warning) {
                NotifyMessageBoxData = new NotifyMessageBoxViewModel() { Title = pMessage.Title, Message = pMessage.Message, Backcolor = "Red" };
            } else {
                NotifyMessageBoxData = new NotifyMessageBoxViewModel() { Title = pMessage.Title, Message = pMessage.Message, Backcolor = "Black" };
            }
            var msgBox = new NotifyMessageBoxView(NotifyMessageBoxData);

            ((NotifyMessageBoxViewModel)msgBox.DataContext).ParentWindow = msgBox;
            //msgBox.Uid = GenGuid("WIN");
            msgBox.ShowDialog();
        }

        public BaseCore CurrentNotification {
            get { return _currentNotification_; }
            private set {
                Set(() => CurrentNotification, ref _currentNotification_, value);
            }
        }

        /// <summary>
        /// Special handle popup need show msg when close
        /// </summary>
        static bool PopupCloseMsg = false;

        public bool IsOpen {
            get { return _isOpen; }
            set {

                if (PopupCloseMsg) {
                    value = true;
                }

                Set(() => IsOpen, ref _isOpen, value);
            }
        }
        public bool IsMinOpen {
            get { return _isMinOpen; }
            set { Set(() => IsMinOpen, ref _isMinOpen, value); }
        }

        public string Title {
            get { return _title_; }
            set {
                Set(() => Title, ref _title_, value);
            }
        }

        public string Message {
            get { return _message_; }
            set {
                Set(() => Message, ref _message_, value);
                //if (Message!=null&&Message.Contains("\r\n")) {
                //    MsgTextAlignment = TextAlignment.Left;
                //} else {
                //    MsgTextAlignment = TextAlignment.Center;
                //}
            }
        }

        public Brush MessageColor {
            get { return _messageColor_; }
            set {
                Set(() => MessageColor, ref _messageColor_, value);
            }
        }

        private TextAlignment _MsgTextAlignment = TextAlignment.Center;

        public TextAlignment MsgTextAlignment {
            get { return _MsgTextAlignment; }
            set { Set(() => MsgTextAlignment, ref _MsgTextAlignment, value); }
        }

        private static async void CloseNotification(Action action, int timeoutInMilliseconds, CancellationToken token) {
            try {
                await Task.Factory.StartNew(() => {
                    int _timeout = timeoutInMilliseconds;
                    while (true) {
                        Thread.Sleep(100);
                        if (token.IsCancellationRequested || _timeout <= 0) {
                            PopupCloseMsg = false;
                            action();
                            break;
                        }
                        _timeout -= 100;
                    }
                }, token);

                //await Task.Delay(timeoutInMilliseconds, token);
                //action();
            } catch (TaskCanceledException ex) {
            }
        }

        private void OnDialogMessage(DialogMessage pMessage) {
            if (_ct_ != null) {
                CurrentNotification = null;
                _ct_.Cancel();
            }

            // data bind
            switch (pMessage.dialogType) {
                case DialogType.Information:
                    Title = Lang.global_msgInformationHeader;
                    MessageColor = Brushes.Green;
                    break;

                case DialogType.Caution:
                    MessageColor = Brushes.Yellow;
                    Title = Lang.global_msgCautionHeader;
                    break;

                case DialogType.Error:
                case DialogType.Warning:
                    Title = Lang.global_msgErrorHeader;
                    MessageColor = Brushes.Red;
                    break;
            }

            Message = pMessage.Message;
            SysInfo.HelperCurrentMessage = pMessage.Message;

            CurrentNotification = new NotifyMessageView();
            CurrentNotification.DataContext = this;
            Thread.Sleep(200);
            _ct_ = new CancellationTokenSource();
            PopupCloseMsg = pMessage.PopupCloseMsg;
            if (SysInfo.CurrentWindowState == WindowState.Minimized) {
                IsMinOpen = true;
                CloseNotification(() => {
                    IsMinOpen = false;
                    CurrentNotification = null;
                }, pMessage.timeoutInMilliseconds, _ct_.Token);
            } else {
                IsOpen = true;
                CloseNotification(() => {
                    IsOpen = false;
                    CurrentNotification = null;
                }, pMessage.timeoutInMilliseconds, _ct_.Token);
            }
        }
    }
}