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
                    SetTaskInProgress(true, "SMS", _taskKey, "SMS" + _smsTypeStr + Lang.global_txtPreparing, true, null, "", "", null, false, (_SMSModelList.FirstOrDefault().SMSType == SMSTemplateType.SMS_OUTSTORE_LIMIT ? false : true));
                }

                SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
                List<object> _smsResultList = new List<object>();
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
		
    }
}