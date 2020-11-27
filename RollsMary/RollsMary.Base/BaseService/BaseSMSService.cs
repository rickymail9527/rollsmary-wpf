using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        public void BaseSetSMS(List<Share.Models.SMS.SetSMSModel> _SMSModelList, bool _IsShowPopUp = false) {
            Task.Run(async () => {
                await Task.Delay(1);
                string _taskKey = Variable.Get_IncrementTaskKey("SMS");
                string _smsTypeStr = "";
                List<object> _smsResultList = new List<object>();

                if (_SMSModelList.Select(s => s.SMSType).Distinct().Count() == 1) {
                    List<string> _smsStrList = SMSTypeLst.Options.Where(w => w.Key == _SMSModelList.Select(s => s.SMSType).Distinct().FirstOrDefault().ToString()).Select(s => s.Title).ToList();

                    if (_smsStrList.Any()) {
                        _smsTypeStr = _smsStrList.FirstOrDefault();
                        if (!string.IsNullOrEmpty(_smsTypeStr)) {
                            _smsTypeStr = "(" + _smsTypeStr + ")";
                        }
                    }
                }
                if (_SMSModelList.Count > 0) {
                    if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                        SetTaskInProgress(true, "SMS", _taskKey, "SMS" + _smsTypeStr + Lang.global_txtPreparing, true, null, "", "", null, false, (_SMSModelList.FirstOrDefault().SMSType == SMSTemplateType.SMS_OUTSTORE_LIMIT ? false : true));
                    }

                    SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
                    _smsResultList = _sms.SetTransferSMS(_SMSModelList);

                    List<FieldModel> _fieldModelList = new List<FieldModel>() {
                new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

                    if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                        string _smsStatus = (_SMSModelList.FirstOrDefault().pPreviewMode) ? Lang.global_txtCanPreview : Lang.global_txtAlreadySent;
                        SetTaskInProgress(false, "SMS", _taskKey, _smsStatus + "SMS" + _smsTypeStr, true,
                          new ModelBase() {
                              bData = new SMSResultModel() {
                                  FieldModelList = _fieldModelList,
                                  SMSDataList = _smsResultList
                              }
                          }, "RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupSMSOperationView", null, false, (_SMSModelList.FirstOrDefault().SMSType == SMSTemplateType.SMS_OUTSTORE_LIMIT ? false : true)
                        );
                    }
                    if (_IsShowPopUp) {
                        var gridview = new GridView();
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wAgentCode") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTelNo, DisplayMemberBinding = new Binding("wTelNo") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtSMS, CellTemplate = Application.Current.FindResource("Template_wMessage") as DataTemplate });
                        CreatePopup_List(new PopupListModel() {
                            pView = gridview,
                            pDataSet = _smsResultList,
                            pTitle = Lang.action_SMS_type
                        });
                    }
                }
            });
        }

        public List<Share.Models.SMS.SMSResultModel> BasePreviewSMS(List<Share.Models.SMS.SetSMSModel> _SMSModelList) {
            SMS.ViewModel.SMSProcess sms = new SMS.ViewModel.SMSProcess();
            List<Share.Models.SMS.SMSResultModel> _smsResultList = new List<Share.Models.SMS.SMSResultModel>();
            _smsResultList = sms.SetTransferSMS(_SMSModelList).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSResultModel>()).ToList();
            return _smsResultList;
        }

        public void SendMissingMthInterestSMS(string pYearMth, long? pUpdBy) {
            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
            _sms.GetMonthlyInterest_MissingSMS(pYearMth, pUpdBy);
        }

        public async Task<string> SendSMS(Share.Models.SMS.SetProcessSMSModel _rt) {
            string _u = string.Empty;
            SMS.ViewModel.SMSProcess sms = new SMS.ViewModel.SMSProcess();
            _u = await sms.SendSMS(_rt);

            return _u;
        }

        public void BaseSetSMSCRM(List<Share.Models.SMS.SetSMSModel> _SMSModelList, bool _IsShowPopUp = false) {
            Task.Run(async () => {
                await Task.Delay(1);
                string _taskKey = Variable.Get_IncrementTaskKey("SMS");
                string _smsTypeStr = "";
                if (_SMSModelList.Select(s => s.SMSType).Distinct().Count() == 1) {
                    List<string> _smsStrList = SMSTypeLst.Options.Where(w => w.Key == _SMSModelList.Select(s => s.SMSType).Distinct().FirstOrDefault().ToString()).Select(s => s.Title).ToList();

                    if (_smsStrList.Any()) {
                        _smsTypeStr = _smsStrList.FirstOrDefault();
                        if (!string.IsNullOrEmpty(_smsTypeStr)) {
                            _smsTypeStr = "(" + _smsTypeStr + ")";
                        }
                    }
                }
                if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                    SetTaskInProgress(true, "SMS", _taskKey, "SMS" + _smsTypeStr + Lang.global_txtPreparing, true, null, "", "", null);
                }

                SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
                List<object> _smsResultList = new List<object>();
                _smsResultList = _sms.SetTransferSMSCRM(_SMSModelList);
                List<FieldModel> _fieldModelList = new List<FieldModel>() {
                new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

                if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                    string _smsStatus = (_SMSModelList.FirstOrDefault().pPreviewMode) ? Lang.global_txtCanPreview : Lang.global_txtAlreadySent;
                    SetTaskInProgress(false, "SMS", _taskKey, _smsStatus + "SMS" + _smsTypeStr, true,
                      new ModelBase() {
                          bData = new SMSResultModel() {
                              FieldModelList = _fieldModelList,
                              SMSDataList = _smsResultList
                          }
                      }, "RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupSMSOperationView", null
                    );
                }
                if (_IsShowPopUp) {
                    var gridview = new GridView();
                    gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wAgentCode") });
                    gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTelNo, DisplayMemberBinding = new Binding("wTelNo") });
                    gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtSMS, CellTemplate = Application.Current.FindResource("Template_wMessage") as DataTemplate });
                    CreatePopup_List(new PopupListModel() {
                        pView = gridview,
                        pDataSet = _smsResultList,
                        pTitle = Lang.action_SMS_type
                    });
                }
            });
        }
        public List<Object> BaseSetSMSCRMSync(List<Share.Models.SMS.SetSMSModel> _SMSModelList, bool _IsShowPopUp = false) {
            string _taskKey = Variable.Get_IncrementTaskKey("SMS");
            string _smsTypeStr = "";
            if (_SMSModelList.Select(s => s.SMSType).Distinct().Count() == 1) {
                List<string> _smsStrList = SMSTypeLst.Options.Where(w => w.Key == _SMSModelList.Select(s => s.SMSType).Distinct().FirstOrDefault().ToString()).Select(s => s.Title).ToList();

                if (_smsStrList.Any()) {
                    _smsTypeStr = _smsStrList.FirstOrDefault();
                    if (!string.IsNullOrEmpty(_smsTypeStr)) {
                        _smsTypeStr = "(" + _smsTypeStr + ")";
                    }
                }
            }
            if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                SetTaskInProgress(true, "SMS", _taskKey, "SMS" + _smsTypeStr + Lang.global_txtPreparing, true, null, "", "", null);
            }

            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
            List<object> _smsResultList = new List<object>();
            _smsResultList = _sms.SetTransferSMSCRM(_SMSModelList);
            //CreatePopup(typeof(PopupCRMSMSPreviewView), SMSTemplateType.SMS_MANUAL.ToString(), new ModelBase() { bData = _smsResultList });
            List<FieldModel> _fieldModelList = new List<FieldModel>() {
                new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

            if (!_SMSModelList.FirstOrDefault().pNotSendSMS) {
                string _smsStatus = (_SMSModelList.FirstOrDefault().pPreviewMode) ? Lang.global_txtCanPreview : Lang.global_txtAlreadySent;
                SetTaskInProgress(false, "SMS", _taskKey, _smsStatus + "SMS" + _smsTypeStr, true,
                  new ModelBase() {
                      bData = new SMSResultModel() {
                          FieldModelList = _fieldModelList,
                          SMSDataList = _smsResultList
                      }
                  }, "RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupSMSOperationView", null
                );
            }
            if (_IsShowPopUp) {
                var gridview = new GridView();
                gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wAgentCode") });
                gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTelNo, DisplayMemberBinding = new Binding("wTelNo") });
                gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtSMS, CellTemplate = Application.Current.FindResource("Template_wMessage") as DataTemplate });
                CreatePopup_List(new PopupListModel() {
                    pView = gridview,
                    pDataSet = _smsResultList,
                    pTitle = Lang.action_SMS_type
                });
            }
            return _smsResultList;

        }

        public string GetSMSAgentUpdateContentStr(Share.Models.SMS.SMSAgentUpdateChangeModel _org, Share.Models.SMS.SMSAgentUpdateChangeModel _new, ref bool _isSendSMS) {
            string _fromValue = string.Empty;
            string _toValue = string.Empty;
            string _agentphoto = string.Empty;
            string _mdbossphoto = string.Empty;

            string _email = string.Empty;
            string _qq = string.Empty;
            string _wechat = string.Empty;
            string _whatsapp = string.Empty;
            string _line = string.Empty;

            string _location = string.Empty;

            List<string> _locationLst = new List<string>();
            List<string> _photoLst = new List<string>();
            List<string> _contactLst = new List<string>();

            string _contentChangeStr = "";
            //_contentChangeStr += Environment.NewLine;

            if (_org.wAgentType != _new.wAgentType) {
                _contentChangeStr += "<wtxtIdentity>： " + "<wtxtAgentType_" + _org.wAgentType + ">" +
                    " -> " + "<wtxtAgentType_" + _new.wAgentType + ">" + Environment.NewLine;
                _isSendSMS = true;
            }

            if (_org.wMarketLevelType != _new.wMarketLevelType) {
                _contentChangeStr += "<wtxtMarketLevelType>： " + (_org.wMarketLevelType != "STAR" ? "<wtxtNo>" : "<wtxtYes>") +
                    " -> " + (_new.wMarketLevelType != "STAR" ? "<wtxtNo>" : "<wtxtYes>") + Environment.NewLine;
                _isSendSMS = true;
            }

            if (_org.wIsPatron != _new.wIsPatron) {
                _contentChangeStr += "<wtxtAgentPatron>： " + (_org.wIsPatron == 'Y' ? "<wtxtYes>" : "<wtxtNo>") +
                    " -> " + (_new.wIsPatron == 'Y' ? "<wtxtYes>" : "<wtxtNo>") + Environment.NewLine;
                _isSendSMS = true;
            }

            if (_org.wNickName != _new.wNickName) {
                _fromValue = _org.wNickName;
                _toValue = _new.wNickName;
                _contentChangeStr += "<wtxtAgentNickName> ： " + _fromValue + " -> " + _toValue + Environment.NewLine;
                _isSendSMS = true;
            }

            if (_org.wAgentPhoto != _new.wAgentPhoto) {
                _agentphoto = "<wtxtAgentPhotoUpdated>" + Environment.NewLine;
                _isSendSMS = true;

                _photoLst.Add(_agentphoto);
            }

            if (_org.wMDBossPhoto != _new.wMDBossPhoto) {
                _mdbossphoto = "<wtxtMDBossPhotoUpdated>" + Environment.NewLine;
                _isSendSMS = true;

                _photoLst.Add(_mdbossphoto);
            }

            if (_photoLst.Count > 0) {
                _contentChangeStr += "<wtxtPhoto>： " + Environment.NewLine;

                for (var _i = 0; _i < _photoLst.Count; _i++) {
                    _contentChangeStr += "\t " + _photoLst[_i];
                }
            }

            if (_org.wNationality != _new.wNationality) {
                _fromValue = _org.wNationality;
                _toValue = _new.wNationality;

                _location = "<wtxtAgentNationality> ： " + _fromValue + " -> " + _toValue + Environment.NewLine;
                _isSendSMS = true;

                _locationLst.Add(_location);
            }

            if (_org.wProvince != _new.wProvince) {
                _fromValue = _org.wProvince;
                _toValue = _new.wProvince; // AgentExtByAgentCodeIn.wProvinceDesc;

                _location = "<wtxtAgentProvince> ： " + _fromValue + " -> " + _toValue + Environment.NewLine;
                _isSendSMS = true;

                _locationLst.Add(_location);
            }
            if (_org.wCity != _new.wCity) {
                _fromValue = _org.wCity;
                _toValue = _new.wCity; // AgentExtByAgentCodeIn.wCityDesc;

                _location = "<wtxtAgentCity> ： " + _fromValue + " -> " + _toValue + Environment.NewLine;
                _isSendSMS = true;

                _locationLst.Add(_location);
            }
            if (_org.wCounty != _new.wCounty) {
                _fromValue = _org.wCounty;
                _toValue = _new.wCounty; // AgentExtByAgentCodeIn.wCountyDesc;

                _location = "<wtxtAgentCounty> ： " + _fromValue + " -> " + _toValue + Environment.NewLine;
                _isSendSMS = true;

                _locationLst.Add(_location);
            }

            if (_locationLst.Count > 0) {
                _contentChangeStr += "<wtxtLocation>： " + Environment.NewLine;

                for (var _i = 0; _i < _locationLst.Count; _i++) {
                    _contentChangeStr += "\t " + _locationLst[_i];
                }
            }

            if (_org.wEmail != _new.wEmail) {
                if (string.IsNullOrEmpty(_org.wEmail)) {
                    _fromValue = "<wtxtEmpty>";
                    _toValue = "<wtxtEmail>";

                    _email = _fromValue + " -> " + _toValue + Environment.NewLine;
                } else {
                    _email += "<wtxtEmail> ： <wtxtUpdated>" + Environment.NewLine;
                }

                _contactLst.Add(_email);

                _isSendSMS = true;
            }

            if (_org.wQQ != _new.wQQ) {
                if (string.IsNullOrEmpty(_org.wQQ)) {
                    _fromValue = "<wtxtEmpty>";
                    _toValue = "<wtxtQQ>";

                    _qq = _fromValue + " -> " + _toValue + Environment.NewLine;
                } else {
                    _qq += "<wtxtQQ> ： <wtxtUpdated>" + Environment.NewLine;
                }

                _contactLst.Add(_qq);

                _isSendSMS = true;
            }

            if (_org.wWeChat != _new.wWeChat) {
                if (string.IsNullOrEmpty(_org.wWeChat)) {
                    _fromValue = "<wtxtEmpty>";
                    _toValue = "<wtxtWeChat>";

                    _wechat = _fromValue + " -> " + _toValue + Environment.NewLine;
                } else {
                    _wechat += "<wtxtWeChat> ： <wtxtUpdated>" + Environment.NewLine;
                }

                _contactLst.Add(_wechat);

                _isSendSMS = true;
            }

            if (_org.wWhatsApp != _new.wWhatsApp) {
                if (string.IsNullOrEmpty(_org.wWhatsApp)) {
                    _fromValue = "<wtxtEmpty>";
                    _toValue = "<wtxtWhatsApp>";

                    _whatsapp = _fromValue + " -> " + _toValue + Environment.NewLine;
                } else {
                    _whatsapp += "<wtxtWhatsApp> ： <wtxtUpdated>" + Environment.NewLine;
                }

                _contactLst.Add(_whatsapp);

                _isSendSMS = true;
            }

            if (_org.wLINE != _new.wLINE) {
                if (string.IsNullOrEmpty(_org.wLINE)) {
                    _fromValue = "<wtxtEmpty>";
                    _toValue = "<wtxtLINE>";

                    _line = _fromValue + " -> " + _toValue + Environment.NewLine;
                } else {
                    _line += "<wtxtLINE> ： <wtxtUpdated>" + Environment.NewLine;
                }

                _contactLst.Add(_line);

                _isSendSMS = true;
            }

            if (_contactLst.Count > 0) {
                _contentChangeStr += "<wtxtDigitalContact>： " + Environment.NewLine;

                for (var _i = 0; _i < _contactLst.Count; _i++) {
                    _contentChangeStr += "\t " + _contactLst[_i];
                }
            }

            return _contentChangeStr;
        }

        public void SetSMSRecoveryJsonRequest(Share.Models.SMS.SetSMSModel model) {
            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
            _sms.SetSMSRecoveryRequestAsync(model);
        }

        public void SendChangedPwdSMS() {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = __PageAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_CHANGEPWD;
            _smsModel.MainCompNo = LoginInfo.wCompNo;
            _smsModel.ActionType = 'I';
            //_smsModel.pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0);
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);
        }
        //public void SendChangedPwdSMS(string pAgentCodeIn, long pUpdBy) {
        public void SendChangedPwdSMS(string pAgentCodeIn) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_CHANGEPWD;
            _smsModel.MainCompNo = LoginInfo.wCompNo;
            _smsModel.ActionType = 'I';
            //_smsModel.pUpdBy = pUpdBy;
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);
        }

        public void SetOneTimePassword(string pDialCode, string pTel, string pAgentCodeIn, string pOneTimePassword, long pRequestID) {
            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
            _sms.SetOneTimePassword(pDialCode, pTel, pAgentCodeIn, pOneTimePassword, pRequestID);
        }

        public async Task<string> SendBaseSunERPSMSResultAsync(Share.Models.SMS.SetSunERPSMSModel sunERPSMS) {
            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();

            return await _sms.SendBaseSunERPSMSResult(sunERPSMS);

        }
    }
}