using RollsMary.IISMonitorModel.DataContext;
using RollsMary.IISMonitorModel.Infos;
using RollsMary.IISMonitorService.Contracts;
using RollsMary.IISMonitorService.Helper;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.ServiceModel;
using System.Threading;

namespace RollsMary.IISMonitorService {

    [ServiceBehavior(InstanceContextMode = InstanceContextMode.Single)]
    public class IISMonitorService : IIISMonitorChannel {
        private const string APPTITLE = "IISMonitor";
        private const string PIPEURI = "net.pipe://localhost/iismonitorservice";

        private static IISMonitorService _instance;
        private readonly List<IIISMonitorCallbackChannel> __callbackChannels;
        private string __appTitle = APPTITLE;
        private ServiceHost __host;
        private bool __isHQ;
        private List<GetIISLstResult> __lstIISSlaveResult;
        private RollsMaryInfo __repository = new RollsMaryInfo();
        private CancellationToken __token;
        private CancellationTokenSource __tokenSource;

        public string AppTitle {
            get { return __appTitle; }
            set { __appTitle = value; }
        }

        public bool IsHQ {
            get { return __isHQ; }
            set { __isHQ = value; }
        }

        public bool IsRunningAsService { get; set; }

        public List<GetIISLstResult> LstIISSlaveResult {
            get { return __lstIISSlaveResult; }
            set {
                __lstIISSlaveResult = value;
            }
        }

        public IISMonitorService() {
            __callbackChannels = new List<IIISMonitorCallbackChannel>();
        }

        private void AddCallBackChannel(IIISMonitorCallbackChannel pChannel) {
            if (__callbackChannels == null)
                return;

            lock (__callbackChannels) {
                try {
                    pChannel.UpdateAppTitle(AppTitle);
                    pChannel.UpdateIIS(LstIISSlaveResult);

                    __callbackChannels.Add(pChannel);
                } catch (CommunicationObjectAbortedException) {
                }
            }
        }

        private void IISPropertyChanged(object sender, PropertyChangedEventArgs e) {
            UpdateCallBackChannels(CallBackChannelType.UpdateIIS);
        }

        /// <summary>
        /// Set up Timer to keep pining
        /// </summary>
        private void InitTimer() {
            if (LstIISSlaveResult != null && LstIISSlaveResult.Count > 0)
                LstIISSlaveResult.ForEach(q => {
                    q.PropertyChanged -= IISPropertyChanged;
                    q.PropertyChanged += IISPropertyChanged;
                    q.RunTimer();
                });
        }

        private void LoadIISLst() {
            try {
                List<GetIISLstResult> _result = new List<GetIISLstResult>();
                _result = __repository.GetIISLst();

                if (_result != null && _result.Count() > 0) {
                    //Get Slave machine
                    LstIISSlaveResult = _result.Where(q => q.wMaster == 'N' && q.wSlave == 'Y').ToList();

                    IsHQ = _result.Any(x => x.wMaster == 'Y' && x.wSlave == 'N' && x.wHQ == 'Y');//Determine Local is HQ
                    AppTitle += " " + _result.Where(x => x.wMaster == 'Y' && x.wSlave == 'N').Select(x => x.wAddress).FirstOrDefault();

                    LstIISSlaveResult.ForEach(q => {
                        q.MasterCompNo = _result.Where(x => x.wMaster == 'Y' && x.wSlave == 'N').Select(x => x.wCompNo).FirstOrDefault();//Get Local master Comp No
                        q.IsHQ = IsHQ;
                    });

                    /*
                    for (int x = 1; x < 40; x++) {
                        LstIISSlaveResult.Add(new GetIISLstResult() { wAddress = "Dummy" + x.ToString(), wIsOnline = x % 2 == 0 ? 'Y' : 'N' });
                    }
                    */
                }
            } catch (Exception _ex) {
            }
        }

        private void RunConfig() {
            if (IsHQ) {
                SysInfo.STR_ENDPOINT = Program.GetWebConfigValue("EndPointAddress");
            }
        }

        private void ShutDownCallBackChannels() {
            if (__callbackChannels == null)
                return;

            lock (__callbackChannels) {
                __callbackChannels.ForEach(c => c.ServiceShutDown());
            }
        }

        private void StartService() {
            // wcf
            __host = new ServiceHost(this);

            NetNamedPipeBinding _binding = new NetNamedPipeBinding();
            _binding.ReceiveTimeout = TimeSpan.MaxValue;

            __host.AddServiceEndpoint(typeof(IIISMonitorChannel),
                _binding,
                new Uri(PIPEURI)
            );

            __host.Open();

            // service
            if (__tokenSource == null)
                __tokenSource = new CancellationTokenSource();

            __token = __tokenSource.Token;
        }

        private void StopService() {
            // service
            if (__tokenSource == null || __tokenSource.IsCancellationRequested == true)
                return;

            __tokenSource.Cancel();
            __tokenSource.Dispose();

            // wcf
            ShutDownCallBackChannels();

            __host.Close();
        }

        private void UpdateCallBackChannels(CallBackChannelType pType) {
            if (__callbackChannels == null)
                return;

            List<IIISMonitorCallbackChannel> _badChannels = new List<IIISMonitorCallbackChannel>();

            lock (__callbackChannels) {
                __callbackChannels.ForEach(c => {
                    try {
                        switch (pType) {
                            case CallBackChannelType.UpdateAppTitle:
                                c.UpdateAppTitle(AppTitle);
                                break;

                            case CallBackChannelType.UpdateIIS:
                                c.UpdateIIS(LstIISSlaveResult);
                                break;
                        }
                    } catch (CommunicationObjectAbortedException) {
                        _badChannels.Add(c);
                    }
                });

                __callbackChannels.RemoveAll(x => _badChannels.Contains(x));
            }
        }

        public static IISMonitorService GetInstance() {
            return _instance ?? (_instance = new IISMonitorService());
        }

        public void Connect() {
            AddCallBackChannel(OperationContext.Current.GetCallbackChannel<IIISMonitorCallbackChannel>());
        }

        public void DoRetry(long? pRowID) {
            if (pRowID == null || pRowID == 0)
                return;

            if (LstIISSlaveResult != null && LstIISSlaveResult.Where(q => q.RowID == pRowID).FirstOrDefault() != null) {
                LstIISSlaveResult.Where(q => q.RowID == pRowID).FirstOrDefault().DoRetry();
            }
        }

        public void Start() {
            LoadIISLst();
            RunConfig();
            InitTimer();
            StartService();
            UpdateCallBackChannels(CallBackChannelType.UpdateAppTitle);
            UpdateCallBackChannels(CallBackChannelType.UpdateIIS);
        }

        public void Stop() {
            if (LstIISSlaveResult != null && LstIISSlaveResult.Count > 0) {
                LstIISSlaveResult.ForEach(q => {
                    q.PropertyChanged -= IISPropertyChanged;
                    q.DisposeTimer();
                });
            }
            StopService();
        }
    }
}