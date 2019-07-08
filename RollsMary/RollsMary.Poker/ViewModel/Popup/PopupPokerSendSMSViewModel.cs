using GalaSoft.MvvmLight.CommandWpf;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.Poker.ViewModel {
    public class PopupPokerSendSMSViewModel : Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerSendSMSViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repository = new PokerRepository();
        GetPokerAgentRollSMSPreviewRt __rt = null;
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor

        #region commands
        #endregion commands

        #region getters and setters
        private RelayCommand __sendCommand;
        public RelayCommand SendCommand {
            get {
                if (__sendCommand == null) {
                    __sendCommand = new RelayCommand(OnSendCommand);
                }
                return __sendCommand;
            }
        }

        private RelayCommand __notSendCommand;
        public RelayCommand NotSendCommand {
            get {
                if (__notSendCommand == null) {
                    __notSendCommand = new RelayCommand(OnNotSendCommand);
                }
                return __notSendCommand;
            }
        }

        private RelayCommand __previewCommand;
        public RelayCommand PreviewCommand {
            get {
                if (__previewCommand == null) {
                    __previewCommand = new RelayCommand(OnPreviewCommand);
                }
                return __previewCommand;
            }
        }

        // private ObservableCollection<GetIOU_PLACEResult> __IOUDataList;
        // public ObservableCollection<GetIOU_PLACEResult> IOUDataList { get { return __IOUDataList; } set { Set(() => IOUDataList, ref __IOUDataList, value); } }

        private ObservableCollection<Share.Models.SMS.PokerSMSResultModel> __LoadSMSResultList;
        public ObservableCollection<Share.Models.SMS.PokerSMSResultModel> LoadSMSResultList { get { return __LoadSMSResultList; } set { Set(() => LoadSMSResultList, ref __LoadSMSResultList, value); } }

        private ObservableCollection<Share.Models.SMS.PokerSMSResultModel> __SMSResultList;
        public ObservableCollection<Share.Models.SMS.PokerSMSResultModel> SMSResultList { get { return __SMSResultList; } set { Set(() => SMSResultList, ref __SMSResultList, value); } }

        private Visibility _isVisListView = Visibility.Collapsed;
        public Visibility isVisListView {
            get { return _isVisListView; }
            set { Set(() => isVisListView, ref _isVisListView, value); }
        }

        private Visibility __VisPreviewSMS = Visibility.Collapsed;
        public Visibility VisPreviewSMS {
            get { return __VisPreviewSMS; }
            set { Set(() => VisPreviewSMS, ref __VisPreviewSMS, value); }
        }

        private bool __wIsSendUpAgent;
        public bool wIsSendUpAgent {
            get { return __wIsSendUpAgent; }
            set { Set(() => wIsSendUpAgent, ref __wIsSendUpAgent, value); }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPPOKERSENDSMS;
            ModuleTitle = Lang.global_txtIOU;

            TitleName = Lang.global_txtIOU;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn.bData != null) {
                __rt = ParamIn.bData as GetPokerAgentRollSMSPreviewRt;
                LoadData(__rt);
                //LoadData(__rt.pSMSType, __rt.pAgentCodeIn, __rt.pRowID, __rt.pUUID, __rt.pPokerCentreRID, __rt.pCageCName, __rt.pCageEName, __rt.pCompNo, __rt.pCageCodeIn, __rt.pUpdBy);
            }

            base.Preload();
        }


        //public override void Run_SMSCommand() {
        //  ProcessSMS();
        //  base.Run_SMSCommand();
        //}

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //  base.Base_ListViewExport<GetIOU_PLACEResult>(pListView);
        //}

        #endregion public functions

        #region private functions

        //private async void GetAgentSunAppsAuth(string pAgentCodeIn) {
        //    try {
        //        GetAgentAppsAuthAccessRp _rp = await _repository.GetAgentAppsAuthAccessAsync(new GetAgentAppsAuthAccessRt() { pAgentCodeIn = pAgentCodeIn });
        //        if (_rp.msg == "OK" && _rp.wResult.IndexOf("\"status_code\":", StringComparison.CurrentCultureIgnoreCase) < 0) {
        //            SunAppAuthRight = new ObservableCollection<SunAppAuthRightItem>(JsonConvert.DeserializeObject<List<SunAppAuthRightItem>>(_rp.wResult));
        //            if (pAgentCodeIn == "0") {
        //                SunAppAuthRight.ToList().ForEach(p => p.IsSelected = false);
        //            }
        //        }
        //    } catch (System.Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
        //        throw new Exception(_ex.Message);
        //    }
        //}




        private async void ProcessSMS(string pType) {
            IsBusy = true;
            try {
                if (__rt != null) {

                    if (pType == "PREVIEW") {
                        VisPreviewSMS = Visibility.Visible;
                        SMSResultList = new ObservableCollection<Share.Models.SMS.PokerSMSResultModel>();
                        SMSResultList = LoadSMSResultList;
                    }

                    if (pType == "SEND") {

                        GetPokerAgentRollSMSPreviewRequest _jsonRequest = new GetPokerAgentRollSMSPreviewRequest();
                        _jsonRequest.pSMSType = __rt.pSMSType;
                        _jsonRequest.pAgentCodeIn = __rt.pAgentCodeIn;
                        _jsonRequest.pRowID = __rt.pRowID;
                        _jsonRequest.pUUID = __rt.pUUID;
                        _jsonRequest.pPokerCentreRID = __rt.pPokerCentreRID;
                        _jsonRequest.pCageCName = __rt.pCageCName;
                        _jsonRequest.pCageEName = __rt.pCageEName;
                        _jsonRequest.pCompNo = __rt.pCompNo;
                        _jsonRequest.pCageCodeIn = __rt.pCageCodeIn;
                        _jsonRequest.pUpdBy = __rt.pUpdBy;

                        GetPokerAgentRollSendSMSResultRt pRt = new GetPokerAgentRollSendSMSResultRt();
                        pRt.RowID = 0;
                        pRt.CompNo = __rt.pCompNo;
                        pRt.SMSType = "POKER";
                        pRt.ReferRID = __rt.pRowID;
                        pRt.UUID = "";
                        pRt.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                        pRt.JsonContent = "";
                        pRt.RecStatus = "O";
                        pRt.CrtDT = DateTime.UtcNow.AddHours(8);
                        pRt.CrtBy = base.UpdateUserRid ?? 0;
                        pRt.UpdDT = DateTime.UtcNow.AddHours(8);
                        pRt.UpdBy = base.UpdateUserRid ?? 0;
                        pRt.Response = "";
                        pRt.Priority = 5;
                        pRt.ActionDT = DateTime.UtcNow.AddHours(8);

                        GetPokerAgentRollSendSMSResultRp _u = await __repository.GetPokerAgentRollSendSMSResultAsync(pRt);


                        if (_u.msg == "OK" && !string.IsNullOrEmpty(_u.wResult)) {

                            var obj = JObject.Parse(_u.wResult);
                            object _rtn = obj["Msg"];
                            if (string.IsNullOrEmpty(_rtn.ToString())) {
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                base.Run_CloseCommand(true);

                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail);
                            }


                            //var abc = "[{\"RowID\":0,\"AgentCName\":\"jacky1\",\"AgentCode\":\"001組 9811\",\"AgentCodeIn\":\"1000048718\",\"AgentEName\":\"Agent Eng NameAA9811\",\"TelNo\":\"+216-9999, \\r\\n+853-999888, \\r\\n+86-00000, \\r\\n+86-12333333, \\r\\n+86-123456, \\r\\n+86-1234889\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n(AA) 001組 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null},{\"RowID\":0,\"AgentCName\":\"戶口姓名AA1\",\"AgentCode\":\"001組 1\",\"AgentCodeIn\":\"1000010180\",\"AgentEName\":\"Agent Eng NameAA1\",\"TelNo\":\"+853-622700661111, \\r\\n+86-324234353, \\r\\n+86-23232325555, \\r\\n+86-300000000\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n您的下線(AA) 001組 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null},{\"RowID\":0,\"AgentCName\":\"戶口姓名A\",\"AgentCode\":\"A\",\"AgentCodeIn\":\"1000010016\",\"AgentEName\":\"Agent Eng NameA\",\"TelNo\":\"+853-62290222, \\r\\n+853-63007733, \\r\\n+853-66663300\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n您的下線(AA) 001組 1 戶口姓名AA1 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null}]";
                            //LoadSMSResultList = new ObservableCollection<Share.Models.SMS.PokerSMSResultModel>(JsonConvert.DeserializeObject<List<Share.Models.SMS.PokerSMSResultModel>>(abc));


                        }
                    }


                    //if (!_smsModel.pPreviewMode) {
                    //    //SetRollTranSMSStatusRp _u = await __repository.SetRollTranSMSStatus(_tranRID);
                    //}
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_txtAlready + Lang.global_txtSend + Lang.global_txtSMS + "\r\n" + Lang.global_txtRefNo + Lang.global_txtInvalid);
                }
                //}
            } finally {
                IsBusy = false;
            }
            if (pType != "PREVIEW")
                Run_CloseCommand();
        }

        private async void LoadData(GetPokerAgentRollSMSPreviewRt pRt) {
            IsBusy = true;
            try {
                GetPokerAgentRollSMSPreviewRp _u = await __repository.GetPokerAgentRollSMSPreviewAsync(pRt);


                if (_u.msg == "OK" && !string.IsNullOrEmpty(_u.wResult)) {
                    isVisListView = Visibility.Visible;
                    var obj = JObject.Parse(_u.wResult);
                    object _SMSMsg = obj["Result"];


                    //var abc = "[{\"RowID\":0,\"AgentCName\":\"jacky1\",\"AgentCode\":\"001組 9811\",\"AgentCodeIn\":\"1000048718\",\"AgentEName\":\"Agent Eng NameAA9811\",\"TelNo\":\"+216-9999, \\r\\n+853-999888, \\r\\n+86-00000, \\r\\n+86-12333333, \\r\\n+86-123456, \\r\\n+86-1234889\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n(AA) 001組 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null},{\"RowID\":0,\"AgentCName\":\"戶口姓名AA1\",\"AgentCode\":\"001組 1\",\"AgentCodeIn\":\"1000010180\",\"AgentEName\":\"Agent Eng NameAA1\",\"TelNo\":\"+853-622700661111, \\r\\n+86-324234353, \\r\\n+86-23232325555, \\r\\n+86-300000000\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n您的下線(AA) 001組 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null},{\"RowID\":0,\"AgentCName\":\"戶口姓名A\",\"AgentCode\":\"A\",\"AgentCodeIn\":\"1000010016\",\"AgentEName\":\"Agent Eng NameA\",\"TelNo\":\"+853-62290222, \\r\\n+853-63007733, \\r\\n+853-66663300\",\"ExtraTelNo\":null,\"Message\":\"星際撲克王\\r\\n您的下線(AA) 001組 1 戶口姓名AA1 9811 jacky1\\r\\n本金: 23萬\\r\\n離檯: 25萬\\r\\n上下數: 上2萬\\r\\n跟單員工: SYSTEM\\r\\n入數時間: 2019-07-04 09:50 UTC+8\\r\\n(如有任何查詢，請致電聯絡我們，查詢電話: +853-88911668,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+853-63903366,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669,+63-9178266669)\",\"CurDateTime\":\"0001-01-01T00:00:00\",\"Lang\":null,\"AgentCode_Display\":null}]";
                    //LoadSMSResultList = new ObservableCollection<Share.Models.SMS.PokerSMSResultModel>(JsonConvert.DeserializeObject<List<Share.Models.SMS.PokerSMSResultModel>>(abc));

                    LoadSMSResultList = new ObservableCollection<Share.Models.SMS.PokerSMSResultModel>(JsonConvert.DeserializeObject<List<Share.Models.SMS.PokerSMSResultModel>>(_SMSMsg.ToString()));
                    wIsSendUpAgent = true;
                } else {
                    //IOUDataList = new ObservableCollection<GetIOU_PLACEResult>(new List<GetIOU_PLACEResult>());
                    //ProcessSMS();
                    wIsSendUpAgent = false;
                }
                ProcessSMS("PREVIEW");
            } finally {
                IsBusy = false;
            }
        }

        private void OnSendCommand() {
            ProcessSMS("SEND");
        }

        private void OnNotSendCommand() {
            ProcessSMS("NOTSEND");
        }

        private void OnPreviewCommand() {
            ProcessSMS("PREVIEW");
        }
        #endregion private functions

        public class GetPokerAgentRollSMSPreviewRequest {
            public string pSMSType { get; set; }
            public string pAgentCodeIn { get; set; }
            public long? pRowID { get; set; }
            public string pUUID { get; set; }
            public long pPokerCentreRID { get; set; }
            public string pCageCName { get; set; }
            public string pCageEName { get; set; }
            public int pCompNo { get; set; }
            public string pCageCodeIn { get; set; }
            public long? pUpdBy { get; set; }
        }
    }
}
