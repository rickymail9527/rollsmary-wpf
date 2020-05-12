using GalaSoft.MvvmLight.CommandWpf;

namespace RollsMary.Base.ViewModel.Popup {
    public class NotifyMessageBoxViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

        }

        private string _title_;
        public string Title {
            get { return _title_; }
            set {
                Set(() => Title, ref _title_, value);
            }
        }


        private string _message_;
        public string Message {
            get { return _message_; }
            set {
                Set(() => Message, ref _message_, value);
            }
        }

        private string _backcolor_;
        public string Backcolor {
            get { return _backcolor_; }
            set {
                Set(() => Backcolor, ref _backcolor_, value);
            }
        }


        private System.Windows.TextAlignment _MsgAlignment = System.Windows.TextAlignment.Center;
        public System.Windows.TextAlignment MsgAlignment {
            get { return _MsgAlignment; }
            set {
                Set(() => MsgAlignment, ref _MsgAlignment, value);
            }
        }

        public RelayCommand CloseCommand {
            get {
                return new RelayCommand(OnCloseCommand);
            }
        }

        private void OnCloseCommand() {
            //base.Run_CloseCommand(true);
            this.ParentWindow.DialogResult = true;
            this.ParentWindow.Close();
            //for (int i = Application.Current.Windows.Count - 1; i >= 0; i--) {
            //    if (Application.Current.Windows[i].Uid == this.ParentWindow.Uid && !string.IsNullOrEmpty(Application.Current.Windows[i].Uid)) {
            //        Application.Current.Windows[i].Close();
            //        break;
            //    }
            //}
        }

        private RelayCommand __LoadedCommand;

        public RelayCommand LoadedCommand {
            get {
                if (__LoadedCommand == null)
                    __LoadedCommand = new RelayCommand(OnLoadedCommand);
                return __LoadedCommand;
            }
        }

        private void OnLoadedCommand() {
            if (this.ParentWindow != null) {
                if (this.ParentWindow.Width > 780 || this.ParentWindow.Height > 150) {
                    if (this.MsgAlignment != System.Windows.TextAlignment.Left) {
                        this.MsgAlignment = System.Windows.TextAlignment.Left;
                    }
                } else {
                    if (this.MsgAlignment != System.Windows.TextAlignment.Center) {
                        this.MsgAlignment = System.Windows.TextAlignment.Center;
                    }
                }
            }
        }

    }
}
