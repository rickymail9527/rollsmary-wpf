using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using RollsMary.IISMonitorModel.DataContext;
using RollsMary.IISMonitorService.Contracts;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;
using System.Threading;
using System.Windows.Input;

namespace RollsMary.IISMonitorApp.ViewModel {

    public class MainViewModel : ViewModelBase, IIISMonitorCallbackChannel {
        private const string PIPEURI = "net.pipe://localhost/iismonitorservice";

        private string __appTitle;
        private IIISMonitorChannel __channel;
        private bool __isConnected;
        private List<GetIISLstResult> __lstIISSlaveResult;
        private RelayCommand<object> __retryCommand;
        private int __selectedIndex;
        private GetIISLstResult __selectedRollTran;

        public string AppTitle {
            get { return __appTitle; }
            set { Set(() => AppTitle, ref __appTitle, value); }
        }

        public List<GetIISLstResult> LstIISSlaveResult {
            get { return __lstIISSlaveResult; }
            set {
                Set(() => LstIISSlaveResult, ref __lstIISSlaveResult, value);
            }
        }

        public ICommand RetryCommand {
            get {
                return __retryCommand ?? (__retryCommand = new RelayCommand<object>(DoRetryCommand));
            }
            set { }
        }

        public int SelectedIndex {
            get { return __selectedIndex; }
            set { Set(() => SelectedIndex, ref __selectedIndex, value); }
        }

        public GetIISLstResult SelectedRollTran {
            get { return __selectedRollTran; }
            set {
                Set(() => SelectedRollTran, ref __selectedRollTran, value);
                RaisePropertyChanged("SelectedRollTran");
                RaisePropertyChanged("IsShowSelectedRollTran");
            }
        }

        public bool IsShowSelectedRollTran {
            get {
                return SelectedRollTran != null;
            }
        }

        public MainViewModel() {
            Connect();
        }

        // Till successfully connected
        private void Connect() {
            while (!__isConnected) {
                try {
                    if (__isConnected)
                        return;

                    DuplexChannelFactory<IIISMonitorChannel> _channelFactory = new DuplexChannelFactory<IIISMonitorChannel>(new InstanceContext(this),
                        new NetNamedPipeBinding(),
                        new EndpointAddress(PIPEURI));

                    __channel = _channelFactory.CreateChannel();
                    __channel.Connect();

                    __isConnected = true;
                    Console.WriteLine("Channel connected.");
                } catch (Exception) {
                    Console.WriteLine("Failed to connect to channel.");
                    __isConnected = false;
                    Thread.Sleep(1000);
                }
            }
        }

        private void DoRetryCommand(object obj) {
            if (obj == null)
                return;
            __channel.DoRetry((obj as GetIISLstResult).RowID);
        }

        public void ServiceShutDown() {
            __isConnected = false;
            LstIISSlaveResult = null;
            SelectedRollTran = null;
            SelectedIndex = 0;
        }

        public void UpdateAppTitle(string pAppTitle) {
            AppTitle = pAppTitle;
        }

        public void UpdateIIS(List<GetIISLstResult> pLst) {
            int _index = SelectedIndex;
            LstIISSlaveResult = pLst;

            if (_index > 0) {
                SelectedRollTran = LstIISSlaveResult[_index];
            } else {
                SelectedRollTran = LstIISSlaveResult.FirstOrDefault();
            }
        }
    }
}