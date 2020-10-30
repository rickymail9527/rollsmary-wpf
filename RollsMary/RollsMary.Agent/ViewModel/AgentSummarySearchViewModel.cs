using GalaSoft.MvvmLight.CommandWpf;
using Newtonsoft.Json;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Helpers.SerialPort;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace RollsMary.Agent.ViewModel {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class AgentSummarySearchViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            __ucCardReaderVM_AGENT.PropertyChanged -= __ucCardReadVM_PropertyChanged;
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSummarySearchViewModel>(TypeKey);
        }

        #region private properties

        private Service.IAgentRepository __repository;
        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the AgentSummarySearchViewModel class.
        /// </summary>
        public AgentSummarySearchViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;
        }

        #region commands

        private RelayCommand<string> __searchAgentCodeCommand = null;
        public RelayCommand<string> SearchAgentCodeCommand { get { return __searchAgentCodeCommand ?? new RelayCommand<string>(OnSearchAgentCodeCommand); } }

        private RelayCommand __remoteMachineInputCommand = null;
        public RelayCommand RemoteMachineInputCommand { get { return __remoteMachineInputCommand ?? new RelayCommand(OnRemoteMachineInputCommand); } }

        #endregion commands

        #region getters and setters

        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            private set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }

        private UcCardReadViewModel __ucCardReaderVM_AGENT = null;

        public UcCardReadViewModel UcCardReadVM_AGENT {
            get {
                if (__ucCardReaderVM_AGENT == null) {
                    __ucCardReaderVM_AGENT = new UcCardReadViewModel();
                    __ucCardReaderVM_AGENT.ReadType = CardReader.ENUM_CODE_TYPE.AGENT;
                    __ucCardReaderVM_AGENT.PropertyChanged += __ucCardReadVM_PropertyChanged;
                }
                return __ucCardReaderVM_AGENT;
            }
        }

        #endregion getters and setters

        #region private functions

        private void OnSearchAgentSummary() {
            GetAgentSummaryRt.pAgentCodeIn = null;//when click button search, set null in order to search difference agent

            //Suncity(Luis, Candy & Will) confirmed that it is needed to expire previous IVR authen whenever performing Agent Summary Search (Confirm date: 17-02-01, IVR WhatsApp Group)
            Share.Global.SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8);

            //Check Agent Exist
            GetAgentSummaryRt.pAgentEName = GetAgentSummaryRt.pAgentCode;
            GetAgentSummaryRt.pAgentCName = GetAgentSummaryRt.pAgentCode;
            GetAgentSummaryRt.pUserLineGrp = LoginInfo.wLineGrp;

            GetAgentSummary_ExistRp _rp = __repository.GetAgentSummary_Exist(GetAgentSummaryRt);
            if (_rp.wData != null && _rp.wData.Count() >= 1) {
                if (_rp.wData.Count() == 1) {
                    GetAgentSummaryRt.pAgentCodeIn = _rp.wData.FirstOrDefault().wAgentCodeIn;

                    //if ((SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y") {

                    //    CreatePage(typeof(View.CRMDashboardView).Module.Name,
                    //      typeof(View.CRMDashboardView).FullName,
                    //      "AGENTCRMDASHBOARD",
                    //      new ModelBase() { bRt = GetAgentSummaryRt },
                    //      ActionType.NAVIGATE);
                    //} else {

                    //CreatePage(typeof(View.AgentSummaryView).Module.Name,
                    //      typeof(View.AgentSummaryView).FullName,
                    //      "AGENT_SUMMARY",
                    //      new ModelBase() { bRt = GetAgentSummaryRt },
                    //      ActionType.NAVIGATE);
                    CreatePage(typeof(View.AgentSummaryMainView).Module.Name,
                          typeof(View.AgentSummaryMainView).FullName,
                          "AGENTSUMMARYMAIN",
                          new ModelBase() { bRt = GetAgentSummaryRt },
                          ActionType.NAVIGATE);

                    long _updateUserRid = GetAgentSummaryRt.bUsrId == "" ? 0 : Convert.ToInt64(GetAgentSummaryRt.bUsrId);
                    if (_updateUserRid != 0) {
                        AgentSearchRequest _jsonRequest = new AgentSearchRequest();
                        _jsonRequest.pSMSType = "AGENTSUMMARY_SEARCH";
                        _jsonRequest.pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                        _jsonRequest.pUpdBy = _updateUserRid;
                        _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);
                        //_jsonRequest.pDailyCashInAmt = __dailyCashInAmt + ((FinancialServiceType != "WITHDRAWAL")? UcAmount_DepositTypeVM.wAmountHKD_Ttl)
                        Share.Models.SMS.SetSunERPSMSModel sunERPSMSModel = new Share.Models.SMS.SetSunERPSMSModel();
                        sunERPSMSModel.RowID = 0;
                        sunERPSMSModel.CompNo = LoginInfo.wCompNo;
                        sunERPSMSModel.SMSType = "AGENTSUMMARY_SEARCH";
                        sunERPSMSModel.ReferRID = Int64.Parse(GetAgentSummaryRt.pAgentCodeIn);
                        sunERPSMSModel.UUID = "";
                        sunERPSMSModel.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                        sunERPSMSModel.JsonContent = "";
                        sunERPSMSModel.RecStatus = "O";
                        sunERPSMSModel.CrtDT = DateTime.UtcNow.AddHours(8);
                        sunERPSMSModel.CrtBy = _updateUserRid;
                        sunERPSMSModel.UpdDT = DateTime.UtcNow.AddHours(8);
                        sunERPSMSModel.UpdBy = _updateUserRid;
                        sunERPSMSModel.Response = "";
                        sunERPSMSModel.Priority = 5;
                        sunERPSMSModel.ActionDT = DateTime.UtcNow.AddHours(8);

                        //StoreRepository _repository = new StoreRepository();
                        SendBaseSunERPSMSResultAsync(sunERPSMSModel);
                    }
                    //}

                } else if (_rp.wData.Count() > 1) {
                    CreatePage(typeof(View.AgentLstView).Module.Name,
                       typeof(View.AgentLstView).FullName,
                       ViewModelCode.AGENTLST,
                       new ModelBase() { bFunctionCd = "AGENTLSTMAIN", bRt = new GetAgentListRt() { pAgentCode = GetAgentSummaryRt.pAgentCode, pCName = GetAgentSummaryRt.pAgentCName } },
                       ActionType.NAVIGATE);
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentNotFound);
            }
        }

        private void OnSearchAgentCodeCommand(string pAgentCode) {
            //The agent code input accept Chinese name and English name
            GetAgentSummaryRt = new AgentService.GetAgentSummaryRt() { pAgentCode = pAgentCode, pDisplayAgentCode = pAgentCode, pAgentCName = pAgentCode, pAgentEName = pAgentCode };
            OnSearchAgentSummary();
            //GetAgentSummaryRt = null; //can't find agent again if set null
        }

        private void __ucCardReadVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (__ucCardReaderVM_AGENT.CardReadResult.ContainsKey(CardReader.ENUM_CODE_TYPE.AGENT)) {
                string _agentCode = __ucCardReaderVM_AGENT.CardReadResult[CardReader.ENUM_CODE_TYPE.AGENT];
                if (_agentCode != GetAgentSummaryRt.pAgentCode) {
                    GetAgentSummaryRt.pAgentCode = _agentCode;
                    RaisePropertyChanged("");
                    OnSearchAgentSummary();
                }
            }
        }

        private void OnRemoteMachineInputCommand() {
            string _compPort = "COM2";
            using (SerialWrapper _sw = new SerialWrapper(_compPort, 9600, SerialWrapper.StopBits.One, SerialWrapper.Parity.None, 8)) {
                try {
                    _sw.Open();
                    Byte[] tx_buffer = new Byte[1];
                    tx_buffer[0] = 0xF1;
                    string rx_buffer = "";
                    bool bContinue = true;

                    DateTime _startTime = DateTime.Now;

                    _sw.Write(tx_buffer);

                    int _currSecDiff = 0;

                    do {
                        Byte[] _buffer = new Byte[64];
                        _sw.Read(_buffer);
                        if (_buffer[0] == 0x3D) {
                            ShowMessage(DialogType.Caution, Lang.txtAlready + Lang.txtCancel + Lang.global_txtInput);
                            break;
                        }

                        rx_buffer += System.Text.UTF8Encoding.UTF8.GetString(_buffer, 0, _buffer.Length).Trim('\0');

                        if (rx_buffer.Length > 0) {
                            if (rx_buffer.Substring(rx_buffer.Length - 1, 1) == "=") {
                                bContinue = false;
                                Byte[] _buffer2 = Convert.FromBase64String(rx_buffer);
                                string _input = System.Text.UTF8Encoding.UTF8.GetString(_buffer2, 0, _buffer2.Length);

                                OnSearchAgentCodeCommand(_input.Replace("~", ""));
                                break;
                            }
                        }

                        int _secDiff = (int)(DateTime.Now - _startTime).TotalSeconds;

                        if (DateTime.Now >= _startTime.AddSeconds(60)) {
                            bContinue = false;
                            ShowMessage(DialogType.Caution, Lang.txtTimeExceedWaitPeriod + "," + Lang.txtPlease + Lang.txtRetry);
                        }

                        System.Threading.Thread.Sleep(200);

                        if (_secDiff > _currSecDiff) {
                            _sw.Write(tx_buffer);
                            _currSecDiff = _secDiff;
                        }
                    } while (bContinue);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message + "(" + _compPort + ")");
                }
            }
        }



        #endregion private functions

        public class AgentSearchRequest {
            public string pSMSType { get; set; }
            public string pAgentCodeIn { get; set; }
            public long? pUpdBy { get; set; }
            public DateTime pUpdDT { get; set; }
        }
    }
}