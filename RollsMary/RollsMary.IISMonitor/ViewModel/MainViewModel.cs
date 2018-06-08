using GalaSoft.MvvmLight;
using RollsMary.IISMonitor.DataContext;
using RollsMary.IISMonitor.Helper;
using RollsMary.IISMonitor.Infos;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.IISMonitor.ViewModel {
    public class MainViewModel : ViewModelBase {
        private const string APPTITLE = "CageMonitor";
        private RollsMaryInfo __repository = new RollsMaryInfo();

        private List<GetIISLstResult> __lstIISSlaveResult;
        public List<GetIISLstResult> LstIISSlaveResult {
            get { return __lstIISSlaveResult; }
            set {
                Set(() => LstIISSlaveResult, ref __lstIISSlaveResult, value);
            }
        }

        private GetIISLstResult __selectedRollTran;
        public GetIISLstResult SelectedRollTran {
            get { return __selectedRollTran; }
            set {
                Set(() => SelectedRollTran, ref __selectedRollTran, value);
                RaisePropertyChanged("SelectedRollTran");
            }
        }

        private bool __isHQ;
        public bool IsHQ {
            get { return __isHQ; }
            set { Set(() => IsHQ, ref __isHQ, value); }
        }

        private string __appTitle = APPTITLE;
        public string AppTitle {
            get { return __appTitle; }
            set { Set(() => AppTitle, ref __appTitle, value); }
        }

        /// <summary>
        /// Initializes a new instance of the MainViewModel class.
        /// </summary>
        public MainViewModel() {
            LogUtil.Log(LogType.Trace, "Application Start");
            LoadIISLst();
            RunConfig();
            InitTimer();
        }

        ~MainViewModel() {
            LogUtil.Log(LogType.Trace, "Stop Pinging");
            if (LstIISSlaveResult != null && LstIISSlaveResult.Count > 0) {
                LstIISSlaveResult.ForEach(q => q.DisposeTimerDemo());
            }
        }

        /// <summary>
        /// Set up Timer to keep pining
        /// </summary>
        private void InitTimer() {
            if (LstIISSlaveResult != null && LstIISSlaveResult.Count > 0)
                LstIISSlaveResult.ForEach(q => q.RunTimerDemo());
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

                    SelectedRollTran = new GetIISLstResult() { wIsOnline = 'Y' };
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        private void RunConfig() {
            if (IsHQ) {
                SysInfo.STR_ENDPOINT = App.GetWebConfigValue("EndPointAddress");
            }
        }
    }
}
