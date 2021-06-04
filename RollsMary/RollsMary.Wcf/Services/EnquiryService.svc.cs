using RollsMary.Data;
using RollsMary.Data.Infos.Enquiry;
using RollsMary.Data.RequestModels.Enquiry;
using RollsMary.Share.Global.Constants;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Enquiry;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "EnquiryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select EnquiryService.svc or EnquiryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class EnquiryService : IEnquiryService {

        public GetEnquiryTranLogRp GetEnquiryTranLog(GetEnquiryTranLogRt pRt) {
            GetEnquiryTranLogRp _rp = new GetEnquiryTranLogRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetEnquiryTranLog(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetSMSRp GetSMS(GetSMSRt pRt) {
            GetSMSRp _rp = new GetSMSRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetSMS(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetSMSDtlRp GetSMSDtl(GetSMSDtlRt pRt) {
            GetSMSDtlRp _rp = new GetSMSDtlRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetSMSDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetSMSMessageLangRp GetSMSMessageLang(GetSMSMessageLangRt pRt) {
            GetSMSMessageLangRp _rp = new GetSMSMessageLangRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetSMSMessageLang(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetRollEnqRp GetRollEnq(GetRollEnqRt pRt) {
            GetRollEnqRp _rp = new GetRollEnqRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetRollEnq(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetRollEnq_GrpRp GetRollEnq_Grp(GetRollEnqRt pRt) {
            GetRollEnq_GrpRp _rp = new GetRollEnq_GrpRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetRollEnq_Grp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetPotentialAgentRp GetPotentialAgent(GetPotentialAgentRt pRt) {
            GetPotentialAgentRp _rp = new GetPotentialAgentRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetPotentialAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetSMSDtlByIdRp SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rtn.wLst = _info.SetSMSDtl(pRt, ref _msg, ref _errCode);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }
        public GetSMSDtlByIdRp SUNERP_SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rtn.wLst_Sunerp = _info.SUNERP_SetSMSDtl(pRt, ref _msg, ref _errCode);
                _rtn.wRecordCount = _rtn.wLst_Sunerp.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst_Sunerp = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }

        public GetIOEnquiryRp GetIOEnquiry(GetIOEnquiryRt pRt) {
            GetIOEnquiryRp _rp = new GetIOEnquiryRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetIOEnquiry(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetIOEnquiryDtlRp GetIOEnquiryDtl(GetIOEnquiryDtlRt pRt) {
            GetIOEnquiryDtlRp _rp = new GetIOEnquiryDtlRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetIOEnquiryDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt) {
            string _msg = String.Empty;

            try {
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                return _info.WriteUserEnquiryLog(pRt, ref _msg);
            } catch (Exception _ex) {
                return _ex.Message;
            }
        }

        public GetSettleItemSetSummary_ByAgentCodeInRp GetSettleItemSetSummary_ByAgentCodeIn(GetSettleItemSetSummary_ByAgentCodeInRt pRt) {
            GetSettleItemSetSummary_ByAgentCodeInRp _rp = new GetSettleItemSetSummary_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetSettleItemSetSummary_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetCiscoActionHistory_EnquiryRp GetCiscoActionHistory_Enquiry(GetCiscoActionHistory_EnquiryRt pRt) {
            GetCiscoActionHistory_EnquiryRp _rp = new GetCiscoActionHistory_EnquiryRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetCiscoActionHistory_Enquiry(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetCiscoActionHistoryDtl_EnquiryRp GetCiscoActionHistoryDtl_Enquiry(GetCiscoActionHistoryDtl_EnquiryRt pRt) {
            GetCiscoActionHistoryDtl_EnquiryRp _rp = new GetCiscoActionHistoryDtl_EnquiryRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetCiscoActionHistoryDtl_Enquiry(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetApiAuthTranRp GetApiAuthTran(GetApiAuthTranRt pRt) {
            GetApiAuthTranRp _rp = new GetApiAuthTranRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetApiAuthTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetApiAuthTranDtlRp GetApiAuthTranDtl(GetApiAuthTranRt pRt) {
            GetApiAuthTranDtlRp _rp = new GetApiAuthTranDtlRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetApiAuthTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetIVRActionVerifyRequestDtl_EnquiryRp GetIVRActionVerifyRequestDtl_Enquiry(GetIVRActionVerifyRequestDtl_EnquiryRt pRt) {
            GetIVRActionVerifyRequestDtl_EnquiryRp _rp = new GetIVRActionVerifyRequestDtl_EnquiryRp();
            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetIVRActionVerifyRequestDtl_Enquiry(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }
        public GetTranLogDetailRp GetTranLogDetail(GetTranLogDetailRt pRt) {
            GetTranLogDetailRp _rp = new GetTranLogDetailRp();

            string _msg = String.Empty;

            try {
                EnquiryInfo _info = new EnquiryInfo();
                _rp.wLst = _info.GetTranLogDetail(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

    }
}