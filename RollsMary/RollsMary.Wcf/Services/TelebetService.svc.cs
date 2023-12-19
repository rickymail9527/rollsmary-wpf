using RollsMary.Data;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Data.Infos.Telebet;
using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Telebet;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "TelebetService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select TelebetService.svc or TelebetService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class TelebetService : ITelebetService {
        public GetCustomerTelbRp GetCustomerTelb(GetCustomerTelbRt pRt) {
            GetCustomerTelbRp _rp = new GetCustomerTelbRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelb(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerTelbInfoRp GetCustomerTelbInfo(GetCustomerTelbInfoRt pRt) {
            GetCustomerTelbInfoRp _rp = new GetCustomerTelbInfoRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelbInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerTelbV2Rp GetCustomerTelbV2(GetCustomerTelbV2Rt pRt) {
            GetCustomerTelbV2Rp _rp = new GetCustomerTelbV2Rp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelbV2(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranInfoRp GetTelebetTranInfo(GetTelebetTranInfoRt pRt) {
            GetTelebetTranInfoRp _rp = new GetTelebetTranInfoRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPropsChipTranRp GetPropsChipTran(GetPropsChipTranRt pRt) {
            GetPropsChipTranRp _rp = new GetPropsChipTranRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetPropsChipTran(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetRollingRequestRp GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt) {
            GetTelebetRollingRequestRp _rp = new GetTelebetRollingRequestRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetRollingRequest(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranLstRp GetTelebetTranLst(GetTelebetTranLstRt pRt) {
            GetTelebetTranLstRp _rp = new GetTelebetTranLstRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rp = new GetTelebetTranDtlRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtl_ByRowIDRp GetTelebetTranDtl_ByRowID(GetTelebetTranDtl_ByRowIDRt pRt) {
            GetTelebetTranDtl_ByRowIDRp _rp = new GetTelebetTranDtl_ByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtl_ByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public SetTelebetPropsChipTranRp SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pRt) {
            SetTelebetPropsChipTranRp _rp = new SetTelebetPropsChipTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.SetTelebetPropsChipTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }


        public SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt) {
            SetTelebetTranDtlRp _rp = new SetTelebetTranDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.SetTelebetTranDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public SetProcessTelebetTranRp SetProcessTelebetTran(SetProcessTelebetTranRt pRt) {
            SetProcessTelebetTranRp _rp = new SetProcessTelebetTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;
            long? _tranRowID = 0;
            long? _tranDtlRowID = 0;
            TelebetInfo _info = new TelebetInfo();
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
            GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            GetTelebetTranLstResult _GetTelebetTran = new GetTelebetTranLstResult();

            try {
                _info.SetProcessTelebetTran(pRt, ref _errCode, ref _msg, ref _tranRowID, ref _tranDtlRowID);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                if (pRt.pIsEastBetNewFlow == "N") {
                    if (_rp.msg == "OK") {
                        // Call SCM to fund in 
                        _v2RespModel = _info.CallPreFundInComplete(pRt.pData, _tranDtlRowID ?? 0, pRt.pIsEastBetNewFlow, ref _telebetTranDtl);

                        if (_v2RespModel != null) {
                            if (_v2RespModel.errCd == 0) {
                                GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                                if ((_tranRowID ?? 0) != 0) {
                                    _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = _tranRowID ?? 0, pCompNo = 0, pCustomerRID = 0, pCageCodeIn = "" }, ref _msg);
                                    if (_tranLstRp.wLst.Count > 0) {
                                        _GetTelebetTran = _tranLstRp.wLst.FirstOrDefault();

                                        _GetTelebetTran.wSessionID = _v2RespModel.memberSessionId ?? 0;
                                        _GetTelebetTran.wSysStage = "3";

                                        _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _GetTelebetTran }, ref _errCode, ref _msg);
                                    }
                                    //_info.Add_ApiLog(99, "ProcessTelebetTran", "Return", "TranCount: " + _tranLstRp.wLst.Count,
                                    //                "O", "RollsMary", "", 0, _tranDtlRowID ?? 0, "C", "", ref _errCode, ref _msg);
                                } else {
                                    _info.Add_ApiLog(99, "ProcessTelebetTran", "Return", "TranRowID: " + (_tranRowID ?? 0),
                                                    "O", "RollsMary", "", 0, _tranDtlRowID ?? 0, "C", "", ref _errCode, ref _msg);
                                }
                            }
                        }

                        //_info.Add_ApiLog(99, "ProcessTelebetTran", "Return", "TranRowID: " + _tranRowID + " TranDtlRowID: " + _tranDtlRowID ?? 0 + " RespModel: " + (_v2RespModel != null ? "Not null" : "Null"),
                        //                "O", "RollsMary", "", 0, _tranDtlRowID ?? 0, "C", "", ref _errCode, ref _msg);

                        if (_telebetTranDtl != null) {
                            if (!string.IsNullOrEmpty(_telebetTranDtl.wHoldRefNo))
                                _info.CallPreFundInUpdate(_telebetTranDtl.RowID, _telebetTranDtl.wAmount, ref _telebetTranDtl);
                        }
                    }
                }//End pIsEastBetNewFlow N

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
                //_info.Add_ErrorLog(99, 99, "ProcessTelebetTran", _rp.msg + _ex.StackTrace);
                _info.Add_ErrorLog(99, 99, "ProcessTelebetTran", _rp.msg + " RespModel: " + (_v2RespModel != null ? ("Not null" + " SessionId: " + _v2RespModel.memberSessionId + " errCd: " + _v2RespModel.errCd) : "Null")
                    + " TelebetTranDtl: " + (_telebetTranDtl != null ? "Not null" : "Null") + " " + _ex.StackTrace);
            }

            return _rp;
        }

        public SetProcessTelebetRollingSettleRp SetProcessTelebetRollingSettle(SetProcessTelebetRollingSettleRt pRt) {
            SetProcessTelebetRollingSettleRp _rp = new SetProcessTelebetRollingSettleRp();
            string _msg = String.Empty;
            int? _errCode = -1;
            TelebetInfo _info = new TelebetInfo();

            try {
                _info.SetProcessTelebetRollingSettle(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetTelebetTranDtlRp SetProcessTelebetTranDtl(SetProcessTelebetTranDtlRt pRt) {
            SetTelebetTranDtlRp _rp = new SetTelebetTranDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                if (pRt.pIsEastBetNewFlow == "Y") {
                    _info.SetProcessTelebetTranDtl(pRt, ref _errCode, ref _msg);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                    if (_rp.msg == "OK") {
                        GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                        _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.wTelebetTranRid, pCompNo = 0, pCustomerRID = 0, pCageCodeIn = "" }, ref _msg);
                        _tranLstRp.wLst.FirstOrDefault().wSysStage = "202";

                        _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);
                    }
                } else {
                    SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
                    GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
                    _v2RespModel = _info.CallPreFundInUpdate(pRt.pData.RowID, pRt.pData.wAmount, ref _telebetTranDtl);
                    if (_v2RespModel.errCd == 0) {
                        _info.SetProcessTelebetTranDtl(pRt, ref _errCode, ref _msg);
                        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                        if (_rp.msg == "OK") {
                            GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                            _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.wTelebetTranRid, pCompNo = 0, pCustomerRID = 0, pCageCodeIn = "" }, ref _msg);
                            _tranLstRp.wLst.FirstOrDefault().wSysStage = "3";

                            _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);
                        }
                    } else {
                        _rp.msg = _v2RespModel.errMsg;
                    }
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public SCMv2APIRespModel CallPreFundInComplete(CallPreFundInCompleteRt pRt) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
            SCMv2APIRespModel _v2RespModelDtl = new SCMv2APIRespModel();
            string _msg = String.Empty;
            int? _errCode = -1;
            try {
                TelebetInfo _info = new TelebetInfo();
                GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
                _v2RespModel = _info.CallPreFundInComplete(pRt.pData, pRt.pTelebetTranDtlRid, pRt.pIsEastBetNewFlow, ref _telebetTranDtl);

                if (_v2RespModel.errCd == 0) {
                    GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                    _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.RowID }, ref _msg);
                    _tranLstRp.wLst.FirstOrDefault().wSessionID = _v2RespModel.memberSessionId ?? 0;
                    _tranLstRp.wLst.FirstOrDefault().wSysStage = pRt.pIsEastBetNewFlow == "Y" ? "203" : "3";

                    _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);

                    //if (!string.IsNullOrEmpty(_telebetTranDtl.wHoldRefNo))
                    //    _v2RespModelDtl = CallPreFundInUpdate(_telebetTranDtl.RowID, _telebetTranDtl.wAmount);
                }
                if (!string.IsNullOrEmpty(_telebetTranDtl.wHoldRefNo) && pRt.pIsEastBetNewFlow == "N")
                    _v2RespModelDtl = _info.CallPreFundInUpdate(_telebetTranDtl.RowID, _telebetTranDtl.wAmount, ref _telebetTranDtl);

                //update TelebetTran Dtl
                //_telebetTranDtl.wCustCurTableBal = _v2RespModel.custCurTableBal ?? 0;
                _telebetTranDtl.wAgentTotCustCurTableBal_HKD = _v2RespModel.agentTotCustCurTableBal_HKD ?? 0;
                _telebetTranDtl.wAgentTotCustCurTableBal_CNY = _v2RespModel.agentTotCustCurTableBal_CNY ?? 0;
                _telebetTranDtl.wAgentTotCustCurTableBal_PHP = _v2RespModel.agentTotCustCurTableBal_PHP ?? 0;
                _telebetTranDtl.wCustCurTableBal = _v2RespModel.custCurTableBal ?? 0;

                GetTelebetTranDtlResult _GetTelebetTranDtlResult = new GetTelebetTranDtlResult();
                _GetTelebetTranDtlResult = Utils.CastWithPropertyNames<GetTelebetTranDtlResult>(_telebetTranDtl);

                SetTelebetTranDtlRt _newTranDtlRt = new SetTelebetTranDtlRt();
                _newTranDtlRt.pData = _GetTelebetTranDtlResult;
                _info.SetTelebetTranDtl(_newTranDtlRt, ref _errCode, ref _msg);

            } catch (Exception _ex) {
                _v2RespModel.errMsg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _v2RespModel;
        }

        public SetPropsChipTranRp SetPropsChipTran(SetPropsChipTranRt pRt) {
            SetPropsChipTranRp _rp = new SetPropsChipTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.SetPropsChipTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }


        //public SetCustomerTelebetLogRp SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt) {
        //    SetCustomerTelebetLogRp _rp = new SetCustomerTelebetLogRp();
        //    string _msg = String.Empty;
        //    int? _errCode = -1;

        //    try {
        //        TelebetInfo _info = new TelebetInfo();
        //        _rp.wData = _info.SetCustomerTelebetLog(pRt, ref _errCode, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wData = -1;
        //    }

        //    return _rp;
        //}

        public SetCustomerTelebetLogRp SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            SetCustomerTelebetLogRp _rtn = new SetCustomerTelebetLogRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.pResult = _info.SetCustomerTelebetLog(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }


        public SetTelebetRollingRequestRp SetTelebetRollingRequest(SetTelebetRollingRequestRt pRt) {
            SetTelebetRollingRequestRp _rp = new SetTelebetRollingRequestRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.SetTelebetRollingRequest(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }




        public GetCustomer_ByRowID_TelebetRp GetCustomer_ByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCustomer_ByRowID_TelebetRp _rp = new GetCustomer_ByRowID_TelebetRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomer_ByRowID_Telebet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ActionTelebetMovementRp ActionTelebetMovement(ActionTelebetMovementRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            long? _rtnRequestRid = 0;
            long? _rtnSessionID = 0;
            ActionTelebetMovementRp _rtn = new ActionTelebetMovementRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.ActionTelebetMovement(pRt, ref _Code, ref _msg, ref _rtnRequestRid, ref _rtnSessionID);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public UpdateTelebetExtNoRp UpdateTelebetExtNo(UpdateTelebetExtNoRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            UpdateTelebetExtNoRp _rtn = new UpdateTelebetExtNoRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.UpdateTelebetExtNo(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public CallPreFundInRequestRp CallPreFundInRequest(CallPreFundInRequestRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            CallPreFundInRequestRp _rtn = new CallPreFundInRequestRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallPreFundInRequest(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public RejectReserveRollingRp RejectReserveRolling(RejectReserveRollingRt pRt) {
            long? _rtnCode = 0;
            string _msg = String.Empty;
            RejectReserveRollingRp _rtn = new RejectReserveRollingRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.RejectReserveRolling(pRt, ref _rtnCode, ref _msg);
                _rtn.pRtnCode = _rtnCode;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public WriteCustTelebetLogRp WriteCustTelebetLog(WriteCustTelebetLogRt pRt) {
            long? _rtnCode = 0;
            string _msg = String.Empty;
            WriteCustTelebetLogRp _rtn = new WriteCustTelebetLogRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.WriteCustTelebetLog(pRt, ref _rtnCode, ref _msg);
                _rtn.pRtnCode = _rtnCode;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetCustomerTelebetLog_TelebetRp GetCustomerTelebetLog_Telebet(GetCustomerTelebetLog_TelebetRt pRt) {
            GetCustomerTelebetLog_TelebetRp _rp = new GetCustomerTelebetLog_TelebetRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelebetLog_Telebet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCustomerTelebetReservation_TelebetRp GetCustomerTelebetReservation_Telebet(GetCustomerTelebetReservation_TelebetRt pRt) {
            GetCustomerTelebetReservation_TelebetRp _rp = new GetCustomerTelebetReservation_TelebetRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelebetReservation_Telebet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCustomerTelebetTran_TelebetRp GetCustomerTelebetTran_Telebet(GetCustomerTelebetTran_TelebetRt pRt) {
            GetCustomerTelebetTran_TelebetRp _rp = new GetCustomerTelebetTran_TelebetRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelebetTran_Telebet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCustomerTelebetBuyChipLogRp GetCustomerTelebetBuyChipLog(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCustomerTelebetBuyChipLogRp _rp = new GetCustomerTelebetBuyChipLogRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerTelebetBuyChipLog(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChkDuplicateCustomerRp GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt) {
            GetChkDuplicateCustomerRp _rp = new GetChkDuplicateCustomerRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wRecordCount = _info.GetChkDuplicateCustomer(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCheckAllCustomerRp GetCheckAllCustomer(GetCheckAllCustomerRt pRt) {
            GetCheckAllCustomerRp _rp = new GetCheckAllCustomerRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wRecordCount = _info.GetCheckAllCustomer(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetUsrSMSGroupSet_TelbRp GetUsrSMSGroupSet_Telb(GetUsrSMS_TelbRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetUsrSMSGroupSet_TelbRp();
            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.wLst = _info.GetUsrSMSGroupSet_Telb(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetUsrSMSTel_ByUser_TelbRp GetUsrSMSTel_ByUser_Telb(GetUsrSMS_TelbRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetUsrSMSTel_ByUser_TelbRp();
            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.wLst = _info.GetUsrSMSTel_ByUser_Telb(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetTelbCustCreditRp GetTelbCustCredit(GetTelbCustCreditRt pRt) {
            GetTelbCustCreditRp _rp = new GetTelbCustCreditRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wTelbAvailCredit = _info.GetTelbCustCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wTelbAvailCredit = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetCustomer(SetCustomerRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.ReturnRowID = _info.SetCustomer(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public GetCustomerChipTranByCustRidRp GetCustomerChipTranByCustRid(GetCustomerChipTranByCustRidRt pRt) {
            GetCustomerChipTranByCustRidRp _rp = new GetCustomerChipTranByCustRidRp();

            string _msg = String.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerChipTranByCustRid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCustomerChipTranByTypeRp GetCustomerChipTranByType(GetCustomerChipTranByTypeRt pRt) {
            GetCustomerChipTranByTypeRp _rp = new GetCustomerChipTranByTypeRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerChipTranByType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetCustomerChipTranByRowID_TelebetRp GetCustomerChipTranByRowID_Telebet(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCustomerChipTranByRowID_TelebetRp _rp = new GetCustomerChipTranByRowID_TelebetRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.GetCustomerChipTranByRowID_Telebet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetCustomerChipTranReturnRp GetCustomerChipTranReturn(GetCustomerChipTranReturnRt pRt) {
            GetCustomerChipTranReturnRp _rp = new GetCustomerChipTranReturnRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wRecordCount = _info.GetCustomerChipTranReturn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            UpdateTelbStatusRp _rtn = new UpdateTelbStatusRp();

            try {
                TelebetInfo _info = new TelebetInfo();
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

        public LockCustomerTelebetRequestRp LockCustomerTelebetRequest(LockCustomerTelebetRequestRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            LockCustomerTelebetRequestRp _rtn = new LockCustomerTelebetRequestRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.pResult = _info.LockCustomerTelebetRequest(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public CallFundInReadyFastStartRp CallFundInReadyFastStart(CallFundInReadyFastStartRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            CallFundInReadyFastStartRp _rtn = new CallFundInReadyFastStartRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallFundInReadyFastStart(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public CallPreFundInFastStartRp CallPreFundInFastStart(CallPreFundInFastStartRt pRt) {
            string _Code = String.Empty;
            string _msg = String.Empty;
            CallPreFundInFastStartRp _rtn = new CallPreFundInFastStartRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallPreFundInFastStart(pRt, ref _Code, ref _msg);
                _rtn.pRtnCode = _Code;
                _rtn.pErrMessage = _msg;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public ResponseModels.SetBaseRp SetCustomerChipTran(SetCustomerChipTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.ReturnRowID = _info.SetCustomerChipTran(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public SetCustomerChipMovementCentreRp SetCustomerChipMovementCentre(SetCustomerChipMovementCentreRt pRt) {
            long? _rtnRowID = 0;
            string _guid = String.Empty;
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetCustomerChipMovementCentreRp _rtn = new SetCustomerChipMovementCentreRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.wLst = _info.SetCustomerChipMovementCentre(pRt, ref _rtnRowID, ref _guid, ref _ErrCode, ref _msg);
                _rtn.pRtnRowID = _rtnRowID;
                _rtn.pGuid = _guid;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }

        public GetCustomerChipTranCurrAmtByCustRid_TelebetRp GetCustomerChipTranCurrAmtByCustRid_Telebet(GetCustomerChipTranCurrAmtByCustRid_TelebetRt pRt) {
            string _msg = String.Empty;
            GetCustomerChipTranCurrAmtByCustRid_TelebetRp _rtn = new GetCustomerChipTranCurrAmtByCustRid_TelebetRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.wLst = _info.GetCustomerChipTranCurrAmtByCustRid_Telebet(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }

        public GetCustomerChipsByCageRp GetCustomerChipsByCage(GetCustomerChipsByCageRt pRt) {
            GetCustomerChipsByCageRp _rp = new GetCustomerChipsByCageRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetCustomerChipsByCage(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranLst_TelebetRp GetTelebetTranLst_Telebet(GetTelebetTranLst_TelebetRt pRt) {
            GetTelebetTranLst_TelebetRp _rp = new GetTelebetTranLst_TelebetRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranLst_Telebet(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtlLst_TelebetRp GetTelebetTranDtlLst_Telebet(GetTelebetTranLst_TelebetRt pRt) {
            GetTelebetTranDtlLst_TelebetRp _rp = new GetTelebetTranDtlLst_TelebetRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtlLst_Telebet(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtlLst_ByRowIDRp GetTelebetTranDtlLst_ByRowID(GetTelebetTranDtlLst_ByRowIDRt pRt) {
            GetTelebetTranDtlLst_ByRowIDRp _rp = new GetTelebetTranDtlLst_ByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtlLst_ByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetExchangeRp SetTelebetExchange(SetTelebetExchangeRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _pGuid = "";
            SetTelebetExchangeRp _rtn = new SetTelebetExchangeRp();

            try {
                TelebetInfo _info = new TelebetInfo();
                _rtn.wLst = _info.SetTelebetExchange(pRt, ref _ErrCode, ref _msg, ref _pGuid);
                _rtn.ErrCode = _ErrCode;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wGuid = _pGuid;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }

        public SCMv2APIRespModel CallPreFundInUpdate(long pTelebetTranDtlRowID, decimal pAmount) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();

            string _msg = String.Empty;
            int? _errCode = -1;
            try {
                TelebetInfo _info = new TelebetInfo();
                GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
                GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                _v2RespModel = _info.CallPreFundInUpdate(pTelebetTranDtlRowID, pAmount, ref _telebetTranDtl);
                if (_v2RespModel.errCd == 0 && !string.IsNullOrEmpty(_telebetTranDtl.wHoldRefNo)) {
                    _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = _telebetTranDtl.wTelebetTranRid, pCompNo = 0, pCustomerRID = 0, pCageCodeIn = "" }, ref _msg);
                    _tranLstRp.wLst.FirstOrDefault().wSysStage = "204";
                    _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);
                }

            } catch (Exception _ex) {
                _v2RespModel.errMsg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _v2RespModel;
        }

        public GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rp = new GetBPlayCommRp();
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetBPlayComm(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetFundOutRp SetTelebetFundOut(SetTelebetFundOutRt pRt) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
            int? _errCode = 0;
            string _msg = String.Empty;
            SetTelebetFundOutRp _rp = new SetTelebetFundOutRp();
            string _GUID = "";

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SetTelebetFundOut(pRt, ref _errCode, ref _msg, ref _GUID).ToList();
                if (_msg == "OK" && pRt.pTryRun == 'N') {
                    GetTelebetTranDtl_ByGuidResult _telebetTranDtl = new GetTelebetTranDtl_ByGuidResult();
                    _v2RespModel = _info.CallPreFundOutComplete(pRt.pSession, _GUID, ref _telebetTranDtl);
                    if (_v2RespModel.errCd == 0) {
                        _telebetTranDtl.wSysStatus = 'C';
                    } else {
                        _telebetTranDtl.wSysStatus = 'F';
                    }

                    _info.SetTelebetTranDtl_FundOut(new SetTelebetTranDtl_FundOutRt { bActionType = 'U', pData = _telebetTranDtl }, ref _errCode, ref _msg);
                }
                _rp.wGUID = _GUID;
                _rp.msg = _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SCMv2APIRespModel PreFundOutComplete(PreFundOutCompleteRt pRt) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
            int? _errCode = 0;
            string _msg = String.Empty;
            string _GUID = "";

            try {
                TelebetInfo _info = new TelebetInfo();
                if (pRt.pSessionID > 0 && !string.IsNullOrEmpty(pRt.pGuid)) {
                    GetTelebetTranDtl_ByGuidResult _telebetTranDtl = new GetTelebetTranDtl_ByGuidResult();
                    _v2RespModel = _info.CallPreFundOutComplete(pRt.pSessionID, pRt.pGuid, ref _telebetTranDtl);
                    if (_v2RespModel.errCd == 0) {
                        _telebetTranDtl.wSysStatus = 'C';
                        _info.SetTelebetTranDtl_FundOut(new SetTelebetTranDtl_FundOutRt { bActionType = 'U', pData = _telebetTranDtl }, ref _errCode, ref _msg);
                    }
                }
            } catch (Exception _ex) {
                _v2RespModel.errMsg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _v2RespModel;
        }

        public GetEasyBetGameHistBySessionIDRp GetEasyBetGameHistBySessionID(GetEasyBetGameHistBySessionIDRt pRt) {
            GetEasyBetGameHistBySessionIDRp _rp = new GetEasyBetGameHistBySessionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetEasyBetGameHistBySessionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetEasyBetGameRollingHistBySessionIDRp GetEasyBetGameRollingHistBySessionID(GetEasyBetGameRollingHistBySessionIDRt pRt) {
            GetEasyBetGameRollingHistBySessionIDRp _rp = new GetEasyBetGameRollingHistBySessionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetEasyBetGameRollingHistBySessionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetAgentWalletTranListRp GetTelebetAgentWalletTranList(GetTelebetAgentWalletTranListRt pRt) {
            GetTelebetAgentWalletTranListRp _rp = new GetTelebetAgentWalletTranListRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetAgentWalletTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rp = new GetTelebetAgentWalletTranByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetAgentWalletTranByRowID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt) {
            SetProcessTelebetAgentWalletTranRp _rp = new SetProcessTelebetAgentWalletTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.ReturnRowID = _info.SetProcessTelebetAgentWalletTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }

            return _rp;
        }

        public SetTelebetAgentWalletCashoutRp SetTelebetAgentWalletCashout(SetTelebetAgentWalletCashoutRt pRt) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
            int? _errCode = 0;
            string _msg = String.Empty;
            SetTelebetAgentWalletCashoutRp _rp = new SetTelebetAgentWalletCashoutRp();
            string _GUID = "";

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SetTelebetAgentWalletCashout(pRt, ref _errCode, ref _msg, ref _GUID).ToList();

                _rp.wGUID = _GUID;
                _rp.msg = _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetAgentWalletBalByAgentCodeInRp GetTelebetAgentWalletBalByAgentCodeIn(GetTelebetAgentWalletBalByAgentCodeInRt pRt) {
            GetTelebetAgentWalletBalByAgentCodeInRp _rp = new GetTelebetAgentWalletBalByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetAgentWalletBalByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetCustomerIDAmountInfoRp GetTelebetCustomerIDAmountInfo(GetTelebetCustomerIDAmountInfoRt pRt) {
            GetTelebetCustomerIDAmountInfoRp _rp = new GetTelebetCustomerIDAmountInfoRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetCustomerIDAmountInfo(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPitLocationRp GetPitLocation(GetPitLocationRt pRt) {
            GetPitLocationRp _rp = new GetPitLocationRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetPitLocation(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetRequestAccountLstRp GetTelebetRequestAccountLst(GetTelebetRequestAccountLstRt pRt) {
            GetTelebetRequestAccountLstRp _rp = new GetTelebetRequestAccountLstRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetRequestAccountLst(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetWalletTranListRp GetTelebetWalletTranList(GetTelebetWalletTranListRt pRt) {
            GetTelebetWalletTranListRp _rp = new GetTelebetWalletTranListRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetWalletTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetRollingSettleTranRp GetTelebetRollingSettleTran(GetTelebetRollingSettleTranRt pRt) {
            GetTelebetRollingSettleTranRp _rp = new GetTelebetRollingSettleTranRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetRollingSettleTran(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt) {
            GetTelebetWalletTranByRowIDRp _rp = new GetTelebetWalletTranByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetWalletTranByRowID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetWalletBalByAgentCodeInRp GetTelebetWalletBalByAgentCodeIn(GetTelebetWalletBalByAgentCodeInRt pRt) {
            GetTelebetWalletBalByAgentCodeInRp _rp = new GetTelebetWalletBalByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetWalletBalByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt) {
            SetProcessTelebetWalletTranRp _rp = new SetProcessTelebetWalletTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.ReturnRowID = _info.SetProcessTelebetWalletTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }

            return _rp;
        }

        public SetTelebetRequestAccountStatusRp SetTelebetRequestAccountStatus(SetTelebetRequestAccountStatusRt pRt) {
            SetTelebetRequestAccountStatusRp _rp = new SetTelebetRequestAccountStatusRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.SetTelebetRequestAccountStatus(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetTelebetWalletCashoutRp SetTelebetWalletCashout(SetTelebetWalletCashoutRt pRt) {
            int? _errCode = 0;
            string _msg = String.Empty;
            SetTelebetWalletCashoutRp _rp = new SetTelebetWalletCashoutRp();
            string _UUID = "";

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SetTelebetWalletCashout(pRt, ref _errCode, ref _msg, ref _UUID).ToList();

                _rp.wUUID = _UUID;
                _rp.msg = _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetWalletTranAmountInfoRp GetTelebetWalletTranAmountInfo(GetTelebetWalletTranAmountInfoRt pRt) {
            GetTelebetWalletTranAmountInfoRp _rp = new GetTelebetWalletTranAmountInfoRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetWalletTranAmountInfo(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rp = new GetDocumentByRefRidRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetDocumentByRefRid(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranFundInRequestRp GetTelebetTranFundInRequest(GetTelebetTranFundInRequestRt pRt) {
            GetTelebetTranFundInRequestRp _rp = new GetTelebetTranFundInRequestRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranFundInRequest(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CallFundInCompleteRp CallFundInComplete(CallFundInCompleteRt pRt) {
            CallFundInCompleteRp _rp = new CallFundInCompleteRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallFundInComplete(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public CallPropsChipCompleteRp CallPropsChipComplete(CallPropsChipCompleteRt pRt) {
            CallPropsChipCompleteRp _rp = new CallPropsChipCompleteRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallPropsChipComplete(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public CallRetryTelebetPropsChipApprovalCallOutCompleteRp CallRetryTelebetPropsChipApprovalCallOutComplete(CallRetryTelebetPropsChipApprovalCallOutCompleteRt pRt) {
            CallRetryTelebetPropsChipApprovalCallOutCompleteRp _rp = new CallRetryTelebetPropsChipApprovalCallOutCompleteRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallRetryTelebetPropsChipApprovalCallOutComplete(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetTranFundInRequestByRowIDRp GetTelebetTranFundInRequestByRowID(GetTelebetTranFundInRequestByRowIDRt pRt) {
            GetTelebetTranFundInRequestByRowIDRp _rp = new GetTelebetTranFundInRequestByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranFundInRequestByRowID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt) {
            GetTelebetPropsChipTranListByRowIDRp _rp = new GetTelebetPropsChipTranListByRowIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetPropsChipTranListByRowID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CallFundInRequestRp CallFundInRequest(CallFundInRequestRt pRt) {
            CallFundInRequestRp _rp = new CallFundInRequestRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.CallFundInRequest(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetTranPlayTypeInfoListRp GetTelebetTranPlayTypeInfoList(GetTelebetTranPlayTypeInfoListRt pRt) {
            GetTelebetTranPlayTypeInfoListRp _rp = new GetTelebetTranPlayTypeInfoListRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranPlayTypeInfoList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessTelebetTranPlayTypeInfoRp SetProcessTelebetTranPlayTypeInfo(SetProcessTelebetTranPlayTypeInfoRt pRt) {
            SetProcessTelebetTranPlayTypeInfoRp _rp = new SetProcessTelebetTranPlayTypeInfoRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.SetProcessTelebetTranPlayTypeInfo(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetTranListRp GetTelebetTranList(GetTelebetTranListRt pRt) {
            GetTelebetTranListRp _rp = new GetTelebetTranListRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetPropsChipTranListRp GetTelebetPropsChipTranList(GetTelebetPropsChipTranListRt pRt) {
            GetTelebetPropsChipTranListRp _rp = new GetTelebetPropsChipTranListRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetPropsChipTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetPropsChipTranListRequestRp GetTelebetPropsChipTranListRequest(GetTelebetPropsChipTranListRequestRt pRt) {
            GetTelebetPropsChipTranListRequestRp _rp = new GetTelebetPropsChipTranListRequestRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetPropsChipTranListRequest(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtlLst_ByAdmissionIDRp GetTelebetTranDtlLst_ByAdmissionID(GetTelebetTranDtlLst_ByAdmissionIDRt pRt) {
            GetTelebetTranDtlLst_ByAdmissionIDRp _rp = new GetTelebetTranDtlLst_ByAdmissionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtlLst_ByAdmissionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetTelebetTranList_ByAdmissionIDRp GetTelebetTranList_ByAdmissionID(GetTelebetTranList_ByAdmissionIDRt pRt) {
            GetTelebetTranList_ByAdmissionIDRp _rp = new GetTelebetTranList_ByAdmissionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranList_ByAdmissionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessTelebetAdjustRollingRp SetProcessTelebetAdjustRolling(SetProcessTelebetAdjustRollingRt pRt) {
            SetProcessTelebetAdjustRollingRp _rp = new SetProcessTelebetAdjustRollingRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.SetProcessTelebetAdjustRolling(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SendTelebetSMSRp SendTelebetSMS(SendTelebetSMSRt pRt) {
            SendTelebetSMSRp _rp = new SendTelebetSMSRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.SendTelebetSMS(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SCMv3_ActionTelebetExchangeRp SCMv3_ActionTelebetExchange(SCMv3_ActionTelebetExchangeRt pRt) {
            SCMv3_ActionTelebetExchangeRp _rp = new SCMv3_ActionTelebetExchangeRp();

            int? _errCode = 0;
            string _msg = string.Empty;
            string _guid = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SCMv3_ActionTelebetExchange(pRt, ref _errCode, ref _msg, ref _guid);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
                _rp.pErrMessage = _msg;
                _rp.pGuid = _guid;
                if ((_errCode ?? 0) != 0) {
                    _rp.pRtnCode = _errCode.ToString();
                }


            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public MTB_ActionTelebetExchangeRp MTB_ActionTelebetExchange(MTB_ActionTelebetExchangeRt pRt) {
            MTB_ActionTelebetExchangeRp _rp = new MTB_ActionTelebetExchangeRp();

            int? _errCode = 0;
            string _msg = string.Empty;
            string _guid = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.MTB_ActionTelebetExchange(pRt, ref _errCode, ref _msg, ref _guid);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
                _rp.pErrMessage = _msg;
                _rp.pGuid = _guid;
                if ((_errCode ?? 0) != 0) {
                    _rp.pRtnCode = _errCode.ToString();
                }


            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetTelebetTranDtlTransferAllTranRp GetTelebetTranDtlTransferAllTran(GetTelebetTranDtlTransferAllTranRt pRt) {
            GetTelebetTranDtlTransferAllTranRp _rp = new GetTelebetTranDtlTransferAllTranRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranDtlTransferAllTran(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetGameHistByAdmissionIDRp GetTelebetGameHistByAdmissionID(GetTelebetGameHistByAdmissionIDRt pRt) {
            GetTelebetGameHistByAdmissionIDRp _rp = new GetTelebetGameHistByAdmissionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetGameHistByAdmissionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeleBetGameRollingHistByAdmissionIDRp GetTeleBetGameRollingHistByAdmissionID(GetTeleBetGameRollingHistByAdmissionIDRt pRt) {
            GetTeleBetGameRollingHistByAdmissionIDRp _rp = new GetTeleBetGameRollingHistByAdmissionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTeleBetGameRollingHistByAdmissionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SCMv3_SetTelebetTranDtlRp SCMv3_SetTelebetTranDtl(SCMv3_SetTelebetTranDtlRt pRt) {
            SCMv3_SetTelebetTranDtlRp _rp = new SCMv3_SetTelebetTranDtlRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.SCMv3_SetTelebetTranDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetTelbCustAvailCreditRp GetTelbCustAvailCredit(GetTelbCustAvailCreditRt pRt) {
            GetTelbCustAvailCreditRp _rp = new GetTelbCustAvailCreditRp();
            string _msg = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wTelbAvailCredit = _info.GetTelbCustAvailCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wTelbAvailCredit = 0;
            }
            return _rp;
        }

        public GetTelebetTranCheckOutByAdmissionIDRp GetTelebetTranCheckOutByAdmissionID(GetTelebetTranCheckOutByAdmissionIDRt pRt) {
            GetTelebetTranCheckOutByAdmissionIDRp _rp = new GetTelebetTranCheckOutByAdmissionIDRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetTranCheckOutByAdmissionID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetAgentRatioAmountLstRp GetTelebetAgentRatioAmountLst(GetTelebetAgentRatioAmountLstRt pRt) {
            GetTelebetAgentRatioAmountLstRp _rp = new GetTelebetAgentRatioAmountLstRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetAgentRatioAmountLst(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public RetryTeleBetApprovalFundInCompleteRp RetryTeleBetApprovalFundInComplete(RetryTeleBetApprovalFundInCompleteRt pRt) {
            RetryTeleBetApprovalFundInCompleteRp _rp = new RetryTeleBetApprovalFundInCompleteRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                TelebetInfo _info = new TelebetInfo();
                _info.RetryTeleBetApprovalFundInComplete(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SCMv3_ActionExtGrpConfirmRp SCMv3_ActionExtGrpConfirm(SCMv3_ActionExtGrpConfirmRt pRt) {
            SCMv3_ActionExtGrpConfirmRp _rp = new SCMv3_ActionExtGrpConfirmRp();

            int? _errCode = 0;
            string _msg = string.Empty;
            string _UUID = string.Empty;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SCMv3_ActionExtGrpConfirm(pRt, ref _errCode, ref _msg, ref _UUID);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
                _rp.pUUID = _UUID;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetTelebetTranDtlExtRp SetTelebetTranDtlExt(SetTelebetTranDtlExtRt pRt) {
            SetTelebetTranDtlExtRp _rp = new SetTelebetTranDtlExtRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wData = _info.SetTelebetTranDtlExt(pRt, ref _errCode, ref _msg);

                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
                //MTB Version Confirm FUND_IN_REQUEST
                // _info.SetMTBAPlayFundIn(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }


        public SetMTBActionWalletFundInRp SetMTBActionWalletFundIn(SetMTBActionWalletFundInRt pRt) {
            SetMTBActionWalletFundInRp _rp = new SetMTBActionWalletFundInRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                TelebetInfo _info = new TelebetInfo();

                //MTB Version Confirm FUND_IN_REQUEST
                _info.SetMTBActionWalletFundIn(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }


        public GetTelebetCommSetRp GetTelebetCommSet(GetTelebetCommSetRt pRt) {
            GetTelebetCommSetRp _rp = new GetTelebetCommSetRp();

            string _msg = String.Empty;

            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetCommSet(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetCommSetRp SetTelebetCommSet(SetTelebetCommSetRt pRt) {
            SetTelebetCommSetRp _rp = new SetTelebetCommSetRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.SetTelebetCommSet(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetTelebetCompanySiteListRp GetTelebetCompanySiteList(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetTelebetCompanySiteListRp _rp = new GetTelebetCompanySiteListRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetCompanySiteList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetTelebetCompSetOptLstRp GetTelebetCompSetOptLst(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetTelebetCompSetOptLstRp _rp = new GetTelebetCompSetOptLstRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetTelebetCompSetOptLst(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetMarkerListForOrderingRp GetMarkerListForOrdering(GetMarkerListForOrderingRt pRt) {
            GetMarkerListForOrderingRp _rp = new GetMarkerListForOrderingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                TelebetInfo _info = new TelebetInfo();
                _rp.wLst = _info.GetMarkerListForOrdering(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }


    }

}
