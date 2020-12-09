using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignIOUViewModel : Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignIOUViewModel>(TypeKey);
        }

        #region private properties
        private ForeignRepository __repository = new ForeignRepository();
        GetIOU_ForeignRt __rt = null;
        private string _smsType;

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

        private ObservableCollection<GetIOU_ForeignResult> __IOUDataList;
        public ObservableCollection<GetIOU_ForeignResult> IOUDataList { get { return __IOUDataList; } set { Set(() => IOUDataList, ref __IOUDataList, value); } }

        private List<Share.Models.SMS.SMSResultModel> __SMSResultList;
        public List<Share.Models.SMS.SMSResultModel> SMSResultList { get { return __SMSResultList; } set { Set(() => SMSResultList, ref __SMSResultList, value); } }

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
            FunctionCd = "FOREIGN_IOU";
            ModuleTitle = Lang.action_SMS_type;

            TitleName = Lang.action_SMS_type;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn.bRt is GetIOU_ForeignRt) {
                __rt = ParamIn.bRt as GetIOU_ForeignRt;
                _smsType = ParamIn.bType;
                LoadData(__rt.pCompNo, __rt.pAgentCodeIn, __rt.pRollTranNo, __rt.pStartDateTime, __rt.pCurrCode, __rt.pCurrCodeAvailable);
            }

            base.Preload();
        }


        //public override void Run_SMSCommand() {
        //	ProcessSMS();
        //	base.Run_SMSCommand();
        //}

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //	base.Base_ListViewExport<GetIOU_ForeignResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private async void ProcessSMS(string pType) {
            IsBusy = true;

            try {
                if (__rt != null) {
                    long _tranRID = -1;
                    if (long.TryParse(__rt.pRollTranNo, out _tranRID)) {
                        //Old
                        //SetSMSTableRollRp _rp = await __repository.SetSMSTableRoll(__rt.pAgentCodeIn, __rt.pCurrCode, __rt.pRefNoBPlay, _tranRID, IOUDataList.Where(w => w.wIsSelected).ToList(), SysInfo.GetLoginInfoCtrlParam("EXCLUDE_SMS_IOU_DETAIL_LINE"), __rt.pRollTranNo);
                        //if (_rp != null && _rp.wLst != null)
                        //    foreach (string _s in _rp.wLst) {
                        //        ShowMessage(DialogType.Information, _s);
                        //    }

                        // New
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = __rt.pAgentCodeIn;
                        _smsModel.wCurrCode = __rt.pCurrCode;
                        _smsModel.pRefNoBPlay = __rt.pRefNoBPlay;
                        _smsModel.SMSType = _smsType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.RowID = _tranRID;
                        _smsModel.pRowIDList = IOUDataList.Where(w => w.wIsSelected).Select(w => w.RowID).ToList();
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _smsModel.pSendUpAgent = wIsSendUpAgent;

                        if (pType == "SEND") {
                            _smsModel.pPreviewMode = false;
                            _smsModel.pNotSendSMS = false;
                        } else if (pType == "NOTSEND") {
                            _smsModel.pPreviewMode = false;
                            _smsModel.pNotSendSMS = true;
                        } else if (pType == "PREVIEW") {
                            _smsModel.pPreviewMode = true;
                            _smsModel.pNotSendSMS = false;
                        }

                        //MessageBoxResult _msgBoxResult = MessageBox.Show(Lang.txtMsgNeedPreviewSMSMessage, Lang.msgAskConfirm, MessageBoxButton.YesNoCancel);
                        //if (_msgBoxResult == MessageBoxResult.Yes) {
                        //	_smsModel.pPreviewMode = true;
                        //} else if (_msgBoxResult == MessageBoxResult.No) {
                        //	_smsModel.pPreviewMode = false;
                        //} else {
                        //	return;
                        //}
                        smsModelList.Add(_smsModel);

                        if (pType == "PREVIEW") {
                            VisPreviewSMS = Visibility.Visible;
                            SMSResultList = new List<Share.Models.SMS.SMSResultModel>();
                            SMSResultList = BasePreviewSMS(smsModelList);
                        } else {
                            BaseSetSMS(smsModelList);
                            VisPreviewSMS = Visibility.Collapsed;
                        }
                        if (!_smsModel.pPreviewMode) {
                            SetRollTranSMSStatusForeignRp _u = await __repository.SetRollTranSMSStatusForeign(_tranRID);
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.global_txtAlready + Lang.global_txtSend + Lang.global_txtSMS + "\r\n" + Lang.global_txtRefNo + Lang.global_txtInvalid);
                    }
                }
            } finally {
                IsBusy = false;
            }
            if (pType != "PREVIEW")
                Run_CloseCommand();
        }

        private async void LoadData(int? pCompNo, string pAgentCodeIn, string pRollTranNo, DateTime? pStartDateTime, string pCurrCode, string pCurrCodeAvailable) {
            IsBusy = true;
            try {
                GetIOU_ForeignRp _u = await __repository.GetIOU_Foreign(
                   pCompNo, pAgentCodeIn, pRollTranNo, pStartDateTime, pCurrCode, pCurrCodeAvailable
                );

                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    isVisListView = Visibility.Visible;
                    IOUDataList = new ObservableCollection<GetIOU_ForeignResult>(_u.wLst);
                    wIsSendUpAgent = true;
                } else {
                    IOUDataList = new ObservableCollection<GetIOU_ForeignResult>(new List<GetIOU_ForeignResult>());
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
    }
}