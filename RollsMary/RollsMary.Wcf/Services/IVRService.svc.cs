using Newtonsoft.Json;
using RollsMary.Data.DataContext.IVRContext;
using RollsMary.Data.Infos.IVR;
using RollsMary.Data.RequestModels.IVR;
using RollsMary.Wcf.ResponseModels.IVR;
using System;
using System.Collections.Generic;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollsMaryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollsMaryService.svc or RollsMaryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class IVRService : Interfaces.IIVRService {

        public SetCiscoAPIRp SetAPIClickToDial(SetAPIClickToDialRt pRt) {
            SetCiscoAPIRp _rp = new SetCiscoAPIRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                string _errMsg = "";
                string _response = _info.SetAPIClickToDial(pRt, ref _guid, ref _errMsg);

                if (!string.IsNullOrEmpty(_errMsg)) {
                    _rp.msg = _errMsg;
                } else {
                    _rp.data = JsonConvert.DeserializeObject<SetCiscoAPIData>(_response);
                    _rp.guid = _guid;
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.data = null;
            }

            return _rp;
        }


        public SetCiscoAPIRp SetAPIRedial(SetAPIRedialRt pRt) {
            SetCiscoAPIRp _rp = new SetCiscoAPIRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                string _errMsg = "";
                string _response = _info.SetAPIRedial(pRt, ref _guid, ref _errMsg);

                if (!string.IsNullOrEmpty(_errMsg)) {
                    _rp.msg = _errMsg;
                } else {
                    _rp.data = JsonConvert.DeserializeObject<SetCiscoAPIData>(_response);
                    _rp.guid = _guid;
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.data = null;
            }

            return _rp;
        }

        public SetCiscoAPIRp SetAPIOtp(SetAPIOtpRt pRt) {
            SetCiscoAPIRp _rp = new SetCiscoAPIRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                string _errMsg = "";
                string _response = _info.SetAPIOtp(pRt, ref _guid, ref _errMsg);

                if (!string.IsNullOrEmpty(_errMsg)) {
                    _rp.msg = _errMsg;
                } else {
                    _rp.data = JsonConvert.DeserializeObject<SetCiscoAPIData>(_response);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
                _rp.guid = _guid;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.data = null;
            }

            return _rp;
        }

        public SetCiscoAPIRp SetAPIPinVerify(SetAPIPinVerifyRt pRt) {
            SetCiscoAPIRp _rp = new SetCiscoAPIRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                string _errMsg = "";
                string _response = _info.SetAPIPinVerify(pRt, ref _guid, ref _errMsg);

                if (!string.IsNullOrEmpty(_errMsg)) {
                    _rp.msg = _errMsg;
                } else {
                    _rp.data = JsonConvert.DeserializeObject<SetCiscoAPIData>(_response);
                    _rp.guid = _guid;
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.data = null;
            }

            return _rp;
        }

        public SetCiscoAPIRp SetAPIPinReset(SetAPIPinResetRt pRt) {
            SetCiscoAPIRp _rp = new SetCiscoAPIRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                string _errMsg = "";
                string _response = _info.SetAPIPinReset(pRt, ref _guid, ref _errMsg);

                if (!string.IsNullOrEmpty(_errMsg)) {
                    _rp.msg = _errMsg;
                } else {
                    _rp.data = JsonConvert.DeserializeObject<SetCiscoAPIData>(_response);
                    _rp.guid = _guid;
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.data = null;
            }

            return _rp;
        }

        public GetPasswordByTokenRp GetPasswordByToken(GetPasswordByTokenRt pRt) {
            GetPasswordByTokenRp _rp = new GetPasswordByTokenRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetPasswordByToken(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPasswordByToken_QueueRp GetPasswordByToken_Queue(GetPasswordByToken_QueueRt pRt) {
            GetPasswordByToken_QueueRp _rp = new GetPasswordByToken_QueueRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetPasswordByToken_Queue(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetQueueMessageByTokenRp GetQueueMessageByToken(GetQueueMessageByTokenRt pRt) {
            GetQueueMessageByTokenRp _rp = new GetQueueMessageByTokenRp();
            string _msg = string.Empty;

            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetQueueMessageByToken(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public Setdb_ivr1_bufferRp Setdb_ivr1_buffer(Setdb_ivr1_bufferRt pRt) {
            Setdb_ivr1_bufferRp _rp = new Setdb_ivr1_bufferRp();
            string _Token = string.Empty;
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.Setdb_ivr1_buffer(pRt, ref _Token, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.pToken = _Token;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public Setdb_ivr_queueRp Setdb_ivr_queue(Setdb_ivr_queueRt pRt) {
            Setdb_ivr_queueRp _rp = new Setdb_ivr_queueRp();
            string _Token = string.Empty;
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.Setdb_ivr_queue(pRt, ref _Token, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.pToken = _Token;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAppsLatestStatusRp GetAppsLatestStatus(GetAppsLatestStatusRt pRt) {
            GetAppsLatestStatusRp _rp = new GetAppsLatestStatusRp();

            //int? _ErrCode = 0;
            string _msg = String.Empty;
            List<SC_SetRequestIDResult> _requestIDLst = new List<SC_SetRequestIDResult>();

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                _rp.wStatus = _info.GetAppsLatestStatus(pRt, ref _requestIDLst, ref _msg, ref _guid);
                _rp.Guid = _guid;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp._RequestIDLst = _requestIDLst;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetApiAuthDoneRp SetApiAuthDone(SetApiAuthDoneRt pRt) {
            SetApiAuthDoneRp _rp = new SetApiAuthDoneRp();
            string _Token = string.Empty;
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.SetApiAuthDone(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public PostAgentPasswordActionRp PostAgentPasswordAction(PostAgentPasswordActionRt pRt) {
            PostAgentPasswordActionRp _rp = new PostAgentPasswordActionRp();

            //int? _ErrCode = 0;
            string _msg = String.Empty;
            List<SC_SetRequestIDResult> _requestIDLst = new List<SC_SetRequestIDResult>();

            try {
                IVRInfo _info = new IVRInfo();
                string _guid = "";
                _rp.wStatus = _info.PostAgentPasswordAction(pRt, ref _requestIDLst, ref _msg, ref _guid);
                _rp.Guid = _guid;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp._RequestIDLst = _requestIDLst;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetIVRActionVerifyRequestDtlRp GetIVRActionVerifyRequestDtl(GetIVRActionVerifyRequestDtlRt pRt) {
            GetIVRActionVerifyRequestDtlRp _rp = new GetIVRActionVerifyRequestDtlRp();
            string _msg = string.Empty;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetIVRActionVerifyRequestDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetProcessIVRActionVerifyRequestRp SetProcessIVRActionVerifyRequest(SetProcessIVRActionVerifyRequestRt pRt) {
            SetProcessIVRActionVerifyRequestRp _rp = new SetProcessIVRActionVerifyRequestRp();
            List<GetIVRActionVerifyRequestDtlResult> _dtlList = new List<GetIVRActionVerifyRequestDtlResult>();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.SetProcessIVRActionVerifyRequest(pRt, ref _dtlList, ref _ErrCode, ref _msg);
                _rp.wDtlLst = _dtlList;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetIVRActionVerifyRequestByRowIDRp GetIVRActionVerifyRequestByRowID(GetByRowIdRt_IVR pRt) {
            GetIVRActionVerifyRequestByRowIDRp _rp = new GetIVRActionVerifyRequestByRowIDRp();
            string _msg = string.Empty;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetIVRActionVerifyRequestByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetIVRActionVerifyRequestRp SetIVRActionVerifyRequest(SetIVRActionVerifyRequestRt pRt) {
            SetIVRActionVerifyRequestRp _rp = new SetIVRActionVerifyRequestRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.SetIVRActionVerifyRequest(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetApiLookUpRp GetApiLookUp(GetApiLookUpRt pRt) {
            GetApiLookUpRp _rp = new GetApiLookUpRp();
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wLst = _info.GetApiLookUp(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetUsrSMSTel_ByTelRp GetUsrSMSTel_ByTel(GetUsrSMSTel_ByTelRt pRt) {
            GetUsrSMSTel_ByTelRp _rp = new GetUsrSMSTel_ByTelRp();
            string _msg = string.Empty;
            try {
                IVRInfo _info = new IVRInfo();
                _rp.wStatus = _info.GetUsrSMSTel_ByTel(pRt.pAgentCodeIn, pRt.pTel);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wStatus = false;
            }
            return _rp;
        }

    }
}