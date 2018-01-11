using RollsMary.Base.Model;
using RollsMary.Share.Global;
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
        public void SendSMSOperateDb(List<Share.Models.SMS.SetSMSModel> _SMSModelList, bool _IsShowPopUp = false, List<long> _RatioChgCompIDLst = null, List<long> _DelCompRIDLst = null, bool pIsResend = false) {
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
                _smsResultList = _sms.SetTransferSMSOperate(_SMSModelList, _RatioChgCompIDLst, _DelCompRIDLst, pIsResend);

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

        public async Task<SMSResultModel> SMSPreviewOperateDb(List<Share.Models.SMS.SetSMSModel> _SMSModelList, bool _IsShowPopUp = false, List<long> _RatioChgCompIDLst = null, List<long> _DelCompRIDLst = null, bool pIsResend = false, bool pIsSMSPreview = false) {
            SMSResultModel _sMSResultModel = new SMSResultModel();

            SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
            List<object> _smsResultList = new List<object>();
            _smsResultList = await _sms.SetTransferSMSOperateAsync(_SMSModelList, _RatioChgCompIDLst, _DelCompRIDLst, pIsResend, pIsSMSPreview);

            List<FieldModel> _fieldModelList = new List<FieldModel>() {
                new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

            _sMSResultModel = new SMSResultModel() {
                FieldModelList = _fieldModelList,
                SMSDataList = _smsResultList
            };
            return _sMSResultModel;
        }
    }
}
