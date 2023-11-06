using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Windows;

namespace RollsMary.Agent.ViewModel {

    public class AgentSMSMessageWithTelViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            if (UcTelVM != null) {
                UcTelVM.PropertyChanged -= UcTelVM_PropertyChanged;
                UcTelVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSMSMessageWithTelViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        public string __key;
        private char __orgStatus = 'A';
        private bool __isModified = false;
        private bool __IsAuthNeeded = false;
        private bool _sendSMS = true;
        private ObservableCollection<SMSTelModel> __TelData = new ObservableCollection<SMSTelModel>();
        private List<GetUsrSMSGroupSetResult> __SMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __AppData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __SCSMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetCRMAgentSMSPreferenceResult> __SMSCRMData = new List<GetCRMAgentSMSPreferenceResult>();
        private List<GetCRMAgentSMSPreferenceResult> __SMSEXPData = new List<GetCRMAgentSMSPreferenceResult>();
        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __SMSInputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
        private List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTSMSMESSAGEWITHTEL;
            SetDtlTitleName(Lang.txtAGENTSMSMESSAGEWITHTEL_Core);
            ModuleTitle = Lang.txtAGENTSMSMESSAGEWITHTEL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            LoadData();
        }

        //Command Function


        public override bool Before_SaveCommand() {

            var isAgentTelSMSMod = UsrSMSTel_ByAgentCodeIn.GetChange().Count() > 0 || UsrSMSTel_ByUser.GetChange().Count() > 0;


            if (AgentDtlResult.wType == "AGENT") {
                //2018-11-20 OP#23707,沒有電話號碼自動变不活躍，填入電話變為活躍
                if (AgentDtlResult.wStatus == 'A' && (UcTelVM.TelData.Count() == 0 || UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count == 0)) {
                    if (MessageBox.Show(Lang.msgDiaOrSmsNumEmpty, "", MessageBoxButton.YesNo) == MessageBoxResult.No) {
                        return false;
                    } else {
                        AgentDtlResult.wStatus = 'I';
                    }
                }
            }


            foreach (var item in UcTelInputVM.InputDataList) {
                if (item.wTel == null || !Regex.IsMatch(item.wTel, @"^\d+$")) {
                    ShowMessage(DialogType.Error, (string.IsNullOrEmpty(item.wTel) ? "" : item.wTel.ToString()) + " " + Lang.msgErrIncorrectPhoneFormat);
                    return false;
                }
            }






            if (AgentDtlResult.wType == "AGENT" || AgentDtlResult.wType == "AUTH") {
                foreach (var item in UcTelVM2.TelData) {
                    SMSTelModel _stm = new SMSTelModel();
                    _stm = item as SMSTelModel;
                    if (_stm.SMS_GRP_ACCOUNT == 'T'
                        && _stm.SMS_GRP_AGENTUPD == 'T'
                        && _stm.SMS_GRP_COMMISSION == 'T'
                        && _stm.SMS_GRP_BOOKING == 'T'
                        && _stm.SMS_GRP_EXPENSE == 'T' && _stm.SMS_GRP_IOU == 'T'
                        && _stm.SMS_GRP_OTHER == 'T' && _stm.SMS_GRP_PROMO == 'T'
                        && _stm.SMS_GRP_ROLLING == 'T' && _stm.SMS_GRP_STORE == 'T' && _stm.SMS_GRP_MTHINT == 'T'
                        && _stm.SMS_GRP_TELEBET == 'T'
                        ) {
                        (item as SMSTelModel).SMS_GRP_ACCOUNT = 'A';
                    }

                }
            }

            //Checking Tel-----------------------------------

            foreach (var item in UcTelVM2.TelData) {
                if (item.wTel == null || !Regex.IsMatch(item.wTel, @"^\d+$")) {
                    ShowMessage(DialogType.Error, (string.IsNullOrEmpty(item.wTel) ? "" : item.wTel.ToString()) + " " + Lang.msgErrIncorrectPhoneFormat);
                    return false;
                }
            }

            foreach (var item in UcTelInputVM.InputDataList) {
                if (item.wSMSGrpDisplay == "TEL_GRP_TEL" && item.TEL_GRP_TEL == 'T' && item.TEL_GRP_APP == 'T') {
                    ShowMessage(DialogType.Error, Lang.msgIVROrAPPCanNotBeNull);
                    return false;
                }
            }

            foreach (var item in UcTelInputVM.InputDataList) {
                if ((item.wDialCode == "852" && item.wTel.Length != 8) || (item.wDialCode == "86" && (item.wTel.Length != 7 && item.wTel.Length != 8 && item.wTel.Length != 11))) {
                    ShowMessage(DialogType.Error, Lang.msg_IncorrectLengthofTelNo);
                    return false;
                }
            }

            //----------------------------
            //if (__TelData.Count > UcTelVM.TelData.Count)
            //    __IsAuthNeeded = true;
            //if (__SMSData.Count != UcTelVM.SMSData.Count)
            //    __IsAuthNeeded = true;
            //if (__AppData.Count != UcTelVM.AppData.Count)
            //    __IsAuthNeeded = true;
            //if (__SCSMSData.Count != UcTelVM.SCSMSData.Count)
            //    __IsAuthNeeded = true;
            //if (__SMSCRMData.Count != UcTelVM.SMSCRMData.Count)
            //    __IsAuthNeeded = true;


            //if (!__IsAuthNeeded) {
            //    for (int i = 0; i < __TelData.Count; i++) {
            //        if (!__TelData[i].wDialCode.Equals((UcTelVM.TelData[i] as SMSTelModel).wDialCode) ||
            //            !__TelData[i].wSeq.Equals((UcTelVM.TelData[i] as SMSTelModel).wSeq) ||
            //            !__TelData[i].wTel.Equals((UcTelVM.TelData[i] as SMSTelModel).wTel) ||
            //            !__TelData[i].SMS_GRP_ACCOUNT.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_ACCOUNT) ||
            //            !__TelData[i].SMS_GRP_COMMISSION.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_COMMISSION) ||
            //            !__TelData[i].SMS_GRP_EXPENSE.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_EXPENSE) ||
            //            !__TelData[i].SMS_GRP_IOU.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_IOU) ||
            //            !__TelData[i].SMS_GRP_OTHER.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_OTHER) ||
            //            !__TelData[i].SMS_GRP_PROMO.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_PROMO) ||
            //            !__TelData[i].SMS_GRP_ROLLING.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_ROLLING) ||
            //            !__TelData[i].SMS_GRP_STORE.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_STORE) ||
            //            !__TelData[i].SMS_GRP_MTHINT.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_MTHINT) ||
            //            !__TelData[i].SMS_GRP_TELEBET.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_TELEBET) ||
            //            !__TelData[i].wCountryCode.Equals((UcTelVM.TelData[i] as SMSTelModel).wCountryCode)
            //            ) {
            //            __IsAuthNeeded = true;
            //            break;
            //        }
            //    }
            //}
            //if (!__IsAuthNeeded) {
            //    for (int i = 0; i < __SMSData.Count; i++) {
            //        if (UcTelVM.SMSData[i] != null &&
            //            (!__SMSData[i].wSMSGrp.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
            //            !__SMSData[i].wStatus.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wStatus) ||
            //            !__SMSData[i].wOutputType.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
            //            !__SMSData[i].wAgentCodeIn.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn)
            //            )) {

            //            __IsAuthNeeded = true;
            //            break;
            //        }
            //    }
            //}

            //if (!__IsAuthNeeded) {
            //    for (int i = 0; i < __AppData.Count; i++) {
            //        if (UcTelVM.AppData[i] != null &&
            //           (!__AppData[i].wSMSGrp.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
            //            !__AppData[i].wStatus.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wStatus) ||
            //            !__AppData[i].wOutputType.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
            //            !__AppData[i].wAgentCodeIn.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn)
            //            )) {
            //            __IsAuthNeeded = true;
            //            break;
            //        }
            //    }

            //}

            //if (!__IsAuthNeeded) {
            //    for (int i = 0; i < __SCSMSData.Count; i++) {
            //        if (UcTelVM.SCSMSData[i] != null &&
            //           (!__SCSMSData[i].wSMSGrp.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
            //            !__SCSMSData[i].wStatus.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wStatus) ||
            //            !__SCSMSData[i].wOutputType.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
            //            !__SCSMSData[i].wAgentCodeIn.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn)
            //           )) {
            //            __IsAuthNeeded = true;
            //            break;
            //        }
            //    }

            //}

            //if (!__IsAuthNeeded) {
            //    for (int i = 0; i < __SMSCRMData.Count; i++) {
            //        if (UcTelVM.SMSCRMData[i] != null &&
            //            (!__SMSCRMData[i].wTemplateType.Equals((UcTelVM.SMSCRMData[i] as GetCRMAgentSMSPreferenceResult).wTemplateType) ||
            //            !__SMSCRMData[i].wStatus.Equals((UcTelVM.SMSCRMData[i] as GetCRMAgentSMSPreferenceResult).wStatus)
            //            )) {

            //            __IsAuthNeeded = true;
            //            break;
            //        }
            //    }
            //}

            //if (__IsAuthNeeded) {
            //    Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE }, ViewModelCode.AGENTSMSMESSAGESET);
            //    __IsAuthNeeded = false;
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }


        //btnSMS
        private UcTelViewModel __UcTelVM;

        public UcTelViewModel UcTelVM {
            get {
                if (__UcTelVM == null) {
                    __UcTelVM = new UcTelViewModel();
                    __UcTelVM.IsAgent = true;
                    __UcTelVM.PropertyChanged += UcTelVM_PropertyChanged;
                }
                return __UcTelVM;
            }
        }

        private UcTelViewModel __UcTelVM2;

        public UcTelViewModel UcTelVM2 {
            get {
                if (__UcTelVM2 == null) {
                    __UcTelVM2 = new UcTelViewModel();
                    __UcTelVM2.IsAgent = false;
                    __UcTelVM2.PropertyChanged += UcTelVM_PropertyChanged;
                }
                return __UcTelVM2;
            }
        }

        private UcTelInputViewModel __UcTelInputVM;

        public UcTelInputViewModel UcTelInputVM {
            get {
                if (__UcTelInputVM == null) {
                    __UcTelInputVM = new UcTelInputViewModel();
                }
                return __UcTelInputVM;
            }
        }


        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }

        private DataList<GetUsrSMSGroupSetResult> __UsrSMSGroupSet;

        public DataList<GetUsrSMSGroupSetResult> UsrSMSGroupSet {
            get { return __UsrSMSGroupSet; }
            set {
                Set(() => UsrSMSGroupSet, ref __UsrSMSGroupSet, value);
            }
        }

        private DataList<GetUsrSMSTel_ByUserResult> __UsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> UsrSMSTel_ByUser {
            get { return __UsrSMSTel_ByUser; }
            set {
                Set(() => UsrSMSTel_ByUser, ref __UsrSMSTel_ByUser, value);
            }
        }


        private List<SMSTelModel> __UsrSMSTel_ByUser_Display;

        public List<SMSTelModel> UsrSMSTel_ByUser_Display {
            get { return __UsrSMSTel_ByUser_Display; }
            set {
                Set(() => UsrSMSTel_ByUser_Display, ref __UsrSMSTel_ByUser_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByUserResult> __OrgUsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> OrgUsrSMSTel_ByUser {
            get { return __OrgUsrSMSTel_ByUser; }
            set {
                Set(() => OrgUsrSMSTel_ByUser, ref __OrgUsrSMSTel_ByUser, value);
            }
        }

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __UsrSMSTel_ByAgentCodeIn;

        public DataList<GetUsrSMSTel_ByAgentCodeInResult> UsrSMSTel_ByAgentCodeIn {
            get { return __UsrSMSTel_ByAgentCodeIn; }
            set {
                Set(() => UsrSMSTel_ByAgentCodeIn, ref __UsrSMSTel_ByAgentCodeIn, value);
            }
        }


        private List<UcTelInputModel> __UsrSMSTel_ByAgentCodeIn_Display;

        public List<UcTelInputModel> UsrSMSTel_ByAgentCodeIn_Display {
            get { return __UsrSMSTel_ByAgentCodeIn_Display; }
            set {
                Set(() => UsrSMSTel_ByAgentCodeIn_Display, ref __UsrSMSTel_ByAgentCodeIn_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __OrgUsrSMSTel_ByAgentCodeIn;

        public DataList<GetUsrSMSTel_ByAgentCodeInResult> OrgUsrSMSTel_ByAgentCodeIn {
            get { return __OrgUsrSMSTel_ByAgentCodeIn; }
            set {
                Set(() => OrgUsrSMSTel_ByAgentCodeIn, ref __OrgUsrSMSTel_ByAgentCodeIn, value);
            }
        }

        public bool IsSendSMS {
            get { return _sendSMS; }
            set {
                Set(() => IsSendSMS, ref _sendSMS, value);
            }
        }

        private string __UpLvAgentCName;
        public string UpLvAgentCName {
            get { return __UpLvAgentCName; }
            set {
                Set(() => UpLvAgentCName, ref __UpLvAgentCName, value);
            }
        }

        private Visibility __IsShowAuth = Visibility.Collapsed;
        public Visibility IsShowAuth {
            get { return __IsShowAuth; }
            set {
                Set(() => IsShowAuth, ref __IsShowAuth, value);
            }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM.isUseCardCode = true;
                    __UcAgentVM.IsShowAgentRemark = false;
                }

                return __UcAgentVM;
            }
        }

        #region ICommand
        public RelayCommand _AddSMSTel = null;

        public RelayCommand AddSMSTel {
            get {
                if (_AddSMSTel == null) {
                    _AddSMSTel = new RelayCommand(
                       () => this.OnAddSMSTelCommand(),
                      () => true);
                }
                return _AddSMSTel;
            }
        }

        public RelayCommand _AddTel = null;

        public RelayCommand AddTel {
            get {
                if (_AddTel == null) {
                    _AddTel = new RelayCommand(
                       () => this.OnAddTelCommand(),
                      () => true);
                }
                return _AddTel;
            }
        }
        #endregion ICommand

        #region Function

        private void OnAddSMSTelCommand() {
            UcTelVM.AddCommand(new SMSTelModel() { wDialCode = "86", wCountryCode = "CHN", SMS_GRP_AGENTUPD = 'A' });
        }

        private void OnAddTelCommand() {
            UcTelInputVM.AddData(new UcTelInputModel() { wDialCode = "86", wCountryCode = "CHN", wSMSGrpDisplay = "TEL_GRP_TEL" });
        }

        private void LoadData() {
            LoadAgent(ParamIn.bRowID);
        }

        private async void LoadUsrSMSGeoupSet(string pAgentCodeIn) {
            GetUsrSMSGroupSetRp _rp = await _repository.GetUsrSMSGroupSetAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>(_rp.wLst);
                } else {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>();

                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                    }
                }

                if (UsrSMSGroupSet.Where(s => s.wOutputType == "SMS_SC").Count() == 0) {
                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_SC", wStatus = 'T', wAgentCodeIn = pAgentCodeIn });
                    }
                }

                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO" && q.wSMSGrp != "SMS_GRP_TELEBET"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO" && q.wSMSGrp != "SMS_GRP_TELEBET"));
                UcTelVM.SCSMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_SC"));
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SMSData)
                    __SMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.AppData)
                    __AppData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "APP_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SCSMSData)
                    __SCSMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_SC", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }


        private async void LoadUsrSMSTel_ByUser(string pAgentCodeIn) {
            GetUsrSMSTel_ByUserRp _rp = await _repository.GetUsrSMSTel_ByUserAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());
                OrgUsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());

                UsrSMSTel_ByUser_Display = new List<SMSTelModel>();

                foreach (var item in UsrSMSTel_ByUser) {
                    var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                    if (!_DisplayData.Any()) {
                        Console.WriteLine(item.wTel.ToString());
                        UsrSMSTel_ByUser_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, wCountryCode = item.wCountryCode });
                    }


                    PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }

                UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);
                UcTelVM2.TelData = new ObservableCollection<dynamic>();



                foreach (SMSTelModel model in UcTelVM.TelData)
                    __TelData.Add(new SMSTelModel {
                        wTel = model.wTel,
                        wDialCode = model.wDialCode,
                        wSeq = model.wSeq,
                        SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
                        SMS_GRP_AGENTUPD = model.SMS_GRP_AGENTUPD,
                        SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
                        SMS_GRP_BOOKING = model.SMS_GRP_BOOKING,
                        SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = model.SMS_GRP_IOU,
                        SMS_GRP_OTHER = model.SMS_GRP_OTHER,
                        SMS_GRP_PROMO = model.SMS_GRP_PROMO,
                        SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = model.SMS_GRP_STORE,
                        SMS_GRP_MTHINT = model.SMS_GRP_MTHINT,
                        SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
                        wCountryCode = model.wCountryCode
                    });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }


        private async void LoadUsrSMSTel_ByAgentCodeIn(string pAgentCodeIn) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = await _repository.GetUsrSMSTel_ByAgentCodeInAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                UsrSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderByDescending(o => o.wSMSGrp == "TEL_GRP_OTHERS").ToList());
                UsrSMSTel_ByAgentCodeIn_Display = new List<UcTelInputModel>();

                foreach (var item in UsrSMSTel_ByAgentCodeIn) {
                    var _DisplayData = UsrSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                    if (!_DisplayData.Any()) {
                        Console.WriteLine(item.wTel.ToString());
                        UsrSMSTel_ByAgentCodeIn_Display.Add(new UcTelInputModel() {
                            wTel = item.wTel,
                            wDialCode = item.wDialCode,
                            wCountryCode = item.wCountryCode,
                            wSMSGrpDisplay = (item.wSMSGrp == "TEL_GRP_TEL" || item.wSMSGrp == "TEL_GRP_APP") ? "TEL_GRP_TEL" : "TEL_GRP_OTHERS",
                            TEL_GRP_APP = 'T',
                            TEL_GRP_TEL = 'T',
                            TEL_GRP_OTHERS = 'T'
                        });
                    }


                    PropertyInfo _propInfo = typeof(UcTelInputModel).GetProperty(item.wSMSGrp);

                    _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UcTelInputVM.InputDataList = new ObservableCollection<dynamic>(UsrSMSTel_ByAgentCodeIn_Display.OrderByDescending(o => o.TEL_GRP_TEL == 'A').ThenBy(q => q.wDialCode).ThenBy(q => q.wTel));

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }



        private async void LoadAgent(long? id) {
            try {
                IsBusy = true;
                GetAgent_ByKeyRp _rp = await _repository.GetAgent_ByKey((ParamIn == null) ? -1 : (ParamIn.bRowID));
                UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                if (!string.IsNullOrEmpty(ParamIn.bType) && ParamIn.bType == "EditAuthSMSTypeSet") {
                    UpLvAgentCName = ParamIn.bMsg;
                    IsShowAuth = Visibility.Visible;
                } else {
                    UpLvAgentCName = _rp.wResult.wCName;
                }

                if (_rp != null) {
                    if (_rp.msg == "OK" && _rp.wResult != null) {
                        __isModified = false;
                        AgentDtlResult = _rp.wResult;
                        __orgStatus = _rp.wResult.wStatus;
                        LoadUsrSMSGeoupSet(AgentDtlResult.wAgentCodeIn);
                        LoadUsrSMSTel_ByUser(AgentDtlResult.wAgentCodeIn);
                        LoadUsrSMSTel_ByAgentCodeIn(AgentDtlResult.wAgentCodeIn);
                        LoadCRMAgentSMSPreference(AgentDtlResult.wAgentCodeIn);

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (AgentDtlResult.wAuthIdentity == "MDBOSS") {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtMDBoss);
            } else {
                //if (UcTelVM2.TelData.Count() > 0) {
                //    foreach (SMSTelModel model in UcTelVM2.TelData)
                //        UcTelVM.TelData.Add(new SMSTelModel {
                //            wTel = model.wTel,
                //            wDialCode = model.wDialCode,
                //            wSeq = model.wSeq,
                //            SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
                //            SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
                //            SMS_GRP_BOOKING = model.SMS_GRP_BOOKING,
                //            SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
                //            SMS_GRP_IOU = model.SMS_GRP_IOU,
                //            SMS_GRP_OTHER = model.SMS_GRP_OTHER,
                //            SMS_GRP_PROMO = model.SMS_GRP_PROMO,
                //            SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
                //            SMS_GRP_STORE = model.SMS_GRP_STORE,
                //            SMS_GRP_MTHINT = model.SMS_GRP_MTHINT,
                //            SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
                //            wCountryCode = model.wCountryCode
                //        });
                //}
                Cal_UsrSMSTel_ByUser();
                Cal_UsrSMSTel_ByAgentCodeIn();
                Fill_SMSTel();

                AgentDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
                AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                AgentDtlResult.wAuthBy = base.UpdateAuthRid ?? 0;
                AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                AgentDtlResult.wIsShareGrp = AgentDtlResult.wIsShareGrp == 'N' ? ' ' : AgentDtlResult.wIsShareGrp;
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                try {
                    List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = UsrSMSTel_ByUser.GetChange().ToList();
                    List<GetUsrSMSGroupSetResult> _usrSMSGroupChangeList = UsrSMSGroupSet.GetChange().ToList();
                    if (UcTelInputVM != null && UcTelInputVM.InputDataList != null) {
                        _usrSMSTelChangeList.AddRange(UsrSMSTel_ByAgentCodeIn.GetChange().Select(s => s.CastWithPropertyNames<GetUsrSMSTel_ByUserResult>()).ToList());

                        if (_usrSMSTelChangeList.Where(x => x.RecordState.Equals("I") && x.wTel == null).Count() > 0) {
                            ShowMessage(DialogType.Warning, Lang.MsgSaveFailTel);
                            IsBusy = false;
                            return;
                        }
                    }

                    GetAgentAccountTypeTranV2LstResult _agentAccountType = new GetAgentAccountTypeTranV2LstResult {
                        RowID = 0,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                        wAccountTypeFm = AgentDtlResult.wAccountType == null ? string.Empty : AgentDtlResult.wAccountType,
                        wAccountTypeTo = AgentDtlResult.wAccountType,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wStatus = '-',
                        //2019-09-27,OP#32175,新增字段wNewStarCount，wPopStarCount，刪除字段 wNormalCount 
                        //wNormalCount = 0,
                        wStarCount = 0,
                        wKingCount = 0,
                        wRollingAmt = 0,
                        wIsManual = 'Y'
                    };

                    if (_usrSMSTelChangeList.Count() > 0) {
                        _usrSMSTelChangeList.ForEach(q => q.wUpdBy = base.UpdateUserRid);
                        _usrSMSTelChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                    }

                    if (_usrSMSGroupChangeList.Count() > 0) {
                        _usrSMSGroupChangeList.ForEach(q => q.wUpdBy = base.UpdateUserRid ?? 0);
                        _usrSMSGroupChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                    }

                    //  List<GetUsrSMSGroupSetResult> _tmpSMSGroupSetLst = new List<GetUsrSMSGroupSetResult>();
                    var _rtn = await _repository.SetAgent(
                         new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                         _usrSMSTelChangeList,
                         new List<GetUsrSMSGroupSetResult>(UsrSMSGroupSet.GetChange()), //UsrSMSGroupSet.GetChange()
                         new List<GetAgentAccountTypeTranV2LstResult>() { null }, //_agentAccountType
                          'U',
                         new List<GetTranLogDetailResult> { });
                    if (_rtn.msg == "OK") {
                        // Update CRM SMS Template Setting
                        if (AgentDtlResult.wType == "AGENT") {
                            __SMSCRMData.ForEach(s => s.wAgentCodeIn = AgentDtlResult.wAgentCodeIn);
                            __SMSCRMData.ForEach(s => s.wUpdBy = base.UpdateUserRid);
                            foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                                if (__SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus != _rec.wStatus && _rec.RecordState != "I") {
                                    __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                    __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().RecordState = "U";
                                } else if (_rec.RecordState == "I") {
                                    __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                    __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wUpdDt = DateTime.UtcNow.AddHours(8); ;
                                }
                            }

                            __SMSEXPData.ForEach(s => s.wAgentCodeIn = AgentDtlResult.wAgentCodeIn);
                            __SMSEXPData.ForEach(s => s.wUpdBy = base.UpdateUserRid);
                            foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                                if (__SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus != _rec.wStatus && _rec.RecordState != "I") {
                                    __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                    __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().RecordState = "U";
                                } else if (_rec.RecordState == "I") {
                                    __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                    __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wUpdDt = DateTime.UtcNow.AddHours(8); ;
                                }
                            }

                            var _rp = await _repository.SetCRMAgentSMSPreferenceAsync(new SetCRMAgentSMSPreferenceRt() { pData = (__SMSCRMData.Concat(__SMSEXPData)).ToArray() });
                            if (_rp.msg != "OK") {
                                ShowMessage(DialogType.Error, Lang.txtSetCRMAgentSMSPreferenceFail + "\r\n" + _rp.msg);
                            } else {
                                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                                    _rec.RecordState = "N";
                                }

                                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                                    _rec.RecordState = "N";
                                }
                            }
                        }
                        if (_rtn.wResult != null) {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            Run_CloseCommand(PopupResultType.Success);
                        }


                        //    if (_rtn.wResult != null && LoginInfo.wLineGrp == "" && AgentDtlResult.wAuthIdentity != "MDBOSS") {
                        //        string _contentChangeStr = "";
                        //        SexOptLst _sexOptLst = new SexOptLst();
                        //        AgentStatusLstAll _agentStatusLst = new AgentStatusLstAll();
                        //        string _fromValue, _toValue;
                        //        _contentChangeStr += Environment.NewLine;

                        //        SMSTelNoModel oldTelNoModel = new SMSTelNoModel();
                        //        SMSTelNoModel newTelNoModel = new SMSTelNoModel();

                        //        foreach (SMSTelModel model in __TelData) {
                        //            if (model.SMS_GRP_ACCOUNT == 'A') {
                        //                oldTelNoModel.wTelSMS_Account += (oldTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;

                        //            }
                        //            if (model.SMS_GRP_IOU == 'A') {
                        //                oldTelNoModel.wTelSMS_IOU += (oldTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_ROLLING == 'A') {
                        //                oldTelNoModel.wTelSMS_ROLLING += (oldTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_COMMISSION == 'A') {
                        //                oldTelNoModel.wTelSMS_COMMISSION += (oldTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_STORE == 'A') {
                        //                oldTelNoModel.wTelSMS_STORE += (oldTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_MTHINT == 'A') {
                        //                oldTelNoModel.wTelSMS_MTHINT += (oldTelNoModel.wTelSMS_MTHINT.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_BOOKING == 'A') {
                        //                oldTelNoModel.wTelSMS_BOOKING += (oldTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_EXPENSE == 'A') {
                        //                oldTelNoModel.wTelSMS_EXPENSE += (oldTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_TELEBET == 'A') {
                        //                oldTelNoModel.wTelSMS_TELEBET += (oldTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_PROMO == 'A') {
                        //                oldTelNoModel.wTelSMS_PROMO += (oldTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_OTHER == 'A') {
                        //                oldTelNoModel.wTelSMS_OTHER += (oldTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }

                        //        }

                        //        foreach (SMSTelModel model in UsrSMSTel_ByUser_Display) {
                        //            if (model.SMS_GRP_ACCOUNT == 'A') {
                        //                newTelNoModel.wTelSMS_Account += (newTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_IOU == 'A') {
                        //                newTelNoModel.wTelSMS_IOU += (newTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_ROLLING == 'A') {
                        //                newTelNoModel.wTelSMS_ROLLING += (newTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_COMMISSION == 'A') {
                        //                newTelNoModel.wTelSMS_COMMISSION += (newTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_STORE == 'A') {
                        //                newTelNoModel.wTelSMS_STORE += (newTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_MTHINT == 'A') {
                        //                newTelNoModel.wTelSMS_MTHINT += (newTelNoModel.wTelSMS_MTHINT.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_BOOKING == 'A') {
                        //                newTelNoModel.wTelSMS_BOOKING += (newTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_EXPENSE == 'A') {
                        //                newTelNoModel.wTelSMS_EXPENSE += (newTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_TELEBET == 'A') {
                        //                newTelNoModel.wTelSMS_TELEBET += (newTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_PROMO == 'A') {
                        //                newTelNoModel.wTelSMS_PROMO += (newTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //            if (model.SMS_GRP_OTHER == 'A') {
                        //                newTelNoModel.wTelSMS_OTHER += (newTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                        //            }
                        //        }



                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_Account, newTelNoModel.wTelSMS_Account)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Account> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_Account + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_Account + Environment.NewLine;
                        //        }

                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_IOU, newTelNoModel.wTelSMS_IOU)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_IOU> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_IOU + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_IOU + Environment.NewLine;
                        //        }
                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_ROLLING, newTelNoModel.wTelSMS_ROLLING)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Roll> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_ROLLING + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_ROLLING + Environment.NewLine;
                        //        }

                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_COMMISSION, newTelNoModel.wTelSMS_COMMISSION)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Commission> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_COMMISSION + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_COMMISSION + Environment.NewLine;
                        //        }
                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_STORE, newTelNoModel.wTelSMS_STORE)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Store> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_STORE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_STORE + Environment.NewLine;
                        //        }

                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_EXPENSE, newTelNoModel.wTelSMS_EXPENSE)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Exp> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_EXPENSE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_EXPENSE + Environment.NewLine;
                        //        }

                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_TELEBET, newTelNoModel.wTelSMS_TELEBET)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Telebet> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_TELEBET + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_TELEBET + Environment.NewLine;
                        //        }
                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_PROMO, newTelNoModel.wTelSMS_PROMO)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Promo> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_PROMO + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_PROMO + Environment.NewLine;
                        //        }
                        //        if (CompareIsTelChange(oldTelNoModel.wTelSMS_OTHER, newTelNoModel.wTelSMS_OTHER)) {
                        //            _contentChangeStr += "<wtxtAgentTelSMS_Other> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_OTHER + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_OTHER + Environment.NewLine;
                        //        }

                        //        if (!string.IsNullOrEmpty(_contentChangeStr)) {
                        //            _contentChangeStr = _contentChangeStr.Substring(0, _contentChangeStr.Length - 2);
                        //        }
                        //        if (!string.IsNullOrEmpty(_contentChangeStr)) {
                        //            List<object> _smsResultList = new List<object>();
                        //            if (smsModelList == null)
                        //                smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        //            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        //            _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                        //            _smsModel.SMSType = SMSTemplateType.SMS_AGENTUPD;
                        //            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        //            _smsModel.ActionType = 'I';

                        //            Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                        //            _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                        //            _smsTmp.wAgentCName = AgentDtlResult.wCName;
                        //            _smsTmp.wAgentEName = AgentDtlResult.wEName;
                        //            _smsTmp.wType = AgentDtlResult.wType;
                        //            _smsTmp.wChangedContent = _contentChangeStr;
                        //            _smsTmp.wCageCName = LoginInfo.wCageCName;
                        //            _smsTmp.wCageEName = LoginInfo.wCageEName;
                        //            _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                        //            _smsModel.pAgnetUpdateModel = _smsTmp;
                        //            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                        //            _smsModel.pOrgSMSTel = new List<string>();
                        //            _smsModel.pOrgSMSTel = OrgUsrSMSTel_ByUser.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT").Select(s => "+" + s.wDialCode + "-" + s.wTel).ToList();

                        //            smsModelList.Add(_smsModel);
                        //            BaseSetSMS(smsModelList);
                        //        }

                        //        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        //        Run_CloseCommand(PopupResultType.Success);
                        //    }
                        //} else {
                        //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                        //}
                    }
                } finally {
                    IsBusy = false;
                    Set_CommandEnable(CommandLst.SaveCommand, true);
                }

            }
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);


        }

        private async void LoadCRMAgentSMSPreference(string pAgentCodeIn) {
            GetCRMAgentSMSPreferenceRp _rp = await _repository.GetCRMAgentSMSPreferenceAsync(new GetCRMAgentSMSPreferenceRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                if (_rp != null && _rp.wLst.Count() > 0) {
                    UcTelVM.SMSCRMData = new List<object>(new List<GetCRMAgentSMSPreferenceResult>());
                    UcTelVM.SMSEXPData = new List<object>(new List<GetCRMAgentSMSPreferenceResult>());
                    foreach (GetCRMAgentSMSPreferenceResult result in _rp.wLst) {
                        if (new[] { "SMS_CRM_INV_CUSTWINLOSS_OPEN", "SMS_CRM_INVENTORY_PURCHASE", "SMS_CRM_PURCHASE_REMINDER" }.Contains(result.wTemplateType)) {
                            UcTelVM.SMSEXPData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                            __SMSEXPData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                        } else {
                            UcTelVM.SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                            __SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == ViewModelCode.AGENTSMSMESSAGESET) {
                SaveData();
            }
        }

        private void Cal_UsrSMSTel_ByUser() {
            var _GroupQuery = from p in UcTelVM.TelData
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode
                              };

            foreach (var item in UsrSMSTel_ByUser.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode).Any()) {
                    UsrSMSTel_ByUser.Remove(item);
                }
            }

            var _properties = typeof(SMSTelModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(SMSTelModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(SMSTelModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(SMSTelModel).GetProperty("wCountryCode");
            foreach (var item in UcTelVM.TelData) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_DisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Add(new SMSTelModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        SMS_GRP_ACCOUNT = item.SMS_GRP_ACCOUNT,
                        SMS_GRP_AGENTUPD = item.SMS_GRP_AGENTUPD,
                        SMS_GRP_COMMISSION = item.SMS_GRP_COMMISSION,
                        SMS_GRP_BOOKING = item.SMS_GRP_BOOKING,
                        SMS_GRP_EXPENSE = item.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = item.SMS_GRP_IOU,
                        SMS_GRP_OTHER = item.SMS_GRP_OTHER,
                        SMS_GRP_ROLLING = item.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = item.SMS_GRP_STORE,
                        SMS_GRP_MTHINT = item.SMS_GRP_MTHINT,
                        SMS_GRP_TELEBET = item.SMS_GRP_TELEBET,
                        SMS_GRP_PROMO = item.SMS_GRP_PROMO
                    });
                }
                foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_"))) {
                    var _query = UsrSMSTel_ByUser.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode);
                    char _itemvalue = prop.GetValue(item);
                    if (_query.Any()) {
                        if (_itemvalue == 'T') {
                            UsrSMSTel_ByUser.Remove(_query.FirstOrDefault());
                        }
                    } else if (_itemvalue == 'A') {
                        UsrSMSTel_ByUser.Add(new GetUsrSMSTel_ByUserResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wStatus = 'A' });
                    }
                }

            }
            foreach (SMSTelModel item in UsrSMSTel_ByUser_Display.ToList()) {
                var _RemoveDisplayData = UcTelVM.TelData.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_RemoveDisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Remove(item);
                }
            }
        }

        private void Cal_UsrSMSTel_ByAgentCodeIn() {
            var _GroupQuery = from p in UcTelInputVM.InputDataList
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode
                              };

            foreach (var item in UsrSMSTel_ByAgentCodeIn.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode).Any()) {
                    UsrSMSTel_ByAgentCodeIn.Remove(item);
                }
            }

            var _properties = typeof(UcTelInputModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(UcTelInputModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(UcTelInputModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(UcTelInputModel).GetProperty("wCountryCode");
            foreach (var item in UcTelInputVM.InputDataList) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                var _DisplayData = UsrSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_DisplayData.Any()) {
                    UsrSMSTel_ByAgentCodeIn_Display.Add(new UcTelInputModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        TEL_GRP_TEL = item.TEL_GRP_TEL,
                        TEL_GRP_APP = item.TEL_GRP_APP,
                        TEL_GRP_OTHERS = item.TEL_GRP_OTHERS,
                    });
                }
                foreach (var prop in _properties.Where(q => q.Name.Contains("TEL_GRP_"))) {
                    var _query = UsrSMSTel_ByAgentCodeIn.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode);
                    char _itemvalue = prop.GetValue(item);
                    if (_query.Any()) {
                        if (_itemvalue == 'T') {
                            UsrSMSTel_ByAgentCodeIn.Remove(_query.FirstOrDefault());
                        }
                    } else if (_itemvalue == 'A') {
                        UsrSMSTel_ByAgentCodeIn.Add(new GetUsrSMSTel_ByAgentCodeInResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wStatus = 'A' });
                    }
                }

            }
            foreach (UcTelInputModel item in UsrSMSTel_ByAgentCodeIn_Display.ToList()) {
                var _RemoveDisplayData = UcTelInputVM.InputDataList.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_RemoveDisplayData.Any()) {
                    UsrSMSTel_ByAgentCodeIn_Display.Remove(item);
                }
            }
        }

        private void Fill_SMSTel() {
            // Add back to wTelSMS

            var _properties = typeof(SMSTelModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(SMSTelModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(SMSTelModel).GetProperty("wTel");

            AgentDtlResult.wTelSMS = AgentDtlResult.wTelSMS_IOU = AgentDtlResult.wTelSMS_Roll = AgentDtlResult.wTelSMS_Exp = "";

            foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_"))) {
                foreach (var item in UsrSMSTel_ByUser.Where(q => q.RecordState != "D" && q.wSMSGrp == prop.Name)) {
                    switch (prop.Name) {
                        case "SMS_GRP_ACCOUNT":
                        case "SMS_GRP_AGENTUPD":
                        case "SMS_GRP_COMMISSION":
                        case "SMS_GRP_OTHER":
                        case "SMS_GRP_PROMO":
                        case "SMS_GRP_STORE":
                        case "SMS_GRP_MTHINT":
                        case "SMS_GRP_TELEBET":
                            if (!AgentDtlResult.wTelSMS.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS = AgentDtlResult.wTelSMS + (AgentDtlResult.wTelSMS.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_IOU":
                            if (!AgentDtlResult.wTelSMS_IOU.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_IOU = AgentDtlResult.wTelSMS_IOU + (AgentDtlResult.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_ROLLING":
                            if (!AgentDtlResult.wTelSMS_Roll.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_Roll = AgentDtlResult.wTelSMS_Roll + (AgentDtlResult.wTelSMS_Roll.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_BOOKING":
                        case "SMS_GRP_EXPENSE":
                            if (!AgentDtlResult.wTelSMS_Exp.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_Exp = AgentDtlResult.wTelSMS_Exp + (AgentDtlResult.wTelSMS_Exp.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;
                    }
                }
            }
        }

        private bool CompareIsTelChange(string _oldTel, string _newTel) {
            bool result = false;
            if (_oldTel == null || _newTel == null) {
                if (string.IsNullOrEmpty(_oldTel) == true && string.IsNullOrEmpty(_newTel) == true) {// null和""算沒改變
                    result = false;
                } else {
                    result = true;
                }
            } else {
                string[] _newTelList = _newTel.Split(',');
                string[] _oldTelList = _oldTel.Split(',');

                if (_newTelList.Length != _oldTelList.Length)
                    result = true;

                for (int i = 0; i < _newTelList.Length; i++) {
                    if (!_oldTelList.Contains(_newTelList[i]))
                        result = true;
                }
            }

            return result;
        }
        private void UcTelVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SetCheckAll") {

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                    _rec.wStatus = UcTelVM.SetCheckAll ? "A" : "T";
                }
            } else if (e.PropertyName == "SetCheckAll2") {

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                    _rec.wStatus = UcTelVM.SetCheckAll2 ? "A" : "T";
                }
            }
        }

        #endregion Function
    }
}
