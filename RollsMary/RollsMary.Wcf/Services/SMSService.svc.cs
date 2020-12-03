using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.SMS;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class SMSService : ISMSService {

        public GetSMSLvl1TemplateRp GetSMSLvl1Template(GetSMSTemplateRt pRt) {
            GetSMSLvl1TemplateRp _rp = new GetSMSLvl1TemplateRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wLst = _info.GetSMSLvl1Template(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSLvl2TemplateRp GetSMSLvl2Template(GetSMSTemplateRt pRt) {
            GetSMSLvl2TemplateRp _rp = new GetSMSLvl2TemplateRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wLst = _info.GetSMSLvl2Template(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSLvl3TemplateRp GetSMSLvl3Template(GetSMSTemplateRt pRt) {
            GetSMSLvl3TemplateRp _rp = new GetSMSLvl3TemplateRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wLst = _info.GetSMSLvl3Template(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDataTableRp GetLastRowDataWithName(GetLastRowDataWithNameRt pRt) {
            GetDataTableRp _rp = new GetDataTableRp();
            string _msg = String.Empty;

            if (pRt == null || string.IsNullOrEmpty(pRt.pName))
                return _rp;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wData = _info.GetLastRowDataWithName(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetDataTableRp GetDataWithStoredProcedure(GetDataWithStoredProcedureRt pRt) {
            GetDataTableRp _rp = new GetDataTableRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wData = _info.GetDataWithStoredProcedure(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            string _rtnList = string.Empty;
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                SMSInfo _info = new SMSInfo();
                _rtnList = _info.SetProcessSMS(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtnList = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtnList;
        }

        public SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt) {
            SetTransferSMSRp _rp = new SetTransferSMSRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                if (pRt.pSMSDb == Share.Global.Constants.SMSDb.OPERATE) {
                    // _rp.wData = _info.SetTransferSMS_Operate(pRt, ref _msg);
                } else {
                    _rp.wData = _info.SetTransferSMS(pRt, ref _msg);
                }
                int sIndexStartM;
                int sIndexEndM;
                int sIndexStartUM;
                int sIndexEndUM;
                string sMaskMessage;
                string sUnMaskMessage;
                string sMaskNameTag;
                string sMaskName;
                string sUnMaskNameTag;
                string sUnMaskName;
                foreach (Share.Models.SMS.SMSResultModel rtnMsg in _rp.wData) {
                    sUnMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = sUnMaskMessage;
                    while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                        sMaskNameTag = "";
                        sMaskName = "";
                        sUnMaskNameTag = "";
                        sUnMaskName = "";

                        if (sUnMaskMessage.Contains("&*&")) {
                            sIndexStartM = sMaskMessage.IndexOf("&*&");

                            sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                            sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                            sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                        }

                        if (sUnMaskMessage.Contains("&#&")) {
                            sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                            sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                            sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                            sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                        }
                        if (!string.IsNullOrEmpty(sMaskNameTag)) {
                            sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                            sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                        }
                        if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                            sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                            sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                        }

                    }
                    rtnMsg.wMessage = sUnMaskMessage;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public SetTransferSMSRp SetTransferSMSCRM(SetTransferSMSCRMRt pRt) {
            SetTransferSMSRp _rp = new SetTransferSMSRp();
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wData = _info.SetTransferSMSCRM(pRt, ref _msg);

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                int sIndexStartM;
                int sIndexEndM;
                int sIndexStartUM;
                int sIndexEndUM;
                string sMaskMessage;
                string sUnMaskMessage;
                string sMaskNameTag;
                string sMaskName;
                string sUnMaskNameTag;
                string sUnMaskName;
                foreach (Share.Models.SMS.SMSResultModel rtnMsg in _rp.wData) {
                    sUnMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = sUnMaskMessage;
                    while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                        sMaskNameTag = "";
                        sMaskName = "";
                        sUnMaskNameTag = "";
                        sUnMaskName = "";

                        if (sUnMaskMessage.Contains("&*&")) {
                            sIndexStartM = sMaskMessage.IndexOf("&*&");

                            sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                            sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                            sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                        }

                        if (sUnMaskMessage.Contains("&#&")) {
                            sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                            sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                            sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                            sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                        }
                        if (!string.IsNullOrEmpty(sMaskNameTag)) {
                            sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                            sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                        }
                        if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                            sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                            sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                        }

                    }
                    rtnMsg.wMessage = sUnMaskMessage;
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public SetTransferSMSRp SetTransferSMSCentre(SetTransferSMSCentreRt pRt) {
            SetTransferSMSRp _rp = new SetTransferSMSRp();
            string _msg = String.Empty;
            //int sIndexStartM;
            //int sIndexEndM;
            //int sIndexStartUM;
            //int sIndexEndUM;
            //string sMaskMessage;
            //string sUnMaskMessage;
            //string sMaskNameTag;
            //string sMaskName;
            //string UnMaskNameTag;
            //string UnMaskName;

            try {
                SMSInfo _info = new SMSInfo();
                _rp.wData = _info.SetTransferSMSCentre(pRt, ref _msg);
                int sIndexStartM;
                int sIndexEndM;
                int sIndexStartUM;
                int sIndexEndUM;
                string sMaskMessage;
                string sUnMaskMessage;
                string sMaskNameTag;
                string sMaskName;
                string sUnMaskNameTag;
                string sUnMaskName;
                foreach (Share.Models.SMS.SMSResultModel rtnMsg in _rp.wData) {
                    sUnMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = rtnMsg.wMessage;
                    sMaskMessage = sUnMaskMessage;
                    while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                        sMaskNameTag = "";
                        sMaskName = "";
                        sUnMaskNameTag = "";
                        sUnMaskName = "";

                        if (sUnMaskMessage.Contains("&*&")) {
                            sIndexStartM = sMaskMessage.IndexOf("&*&");

                            sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                            sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                            sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                        }

                        if (sUnMaskMessage.Contains("&#&")) {
                            sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                            sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                            sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                            sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                        }
                        if (!string.IsNullOrEmpty(sMaskNameTag)) {
                            sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                            sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                        }
                        if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                            sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                            sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                        }

                    }
                    rtnMsg.wMessage = sUnMaskMessage;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public void GetMonthlyInterest_MissingSMS(GetMonthlyInterest_MissingSMSRt pRt) {

            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _info.GetMonthlyInterest_MissingSMS(pRt, ref _msg);
            } catch (Exception _ex) {
                _msg = _msg + " " + _ex.Message;
            }
        }

        public string SetOneTimePassword(SetOneTimePWRt pRt) {
            string _rtn = string.Empty;
            string _msg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();
                _info.SetOneTimePassword(pRt.pDialCode, pRt.pTel, pRt.pAgentCodeIn, pRt.pOneTimePassword, pRt.pRequestID);
            } catch (Exception _ex) {
                _msg = _msg + " " + _ex.Message;
            }
            return _rtn;
        }

        public string SetSMSRecovery(SetSMSRecoveryRt pRt) {
            string _rtnList = string.Empty;
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                SMSInfo _info = new SMSInfo();
                _rtnList = _info.SetSMSRecovery(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtnList = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtnList;
        }

        public SendBaseSunERPSMSResultRp SendBaseSunERPSMSResult(SendBaseSunERPSMSResultRt pRt) {
            SendBaseSunERPSMSResultRp _rp = new SendBaseSunERPSMSResultRp();
            string _msg = String.Empty;
            try {
                SMSInfo _info = new SMSInfo();
                _rp.wResult = _info.SendBaseSunERPSMSResult(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }
            return _rp;
        }
    }
}