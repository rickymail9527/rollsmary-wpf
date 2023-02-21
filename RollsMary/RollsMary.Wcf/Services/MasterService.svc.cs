using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Data.Infos.Master;
using RollsMary.Data.RequestModels.Master;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Master;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "MasterService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select MasterService.svc or MasterService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class MasterService : IMasterService {

        #region "mRole  --- 角色權限管理"

        public GetRoleLstRp GetRoleLst(GetRoleRt rt) {
            GetRoleLstRp _rp = new GetRoleLstRp();
            try {
                // AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                // UserRoleInfo _info = new UserRoleInfo();
                MasterInfo _info = new MasterInfo();
                List<GetRoleListResult> _value = _info.GetRoleLst(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.wLst = _value;
                if (_value != null) {
                    _rp.wRecordCount = _value.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                }
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.wLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetRoleLst", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.wLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetRoleLst", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRoleList_ByCompNoRp GetRoleList_ByCompNo(Data.RequestModels.Core.GetRoleList_ByCompNoRt pRt) {
            GetRoleList_ByCompNoRp _rp = new GetRoleList_ByCompNoRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoleList_ByCompNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFunction_ByFunctionCdRp GetFunction_ByFunctionCd(GetFunction_ByFunctionCdRt pRt) {
            GetFunction_ByFunctionCdRp _rp = new GetFunction_ByFunctionCdRp();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetFunction_ByFunctionCd(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetRole(SetRoleRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetRole(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public ResponseModels.SetBaseRp SetFunction(SetFunctionRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetFunction(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public GetRole_ByRowIDRp GetRole_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetRole_ByRowIDRp _rp = new GetRole_ByRowIDRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRole_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRoleFunctionList_ByFunctionCdRp GetRoleFunctionList_ByFunctionCd(GetRoleFunctionList_ByFunctionCdRt pRt) {
            GetRoleFunctionList_ByFunctionCdRp _rp = new GetRoleFunctionList_ByFunctionCdRp();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoleFunctionList_ByFunctionCd(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRoleFunctionList_ByRoleCdRp GetRoleFunctionList_ByRoleCd(GetRoleFunctionList_ByRoleCdRt pRt) {
            GetRoleFunctionList_ByRoleCdRp _rp = new GetRoleFunctionList_ByRoleCdRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetRoleFunctionList_ByRoleCd(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFunction_RefNumByRoleRp GetFunction_RefNumByRole(GetFunction_RefNumByRoleRt pRt) {
            GetFunction_RefNumByRoleRp _rp = new GetFunction_RefNumByRoleRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetFunction_RefNumByRole(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFunctionAction_RefNumByRoleRp GetFunctionAction_RefNumByRole(GetFunctionAction_RefNumByRoleRt pRt) {
            GetFunctionAction_RefNumByRoleRp _rp = new GetFunctionAction_RefNumByRoleRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetFunctionAction_RefNumByRole(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetRoleFunction_ByListModel(SetRoleFunction_ByListModelRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _info.SetRoleFunction_ByListModel(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetRoleFunction_ByList(SetRoleFunction_ByListRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetRoleFunction_ByList(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public ResponseModels.SetBaseRp CloneRoleAndRoleProg(CloneRoleAndRoleProgRt pRt) {
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.CloneRoleAndRoleProg(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MasterService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }


        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MasterService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MasterService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }



        #endregion "mRole  --- 角色權限管理"

        #region "mUsr  --- 用戶管理"

        public GetUserLstRp GetUserLst(UserListRt rt) {
            GetUserLstRp _rp = new GetUserLstRp();
            try {
                //AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                MasterInfo _info = new MasterInfo();
                List<GetUsrListResult> _value = _info.GetUserLst(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (_value != null) {
                    _rp.wRecordCount = _value.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                }
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserLst", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserLst", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetUsr_ByRowIDRp _rp = new GetUsr_ByRowIDRp();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetUsr_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetUserRp GetUser(GetUserRt pRt) {
            GetUserRp _rp = new GetUserRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetUsr(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrCheck_ADAccountRp GetUsrCheck_ADAccount(GetUsrCheck_ADAccountRt pRt) {
            GetUsrCheck_ADAccountRp _rp = new GetUsrCheck_ADAccountRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetUsrCheck_ADAccount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public SetUsrRp SetUsr(SetUsrRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _actionCode = string.Empty;
            bool _isGenActionCode = false;
            SetUsrRp _rtn = new SetUsrRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetUsr(pRt, ref _ErrCode, ref _msg, ref _actionCode, ref _isGenActionCode);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.IsGenActionCode = _isGenActionCode;
                if (_isGenActionCode) {
                    _rtn.NewActionCode = _actionCode;
                }
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        //public ActionCodeRp CreateUpdUser(CreateUsrRt rt) {
        //    ActionCodeRp _rp = new ActionCodeRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        long? pNowRow = 0;
        //        string _actionCode = string.Empty;
        //        UserRoleInfo _info = new UserRoleInfo();
        //        int _return = _info.CreateUpdUser(rt.pUsr, rt.bDelayTime, ref _msg, ref _actionCode, ref pNowRow);
        //        _rp.RowID = pNowRow ?? 0;
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //        _rp.NewActionCode = _actionCode;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public CheckBoolRp CheckPwdExpiryDate(OnlyBaseRt rt) {
        //    CheckBoolRp _rp = new CheckBoolRp();
        //    try {
        //        string _msg = string.Empty;
        //        UserRoleInfo _info = new UserRoleInfo();
        //        bool bSucc = _info.CheckPwdExpiryDate(rt, ref _msg);
        //        _rp.mIsTrue = bSucc;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckPwdExpiryDate", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckPwdExpiryDate", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public GetUserRp GetUserByUsrId(OnlyBaseRt rt) {
        //    GetUserRp _rp = new GetUserRp();
        //    try {
        //        string _msg = string.Empty;
        //        UserRoleInfo _info = new UserRoleInfo();
        //        var user = _info.GetUserByUsrId(rt, ref _msg);
        //        _rp.msg = _msg;
        //        _rp.User = user;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserByUsrId", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserByUsrId", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public ActionCodeRp UpdExpiryPwd(UpdExpiryDateRt rt) {
        //    ActionCodeRp _rp = new ActionCodeRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        string _actionCode = string.Empty;
        //        UserRoleInfo _info = new UserRoleInfo();
        //        int _return = _info.UpdExpiryPwd(rt, ref _msg, ref _actionCode);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //        _rp.NewActionCode = _actionCode;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public OnlyMsgRp CheckBidPassword(CheckBidPasswordRt rt) {
        //    OnlyMsgRp _rp = new OnlyMsgRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        //string _msg = String.Empty;
        //        //var _success = false;
        //        //AgentInfo _info = new AgentInfo();
        //        //var _agent = _info.GetMAgentByCodeIn(rt.pAgentCodeIn, ref _msg);
        //        //if (_agent!=null) {
        //        //    _success = _agent.wOperateBidPwd == rt.pOperateCompPwd;
        //        //}
        //        //_rp.msg = _success ? ResultMsg.OK.ToString() : ResultMsg.err_SYSTEM_ERROR.ToString();
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckBidPassword", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckBidPassword", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        #endregion "mUsr  --- 用戶管理"

        public GetCurrencyRateRp GetCurrencyRate(GetCurrencyRateRt pRt) {
            GetCurrencyRateRp _rp = new GetCurrencyRateRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCurrencyRate(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCurrencyRateRp SetCurrencyRate(SetCurrencyRateRt pRt) {
            SetCurrencyRateRp _rp = new SetCurrencyRateRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.SetCurrencyRate(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        #region Company Lst

        public GetCompanyRp GetCompany(GetCompanyRt pRt) {
            GetCompanyRp _rp = new GetCompanyRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCompany(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompany_ByRowIDRp GetCompany_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCompany_ByRowIDRp _rp = new GetCompany_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCompany_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetCompany(SetCompanyRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetmCompany(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        #endregion Company Lst

        #region InterestRate Lst

        public GetInterestRateLstRp GetInterestRateLst(GetInterestRateRt pRt) {
            GetInterestRateLstRp _rp = new GetInterestRateLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.mLst = _info.GetInterestRateLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetInterestRate_ByRowIDRp GetInterestRate_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetInterestRate_ByRowIDRp _rp = new GetInterestRate_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetInterestRate_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetInterestRate(SetInterestRateRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetInterestRate(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        #endregion InterestRate Lst

        public GetCurrencyRp GetCurrency(GetCurrencyRt pRt) {
            GetCurrencyRp _rp = new GetCurrencyRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.mLst = _info.GetCurrency(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        #region Agent Category Lst
        public GetAgentCategoryLstRp GetAgentCategoryLst(GetAgentCategoryLstRt pRt) {
            GetAgentCategoryLstRp _rp = new GetAgentCategoryLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAgentCategoryLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCategory_ByRowIDRp GetAgentCategory_ByRowID(GetAgentCategory_ByRowIDRt pRt) {
            GetAgentCategory_ByRowIDRp _rp = new GetAgentCategory_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.GetAgentCategory_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentCategory(SetAgentCategoryRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetAgentCategory(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        #endregion Agent Category Lst

        #region Device Lst

        public GetDeviceListRp GetDeviceList(GetDeviceListRt pRt) {
            GetDeviceListRp _rp = new GetDeviceListRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDeviceList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDevice_ByRowIDRp GetDevice_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetDevice_ByRowIDRp _rp = new GetDevice_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDevice_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetDevice(SetDeviceRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetDevice(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        #endregion Device Lst

        #region ShiftAuth

        public GetShiftAuthLstRp GetShiftAuthLst(GetShiftAuthLstRt pRt) {
            GetShiftAuthLstRp _rp = new GetShiftAuthLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftAuthLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetShiftAuth_RowIDRp GetShiftAuth_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetShiftAuth_RowIDRp _rp = new GetShiftAuth_RowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftAuth_RowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion ShiftAuth

        public GetMUserRp GetMUser(GetMUserRt pRt) {
            GetMUserRp _rp = new GetMUserRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetMUser(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetShiftAuthMUserRp GetShiftAuthMUser(GetShiftAuthMUserRt pRt) {
            GetShiftAuthMUserRp _rp = new GetShiftAuthMUserRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftAuthMUser(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetShiftAuth(SetShiftAuthRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetShiftAuth(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetFunctionByRootRp GetFunctionByRoot(Data.RequestModels.OnlyBaseRt pRt) {
            GetFunctionByRootRp _rp = new GetFunctionByRootRp();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetFunctionByRoot(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetAuthorSource(SetAuthorSourceRt pRt) {
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _info.SetAuthorSource(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetDocumentLstRp GetDocumentLst(GetDocumentLstRt pRt) {
            GetDocumentLstRp _rtn = new GetDocumentLstRp();
            string pMsg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetDocumentLst(pRt, ref pMsg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = pMsg;
            } catch (Exception _ex) {
                _rtn.wLst = null;
                _rtn.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rtn;
        }

        public GetDocumentByIdRp GetDocumentById(Data.RequestModels.GetByRowIdRt pRt) {
            GetDocumentByIdRp _rtn = new GetDocumentByIdRp();
            string pMsg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetDocumentById(pRt, ref pMsg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = pMsg;
            } catch (Exception _ex) {
                _rtn.wLst = null;
                _rtn.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rtn;
        }

        public ResponseModels.SetBaseRp SetDocument(SetDocumentRt pRt) {
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _info.SetDocument(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetUsrSMSTel_ByCompNo_ManageRp GetUsrSMSTel_ByCompNo_Manage(GetUsrSMSTel_ByCompNo_ManageRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetUsrSMSTel_ByCompNo_ManageRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetUsrSMSTel_ByCompNo_Manage(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public string SetUsrSMSTel(SetUsrSMSTelRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.msg = _info.SetUsrSMSTel(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _msg;
        }

        public GetCompVIPMembershipClubRp GetCompVIPMembershipClub(GetCompVIPMembershipClubRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetCompVIPMembershipClubRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetCompVIPMembershipClub(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public string SetCompVIPMembershipClub(SetCompVIPMembershipClubRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.msg = _info.SetCompVIPMembershipClub(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _msg;
        }

        //public SetQueProcsRp SetQueProcs(SetQueProcsRt pRt) {
        //    SetQueProcsRp _rp = new SetQueProcsRp();
        //    string _msg = String.Empty;
        //    int? _errCode = -1;

        //    try {
        //        MasterInfo _info = new MasterInfo();
        //        _rp.wData = _info.SetQueProcs(pRt, ref _errCode, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        #region SysTable
        public GetSysTableLstRp GetSysTableLst(GetSysTableLstRt pRt) {
            GetSysTableLstRp _rp = new GetSysTableLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetSysTableLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetSysTable(SetSysTableRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetSysTable(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            return _rtn;
        }

        public GetSysTableEditRp GetSysTable_ByItemCode(GetSysTable_ByItemCode_EditRt pRt) {
            string _msg = String.Empty;
            GetSysTableEditRp _rtn = new GetSysTableEditRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetSysTable_ByItemCode(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }
        #endregion

        #region Department
        public GetDepartmentLstRp GetDepartmentLst(GetDepartmentLstRt pRt) {
            GetDepartmentLstRp _rp = new GetDepartmentLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDepartmentLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDepartment_ByRowIDRp GetDepartment_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetDepartment_ByRowIDRp _rp = new GetDepartment_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.GetDepartment_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public string SetDepartment(SetDepartmentRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetDepartment(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }
        #endregion Department

        #region ShiftUser
        public GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt) {
            GetShiftUserLstRp _rp = new GetShiftUserLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftUserLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMUser_ByDeptRp GetMUser_ByDept(GetMUser_ByDeptRt pRt) {
            GetMUser_ByDeptRp _rp = new GetMUser_ByDeptRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetMUser_ByDept(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetShiftUser(SetShiftUserRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                MasterInfo _info = new MasterInfo();
                _rtn.ReturnRowID = _info.SetShiftUser(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetShiftUser_RowIDRp GetShiftUser_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetShiftUser_RowIDRp _rp = new GetShiftUser_RowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetShiftUser_RowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion ShiftUser

        #region CompWinLossComp
        public GetCompWinLossCompLstRp GetCompWinLossCompLst(GetCompWinLossCompLstRt pRt) {
            GetCompWinLossCompLstRp _rp = new GetCompWinLossCompLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCompWinLossCompLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompWinLossComp_ByRowIDRp GetCompWinLossComp_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCompWinLossComp_ByRowIDRp _rp = new GetCompWinLossComp_ByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.GetCompWinLossComp_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public string SetCompWinLossComp(SetCompWinLossCompRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetCompWinLossComp(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }
        #endregion CompWinLossComp

        #region 部門組別管理

        public GetDepartmentRp GetDepartment() {
            GetDepartmentRp _rp = new GetDepartmentRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetDepartment(ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamListRp GetTeamList(GetTeamListRt rt) {
            GetTeamListRp _rp = new GetTeamListRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamList(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamMemberListRp GetTeamMembers(GetTeamMemberListRt pRt) {
            GetTeamMemberListRp _rp = new GetTeamMemberListRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamMemberList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetNonTeamMemberListRp GetNonTeamMembers(GetNonTeamMemberListRt pRt) {
            GetNonTeamMemberListRp _rp = new GetNonTeamMemberListRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetNonTeamMemberList(pRt, ref _msg).ToList();
                //_rp.wRecordCount = _rp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTeamRp SetTeam(SetTeamRt pRt, ActionType type) {
            SetTeamRp _rp = new SetTeamRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTeam(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetTeamTargetSetRp SetTeamTargetSet(SetTeamTargetSetRt pRt) {
            SetTeamTargetSetRp _rp = new SetTeamTargetSetRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTeamTargetSet(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetTeamTargetSetRp GetTeamTargetSet(GetTeamTargetSetRt pRt) {
            GetTeamTargetSetRp _rp = new GetTeamTargetSetRp();

            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamTargetSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Gift

        public GetGiftRp GetGift(GetGiftRt pRt) {
            GetGiftRp _rp = new GetGiftRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetGift(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetGift(SetGiftRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetGift(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        #endregion

        #region EMI

        public CreateCardResponseModel GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt) {
            //string _rtn = string.Empty;
            CreateCardResponseModel _resObj = new CreateCardResponseModel();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _resObj = _info.GetBTM_Api_CreateCard(pRt, ref _msg);
                //_resObj = JsonConvert.DeserializeObject<GetBTM_Api_EmptyCardRp>(_rtn);
                //if (_resObj.ResponseCode.Contains("1"))
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _resObj;
        }

        public CardTransferResponseModel GetBTM_Api_CardTransfer(GetBTM_Api_CardTransferRt pRt) {
            //string _rtn = string.Empty;
            CardTransferResponseModel _resObj = new CardTransferResponseModel();
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _resObj = _info.GetBTM_Api_CardTransfer(pRt, ref _msg);
                //_resObj = JsonConvert.DeserializeObject<GetBTM_Api_EmptyCardRp>(_rtn);
                //if (_resObj.ResponseCode.Contains("1"))
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _resObj;
        }

        public GetOperateLocationGrpLstRp GetOperateLocationGrpLst(GetOperateLocationGrpLstRt pRt) {
            GetOperateLocationGrpLstRp _rp = new GetOperateLocationGrpLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetOperateLocationGrpLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        public GetSpecialSMSSetLstRp GetSpecialSMSSetLst(GetSpecialSMSSetLstRt pRt) {
            GetSpecialSMSSetLstRp _rp = new GetSpecialSMSSetLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetSpecialSMSSetLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSpecialSMSWorkLstRp GetSpecialSMSWorkLst(GetSpecialSMSWorkLstRt pRt) {
            GetSpecialSMSWorkLstRp _rp = new GetSpecialSMSWorkLstRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetSpecialSMSWorkLst(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetSpecialSMSRp SetSpecialSMS(SetSpecialSMSRt pRt) {
            SetSpecialSMSRp _rp = new SetSpecialSMSRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetSpecialSMS(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrSMSTel_BySMSGrpRp GetUsrSMSTel_BySMSGrp(GetUsrSMSTel_BySMSGrpRt pRt) {
            GetUsrSMSTel_BySMSGrpRp _rp = new GetUsrSMSTel_BySMSGrpRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetUsrSMSTel_BySMSGrp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamLst_ByUsrRp GetTeamLst_ByUsr(GetTeamLst_ByUsrRt pRt) {
            GetTeamLst_ByUsrRp _rp = new GetTeamLst_ByUsrRp();
            string _msg = string.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamLst_ByUsr(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamMemberLst_ByUsrRp GetTeamMemberLst_ByUsr(GetTeamMemberLst_ByUsrRt pRt) {
            GetTeamMemberLst_ByUsrRp _rp = new GetTeamMemberLst_ByUsrRp();
            string _msg = string.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamMemberLst_ByUsr(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTeamMember_ByUsrRp SetTeamMember_ByUsr(SetTeamMember_ByUsrRt pRt) {
            SetTeamMember_ByUsrRp _rp = new SetTeamMember_ByUsrRp();
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetTeamMember_ByUsr(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentCategoryLst_ByAgentCodeInRp GetAgentCategoryLst_ByAgentCodeIn(GetAgentCategoryLst_ByAgentCodeInRt pRt) {
            GetAgentCategoryLst_ByAgentCodeInRp _rp = new GetAgentCategoryLst_ByAgentCodeInRp();
            string _msg = string.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetAgentCategoryLst_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }





        public GetCompanyPublicIPRp GetCompanyPublicIP(GetCompanyPublicIPRt pRt) {
            GetCompanyPublicIPRp _rp = new GetCompanyPublicIPRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.GetCompanyPublicIPLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wData.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public SetCompanyPublicIPRp SetCompanyPublicIP(SetCompanyPublicIPRt pRt) {
            SetCompanyPublicIPRp _rp = new SetCompanyPublicIPRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetCompanyPublicIPLst(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCompanyCoverageRp GetCompanyCoverage(GetCompanyCoverageRt pRt) {
            GetCompanyCoverageRp _rp = new GetCompanyCoverageRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCompanyCoverage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCompanyCoverageRp SetCompanyCoverage(SetCompanyCoverageRt pRt) {
            SetCompanyCoverageRp _rp = new SetCompanyCoverageRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.SetCompanyCoverage(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCompanyCoverageLstRp GetCompanyCoverageLst(GetCompanyCoverageLstRt pRt) {
            GetCompanyCoverageLstRp _rtn = new GetCompanyCoverageLstRp();
            string pMsg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wLst = _info.GetCompanyCoverageLst(pRt, ref pMsg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = pMsg;
            } catch (Exception _ex) {
                _rtn.wLst = null;
                _rtn.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rtn;
        }
        public SetCurrencyRateBatchRp SetCurrencyRateBatch(SetCurrencyRateBatchRt pRt) {
            SetCurrencyRateBatchRp _rp = new SetCurrencyRateBatchRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.SetCurrencyRateBatch(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }
            return _rp;
        }

        public GetSMSRecoveryRp GetSMSRecovery(GetSMSRecoveryRt pRt) {
            GetSMSRecoveryRp _rp = new GetSMSRecoveryRp();
            string _msg = string.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetSMSRecovery(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region 場館GPS
        public GetCompanyGPSLstRp GetCompanyGPSLst(GetCompanyGPSLstRt pRt) {
            GetCompanyGPSLstRp _rp = new GetCompanyGPSLstRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetCompanyGPSLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        public GetRollingCentreSpecialSetLstRp GetRollingCentreSpecialSetLst(GetRollingCentreSpecialSetLstRt pRt) {
            GetRollingCentreSpecialSetLstRp _rp = new GetRollingCentreSpecialSetLstRp();
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.getRollingCentreSpecialSet(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetProcessRollingCentreSpecialSetRp SetProcessRollingCentreSpecialSet(SetProcessRollingCentreSpecialSetRt pRt) {
            SetProcessRollingCentreSpecialSetRp _rtn = new SetProcessRollingCentreSpecialSetRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wResult = _info.setProcessRollingCentreSpecialSet(pRt, ref _errCode, ref _msg).FirstOrDefault();
                _rtn.msg = _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetEditableLookUpItemTypesRp GetEditableLookUpItemTypes() {
            GetEditableLookUpItemTypesRp _rp = new GetEditableLookUpItemTypesRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetEditableLookUpItemTypes(ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetEditableLookUpItemRp GetEditableLookUpItem(GetEditableLookUpItemRt pRt) {
            GetEditableLookUpItemRp _rp = new GetEditableLookUpItemRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetEditableLookUpItem(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLookUpItemByRowIDRp GetLookUpItemByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetLookUpItemByRowIDRp _rp = new GetLookUpItemByRowIDRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wData = _info.GetLookUpItemByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public string SetLookUpItem(SetLookUpItemRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetLookUpItem(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }
        #region sunerp UsrSMSTel
        public GetTeamTelByRidRp GetTeamTelByRid(GetTeamTelByRidRt pRt) {
            GetTeamTelByRidRp _rp = new GetTeamTelByRidRp();
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetTeamTelByRid(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetUsrSMSTel1(SetUsrSMSTel1Rt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.msg = _info.SetUsrSMSTel1(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _msg;
        }
        #endregion

        public SetSunpplActionCodeFailLogRp SetSunpplActionCodeFailLog(SetSunpplActionCodeFailLogRt pRt) {
            SetSunpplActionCodeFailLogRp _rtn = new SetSunpplActionCodeFailLogRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn.wResult = _info.SetSunpplActionCodeFailLog(pRt, ref _errCode, ref _msg);
                _rtn.msg = _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public string SetAgentScInfo(SetAgentScInfoRt pRt) {
            int? _errCode = 0;
            string _msg = String.Empty;
            string _rtn;
            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetAgentScInfo(pRt, ref _errCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string GetLDAP(GetLDAPRt pRt) {
            string _msg = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _msg = _info.GetLDAP(pRt);
                _msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _msg;

        }


        #region ExcludeUser
        public GetExcludeUserRp GetExcludeUser(GetExcludeUserRt pRt) {
            GetExcludeUserRp _rp = new GetExcludeUserRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetExcludeUser(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public string SetExcludeUser(SetExcludeUserRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MasterInfo _info = new MasterInfo();
                _rtn = _info.SetExcludeUser(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetUserDeptRp GetUserDept(GetUserDeptRt pRt) {
            GetUserDeptRp _rp = new GetUserDeptRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                MasterInfo _info = new MasterInfo();
                _rp.wLst = _info.GetUserDept(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion Excludeuser

    }
}