using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Data.DataContext.CRMDataContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.Infos.Core;
using RollsMary.Data.RequestModels.Core;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.ResponseModels.Core;
using System;
using System.Collections.Generic;
using System.IO;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollsMaryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollsMaryService.svc or RollsMaryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public partial class CoreService : Interfaces.ICoreService {

        #region general functions

        public GetRoleFunctionListRp GetRoleFunctionList(GetRoleFunctionListRt pRt) {
            GetRoleFunctionListRp _rp = new GetRoleFunctionListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetRoleFunctionList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(GetRoleFunctionListRt pRt) {
            GetRoleFunctionList_OfflineRp _rp = new GetRoleFunctionList_OfflineRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetRoleFunctionList_Offline(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFunctionSortRp GetFunctionSort(GetFunctionSortRt pRt) {
            GetFunctionSortRp _rp = new GetFunctionSortRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetFunctionSort(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompShiftListRp GetCompShiftList(GetCompShiftListRt pRt) {
            GetCompShiftListRp _rp = new GetCompShiftListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCompShiftList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GetPlaceShiftListRp GetPlaceShiftList(GetPlaceShiftListRt pRt) {
        //    GetPlaceShiftListRp _rp = new GetPlaceShiftListRp();
        //    string _msg = String.Empty;

        //    try {
        //        CoreInfo _info = new CoreInfo();
        //        _rp.wLst = _info.GetPlaceShiftList(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        public SetSwitchCompShiftRp SetSwitchCompShift(SetSwitchCompShiftRt pRt) {
            SetSwitchCompShiftRp _rp = new SetSwitchCompShiftRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wData = _info.SetSwitchCompShift(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        //public GetCurrencyLstRp GetCurrencyLst(GetCurrencyLstRt pRt) {
        //    GetCurrencyLstRp _rp = new GetCurrencyLstRp();
        //    try {
        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        GeneralInfo _info = new GeneralInfo();
        //        List<spqCurrencyListResult> _value = _info.GetCurrencyLst(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCurrencyLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService__GetCurrencyLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        #endregion general functions

        public LoginRp UserLogin(UserLoginRt rt) {
            LoginRp _rp = new LoginRp();
            try {
                if (string.IsNullOrEmpty(rt.pUser) || (string.IsNullOrEmpty(rt.pPassword) && string.IsNullOrEmpty(rt.pDomain)))
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

                CoreInfo _info = new CoreInfo();
                string _msg = String.Empty;

                ProcessLoginResult _r = _info.ProcessLogin(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.ProcessLogin = _r;
                    //_rp.bUsrId = _r.bUsrId;
                    //_rp.bCageCodeIn = _r.bCageCodeIn;
                    //_rp.wCompNo = _r.wCompNo;
                    //_rp.bToken = _r.bToken;
                    //_rp.wLineGrp = _r.wLineGrp;
                    //_rp.wRoleCd = _r.wRoleCd;
                    //_rp.RowID = _r.RowID;
                    //_rp.wSysLang = _r.wSysLang;
                    //_rp.RptUrlToken = true;
                    //_rp.WebHostAddr = Util.GetWebConfigValue("ReportWebHostAddress", "http://202.175.82.219:89/");
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                return _rp;
            } catch (RequestException _re) {
                // P0: never SerializeObject entire UserLoginRt — pPassword / domain material must not hit logs
                string _exParam = FormatSafeUserLoginLogParam(rt);
                if (!string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = FormatSafeUserLoginLogParam(rt);
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        /// <summary>
        /// Safe correlation params for UserLogin error logs: user, company, flags only.
        /// Never include pPassword, pDomain, pDomainGuid, or full JSON of the request.
        /// </summary>
        internal static string FormatSafeUserLoginLogParam(UserLoginRt rt) {
            if (rt == null)
                return "@rt=null";
            return string.Format(
                "@pUser={0},@pCompNo={1},@hasPassword={2},@hasDomain={3}",
                rt.pUser ?? string.Empty,
                rt.pCompNo,
                !string.IsNullOrEmpty(rt.pPassword),
                !string.IsNullOrEmpty(rt.pDomain));
        }

        public GetUserRp GetUser(GetUserRt pRt) {
            GetUserRp _rp = new GetUserRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetUsr(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetQNDataRp SetQNData(SetQNDataRt pRt) {
            SetQNDataRp _rp = new SetQNDataRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                CoreInfo _info = new CoreInfo();
                _info.SetQNData(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
            }

            return _rp;
        }

        public SetDeviceIdentityMappingRp SetDeviceIdentityMapping(SetDeviceIdentityMappingRt pRt) {
            SetDeviceIdentityMappingRp _rp = new SetDeviceIdentityMappingRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                CoreInfo _info = new CoreInfo();
                _info.SetDeviceIdentityMapping(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
            }

            return _rp;
        }

        public GetAgentByCodeInRp GetAgentByCodeIn(Data.RequestModels.GetAgentByCodeInRt pRt) {
            GetAgentByCodeInRp _rp = new GetAgentByCodeInRp();
            try {
                CoreInfo _info = new CoreInfo();
                _rp.data = _info.GetAgentByCodeIn(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.data = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentByTelNoRp GetAgentByTelNo(GetAgentByTelNoRt pRt) {
            GetAgentByTelNoRp _rp = new GetAgentByTelNoRp();
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetAgentByTelNo(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCurrListRp GetCurrList(GetCurrListRt pRt) {
            GetCurrListRp _rp = new GetCurrListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCurrList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCurrListToCurrRp GetCurrListToCurr(GetCurrListRt pRt) {
            GetCurrListToCurrRp _rp = new GetCurrListToCurrRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCurrListToCurr(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.Core.GetCurrencyRp GetCurrency(GetCurrencyRt pRt) {
            ResponseModels.Core.GetCurrencyRp _rp = new ResponseModels.Core.GetCurrencyRp();
            string _msg = String.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCurrency(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipListRp GetChipList(GetChipListRt pRt) {
            GetChipListRp _rp = new GetChipListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetChip(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeviceIdentityMappingRp GetDeviceIdentityMapping(GetDeviceIdentityMappingRt pRt) {
            GetDeviceIdentityMappingRp _rp = new GetDeviceIdentityMappingRp();
            string _msg = string.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetDeviceIdentityMapping(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCountryListRp GetCountryList() {
            GetCountryListRp _rp = new GetCountryListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCountryList(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCountryCodeRp GetCountryCode(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetCountryCodeRp _rp = new GetCountryCodeRp();
            string _msg = string.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCountryCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        //public GetCompanyLstRp GetCompanyLst(CompanyRt rt) {
        //    GetCompanyLstRp _rp = new GetCompanyLstRp();
        //    try {
        //        if (rt.pCompNo < 0)
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        CompanyInfo _info = new CompanyInfo();
        //        List<spqCompanyListResult> _value = _info.GetCompanyList(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCompanyLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCompanyLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetMAgentRp GetMAgentByCodeIn(GetMAgentByCodeInRt rt) {
        //    GetMAgentRp _rp = new GetMAgentRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _value = _info.GetMAgentByCodeIn(rt.pAgentCodeIn, ref _msg, rt.bDelayTime);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.mAgent = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(re.errorLog))
        //            _exParam += ",@ip=" + re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgentByCodeIn", re, _exParam);
        //        _rp.msg = re.Message;
        //        _rp.mAgent = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgentByCodeIn", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mAgent = null;
        //    }
        //    return _rp;
        //}

        //#region "mCustomer  --- 客人管理"

        //public GetCustomerDtlRp GetCustomerList(CustomerRt rt) {
        //    GetCustomerDtlRp _rp = new GetCustomerDtlRp();
        //    try {
        //        if (rt.wPageNum < 0 || rt.wPageSize < 0)
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<spqCustomerLstResult> _value = _info.GetCustomerList(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null && _value.Count() > 0) {
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        }
        //        else {
        //            _rp.wRecordCount = 0;
        //        }
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCustomerDtl", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCustomerDtl", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetCustomerRp GetCustomerByRowId(GetByRowIdRt rt) {
        //    GetCustomerRp _rp = new GetCustomerRp();
        //    try {
        //        string _msg = string.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        mCustomer _value = _info.GetCustomer(rt, rt.RowID, ref _msg);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.Customer = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCustomerDtl", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.Customer = null;
        //    }
        //    return _rp;
        //}

        //public OnlyMsgRp CreateUpdCustomer(CreateCustomerRt rt) {
        //    OnlyMsgRp _rp = new OnlyMsgRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        int _return = _info.CreateUpdCustomer(rt.pCustomer, ref _msg);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdCustomer", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdCustomer", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //#endregion "mCustomer  --- 客人管理"

        #region "Util --- 幫助函數"

        /// <summary>
        /// 有需要用到經手人的，都需要先執行此函數做檢測，當返回的 wStatus = 'PASS' 的情況下才能接着做 save 的流程
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        //public CheckProcessRp CheckBeforeProcess(CheckBeforeProcessRt rt) {
        //    CheckProcessRp _rp = new CheckProcessRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        spqCheckBeforeProcessResult _result = new spqCheckBeforeProcessResult();
        //        string _msg = String.Empty;
        //        string _status = CheckStatus.FAIL.ToString();
        //        UtilInfo _info = new UtilInfo();
        //        _result = _info.CheckBeforeProcess(rt, ref _status, ref _msg);

        //        if (_result != null) {
        //            _rp.wUpdateUserId = _result.wUpdateUserId;
        //            _rp.wShift = _result.wShift;
        //            _rp.wCompShiftDate = _result.wCompShiftDate;
        //            _rp.wStatus = _status;
        //            if (_status == CheckStatus.FAIL.ToString() && string.IsNullOrEmpty(_msg)) {
        //                _msg = "err_NOT_FOUND";
        //            }
        //            _rp.msg = _msg;
        //        }
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckBeforeProcess", _re, _exParam);
        //        _rp.wStatus = CheckStatus.FAIL.ToString();
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CheckBeforeProcess", _ex, _exParam);
        //        _rp.wStatus = CheckStatus.FAIL.ToString();
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        /// <summary>
        /// 獲取"公司編號" 的 comboBox 的 datasource 的時候使用
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        //public GetCompCageRp GetCompCageLst(GetCompCageRt rt) {
        //    GetCompCageRp _rp = new GetCompCageRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        UtilInfo _info = new UtilInfo();
        //        List<spqGetCompCageListResult> _value = _info.GetCompCageLst(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCompCageLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCompCageLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        /// <summary>
        /// 獲取國家 list 記錄
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        //public GetCountryLstRp GetCountryLst(OnlyBaseRt rt) {
        //    GetCountryLstRp _rp = new GetCountryLstRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        UtilInfo _info = new UtilInfo();
        //        List<mCountry> _value = _info.GetCountry(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null)
        //            _rp.wRecordCount = _value.Count();
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCountryLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetCountryLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        /// <summary>
        /// 獲取登錄者的最新信息
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        public GetLoginInfoRp GetLoginInfo(GetLoginInfoRt rt) {
            GetLoginInfoRp _rp = new GetLoginInfoRp();
            try {
                //AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                GetLoginInfoResult _value = _info.GetLoginInfo(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLoginInfo = _value;

                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLoginInfo = null;
                }

                _rp.msg = _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLoginInfo", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLoginInfo = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLoginInfo", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLoginInfo = null;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp WriteErrorLog(RollsMary.Data.RequestModels.WriteErrorLogRt rt) {
            ResponseModels.OnlyMsgRp _rp = new ResponseModels.OnlyMsgRp();
            try {
                // string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt.pParam));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), rt.pLogCode, rt.pLogInfo, rt.pParam, rt.bMainCompNo, rt.pCompNo);
                _rp.msg = ResultMsg.OK.ToString();
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_WriteErrorLog", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        #endregion "Util --- 幫助函數"

        //public CheckBoolRp CheckActionCodeExist(CheckActionCdRt rt) {
        //    CheckBoolRp _rp = new CheckBoolRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        UserRoleInfo _info = new UserRoleInfo();
        //        bool _return = _info.CheckActionCodeExist(rt.pActionCd, ref _msg);
        //        _rp.mIsTrue = _return;
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mIsTrue = false;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdUser", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mIsTrue = false;
        //    }
        //    return _rp;
        //}

        /// <summary>
        /// 獲得相對固定的列表 list， 如 部門信息.. wType = 'DEPT'
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        public GetLookUpRp GetLookUp() {
            GetLookUpRp _rp = new GetLookUpRp();
            try {
                //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetLookUpResult> _value = _info.GetLookUp(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetLookUp", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetLookUp", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetCiscoStatusRp GetCiscoStatus(GetCiscoStatusRt pRt) {
            GetCiscoStatusRp _rp = new GetCiscoStatusRp();
            string _msg = "";

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCiscoStatus(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLevelSetLstRp GetLevelSetLst(GetLevelSetLstRt rt) {
            GetLevelSetLstRp _rp = new GetLevelSetLstRp();
            try {
                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetLevelSetResult> _value = _info.GetLevelSet(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetLevelSetLst", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetLevelSetLst", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetCompShift_ByCompNoRp GetCompShift_ByCompNo(GetCompShift_ByCompNoRt rt) {
            GetCompShift_ByCompNoRp _rp = new GetCompShift_ByCompNoRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCompShift_ByCompNoList(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompany_UserControlRp GetCompany_UserControl() {
            GetCompany_UserControlRp _rp = new GetCompany_UserControlRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCompany_UserControl(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSysTableRp GetSysTable() {
            GetSysTableRp _rp = new GetSysTableRp();
            try {
                //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetSysTableResult> _value = _info.GetSysTable(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mSysTableLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mSysTableLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTable", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mSysTableLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTable", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mSysTableLst = null;
            }
            return _rp;
        }

        public GetSysTableTypeRp GetSysTableType() {
            GetSysTableTypeRp _rp = new GetSysTableTypeRp();
            try {
                //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetSysTableTypeResult> _value = _info.GetSysTableType(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.wSysTableLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.wSysTableLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTableType", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.wSysTableLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTableType", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.wSysTableLst = null;
            }
            return _rp;
        }

        public GetRoleList_ByCompNoRp GetRoleList_ByCompNo(GetRoleList_ByCompNoRt pRt) {
            GetRoleList_ByCompNoRp _rp = new GetRoleList_ByCompNoRp();
            try {
                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetRoleList_ByCompNoResult> _value = _info.GetRoleList_ByCompNo(pRt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.wLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.wLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetRoleList_ByCompNo", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.wLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetRoleList_ByCompNo", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.wLst = null;
            }
            return _rp;
        }

        public CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt) {
            CheckUpdateAppFileRp _rp = new CheckUpdateAppFileRp();
            string _msg = String.Empty;

            try {
                FileServerHelper fileServerHelper = new FileServerHelper();
                Dictionary<string, FileInfoModel> fileDateTimeDict = new Dictionary<string, FileInfoModel>();
                Dictionary<string, FileInfo> fileInfoDict = new Dictionary<string, FileInfo>();
                GetSysTable_ByItemCode_CoreResult _sysTableData = new GetSysTable_ByItemCode_CoreResult();
                CoreInfo _info = new CoreInfo();
                if (pRt.wFolderName == "RollsMary") {
                    _sysTableData = _info.GetSysTable_ByItem_Code("UPDATE_ALL_ROLLSMARY", ref _msg);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                } else {
                    _sysTableData = _info.GetSysTable_ByItem_Code("UPDATE_ALL_TOOLS", ref _msg);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
                string _IsUpdateAll = "N";
                if (_sysTableData != null)
                    _IsUpdateAll = _sysTableData.wValue;

                Dictionary<string, byte[]> byteFileDict = fileServerHelper.CheckUpdateFileFromFileServer(pRt.wFileInfoDict, pRt.wFolderName, _IsUpdateAll, ref fileDateTimeDict, ref fileInfoDict);
                _rp.wLst = new Dictionary<string, byte[]>();
                _rp.wLst = byteFileDict;
                _rp.wFileDateTimeDict = fileDateTimeDict;
                _rp.wFileInfoDict = fileInfoDict;
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTranLogTableRp GetTranLogTableList() {
            GetTranLogTableRp _rp = new GetTranLogTableRp();
            string _msg = string.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetTranLogTableList(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetUsr_ByRowIDRp _rp = new GetUsr_ByRowIDRp();
            string _msg = string.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetUsr_ByRowId(pRt, ref _msg);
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
                CoreInfo _info = new CoreInfo();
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

        public WriteApiLog_CoreRp WriteApiLog_Core(WriteApiLog_CoreRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            WriteApiLog_CoreRp _rtn = new WriteApiLog_CoreRp();
            try {
                CoreInfo _info = new CoreInfo();
                _info.WriteApiLog_Core(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetManilaCompRollComboRp GetManilaCompRollCombo(GetManilaCompRollComboRt pRt) {
            GetManilaCompRollComboRp _rp = new GetManilaCompRollComboRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetManilaCompRollCombo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentLstRp GetDocumentLst(GetDocumentLstRt pRt) {
            GetDocumentLstRp _rtn = new GetDocumentLstRp();
            string pMsg = string.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rtn.wLst = _info.GetDocumentLst(pRt, ref pMsg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = pMsg;
            } catch (Exception _ex) {
                _rtn.wLst = null;
                _rtn.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rtn;
        }

        public GetRollComboRp GetRollCombo(GetRollComboRt pRt) {
            GetRollComboRp _rp = new GetRollComboRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetRollCombo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDepositByRefNoRp GetDepositByRefNo(GetDepositByRefNoRt pRt) {
            GetDepositByRefNoRp _rp = new GetDepositByRefNoRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetDepositByRefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOURefNoRp GetIOURefNo(GetIOURefNoRt pRt) {
            GetIOURefNoRp _rp = new GetIOURefNoRp();
            string _msg = String.Empty;
            string _pType = string.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetIOURefNo(pRt, ref _msg, ref _pType);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wType = _pType;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCRMBookingByBookingRefNoRp GetCRMBookingByBookingRefNo(GetCRMBookingByBookingRefNoRt pRt) {
            GetCRMBookingByBookingRefNoRp _rp = new GetCRMBookingByBookingRefNoRp();
            string _msg = String.Empty;
            string _pType = string.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCRMBookingByBookingRefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerCountTelebetTranRp GetCustomerCountTelebetTran(GetCustomerCountTelebetTranRt pRt) {
            GetCustomerCountTelebetTranRp _rp = new GetCustomerCountTelebetTranRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCustomerCountTelebetTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetV2TranCountRp GetTelebetV2TranCount(GetTelebetV2TranCountRt pRt) {
            GetTelebetV2TranCountRp _rp = new GetTelebetV2TranCountRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetTelebetV2TranCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAppointmentNoticeRp GetCreditControlAppointmentNotice() {
            GetCreditControlAppointmentNoticeRp _rp = new GetCreditControlAppointmentNoticeRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCreditControlAppointmentNotice(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDepartmentRp GetDepartment() {
            GetDepartmentRp _rp = new GetDepartmentRp();
            string _msg = String.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.mDepartmentLst = _info.GetDepartment(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mDepartmentLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mDepartmentLst = null;
            }
            return _rp;
        }

        //public GetCRMLookUpRp GetCRMLookUp(GetCRMLookUpRt pRt) {
        //    GetCRMLookUpRp _rp = new GetCRMLookUpRp();
        //    string _msg = String.Empty;

        //    try {
        //        CoreInfo _info = new CoreInfo();
        //        _rp.wLst = _info.GetCRMLookUp(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        public GetCRMDBLookupRp GetCRMDBLookUp(GetCRMDBLookupRt rt) {
            GetCRMDBLookupRp _rp = new GetCRMDBLookupRp();
            try {
                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                List<GetCRMDBLookupResult> _value = _info.GetCRMDBLookUp(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.wLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.wLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetCRMDBLookUp", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.wLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetCRMDBLookUp", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetServiceCounterRp GetServiceCounter() {
            GetServiceCounterRp _rp = new GetServiceCounterRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetServiceCounter(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCRMReqBookingQtyRp GetCRMReqBookingQty(GetCRMReqBookingQtyRt pRt) {
            var _rp = new GetCRMReqBookingQtyRp();
            string _msg = string.Empty;
            string _pType = string.Empty;

            try {
                var _info = new CoreInfo();
                _rp.wLst = _info.GetCRMReqBookingQty(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustExternalRollDtlRp GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt) {
            GetCustExternalRollDtlRp _rp = new GetCustExternalRollDtlRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCustExternalRollDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditDaySetRp GetCreditDaySet() {
            GetCreditDaySetRp _rp = new GetCreditDaySetRp();
            string _msg = String.Empty;
            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetCreditDaySet(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetDeptNoticficationListRp GetDeptNoticficationList(GetDeptNoticficationListRt pRt) {
            GetDeptNoticficationListRp _rp = new GetDeptNoticficationListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetDeptNoticficationList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDeptNotificationRp SetDeptNotification(SetDeptNotificationRt pRt) {
            SetDeptNotificationRp _rp = new SetDeptNotificationRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.SetDeptNotification(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeviceListRp GetDeviceList(GetDeviceListRt pRt) {
            GetDeviceListRp _rp = new GetDeviceListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetDeviceList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetmLookUpListRp GetmLookUpList(GetmLookUpListRt pRt) {
            GetmLookUpListRp _rp = new GetmLookUpListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetmLookUpList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetmLookUpCRMListRp GetmLookUpCRMList(GetmLookUpListRt pRt) {
            GetmLookUpCRMListRp _rp = new GetmLookUpCRMListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetmLookUpCRMList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAddressListRp GetAddressList(GetAddressListRt pRt) {
            GetAddressListRp _rp = new GetAddressListRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetAddressList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAppSIPTelInfoBySIPNumberRp GetAppSIPTelInfoBySIPNumber(GetAppSIPTelInfoBySIPNumberRt pRt) {
            GetAppSIPTelInfoBySIPNumberRp _rp = new GetAppSIPTelInfoBySIPNumberRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetAppSIPTelInfoBySIPNumber(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUnCompletedApprovedAgentApplicationCountRp GetUnCompletedApprovedAgentApplicationCount(GetUnCompletedApprovedAgentApplicationCountRt pRt) {
            GetUnCompletedApprovedAgentApplicationCountRp _rp = new GetUnCompletedApprovedAgentApplicationCountRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.Result = _info.GetUnCompletedApprovedAgentApplicationCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.Result = null;
            }

            return _rp;
        }

        public GetPitRequestCountRp GetPitRequestCount(GetPitRequestCountRt pRt) {
            GetPitRequestCountRp _rp = new GetPitRequestCountRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetPitRequestCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCFAgentApplicationCountRp GetCFAgentApplicationCount(GetCFAgentApplicationCountRt pRt) {
            GetCFAgentApplicationCountRp _rp = new GetCFAgentApplicationCountRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.Result = _info.GetCFAgentApplicationCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.Result = null;
            }

            return _rp;
        }

        public GetTelebetTranFundInRequestCountRp GetTelebetTranFundInRequestCount(GetTelebetTranFundInRequestCountRt pRt) {
            GetTelebetTranFundInRequestCountRp _rp = new GetTelebetTranFundInRequestCountRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetTelebetTranFundInRequestCount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranListCountRp GetTelebetTranListCount(GetTelebetTranListCountRt pRt) {
            GetTelebetTranListCountRp _rp = new GetTelebetTranListCountRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetTelebetTranListCount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetALLRollComboRp GetALLRollCombo() {
            GetALLRollComboRp _rp = new GetALLRollComboRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetALLRollCombo(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerCompanyLstRp GetPokerCompanyLst() {
            GetPokerCompanyLstRp _rp = new GetPokerCompanyLstRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetPokerCompanyLst(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerTranCentreCountRp GetPokerTranCentreCount(GetPokerTranCentreCountRt pRt) {
            GetPokerTranCentreCountRp _rp = new GetPokerTranCentreCountRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetPokerTranCentreCount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRemittanceTranExchangeCountRp GetRemittanceTranExchangeCount(GetRemittanceTranExchangeCountRt pRt) {
            GetRemittanceTranExchangeCountRp _rp = new GetRemittanceTranExchangeCountRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetRemittanceTranExchangeCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHoldChipTranCountRp GetHoldChipTranCount(GetHoldChipTranCountRt pRt) {
            GetHoldChipTranCountRp _rp = new GetHoldChipTranCountRp();

            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetHoldChipTranCount(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSDisplayTypeListRp GetSMSDisplayTypeList() {
            GetSMSDisplayTypeListRp _rp = new GetSMSDisplayTypeListRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetSMSDisplayTypeList(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUpdateEndPointRp GetUpdateEndPoint(GetUpdateEndPointRt pRt) {
            GetUpdateEndPointRp _rp = new GetUpdateEndPointRp();
            string _msg = String.Empty;
            string _pType = string.Empty;

            try {
                _rp.wUpdateEndPoint = "";
                if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP01"] != null && pRt.pLocationGrp == "philip01") {
                    _rp.wUpdateEndPoint = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP01"].ToString();
                } else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP02"] != null && pRt.pLocationGrp == "philip02") {
                    _rp.wUpdateEndPoint = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP02"].ToString();
                } else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_VIET01"] != null && pRt.pLocationGrp == "viet01") {
                    _rp.wUpdateEndPoint = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_VIET01"].ToString();
                } else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_DEFAULT"] != null) {
                    _rp.wUpdateEndPoint = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_DEFAULT"].ToString();
                }

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCashTransferRefundCountRp GetCashTransferRefundCount(GetCashTransferRefundCountRt rt) {
            GetCashTransferRefundCountRp _rp = new GetCashTransferRefundCountRp();
            try {
                string _msg = String.Empty;
                CoreInfo _info = new CoreInfo();
                GetCashTransferRefundCountResult _value = _info.GetCashTransferRefundCount(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);

                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.Result = null;
                } else {
                    _rp.Result = _value;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetCashTransferRefundCount", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.Result = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetCashTransferRefundCount", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.Result = null;
            }
            return _rp;
        }

        public GetAgentCNameRp GetAgentCName(GetAgentCNameRt pRt) {
            GetAgentCNameRp _rp = new GetAgentCNameRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetAgentCName(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetQRCodeInfoRp SetQRCodeInfo(SetQRCodeInfoRt pRt) {
            SetQRCodeInfoRp _rp = new SetQRCodeInfoRp();
            string _msg = String.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.SetQRCodeInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIRAgentApplicationCountRp GetIRAgentApplicationCount(GetIRAgentApplicationCountRt pRt) {
            GetIRAgentApplicationCountRp _rp = new GetIRAgentApplicationCountRp();
            string _msg = string.Empty;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.Result = _info.GetIRAgentApplicationCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.Result = null;
            }

            return _rp;
        }

        #region SUN APPS
        public string SUNAPPS_GetQRCodeData(string pRt) {
            string _rp = string.Empty;
            int? _errcode = 0;
            string _errmsg = string.Empty;
            try {
                SUNAPPSUtils _info = new SUNAPPSUtils();
                _rp = _info.SUNAPPS_GetQRCodeData(pRt, ref _errcode, ref _errmsg);
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetQRCodeRp SetPitRequestAction_QRCode(SetQRCodeRt pRt) {
            SetQRCodeRp _rp = new SetQRCodeRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                CoreInfo _info = new CoreInfo();
                _info.SetPitRequestAction_QRCode(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }
        #endregion


        #region financeapps
        public GetFinanceAppsLivePitRequestContentRp GetFinanceAppsLivePitRequestContent(GetFinanceAppsLivePitRequestContentRt pRt) {
            GetFinanceAppsLivePitRequestContentRp _rp = new GetFinanceAppsLivePitRequestContentRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                CoreInfo _info = new CoreInfo();
                _rp.wLst = _info.GetFinanceAppsLivePitRequestContent(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }
        #endregion

    }
}
