using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using System;
using System.Threading;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel.Popup {

    public class CountDownViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CountDownViewModel>(TypeKey);
        }

        private DispatcherTimer _dt = new DispatcherTimer();
        private bool _isOpen;
        private long? _AgentLock_RowID;
        private string _AgentCode_Display;
        private int _timer;

        public CountDownViewModel() {
            Messenger.Default.Register<CountDownMessage>(this, message => {
                if (Thread.CurrentThread == Dispatcher.CurrentDispatcher.Thread) {
                    System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                        OnDialogMessage(message);
                    });
                } else {
                    OnDialogMessage(message);
                }
            });
        }

        public bool IsOpen {
            get { return _isOpen; }
            set {
                Set(() => IsOpen, ref _isOpen, value);
            }
        }

        public string AgentCode_Display {
            get { return _AgentCode_Display; }
            set {
                Set(() => AgentCode_Display, ref _AgentCode_Display, value);
            }
        }

        public int timer {
            get { return _timer; }
            set {
                Set(() => timer, ref _timer, value);
                RaisePropertyChanged("TimerString");
            }
        }

        public string TimerString {
            get {

                int _min = 0;
                int _sec = 0;

                if (timer > 0) {
                    _min = timer / 60;
                    _sec = timer % 60;
                }

                return string.Format("{0:00}:{1:00}", _min, _sec);
            }
        }

        private void OnDialogMessage(CountDownMessage pMessage) {
            if (pMessage.IsStopCountDown) {
                StopCountDown();
            } else {
                _AgentLock_RowID = pMessage.AgentLock_RowID;
                AgentCode_Display = pMessage.AgentCode_Display;
                timer = pMessage.timeoutInseconds;
                Countdown(timer, TimeSpan.FromSeconds(1));
                IsOpen = true;
            }
        }

        private void Countdown(int count, TimeSpan interval) {
            _dt = new DispatcherTimer();
            _dt.Interval = interval;
            _dt.Tick += (_, a) => {
                if (count-- == 0) {
                    Messenger.Default.Send(new CountDownCloseMessage { AgentLock_RowID = _AgentLock_RowID }, _AgentLock_RowID);
                    StopCountDown();
                } else
                    timer = count;
            };
            timer = count;
            _dt.Start();
        }

        private void StopCountDown() {

            if (_dt.IsEnabled) {
                _dt.Stop();
            }
            IsOpen = false;
        }
    }
}
