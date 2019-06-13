using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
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

namespace RollsMary.Agent.ViewModel {

    public class AgentSMSMessageViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            if (UcTelVM != null) {
                UcTelVM.PropertyChanged -= UcTelVM_PropertyChanged;
                UcTelVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        public string __key;
        private char __orgStatus = 'A';
        private bool __isModified = false;
        private ObservableCollection<SMSTelModel> __TelData = new ObservableCollection<SMSTelModel>();
        private List<GetUsrSMSGroupSetResult> __SMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __AppData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __SCSMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetCRMAgentSMSPreferenceResult> __SMSCRMData = new List<GetCRMAgentSMSPreferenceResult>();
        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __SMSInputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTSMSMESSAGE;
            SetDtlTitleName(Lang.txtSMSTypeSet);
            ModuleTitle = Lang.txtSMSTypeSet;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            LoadData();
        }

        //Command Function


        public override bool Before_SaveCommand() {


            if (AgentDtlResult.wType == "AGENT" || AgentDtlResult.wType == "AUTH") {
                foreach (var item in UcTelVM.TelData) {
                    SMSTelModel _stm = new SMSTelModel();
                    _stm = item as SMSTelModel;
                    if (_stm.SMS_GRP_ACCOUNT == 'T' && _stm.SMS_GRP_COMMISSION == 'T'
                        && _stm.SMS_GRP_EXPENSE == 'T' && _stm.SMS_GRP_IOU == 'T'
                        && _stm.SMS_GRP_OTHER == 'T' && _stm.SMS_GRP_PROMO == 'T'
                        && _stm.SMS_GRP_ROLLING == 'T' && _stm.SMS_GRP_STORE == 'T'
                        && _stm.SMS_GRP_TELEBET == 'T'
                        ) {
                        (item as SMSTelModel).SMS_GRP_ACCOUNT = 'A';
                    }

                }
            }

            //Checking Tel-----------------------------------

            foreach (var item in UcTelVM.TelData) {
                if (item.wTel == null || !Regex.IsMatch(item.wTel, @"^\d+$")) {
                    ShowMessage(DialogType.Error, (string.IsNullOrEmpty(item.wTel) ? "" : item.wTel.ToString()) + " " + Lang.msgErrIncorrectPhoneFormat);
                    return false;
                }
            }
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
                    __UcTelVM.PropertyChanged += UcTelVM_PropertyChanged;
                }
                return __UcTelVM;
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
        #endregion ICommand

        #region Function

        private void OnAddSMSTelCommand() {
            UcTelVM.AddCommand(new SMSTelModel() { wDialCode = "86", wCountryCode = "CHN" });
        }

        private void LoadData() {
            //if (__isNew) {
            //    Set_CommandEnable(CommandLst.AddCommand, false);

            //    UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>();
            //    UsrSMSTel_ByUser_Display = new List<SMSTelModel>();


            //    UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);

            //    foreach (SMSTelModel model in UcTelVM.TelData)
            //        __TelData.Add(new SMSTelModel {
            //            wTel = model.wTel,
            //            wDialCode = model.wDialCode,
            //            wSeq = model.wSeq,
            //            SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
            //            SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
            //            SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
            //            SMS_GRP_IOU = model.SMS_GRP_IOU,
            //            SMS_GRP_OTHER = model.SMS_GRP_OTHER,
            //            SMS_GRP_PROMO = model.SMS_GRP_PROMO,
            //            SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
            //            SMS_GRP_STORE = model.SMS_GRP_STORE,
            //            SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
            //            wCountryCode = model.wCountryCode
            //        });

            //    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>();

            //    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
            //        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A' });
            //        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A' });
            //    }


            //    UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
            //    UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));
            //    foreach (GetUsrSMSGroupSetResult result in UcTelVM.SMSData)
            //        __SMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_UO", wStatus = result.wStatus });
            //    foreach (GetUsrSMSGroupSetResult result in UcTelVM.AppData)
            //        __AppData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "APP_UO", wStatus = result.wStatus });

            //} else {
            //    // var param = ((EditAgentMessage)ParamIn);
            //    //load agent
            LoadAgent(ParamIn.bRowID);
            //}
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

                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));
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
                    var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        Console.WriteLine(item.wTel.ToString());
                        UsrSMSTel_ByUser_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, wCountryCode = item.wCountryCode });
                    }


                    PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }

                UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);




                foreach (SMSTelModel model in UcTelVM.TelData)
                    __TelData.Add(new SMSTelModel {
                        wTel = model.wTel,
                        wDialCode = model.wDialCode,
                        wSeq = model.wSeq,
                        SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
                        SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
                        SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = model.SMS_GRP_IOU,
                        SMS_GRP_OTHER = model.SMS_GRP_OTHER,
                        SMS_GRP_PROMO = model.SMS_GRP_PROMO,
                        SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = model.SMS_GRP_STORE,
                        SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
                        wCountryCode = model.wCountryCode
                    });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }



        private async void LoadAgent(long? id) {
            try {
                IsBusy = true;
                GetAgent_ByKeyRp _rp = await _repository.GetAgent_ByKey((ParamIn == null) ? -1 : (ParamIn.bRowID));

                if (_rp != null) {
                    if (_rp.msg == "OK" && _rp.wResult != null) {
                        __isModified = false;
                        AgentDtlResult = _rp.wResult;
                        __orgStatus = _rp.wResult.wStatus;
                        LoadUsrSMSGeoupSet(AgentDtlResult.wAgentCodeIn);
                        LoadUsrSMSTel_ByUser(AgentDtlResult.wAgentCodeIn);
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
            if (AgentDtlResult.wAuthIdentity == "MDBOSS" && ((EditAgentMessage)ParamIn).pActionType == 'I') {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtMDBoss);
            } else {

                Cal_UsrSMSTel_ByUser();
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
                    var _rtn = await _repository.SetAgent(
                         new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                         _usrSMSTelChangeList,
                         new List<GetUsrSMSGroupSetResult>(UsrSMSGroupSet.GetChange()),
                         new List<GetAgentAccountTypeTranV2LstResult>() { null },
                         'U');
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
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
                    foreach (GetCRMAgentSMSPreferenceResult result in _rp.wLst) {
                        UcTelVM.SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                        __SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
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
                var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel);
                if (!_DisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Add(new SMSTelModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        SMS_GRP_ACCOUNT = item.SMS_GRP_ACCOUNT,
                        SMS_GRP_COMMISSION = item.SMS_GRP_COMMISSION,
                        SMS_GRP_EXPENSE = item.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = item.SMS_GRP_IOU,
                        SMS_GRP_OTHER = item.SMS_GRP_OTHER,
                        SMS_GRP_ROLLING = item.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = item.SMS_GRP_STORE,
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
                        UsrSMSTel_ByUser.Add(new GetUsrSMSTel_ByUserResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode });
                    }
                }

            }
            foreach (SMSTelModel item in UsrSMSTel_ByUser_Display.ToList()) {
                var _RemoveDisplayData = UcTelVM.TelData.Where(q => q.wTel == item.wTel);
                if (!_RemoveDisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Remove(item);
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
                        case "SMS_GRP_COMMISSION":
                        case "SMS_GRP_OTHER":
                        case "SMS_GRP_PROMO":
                        case "SMS_GRP_STORE":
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

                        case "SMS_GRP_EXPENSE":
                            if (!AgentDtlResult.wTelSMS_Exp.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_Exp = AgentDtlResult.wTelSMS_Exp + (AgentDtlResult.wTelSMS_Exp.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;
                    }
                }
            }
        }
        private void UcTelVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SetCheckAll") {

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                    _rec.wStatus = UcTelVM.SetCheckAll ? "A" : "T";
                }
            }
        }

        #endregion Function
    }
}
