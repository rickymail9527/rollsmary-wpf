using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.EMI;
using RollsMary.Data.RequestModels.EMI;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.EMI;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "EMIService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select EMIService.svc or EMIService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class EMIService : IEMIService {

        public GetUsrCapitalTranRp GetUsrCapitalTran(GetUsrCapitalTranRt pRt) {
            GetUsrCapitalTranRp _rp = new GetUsrCapitalTranRp();
            string _msg = String.Empty;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrCapitalTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_Store_RefNoRp GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt) {
            GetCapitalTran_Store_RefNoRp _rp = new GetCapitalTran_Store_RefNoRp();
            string _msg = String.Empty;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetCapitalTran_Store_RefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrCapitalTran_Store_RefNoRp GetUsrCapitalTran_Store_RefNo(GetUsrCapitalTran_Store_RefNoRt pRt) {
            GetUsrCapitalTran_Store_RefNoRp _rp = new GetUsrCapitalTran_Store_RefNoRp();
            string _msg = String.Empty;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrCapitalTran_Store_RefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUsrCapitalRp SetUsrCapital(SetUsrCapitalRt pRt) {
            SetUsrCapitalRp _rp = new SetUsrCapitalRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.SetUsrCapital(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrChipTranRp GetUsrChipTran(GetUsrChipTranRt pRt) {
            GetUsrChipTranRp _rp = new GetUsrChipTranRp();
            string _msg = String.Empty;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrChipTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrChipTran_RefNoRp GetUsrChipTran_RefNo(GetUsrChipTran_RefNoRt pRt) {
            GetUsrChipTran_RefNoRp _rp = new GetUsrChipTran_RefNoRp();
            string _msg = String.Empty;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrChipTran_RefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUsrChipTranWithdrawRp SetUsrChipTranWithdraw(SetUsrChipTranWithdrawRt pRt) {
            SetUsrChipTranWithdrawRp _rp = new SetUsrChipTranWithdrawRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.SetUsrChipTranWithdraw(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUsrChipTranRp SetUsrChipTran(SetUsrChipTranRt pRt) {
            SetUsrChipTranRp _rp = new SetUsrChipTranRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.SetUsrChipTran(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUsrChipTranEditRp SetUsrChipTranEdit(SetUsrChipTranEditRt pRt) {
            SetUsrChipTranEditRp _rp = new SetUsrChipTranEditRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.SetUsrChipTranEdit(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrDepositWithdrawRequestRp GetUsrDepositWithdrawRequest(GetUsrDepositWithdrawRequestRt pRt) {
            GetUsrDepositWithdrawRequestRp _rp = new GetUsrDepositWithdrawRequestRp();
            string _msg = String.Empty;
            int? _errCode = null;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrDepositWithdrawRequest(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUsrDepositWithdrawRequestRp SetUsrDepositWithdrawRequest(SetUsrDepositWithdrawRequestRt pRt) {
            SetUsrDepositWithdrawRequestRp _rp = new SetUsrDepositWithdrawRequestRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.SetUsrDepositWithdrawRequest(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrDepositWithdrawRequest_ByRowIDRp GetUsrDepositWithdrawRequest_ByRowID(GetUsrDepositWithdrawRequest_ByRowIDRt pRt) {
            GetUsrDepositWithdrawRequest_ByRowIDRp _rp = new GetUsrDepositWithdrawRequest_ByRowIDRp();
            string _msg = String.Empty;
            int? _errCode = null;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrDepositWithdrawRequest_ByRowID(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrChipCapitalBalRp GetUsrChipCapitalBal(GetUsrChipCapitalBalRt pRt) {
            GetUsrChipCapitalBalRp _rp = new GetUsrChipCapitalBalRp();
            string _msg = String.Empty;
            int? _errCode = null;

            try {
                EMIInfo _info = new EMIInfo();
                _rp.wLst = _info.GetUsrChipCapitalBal(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }
    }
}