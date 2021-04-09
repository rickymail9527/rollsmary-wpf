using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.Rolling;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Rolling;
using System;
using System.Linq;
using System.ServiceModel;
using System.Xml.Linq;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollingService.svc or RollingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class RollingService : IRollingService {

        public string SetRollingCentreSourceStatus(SetRollingCentreSourceStatusRt pRt) {
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _msg = _info.SetRollingCentreSourceStatus(pRt, ref _msg);

            } catch (Exception _ex) {
                _msg = (_ex.Message ?? "") + (_msg ?? "");

            }

            return _msg;
        }
        public GetRollingCenterPitLstRp GetRollingCenterPitLst(GetRollingCenterPitLstRt pRt) {
            GetRollingCenterPitLstRp _rp = new GetRollingCenterPitLstRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterPitLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetRollTranForUpdateByCageRp GetRollTranForUpdateByCage(GetRollTranForUpdateByCageRt pRt) {
            GetRollTranForUpdateByCageRp _rp = new GetRollTranForUpdateByCageRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranForUpdateByCage(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtlForUpdateRp GetRollTranDtlForUpdate(GetRollTranDtlForUpdateRt pRt) {
            GetRollTranDtlForUpdateRp _rp = new GetRollTranDtlForUpdateRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtlForUpdate(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtlRatioRp GetRollTranDtlRatio(GetRollTranDtlRatioRt pRt) {
            GetRollTranDtlRatioRp _rp = new GetRollTranDtlRatioRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtlRatio(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTranForRollingRefRp GetIOUTranForRollingRef(GetIOUTranForRollingRefRt pRt) {
            GetIOUTranForRollingRefRp _rp = new GetIOUTranForRollingRefRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetIOUTranForRollingRef(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTranForRollingUpdateRp GetIOUTranForRollingUpdate(GetIOUTranForRollingUpdateRt pRt) {
            GetIOUTranForRollingUpdateRp _rp = new GetIOUTranForRollingUpdateRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetIOUTranForRollingUpdate(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentInfoForRollingRp GetAgentInfoForRolling(GetAgentInfoForRollingRt pRt) {
            GetAgentInfoForRollingRp _rp = new GetAgentInfoForRollingRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetAgentInfoForRolling(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterRollingRollTranRp GetCounterRollingRollTran(GetCounterRollingRollTranRt pRt) {
            GetCounterRollingRollTranRp _rp = new GetCounterRollingRollTranRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterRollingRollTran(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranDtl_RollingRp GetForeignTranDtl_Rolling(GetForeignTranDtl_RollingRt pRt) {
            GetForeignTranDtl_RollingRp _rp = new GetForeignTranDtl_RollingRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetForeignTranDtl_Rolling(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetRollingTranDtl(SetRollingTranDtlRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetRollingTranDtl(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetRollingTranDtlUpd(SetRollingTranDtlUpdRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetRollingTranDtlUpd(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetOperationCounterBalAuditRp GetOperationCounterBalAudit(GetOperationCounterBalAuditRt pRt) {
            GetOperationCounterBalAuditRp _rp = new GetOperationCounterBalAuditRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetOperationCounterBalAudit(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTranForCounterRp GetIOUTranForCounter(GetIOUTranForCounterRt pRt) {
            GetIOUTranForCounterRp _rp = new GetIOUTranForCounterRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetIOUTranForCounter(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetSpecialIOUTranForCounterRp GetSpecialIOUTranForCounter(GetSpecialIOUTranForCounterRt pRt) {
            GetSpecialIOUTranForCounterRp _rp = new GetSpecialIOUTranForCounterRp();

            string _msg = string.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetSpecialIOUTranForCounter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetCapitalTranForCounterRp GetCapitalTranForCounter(GetCapitalTranForCounterRt pRt) {
            GetCapitalTranForCounterRp _rp = new GetCapitalTranForCounterRp();

            string _msg = string.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetCapitalTranForCounter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetChipTranForCounterRp GetChipTranForCounter(GetChipTranForCounterRt pRt) {
            GetChipTranForCounterRp _rp = new GetChipTranForCounterRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetChipTranForCounter(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetRollTranDtlForCounterRp GetRollTranDtlForCounter(GetRollTranDtlForCounterRt pRt) {
            GetRollTranDtlForCounterRp _rp = new GetRollTranDtlForCounterRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetRollTranDtlForCounter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetOperateRollingForCounterRp GetOperateRollingForCounter(GetOperateRollingForCounterRt pRt) {
            GetOperateRollingForCounterRp _rp = new GetOperateRollingForCounterRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wList = _info.GetOperateRollingForCounter(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wList.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wList = null;
            }
            return _rp;
        }

        public GetCounterBalRp GetCounterBal(GetCounterBalRt pRt) {
            GetCounterBalRp _rp = new GetCounterBalRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBal(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterChipTranLstRp GetCounterChipTranLst(GetCounterChipTranLstRt pRt) {
            GetCounterChipTranLstRp _rp = new GetCounterChipTranLstRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterChipTranLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterBalAuditRp GetCounterBalAudit(GetCounterBalAuditRt pRt) {
            GetCounterBalAuditRp _rp = new GetCounterBalAuditRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBalAudit(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterChipTranRp GetCounterChipTran(GetCounterChipTranRt pRt) {
            GetCounterChipTranRp _rp = new GetCounterChipTranRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterChipTran(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterRollInfoRp GetCounterRollInfo(GetCounterRollInfoRt pRt) {
            GetCounterRollInfoRp _rp = new GetCounterRollInfoRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterRollInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterBalDtlRp GetCounterBalDtl(GetCounterBalDtlRt pRt) {
            GetCounterBalDtlRp _rp = new GetCounterBalDtlRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBalDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string SetOperationCounterBal(SetOperationCounterBalRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetOperationCounterBal(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetCounterBalDetailsRp GetCounterBalDetails(GetCounterBalDetailsRt pRt) {
            GetCounterBalDetailsRp _rp = new GetCounterBalDetailsRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBalDetails(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetCountbalDtlRp SetCounterBalDtl(SetCounterBalDtlRt pRt) {
            SetCountbalDtlRp _rp = new SetCountbalDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wData = _info.SetCounterBalDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }
            return _rp;
        }

        public GetRollingTranRp GetRollingTran(GetRollingTranRt pRt) {
            GetRollingTranRp _rp = new GetRollingTranRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingTranDtlByTranNoRp GetRollTranDtlByTranNo(GetRollingTranDtlByTranNoRt pRt) {
            GetRollingTranDtlByTranNoRp _rp = new GetRollingTranDtlByTranNoRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtlByTranNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetRollTranDtlByTranNo_PrintRp GetRollTranDtlByTranNo_Print(GetRollingTranDtlByTranNoRt pRt) {
            GetRollTranDtlByTranNo_PrintRp _rp = new GetRollTranDtlByTranNo_PrintRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtlByTranNo_Print(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtlByTranNo_CheckOutRp GetRollTranDtlByTranNo_CheckOut(GetRollingTranDtlByTranNoRt pRt) {
            GetRollTranDtlByTranNo_CheckOutRp _rp = new GetRollTranDtlByTranNo_CheckOutRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtlByTranNo_CheckOut(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterRollingPrincipalDtlRp GetCounterRollingPrincipalDtl(GetCounterRollingPrincipalDtlRt pRt) {
            GetCounterRollingPrincipalDtlRp _rp = new GetCounterRollingPrincipalDtlRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterRollingPrincipalDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string UpdateRollTranDtlOperate(UpdateRollTranDtlOperateRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.UpdateRollTranDtlOperate(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public ERollTranRecordInsertXMLRp ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _agentMsg = String.Empty;
            ERollTranRecordInsertXMLRp _rp = new ERollTranRecordInsertXMLRp();
            long? wRollTranDtlRID = 0;
            long? wRollTranRID = 0;

            try {
                RollingInfo _info = new RollingInfo();
                _info.ERollTranRecordInsertXML(pRt, ref _ErrCode, ref _msg, ref wRollTranDtlRID, ref wRollTranRID, ref _agentMsg);
                _rp.wRollTranDtlRID = wRollTranDtlRID;
                _rp.wRollTranRID = wRollTranRID;
                _rp.msg = _msg;
                _rp.wAgentMsg = _agentMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRollTranDtlRID = 0;
            }

            return _rp;
        }

        public SetCounterRollingRp SetCounterRolling(SetCounterRollingRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetCounterRollingRp _rp = new SetCounterRollingRp();
            long? wRollTranDtlRID = 0;
            long? wRollTranRID = 0;
            string _GUID = pRt.pGUID;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetCounterRolling(pRt, ref _GUID, ref _ErrCode, ref _msg, ref wRollTranDtlRID, ref wRollTranRID).ToList();
                _rp.wRollTranDtlRID = wRollTranDtlRID;
                _rp.wRollTranRID = wRollTranRID;
                _rp.msg = _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRollTranDtlRID = 0;
            }

            return _rp;
        }

        public SetRollingBatchRp SetRollingV2(SetRollingBatchRt pRt) {
            SetRollingBatchRp _rp = new SetRollingBatchRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingV2(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string CounterRollOutSide(CounterRollOutSideRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.CounterRollOutSide(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetActiveRptRp _rp = new ResponseModels.Report.GetActiveRptRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetActiveReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ActiveRpt", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ActiveRpt", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetCompSummaryRp GetCompSummary(GetCompSummaryRt pRt) {
            GetCompSummaryRp _rp = new GetCompSummaryRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCompSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCompSummaryTotalRp GetCompSummaryTotal(GetCompSummaryTotalRt pRt) {
            GetCompSummaryTotalRp _rp = new GetCompSummaryTotalRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCompSummaryTotal(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string SetCounterBal(SetCounterBalRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetCounterBal(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        #region "CounterBalV2"

        public SetCounterBalV3Rp SetCounterBalV3(SetCounterBalV3Rt pRt) {
            SetCounterBalV3Rp _rp = new SetCounterBalV3Rp();

            string _msg = string.Empty;
            try {
                //不帶Time
                pRt.pDate = (pRt.pDate.Value != null) ? pRt.pDate.Value.Date : pRt.pDate;
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetCounterBalV3(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterRollInfoV2Rp GetCounterRollInfoV2(GetCounterRollInfoV2Rt pRt) {
            GetCounterRollInfoV2Rp _rp = new GetCounterRollInfoV2Rp();

            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterRollInfoV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterBalAuditV2Rp GetCounterBalAuditV2(GetCounterBalAuditV2Rt pRt) {
            GetCounterBalAuditV2Rp _rp = new GetCounterBalAuditV2Rp();

            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBalAuditV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterChipTranV2Rp GetCounterChipTranV2(GetCounterChipTranV2Rt pRt) {
            GetCounterChipTranV2Rp _rp = new GetCounterChipTranV2Rp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterChipTranV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCounterCustChipTranRp GetCounterCustChipTran(GetCounterCustChipTranRt pRt) {
            GetCounterCustChipTranRp _rp = new GetCounterCustChipTranRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterCustChipTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        /// <summary>
        /// 櫃數表V2-->晚更及非B櫃數表 保存(SelectedShift == "3" && CounterBalV2Rt.pShowType != "B")
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ResponseModels.SetBaseRp SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.ReturnRowIDList = _info.SetCounterBalAuditV2(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rp);
            return _rp;
        }

        public GetCompSummaryTotal_AppsPayRp GetCompSummaryTotal_AppsPay(GetCompSummaryTotal_AppsPayRt pRt) {
            GetCompSummaryTotal_AppsPayRp _rp = new GetCompSummaryTotal_AppsPayRp();
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCompSummaryTotal_AppsPay(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion "CounterBalV2"

        public GetRemoteOperationRp GetRemoteOperation(GetRemoteRollingLstRt pRt) {
            var _rp = new GetRemoteOperationRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.m_lst = _info.GetRemoteOperation(pRt, ref _msg);
                _rp.wRecordCount = _rp.m_lst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public SetActionRemoteOperationRp SetActionRemoteOperation(SetActionRemoteOperationRt pRt) {
            var _rp = new SetActionRemoteOperationRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _info.SetActionRemoteOperation(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetActionRemoteRollingRp GetActionRemoteRolling(GetActionRemoteRollingRt pRt) {
            var _rp = new GetActionRemoteRollingRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.m_result = _info.GetActionRemoteRolling(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.m_result = null;
            }
            return _rp;
        }

        public GetCustomerChipTranForCounterRp GetCustomerChipTranForCounter(GetCustomerChipTranForCounterRt pRt) {
            var _rp = new GetCustomerChipTranForCounterRp();

            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCustomerChipTranForCounter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            UpdateTelbStatusRp _rtn = new UpdateTelbStatusRp();

            try {
                RollingInfo _info = new RollingInfo();
                _info.UpdateTelbStatus(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public PropsChipFundInRp PropsChipFundIn(PropsChipFundInRt pRt) {
            int? _Code = 0;
            string _msg = String.Empty;
            PropsChipFundInRp _rtn = new PropsChipFundInRp();

            try {
                RollingInfo _info = new RollingInfo();
                _info.PropsChipFundIn(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt) {
            var _rp = new GetAgentBPlayRollInfoRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetAgentBPlayRollInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRollingCashRp GetRollingCash(GetRollingCashRt pRt) {
            GetRollingCashRp _rp = new GetRollingCashRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCash(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMCustomerTelbLogBySessionIDRp GetMCustomerTelbLogBySessionID(GetMCustomerTelbLogBySessionIDRt pRt) {
            GetMCustomerTelbLogBySessionIDRp _rp = new GetMCustomerTelbLogBySessionIDRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetMCustomerTelbLogBySessionID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerTelebetLog_RollingRp GetCustomerTelebetLog_Rolling(GetCustomerTelebetLog_RollingRt pRt) {
            GetCustomerTelebetLog_RollingRp _rp = new GetCustomerTelebetLog_RollingRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCustomerTelebetLog_Rolling(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _CustomerRid = 0;
            long? _CustExternalRollRid = 0;
            SetProcessCustExternalRollRp _rp = new SetProcessCustExternalRollRp();
            try {
                RollingInfo _info = new RollingInfo();
                _info.SetProcessCustExternalRoll(pRt, ref _ErrCode, ref _msg, ref _CustomerRid, ref _CustExternalRollRid);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetCounterRollingCheckOutRp SetCounterRollingCheckOut(SetCounterRollingCheckOutRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetCounterRollingCheckOutRp _rp = new SetCounterRollingCheckOutRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetCounterRollingCheckOut(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentreChipIRp SetRollingCentreChipI(SetRollingCentreChipIRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetRollingCentreChipIRp _rp = new SetRollingCentreChipIRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreChipI(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentreChipI_WithdrawRp SetRollingCentreChipI_Withdraw(SetRollingCentreChipI_WithdrawRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetRollingCentreChipI_WithdrawRp _rp = new SetRollingCentreChipI_WithdrawRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreChipI_Withdraw(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentreExchangeRp SetRollingCentreExchange(SetRollingCentreExchangeRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;
            XElement _TansferCentreXML = null;

            SetRollingCentreExchangeRp _rp = new SetRollingCentreExchangeRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreExchange(pRt, ref _TansferCentreXML, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;
                _rp.wTransferCentreXML = _TansferCentreXML;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentreExchangeV2Rp SetRollingCentreExchangeV2(SetRollingCentreExchangeV2Rt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;
            XElement _TansferCentreXML = null;

            SetRollingCentreExchangeV2Rp _rp = new SetRollingCentreExchangeV2Rp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreExchangeV2(pRt, ref _TansferCentreXML, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;
                _rp.wTransferCentreXML = _TansferCentreXML;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentreRtnLastMthRollingRp SetRollingCentreRtnLastMthRolling(SetRollingCentreRtnLastMthRollingRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetRollingCentreRtnLastMthRollingRp _rp = new SetRollingCentreRtnLastMthRollingRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreRtnLastMthRolling(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }


        public SetTelebetRollingRequestRp SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt) {
            SetTelebetRollingRequestRp _rp = new SetTelebetRollingRequestRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wData = _info.SetTelebetRollingRequest(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public GetTelebetRollingRequestRp GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt) {
            GetTelebetRollingRequestRp _rp = new GetTelebetRollingRequestRp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetTelebetRollingRequest(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranTBListRp GetTbRolling(GetRollTranTBListRt pRt) {
            int? _Code = 0;
            string _msg = String.Empty;
            GetRollTranTBListRp _rtn = new GetRollTranTBListRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rtn.wLst = _info.GetTbRolling(pRt, ref _Code, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public SetAgentFollowForMDClientRp SetAgentFollowForMDClient(SetAgentFollowForMDClientRt pRt) {
            int? _Code = 0;
            string _msg = String.Empty;
            SetAgentFollowForMDClientRp _rtn = new SetAgentFollowForMDClientRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rtn.wLst = _info.SetAgentFollowForMDClient(pRt, ref _Code, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }


        public SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt) {
            int? _Code = 0;
            string _msg = String.Empty;
            SetQuickTranRequestWithLoginUsrRp _rtn = new SetQuickTranRequestWithLoginUsrRp();

            try {
                RollingInfo _info = new RollingInfo();
                _info.SetQuickTranRequestWithLoginUsr(pRt, ref _Code, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }


        public GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rp = new GetAgentExtByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetAgentExtByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetSMSIntroduceFollowStaffTemplateTypeRp GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt) {
            GetSMSIntroduceFollowStaffTemplateTypeRp _rp = new GetSMSIntroduceFollowStaffTemplateTypeRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetSMSIntroduceFollowStaffTemplateType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rp = new GetBPlayTranDtlRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetBPlayTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterBalV3_RollingAmtRp GetCounterBalV3_RollingAmt(GetCounterBalV3_RollingAmtRt pRt) {
            GetCounterBalV3_RollingAmtRp _rp = new GetCounterBalV3_RollingAmtRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterBalV3_RollingAmt(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt) {
            GetAgentIsCreateQualifiedRp _rp = new GetAgentIsCreateQualifiedRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wResult = _info.GetAgentIsCreateQualified(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetRollingCenterLstRp GetRollingCenterLst(GetRollingCenterLstRt pRt) {
            GetRollingCenterLstRp _rp = new GetRollingCenterLstRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCenterDetailsLstRp GetRollingCenterDetailsLst(GetRollingCenterDetailsLstRt pRt) {
            GetRollingCenterDetailsLstRp _rp = new GetRollingCenterDetailsLstRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterDetailsLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCenterSourceHistoryRp GetRollingCenterSourceHistory(GetRollingCenterSourceHistoryRt pRt) {
            GetRollingCenterSourceHistoryRp _rp = new GetRollingCenterSourceHistoryRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterSourceHistory(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCenterSourceHistory_RollingCardRp GetRollingCenterSourceHistory_RollingCard(GetRollingCenterSourceHistoryRt pRt) {
            GetRollingCenterSourceHistory_RollingCardRp _rp = new GetRollingCenterSourceHistory_RollingCardRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterSourceHistory_RollingCard(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCentreAgentIOURp GetRollingCentreAgentIOU(GetRollingCentreAgentIOURt pRt) {
            GetRollingCentreAgentIOURp _rp = new GetRollingCentreAgentIOURp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreAgentIOU(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCentreInfoRp GetRollingCentreInfo(GetRollingCentreInfoRt pRt) {
            GetRollingCentreInfoRp _rp = new GetRollingCentreInfoRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetRollingBatchGuidByTranNoRp GetRollingBatchGuidByTranNo(GetRollingBatchGuidByTranNoRt pRt) {
            GetRollingBatchGuidByTranNoRp _rp = new GetRollingBatchGuidByTranNoRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingBatchGuidByTranNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollingCenterSourceHistoryICR_RollingCardRp GetRollingCenterSourceHistoryICR_RollingCard(GetRollingCenterSourceHistoryICR_RollingCardRt pRt) {
            GetRollingCenterSourceHistoryICR_RollingCardRp _rp = new GetRollingCenterSourceHistoryICR_RollingCardRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCenterSourceHistoryICR_RollingCard(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUOutstandingByAgentRp GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt) {
            GetIOUOutstandingByAgentRp _rp = new GetIOUOutstandingByAgentRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetIOUOutstandingByAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCardCodeV2Rp GetCardCodeV2(GetCardCodeV2Rt pRt) {
            GetCardCodeV2Rp _rp = new GetCardCodeV2Rp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCardCodeV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCounterRollingPrincipalDtlForRollingCentreRp GetCounterRollingPrincipalDtlForRollingCentre(GetCounterRollingPrincipalDtlForRollingCentreRt pRt) {
            GetCounterRollingPrincipalDtlForRollingCentreRp _rp = new GetCounterRollingPrincipalDtlForRollingCentreRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetCounterRollingPrincipalDtlForRollingCentre(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPitRequestListRp GetPitRequestList(GetPitRequestListRt pRt) {
            GetPitRequestListRp _rp = new GetPitRequestListRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetPitRequestList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetPitRequestCageAction(SetPitRequestCageActionRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetPitRequestCageAction(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetPitRequestCageIVR(SetPitRequestCageIVRRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rtn = _info.SetPitRequestCageIVR(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }


        public GetPitRequestListCountRp GetPitRequestListCount(GetPitRequestListCountRt pRt) {
            GetPitRequestListCountRp _rp = new GetPitRequestListCountRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetPitRequestListCount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPitRequestTransferAllTranRp GetPitRequestTransferAllTran(GetPitRequestTransferAllTranRt pRt) {
            GetPitRequestTransferAllTranRp _rp = new GetPitRequestTransferAllTranRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetPitRequestTransferAllTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreExchangeLogRp GetRollingCentreExchangeLog(GetRollingCentreExchangeLogRt pRt) {
            GetRollingCentreExchangeLogRp _rp = new GetRollingCentreExchangeLogRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreExchangeLog(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreExchangeCurrRp GetRollingCentreExchangeCurr(GetRollingCentreInfoRt pRt) {
            GetRollingCentreExchangeCurrRp _rp = new GetRollingCentreExchangeCurrRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreExchangeCurr(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetRollingCentreRtnCurrRp SetRollingCentreRtnCurr(SetRollingCentreRtnCurrRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetRollingCentreRtnCurrRp _rp = new SetRollingCentreRtnCurrRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreRtnCurr(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetPitRequestDtlRp GetPitRequestDtl(GetPitRequestDtlRt pRt) {
            GetPitRequestDtlRp _rp = new GetPitRequestDtlRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetPitRequestDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreSpecialRatioCheckRp GetRollingCentreSpecialRatioCheck(GetRollingCentreSpecialRatioCheckRt pRt) {
            GetRollingCentreSpecialRatioCheckRp _rp = new GetRollingCentreSpecialRatioCheckRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreSpecialRatioCheck(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreRatioRp GetRollingCentreRatio(GetRollingCentreInfoRt pRt) {
            GetRollingCentreRatioRp _rp = new GetRollingCentreRatioRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreRatio(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreInOutRp GetRollingCentreInOut(GetRollingCentreInOutRt pRt) {
            GetRollingCentreInOutRp _rp = new GetRollingCentreInOutRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreInOut(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetRollingCentreInOutRp SetRollingCentreInOut(SetRollingCentreInOutRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetRollingCentreInOutRp _rp = new SetRollingCentreInOutRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreInOut(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetRollingCentrePreCheckOutRp GetRollingCentrePreCheckOut(GetRollingCentrePreCheckOutRt pRt) {
            GetRollingCentrePreCheckOutRp _rp = new GetRollingCentrePreCheckOutRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentrePreCheckOut(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranDtl_ByGuidRp GetRollTranDtl_ByGuid(GetRollTranDtl_ByGuidRt pRt) {
            GetRollTranDtl_ByGuidRp _rp = new GetRollTranDtl_ByGuidRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollTranDtl_ByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingSummaryByTranNoRp GetRollingSummaryByTranNo(GetRollingSummaryByTranNoRt pRt) {
            GetRollingSummaryByTranNoRp _rp = new GetRollingSummaryByTranNoRp();
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.mRollingSummary = _info.GetRollingSummaryByTranNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetRollingCentreResumeRp SetRollingCentreResume(SetRollingCentreResumeRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _guid = "";

            SetRollingCentreResumeRp _rp = new SetRollingCentreResumeRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentreResume(pRt, ref _guid, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetRollingCentrePokerRp SetRollingCentrePoker(SetRollingCentrePokerRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _GUID = pRt.pGUID;

            SetRollingCentrePokerRp _rp = new SetRollingCentrePokerRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.SetRollingCentrePoker(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wGUID = _GUID;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rp = new GetBlackListInfoByMatchKeyV2Rp();

            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetBlackListInfoByMatchKeyV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingCentreAgentRelateLogRp GetRollingCentreAgentRelateLog(GetRollingCentreAgentRelateLogRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            GetRollingCentreAgentRelateLogRp _rp = new GetRollingCentreAgentRelateLogRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetRollingCentreAgentRelateLog(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public SetRollingCentreAgentRelateLogRp SetRollingCentreAgentRelateLog(SetRollingCentreAgentRelateLogRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetRollingCentreAgentRelateLogRp _rp = new SetRollingCentreAgentRelateLogRp();

            try {
                RollingInfo _info = new RollingInfo();
                _rp.wResult = _info.SetRollingCentreAgentRelateLog(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #region SUNERP

        public GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
            GetAgentOverdueMarkerSummaryByAgentCodeInRp _rp = new GetAgentOverdueMarkerSummaryByAgentCodeInRp();
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetTelebetPropsChipTranByRowIdRp SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt) {
            SetTelebetPropsChipTranByRowIdRp _rp = new SetTelebetPropsChipTranByRowIdRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                RollingInfo _info = new RollingInfo();
                _info.SetTelebetPropsChipTranByRowId(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetAgentProfileConditionSetByAgentCodeInRp GetAgentProfileConditionSetByAgentCodeIn(GetAgentProfileConditionSetByAgentCodeInRt pRt) {
            GetAgentProfileConditionSetByAgentCodeInRp _rp = new GetAgentProfileConditionSetByAgentCodeInRp();
            string _msg = String.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetAgentProfileConditionSetByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPokerAgentRollInfoRp GetPokerAgentRollInfo(GetPokerAgentRollInfoRt pRt) {
            GetPokerAgentRollInfoRp _rp = new GetPokerAgentRollInfoRp();
            string _msg = string.Empty;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetPokerAgentRollInfo(pRt);
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetProgramCentreAgentRp GetProgramCentreAgent(GetProgramCentreAgentRt pRt) {
            GetProgramCentreAgentRp _rp = new GetProgramCentreAgentRp();
            string _msg = null;
            try {
                RollingInfo _info = new RollingInfo();
                _rp.wLst = _info.GetProgramCentreAgent(pRt, out _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = string.Format("{0}{1}", (_ex.Message ?? string.Empty), (_msg ?? string.Empty));
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

    }
}
