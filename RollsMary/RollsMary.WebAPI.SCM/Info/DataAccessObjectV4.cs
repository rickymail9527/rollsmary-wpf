using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.Share.WebAPI.Resources;
using RollsMary.WebAPI.SCM.DataContext;
using RollsMary.WebAPI.SCM.Models.RequestModels.V4;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V4;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Xml.Linq;


namespace RollsMary.WebAPI.SCM.Info {
    public class DataAccessObjectV4 {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        /// <summary>
        /// IntCheckTelebetCustomer
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public IntCheckTelebetCustomerRp IntCheckTelebetCustomer(IntCheckTelebetCustomerRt pRt) {

            DateTime _now = DateTime.UtcNow;

            IntCheckTelebetCustomerRp _rp = new IntCheckTelebetCustomerRp();

            if (ConfigurationManager.AppSettings["internalTest"] != null) {

                int? _errCode = 0;

                string _errMsg = string.Empty;

                if (string.IsNullOrEmpty(pRt.LoginID)) {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                } else {
                    try {
                        using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {

                            _dc.CommandTimeout = 45;

                            List<SCM_IntCheckTelebetCustomerResult> _lst = new List<SCM_IntCheckTelebetCustomerResult>();

                            SCM_IntCheckTelebetCustomerResult _SpReturnValue = new SCM_IntCheckTelebetCustomerResult();

                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);

                            _symCrpt.Salt = Lang.wSalt;

                            _lst = _dc.SCM_IntCheckTelebetCustomer(pRt.LoginID
                                                                , ref _errCode
                                                                , ref _errMsg)
                                                              .ToList();

                            if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                                _SpReturnValue = _lst.FirstOrDefault();

                                _rp.LoginPw = _symCrpt.Decrypt(_SpReturnValue.telbPw);
                            }
                        }
                    } catch (Exception _ex) {
                        _errCode = 999;
                        _errMsg = _ex.Message;
                    }
                }

                Logging("IntCheckTelebetCustomer", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
                InspectError(_errCode, _errMsg);
            }

            return _rp;
        }

        /// <summary>
        /// CheckAgentSiteLogin
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetTelebetPropsChipTranRp SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pRt) {

            int? _errCode = 0;

            string _errMsg = string.Empty;

            DateTime _now = DateTime.UtcNow;

            SetTelebetPropsChipTranRp _rp = new SetTelebetPropsChipTranRp();

            if (string.IsNullOrEmpty(pRt.ZoneCd)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.ECityPlayType != "TB" && pRt.ECityPlayType != "EB") {
                _errCode = (int)SCMv3ErrorCode.ERR_ECITYPLAYTYPE_NOT_FOUND;
                _errMsg = SCMv3ErrorCode.ERR_ECITYPLAYTYPE_NOT_FOUND.ToString();

            } else if (pRt.CashChipAmt == 0 && pRt.NNChipAmt == 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT;
                _errMsg = SCMv3ErrorCode.ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT.ToString();

            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;

                        List<SCM_ActionPropsChipResult> _lst = new List<SCM_ActionPropsChipResult>();
                        SCM_ActionPropsChipResult objSCM_ActionPropsChipResult = new SCM_ActionPropsChipResult();
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;

                        _lst = _dc.SCM_ActionPropsChip(pRt.ZoneCd, pRt.YearMth, pRt.ECityPlayType, pRt.CashChipAmt,
                                                       pRt.NNChipAmt, pRt.RefRid, ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            objSCM_ActionPropsChipResult = _lst.FirstOrDefault();

                            _rp.RollexFundIOLongRowId = objSCM_ActionPropsChipResult.RowID;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("setTelebetPropsChipTran", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #region Gunner Apps Call
        /// <summary>
        /// 核對槍手行動碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetUserInfoByActionCodeRp GetUserInfoByActionCode(GetUserInfoByActionCodeRt pRt) {
            GetUserInfoByActionCodeRp _rp = new GetUserInfoByActionCodeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || string.IsNullOrEmpty(pRt.pActionCode)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetUserInfoByActionCodeRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("getUserInfoByActionCode", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 設定槍手類型
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetGunnerTypeRp SetGunnerType(SetGunnerTypeRt pRt) {
            SetGunnerTypeRp _rp = new SetGunnerTypeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.pAdmissionID <= 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_SetTelebetGunnerType(pRt.pAdmissionID, pRt.pIsSCGunner, 0, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("setGunnerType", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region Game Operator Call
        /// <summary>
        /// 客人登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GameOperatorLoginRp GameOperatorLogin(GameOperatorLoginRt pRt) {
            GameOperatorLoginRp _rp = new GameOperatorLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || string.IsNullOrEmpty(pRt.pCompanyCode) || string.IsNullOrEmpty(pRt.pUserId) || string.IsNullOrEmpty(pRt.pUserName) || string.IsNullOrEmpty(pRt.pCurrCode)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        long? _CustomerRID = 0;
                        _dc.SCM_TelebetGameOperatorLogin(pRt.pCompanyCode, pRt.pUserId, pRt.pUserName, pRt.pCustTelSMS, 0, ref _CustomerRID, ref _errCode, ref _errMsg);

                        if (_errCode == 0) {
                            if (pRt.pAdmissionID > 0) {
                                _dc.SCM_TelebetGameOperatorFundInOut(pRt.pAdmissionID, pRt.pTranRID, "FUND_IN", pRt.pCompanyCode, pRt.pUserId, pRt.pCurrCode, pRt.pAmount, 0, ref _CustomerRID, ref _errCode, ref _errMsg);
                            }
                        }

                        if (_errCode == 0) {
                            SCM_GetTelbCustInfoByCustomerRIDResult _rtn = _dc.SCM_GetTelbCustInfoByCustomerRID(_CustomerRID).FirstOrDefault();
                            if (_rtn != null) {
                                _rp = _rtn.CastWithPropertyNames<GameOperatorLoginRp>();
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("gameOperatorLogin", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 客人買賣點數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GameOperatorFundInOutRp GameOperatorFundInOut(GameOperatorFundInOutRt pRt) {
            GameOperatorFundInOutRp _rp = new GameOperatorFundInOutRp();
            DateTime _now = Utils.Now;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.pAdmissionID <= 0 || pRt.pTranRID <= 0 || string.IsNullOrEmpty(pRt.pCompanyCode) || string.IsNullOrEmpty(pRt.pGameOpUserId) || string.IsNullOrEmpty(pRt.pCurrCode) || pRt.pAmount == 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        string _actionType = string.Empty;
                        if (pRt.pAmount > 0) {
                            _actionType = "FUND_IN";
                        } else if (pRt.pAmount < 0) {
                            _actionType = "FUND_OUT";
                        }

                        long? _CustomerRID = 0;
                        _dc.SCM_TelebetGameOperatorFundInOut(pRt.pAdmissionID, pRt.pTranRID, _actionType, pRt.pCompanyCode, pRt.pGameOpUserId, pRt.pCurrCode, pRt.pAmount, 0, ref _CustomerRID, ref _errCode, ref _errMsg);

                        if (_errCode == 0) {
                            SCM_GetTelbCustInfoByCustomerRIDResult _rtn = _dc.SCM_GetTelbCustInfoByCustomerRID(_CustomerRID).FirstOrDefault();
                            if (_rtn != null) {
                                _rp = _rtn.CastWithPropertyNames<GameOperatorFundInOutRp>();
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("gameOperatorFundInOut", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region Agent Site Call
        /// <summary>
        /// CheckAgentSiteLogin
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CheckAgentSiteLoginRp CheckAgentSiteLogin(CheckAgentSiteLoginRt pRt) {

            DateTime _now = DateTime.UtcNow;

            CheckAgentSiteLoginRp _rp = new CheckAgentSiteLoginRp();

            int? _errCode = 0;

            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;

                        List<SCM_CheckAgentSiteLoginResult> _lst = new List<SCM_CheckAgentSiteLoginResult>();

                        SCM_CheckAgentSiteLoginResult _agentLoginData = new SCM_CheckAgentSiteLoginResult();

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);

                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;

                        _lst = _dc.SCM_CheckAgentSiteLogin(pRt.LoginID
                                                            , ref _errCode
                                                            , ref _errMsg)
                                                          .ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _agentLoginData = _lst.FirstOrDefault();

                            _rp.OutputUserTypeCd = _agentLoginData.outUserTypeCd;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("checkAgentSiteLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 代理登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentLoginRp AgentLogin(AgentLoginRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            AgentLoginRp _rp = new AgentLoginRp();
            int? _totTelbCustCnt = 0;
            decimal? _agentCreditAmt_HKD = 0;
            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SCM_ActionAgentLoginResult> _lst = new List<SCM_ActionAgentLoginResult>();
                        SCM_ActionAgentLoginResult _agentLoginData = new SCM_ActionAgentLoginResult();

                        List<SCM_GetTelebetCustomerByAgentCodeInResult> _telbCustLst = new List<SCM_GetTelebetCustomerByAgentCodeInResult>();
                        List<SCM_GetAgentBalResult> _agentBalLst = new List<SCM_GetAgentBalResult>();

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;

                        _lst = _dc.SCM_ActionAgentLogin(pRt.LoginID, _symCrpt.Encrypt(pRt.LoginPW), ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _agentLoginData = _lst.FirstOrDefault();

                            _rp.AgentCodeIn = _agentLoginData.AgentCodeIn;
                            _rp.AgentID = _agentLoginData.AgentCode_Old;
                            _rp.AgentName = _agentLoginData.AgentName;
                            _rp.AgentNationality = _agentLoginData.Nationality;
                            _rp.AgentLanguage = _agentLoginData.Language;
                            _rp.TelebetCashType = _agentLoginData.TelbCashType;
                            _rp.IsGameOP = _agentLoginData.IsGameOP;
                            _rp.IsSysTelbPW = _agentLoginData.IsSysTelbPW;

                            //Get Memeber Data
                            _telbCustLst = _dc.SCM_GetTelebetCustomerByAgentCodeIn(_agentLoginData.AgentCodeIn, pRt.pPlatform, ref _totTelbCustCnt).ToList();
                            if (_telbCustLst.Any()) {
                                _rp.TotTelbCustCnt = _totTelbCustCnt ?? 0;
                                _telbCustLst.ForEach(s => _rp.MemberDataLst.Add(s.CastWithPropertyNames<MemberDataLstDataModel>()));
                            }

                            //Get Agent Credit amount
                            _dc.SCM_GetAgentCreditByAgentCodeIn(_agentLoginData.AgentCodeIn, ref _agentCreditAmt_HKD);
                            _rp.AgentCreditLst = new List<AgentCreditDataModel>() {
                            new AgentCreditDataModel {
                                AgentCodeIn = _agentLoginData.AgentCodeIn,
                                CurrCode = "HKD",
                                AgentCreditAmt = _agentCreditAmt_HKD ?? 0
                            }
                        };

                            //Get Agent StoreCashChip list
                            _agentBalLst = _dc.SCM_GetAgentBal(_agentLoginData.AgentCodeIn).ToList();
                            List<StoreCashChipDataModel> _storeCashChipLst = new List<StoreCashChipDataModel>();
                            foreach (var item in _agentBalLst) {
                                _storeCashChipLst.Add(new StoreCashChipDataModel { AgentCodeIn = _agentLoginData.AgentCodeIn, CurrCode = item.CurrCode, StoreCashChipAmt = item.StoreCashChip ?? 0 });
                                _rp.StoreCashChipLst = _storeCashChipLst;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("agentLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 設定Agent 密碼
        /// </summary>
        /// <param name="pRt"></param>
        public SetAgentLoginPwRp SetAgentLoginPw(SetAgentLoginPwRt pRt) {
            SetAgentLoginPwRp _rp = new SetAgentLoginPwRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrWhiteSpace(pRt.pAgentCodeIn) || string.IsNullOrWhiteSpace(pRt.pOldWebPassword) || string.IsNullOrWhiteSpace(pRt.pNewWebPassword)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;

                        _dc.SCM_SetAgentLoginPw(pRt.pAgentCodeIn, _symCrpt.Encrypt(pRt.pOldWebPassword), _symCrpt.Encrypt(pRt.pNewWebPassword), ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("setAgentLoginPw", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(""), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 特級會員登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public UpLvlCustLoginRp UpLvlCustLogin(UpLvlCustLoginRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            UpLvlCustLoginRp _rp = new UpLvlCustLoginRp();
            int? _totTelbCustCnt = 0;

            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SCM_ActionUpLvlCustLoginResult> _lst = new List<SCM_ActionUpLvlCustLoginResult>();
                        SCM_ActionUpLvlCustLoginResult _upLvlCustLoginData = new SCM_ActionUpLvlCustLoginResult();
                        List<SCM_GetTelebetCustomerByUpLvlCustRIDResult> _telbCustLst = new List<SCM_GetTelebetCustomerByUpLvlCustRIDResult>();

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        _lst = _dc.SCM_ActionUpLvlCustLogin(pRt.LoginID, _symCrpt.Encrypt(pRt.LoginPW), ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _upLvlCustLoginData = _lst.FirstOrDefault();

                            _rp.RowID = _upLvlCustLoginData.RowID ?? 0;
                            _rp.TelbCustomerID = _upLvlCustLoginData.TelbCustomerID;
                            _rp.CustCName = _upLvlCustLoginData.CustCName;
                            _rp.TelbCurrCode = _upLvlCustLoginData.TelbCurrCode;
                            _rp.AgentCodeIn = _upLvlCustLoginData.AgentCodeIn;
                            _rp.AgentID = _upLvlCustLoginData.AgentID;
                            _rp.AgentName = _upLvlCustLoginData.AgentName;

                            //Get Memeber Data
                            _telbCustLst = _dc.SCM_GetTelebetCustomerByUpLvlCustRID(_upLvlCustLoginData.RowID, ref _totTelbCustCnt).ToList();
                            if (_telbCustLst.Any()) {
                                _rp.TotTelbCustCnt = _totTelbCustCnt ?? 0;
                                _telbCustLst.ForEach(s => _rp.MemberDataLst.Add(s.CastWithPropertyNames<MemberDataLstDataModel>()));
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("upLvlCustLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 帳房登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CageLoginRp CageLogin(CageLoginRt pRt) {
            CageLoginRp _rp = new CageLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<SCM_ActionCageLoginResult> _lst = new List<SCM_ActionCageLoginResult>();
                        SCM_ActionCageLoginResult _data = new SCM_ActionCageLoginResult();
                        Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                        _hash.Salt = Lang.wSalt;
                        _lst = _dc.SCM_ActionCageLogin(pRt.LoginID, _hash.Encrypt(pRt.LoginPW), ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == 0) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<CageLoginRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("cageLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// Agent Get 客人資料 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustSummaryByAgentRp GetCustSummaryByAgent(GetCustSummaryByAgentRt pRt) {
            GetCustSummaryByAgentRp _rp = new GetCustSummaryByAgentRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                if (pRt.pAgentCodeIn != "") {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<SCM_GetCustSummaryByAgentResult> _lst = new List<SCM_GetCustSummaryByAgentResult>();
                        _lst = _dc.SCM_GetCustSummaryByAgent(pRt.pAgentCodeIn, pRt.pSearchStr, pRt.pStatus, pRt.pPlatform, pRt.pPageNumber, pRt.pPageSize).ToList();

                        if (_lst.Any()) {
                            _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<CustSummaryByAgentData>()).ToList();
                            _rp.TotRec = _lst.Select(s => s.TotRec).FirstOrDefault() ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }

            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getCustSummaryByAgent", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// UpLevel Customer Get 客人資料 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustSummaryByUpLvlCustRp GetCustSummaryByUpLvlCust(GetCustSummaryByUpLvlCustRt pRt) {
            GetCustSummaryByUpLvlCustRp _rp = new GetCustSummaryByUpLvlCustRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {

                if (pRt.pUpLvlCustomerRid != 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        //Get down level customer list
                        List<SCM_GetCustSummaryByUpLvlCustResult> _lst = new List<SCM_GetCustSummaryByUpLvlCustResult>();
                        _lst = _dc.SCM_GetCustSummaryByUpLvlCust(pRt.pUpLvlCustomerRid, pRt.pSearchStr, pRt.pStatus, pRt.pPlatform, pRt.pPageNumber, pRt.pPageSize).ToList();
                        if (_lst.Any()) {
                            _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<CustSummaryByUpLvlCustData>()).ToList();
                        }

                        //Get up level customer information
                        SCM_GetTelbCustInfoByCustomerRIDResult _upLvlCust = new SCM_GetTelbCustInfoByCustomerRIDResult();
                        _upLvlCust = _dc.SCM_GetTelbCustInfoByCustomerRID(pRt.pUpLvlCustomerRid).FirstOrDefault();
                        if (_upLvlCust != null) {
                            _rp.AmountPoint = _upLvlCust.AmountPoint;
                            _rp.AmountWinLoss = _upLvlCust.AmountWinLoss;
                            _rp.AmountGameOp = _upLvlCust.AmountGameOp;
                            _rp.AvailCredit = _upLvlCust.AvailCredit ?? 0;
                            _rp.TelbCustWallet = _upLvlCust.TelbCustWallet;
                        }

                        _rp.TotRec = _lst.Select(s => s.TotRec).FirstOrDefault() ?? 0;
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getCustSummaryByUpLvlCust", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// Cage Get 客人資料 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustSummaryByCageRp GetCustSummaryByCage(GetCustSummaryByCageRt pRt) {
            GetCustSummaryByCageRp _rp = new GetCustSummaryByCageRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<SCM_GetCustSummaryByCageResult> _lst = new List<SCM_GetCustSummaryByCageResult>();
                    _lst = _dc.SCM_GetCustSummaryByCage(pRt.pAgentCode, pRt.pSearchStr, pRt.pStatus, pRt.pPlatform, pRt.pPageNumber, pRt.pPageSize).ToList();

                    if (_lst.Any()) {
                        _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<CustSummaryByCageData>()).ToList();
                        _rp.TotRec = _lst.Select(s => s.TotRec).FirstOrDefault() ?? 0;
                    }
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getCustSummaryByCage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 查詢代理錢包點數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTelebetWalletBalRp GetTelebetWalletBal(GetTelebetWalletBalRt pRt) {
            GetTelebetWalletBalRp _rp = new GetTelebetWalletBalRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                if (pRt.pAgentCodeIn != "") {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<SCM_GetTelebetWalletBalResult> _lst = new List<SCM_GetTelebetWalletBalResult>();
                        _lst = _dc.SCM_GetTelebetWalletBal(pRt.pAgentCodeIn).ToList();

                        if (_lst.Any()) {
                            _lst.ForEach(s => _rp.WalletList.Add(s.CastWithPropertyNames<GetTelebetWalletBalDataModel>()));
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getTelebetWalletBal", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 加減客人額度(點數)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public EditCustPointRp EditCustPoint(EditCustPointRt pRt) {
            EditCustPointRp _rp = new EditCustPointRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _actionType = "";

            try {
                if (pRt.pRefRid > 0 && !string.IsNullOrEmpty(pRt.pAgentCodeIn) && pRt.pCustomerRID != 0 && !string.IsNullOrEmpty(pRt.pCurrCode) && pRt.pCustPointAmt != 0) {
                    if (pRt.pCustPointAmt > 0) {
                        _actionType = "FUND_IN";
                    } else if (pRt.pCustPointAmt < 0) {
                        _actionType = "FUND_OUT";
                    }

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.SCM_ActionTelebetCreditPointInOut(pRt.pRefRid, _actionType, pRt.pAgentCodeIn, pRt.pCustomerRID, pRt.pCurrCode, pRt.pCustPointAmt, pRt.pUpLvlCustomerRid, ref _errCode, ref _errMsg);

                        if (_errCode == 0) {
                            List<SCM_GetTelbCustInfoByCustomerRIDResult> _rtnLst = new List<SCM_GetTelbCustInfoByCustomerRIDResult>();
                            _rtnLst.Add(_dc.SCM_GetTelbCustInfoByCustomerRID(pRt.pCustomerRID).FirstOrDefault());
                            if (pRt.pUpLvlCustomerRid != 0) {
                                _rtnLst.Add(_dc.SCM_GetTelbCustInfoByCustomerRID(pRt.pUpLvlCustomerRid).FirstOrDefault());
                            }

                            _rtnLst.ForEach(s => _rp.EditCustMemebetDataList.Add(s.CastWithPropertyNames<EditCustPointDataModel>()));
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }

            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("editCustPoint", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 加減客人V1上下數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public EditCustWinLossRp EditCustWinLoss(EditCustWinLossRt pRt) {
            EditCustWinLossRp _rp = new EditCustWinLossRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            try {
                if (pRt.pRefRid > 0 && !string.IsNullOrEmpty(pRt.pAgentCodeIn) && pRt.pCustomerRID != 0 && !string.IsNullOrEmpty(pRt.pCurrCode) && pRt.pCustWinLossAmt != 0) {

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.SCM_ActionTelebetCreditWinLossInOut(0, pRt.pRefRid, "AGENT_EDIT", pRt.pAgentCodeIn, pRt.pCustomerRID, pRt.pCurrCode, pRt.pCustWinLossAmt, ref _errCode, ref _errMsg);

                        if (_errCode == 0) {
                            _rp = _dc.SCM_GetTelbCustInfoByCustomerRID(pRt.pCustomerRID).FirstOrDefault().CastWithPropertyNames<EditCustWinLossRp>();
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("editCustWinLoss", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V2 代理派點
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetAssignPointRp TelebetAssignPoint(TelebetAssignPointRt pRt) {
            TelebetAssignPointRp _rp = new TelebetAssignPointRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _telebetTranDtlRID = 0;
            try {
                if (pRt.pAdmissionID > 0
                    && !string.IsNullOrEmpty(pRt.pAgentCodeIn)
                    && pRt.pCustomerRID != 0
                    && !string.IsNullOrEmpty(pRt.pCurrCode)
                    && pRt.pRatio >= 0
                    && (pRt.pAmountCash > 0 || pRt.pAmountMarker > 0)
                    && pRt.pRefRID > 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //2023-07-25 Osborn add, 雙錢包的遊戲類型
                        _dc.MTB_ActionWalletAssignPoint(pRt.pAdmissionID, pRt.pAgentCodeIn, pRt.pCustomerRID, pRt.pCurrCode, pRt.pRatio, pRt.pAmountCash, pRt.pAmountMarker, pRt.pRefRID, 0,pRt.pGameType, ref _errCode, ref _errMsg, ref _telebetTranDtlRID);

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.TelebetTranDtlRowID = _telebetTranDtlRID ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetAssignPoint", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? JsonConvert.SerializeObject(_rp) : JsonConvert.SerializeObject(new SCMv3Exception(_errCode, _errMsg)), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V2 點數特級會員派點
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetPremiumAssignPointRp TelebetPremiumAssignPoint(TelebetPremiumAssignPointRt pRt) {
            TelebetPremiumAssignPointRp _rp = new TelebetPremiumAssignPointRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _telebetTranDtlRID = 0;

            int _defaultMainCompNo = int.Parse(ConfigurationManager.AppSettings["DefaultMainCompNo"].ToString());

            try {
                if (pRt.pAdmissionIDFrom > 0
                    && pRt.pAmount > 0
                    && pRt.pRefRID > 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        // 2023-07-25 Osborn add pGameType, 雙錢包的遊戲類型
                        _dc.MTB_ActionTelebetPremiumAssignPoint(pRt.pAdmissionIDFrom, pRt.pAdmissionIDTo, pRt.pCustomerRIDTo, pRt.pAmount, pRt.pCustCurTableBalFrom, pRt.pCustCurTableBalTo, pRt.pRefRID, _defaultMainCompNo, 0, Guid.NewGuid().ToString(),pRt.pGameType,ref _telebetTranDtlRID, ref _errCode, ref _errMsg);

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.TelebetTranDtlRowID = _telebetTranDtlRID ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetPremiumAssignPoint", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionIDFrom.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 新增電投客人
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public NewTelebetCustomerRp NewTelebetCustomer(NewTelebetCustomerRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long _customerRid = 0;
            // 2023-11-30 Osborn fix, HBet 要求能指定 member 登入密碼, 若沒有指定,需要回傳密碼
            string _loginPw = string.Empty;
            //_loginPw = pRt.pSpecificLoginPw;
            NewTelebetCustomerRp _rp = new NewTelebetCustomerRp();
            List<GetCustomer_ByRowID_WebApiResult> _newCustLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSGroupSet_WebApiResult> _newSMSGroupSetLst = new List<GetUsrSMSGroupSet_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _newSMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();


            if ((string.IsNullOrEmpty(pRt.pAgentCodeIn) && pRt.pUpLvlCustomerRid == 0) || string.IsNullOrEmpty(pRt.pCustCName) || string.IsNullOrEmpty(pRt.pCustTelSms) || (string.IsNullOrEmpty(pRt.pCurrCode) && pRt.pUpLvlCustomerRid == 0) || string.IsNullOrEmpty(pRt.pSMSLangCd) || string.IsNullOrEmpty(pRt.pTelbNotifyAgent) || (pRt.pRatio < 0 || pRt.pRatio > 100)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                        if (pRt.pUpLvlCustomerRid != 0) {
                            // Check up level customer is not Premium account
                            GetCustomer_ByRowID_WebApiResult _upLvlCust = _dc.GetCustomer_ByRowID_WebApi(pRt.pUpLvlCustomerRid).FirstOrDefault();
                            if (_upLvlCust != null) {
                                pRt.pAgentCodeIn = _upLvlCust.wAgentCodeIn;

                                if (_upLvlCust.wIsTelbPremiumAcc == 'N') {
                                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                }
                            }
                        }

                        GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                        if (_agent == null) {
                            _errCode = (int)SCMv3ErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = SCMv3ErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            GetCustomer_ByRowID_WebApiResult _newCust = new GetCustomer_ByRowID_WebApiResult();
                            _newCust.RowID = -1;
                            _newCust.wCompNo = 33;
                            _newCust.wCageCodeIn = "3300000001";
                            _newCust.wAgentCodeIn = _agent.wAgentCodeIn;
                            _newCust.wCustCName = pRt.pCustCName;
                            _newCust.wCustEName = "";
                            _newCust.wNickName = "";
                            _newCust.wStatus = 'A';
                            _newCust.wIsTelbet = 'Y';
                            _newCust.wIsSetCustomerID = "Y";
                            _newCust.wIsSetPassword = "Y";
                            _newCust.wIsSetShadowPw = "Y";
                            _newCust.wTelbCreditType = pRt.pTelbCreditType;
                            _newCust.wTelbSMS = pRt.pCustTelSms;
                            _newCust.wTelbCurrCode = pRt.pCurrCode;
                            _newCust.wTelbWrittenLang = pRt.pSMSLangCd;
                            _newCust.wTelbCredit = 0;
                            _newCust.wUpdBy = 1000000000;
                            _newCust.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _newCust.wTelbBPlayRatio = pRt.pRatio;
                            _newCust.wTelbNotifyAgent = pRt.pTelbNotifyAgent;
                            _newCust.wIsSysTelbPw = 'Y';
                            _newCust.wRemark = pRt.pCustRemark;
                            _newCust.wIsTelbPremiumAcc = pRt.pIsTelbPremiumAcc;
                            _newCust.wUpLvlCustomerRid = pRt.pUpLvlCustomerRid;
                            _newCust.wTelbAcctVer = 1;
                            _newCust.wPlatform = pRt.pPlatform;

                            _newCustLst.Add(_newCust);

                            //Insert UsrSMSGroupSet - SMS
                            GetUsrSMSGroupSet_WebApiResult _newSMS_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                            _newSMS_UO_GroupSet.RecordState = "I";
                            _newSMS_UO_GroupSet.RowID = 0;
                            _newSMS_UO_GroupSet.wSeq = 0;
                            _newSMS_UO_GroupSet.wStatus = 'A';
                            _newSMS_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                            _newSMS_UO_GroupSet.wOutputType = "SMS_UO";

                            //Insert UsrSMSGroupSet - APP
                            GetUsrSMSGroupSet_WebApiResult _newAPP_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                            _newAPP_UO_GroupSet.RecordState = "I";
                            _newAPP_UO_GroupSet.RowID = 0;
                            _newAPP_UO_GroupSet.wSeq = 0;
                            _newAPP_UO_GroupSet.wStatus = 'A';
                            _newAPP_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                            _newAPP_UO_GroupSet.wOutputType = "APP_UO";

                            _newSMSGroupSetLst.Add(_newSMS_UO_GroupSet);
                            _newSMSGroupSetLst.Add(_newAPP_UO_GroupSet);

                            //Insert UsrSMSTel
                            GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();
                            string _tempTel = "";
                            string[] _telList = null;
                            List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                            Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                            foreach (Match match in _regex.Matches(pRt.pCustTelSms)) {
                                _tempTel = pRt.pCustTelSms.Replace(match.Value, match.Value + "-");
                                _tempTel = _tempTel.Replace("--", "-");
                                _tempTel = _tempTel.Replace(" ", "");
                                _tempTel = _tempTel.Replace("+", "");
                                _telList = _tempTel.Split('-');
                            }
                            if (_telList.Count() == 2) {
                                _newSMSTelByUser.RecordState = "I";
                                _newSMSTelByUser.RowID = 0;
                                _newSMSTelByUser.wCustomerRid = _newCust.RowID;
                                _newSMSTelByUser.wType = "CUST";
                                _newSMSTelByUser.wDialCode = _telList[0];
                                _newSMSTelByUser.wTel = _telList[1];
                                _newSMSTelByUser.wSMSGrp = "SMS_GRP_TELEBET";
                                /************************
                                   R#41019, OP#14874 Bug 戶口電話區號更改 
                                   這個參數要重新傳入 2017-12-20
                                  **********************************/
                                _newSMSTelByUser.wCountryCode = "";//要傳的參數
                                _newSMSTelByUserLst.Add(_newSMSTelByUser);
                            }
                            // 2023-11-30 Osborn fix, HBet 要求回傳登入密碼
                            _customerRid = NewTelCust(new SetCustomerRt {
                                pCustomerData = _newCustLst,
                                pUsrSMSGroupSetData = _newSMSGroupSetLst,
                                pUsrSMSTel_ByUserData = _newSMSTelByUserLst
                            }, _loginPw, ref _loginPw, ref _errCode, ref _errMsg);

                            if (_errCode == (int)SCMv3ErrorCode.NoError) {
                                _cust = _dc.GetCustomer_ByRowID_WebApi(_customerRid).FirstOrDefault();
                                if (_cust != null) {
                                    _rp.RowID = _cust.RowID;
                                    _rp.TelbCustomerID = _cust.wTelbCustomerID;
                                    _rp.TelbCustomerNumID = _cust.wTelbCustomerNumID;
                                }
                                //Send SMS to Customer
                                SendTelebetSMS(new SendTelebetSMSRt() { CustomerRID = _customerRid, SMSType = "CreateLogin" });
                                //AddSMSRequestToApiLog("CreateLogin", _customerRid);
                            }

                            //FUND_IN 改用CALL API 不放一個
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("newTelebetCustomer", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 2023-12-14 Osborn add, 新增 BM 電投客人
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public NewTelebetBMCustomerRp NewTelebetBMCustomer(NewTelebetBMCustomerRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long _customerRid = 0;
            // 2023-12-14 Osborn add, BM 用戶不發 SMS, 但還是給一個假的, 避免資料上的缺漏造成無法儲存
            string fakeCustTelSms = "+852-44336688";
            string fakeSmsLangCd = "MD";
            string _loginPw =pRt.pSpecificPW?? string.Empty;
            
            NewTelebetBMCustomerRp _rp = new NewTelebetBMCustomerRp();
            List<GetCustomer_ByRowID_WebApiResult> _newCustLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSGroupSet_WebApiResult> _newSMSGroupSetLst = new List<GetUsrSMSGroupSet_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _newSMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();


            if ((string.IsNullOrEmpty(pRt.pAgentCodeIn) && pRt.pUpLvlCustomerRid == 0) || string.IsNullOrEmpty(pRt.pCustCName) || (string.IsNullOrEmpty(pRt.pCurrCode) && pRt.pUpLvlCustomerRid == 0) || string.IsNullOrEmpty(pRt.pTelbNotifyAgent) || (pRt.pRatio < 0 || pRt.pRatio > 100)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            }
            else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                        if (pRt.pUpLvlCustomerRid != 0) {
                            // Check up level customer is not Premium account
                            GetCustomer_ByRowID_WebApiResult _upLvlCust = _dc.GetCustomer_ByRowID_WebApi(pRt.pUpLvlCustomerRid).FirstOrDefault();
                            if (_upLvlCust != null) {
                                pRt.pAgentCodeIn = _upLvlCust.wAgentCodeIn;

                                if (_upLvlCust.wIsTelbPremiumAcc == 'N') {
                                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                }
                            }
                        }

                        GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                        if (_agent == null) {
                            _errCode = (int)SCMv3ErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = SCMv3ErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            GetCustomer_ByRowID_WebApiResult _newCust = new GetCustomer_ByRowID_WebApiResult();
                            _newCust.RowID = -1;
                            _newCust.wCompNo = 33;
                            _newCust.wCageCodeIn = "3300000001";
                            _newCust.wAgentCodeIn = _agent.wAgentCodeIn;
                            _newCust.wCustCName = pRt.pCustCName;
                            _newCust.wCustEName = "";
                            _newCust.wNickName = "";
                            _newCust.wStatus = 'A';
                            _newCust.wIsTelbet = 'Y';
                            _newCust.wIsSetCustomerID = "Y";
                            _newCust.wIsSetPassword = "Y";
                            _newCust.wIsSetShadowPw = "Y";
                            _newCust.wTelbCreditType = pRt.pTelbCreditType;
                            _newCust.wTelbSMS = fakeCustTelSms;
                            _newCust.wTelbCurrCode = pRt.pCurrCode;
                            _newCust.wTelbWrittenLang = fakeSmsLangCd;
                            _newCust.wTelbCredit = 0;
                            _newCust.wUpdBy = 1000000000;
                            _newCust.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _newCust.wTelbBPlayRatio = pRt.pRatio;
                            _newCust.wTelbNotifyAgent = pRt.pTelbNotifyAgent;
                            _newCust.wIsSysTelbPw = 'Y';
                            _newCust.wRemark = pRt.pCustRemark;
                            _newCust.wIsTelbPremiumAcc = pRt.pIsTelbPremiumAcc;
                            _newCust.wUpLvlCustomerRid = pRt.pUpLvlCustomerRid;
                            _newCust.wTelbAcctVer = 1;
                            _newCust.wPlatform = pRt.pPlatform;

                            _newCustLst.Add(_newCust);

                            //Insert UsrSMSGroupSet - SMS
                            GetUsrSMSGroupSet_WebApiResult _newSMS_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                            _newSMS_UO_GroupSet.RecordState = "I";
                            _newSMS_UO_GroupSet.RowID = 0;
                            _newSMS_UO_GroupSet.wSeq = 0;
                            _newSMS_UO_GroupSet.wStatus = 'A';
                            _newSMS_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                            _newSMS_UO_GroupSet.wOutputType = "SMS_UO";

                            //Insert UsrSMSGroupSet - APP
                            GetUsrSMSGroupSet_WebApiResult _newAPP_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                            _newAPP_UO_GroupSet.RecordState = "I";
                            _newAPP_UO_GroupSet.RowID = 0;
                            _newAPP_UO_GroupSet.wSeq = 0;
                            _newAPP_UO_GroupSet.wStatus = 'A';
                            _newAPP_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                            _newAPP_UO_GroupSet.wOutputType = "APP_UO";

                            _newSMSGroupSetLst.Add(_newSMS_UO_GroupSet);
                            _newSMSGroupSetLst.Add(_newAPP_UO_GroupSet);

                            //Insert UsrSMSTel
                            GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();
                            string _tempTel = "";
                            string[] _telList = null;
                            List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                            Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                            // 2023-12-14 Osborn, BM 用戶不發 SMS
                            foreach (Match match in _regex.Matches(fakeCustTelSms)) {
                                _tempTel = fakeCustTelSms.Replace(match.Value, match.Value + "-");
                                _tempTel = _tempTel.Replace("--", "-");
                                _tempTel = _tempTel.Replace(" ", "");
                                _tempTel = _tempTel.Replace("+", "");
                                _telList = _tempTel.Split('-');
                            }
                            if (_telList.Count() == 2) {
                                _newSMSTelByUser.RecordState = "I";
                                _newSMSTelByUser.RowID = 0;
                                _newSMSTelByUser.wCustomerRid = _newCust.RowID;
                                _newSMSTelByUser.wType = "CUST";
                                _newSMSTelByUser.wDialCode = _telList[0];
                                _newSMSTelByUser.wTel = _telList[1];
                                _newSMSTelByUser.wSMSGrp = "SMS_GRP_TELEBET";
                                /************************
                                   R#41019, OP#14874 Bug 戶口電話區號更改 
                                   這個參數要重新傳入 2017-12-20
                                  **********************************/
                                _newSMSTelByUser.wCountryCode = "";//要傳的參數
                                _newSMSTelByUserLst.Add(_newSMSTelByUser);
                            }
                            // 2023-11-30 Osborn fix, HBet 要求回傳登入密碼
                            _customerRid = NewTelCust(new SetCustomerRt {
                                pCustomerData = _newCustLst,
                                pUsrSMSGroupSetData = _newSMSGroupSetLst,
                                pUsrSMSTel_ByUserData = _newSMSTelByUserLst
                            }, _loginPw, ref _loginPw, ref _errCode, ref _errMsg);

                            if (_errCode == (int)SCMv3ErrorCode.NoError) {
                                _cust = _dc.GetCustomer_ByRowID_WebApi(_customerRid).FirstOrDefault();
                                if (_cust != null) {
                                    //_rp.RowID = _cust.RowID;
                                    _rp.TelbCustomerID = _cust.wTelbCustomerID;
                                    _rp.TelbCustomerNumID = _cust.wTelbCustomerNumID;
                                    // 2023-12-14 Osborn , BM 用戶回傳登入密碼, 用來自動登入
                                    _rp.TelebetCustomerPW = _loginPw;
                                }
                                //Send SMS to Customer
                                SendTelebetSMS(new SendTelebetSMSRt() { CustomerRID = _customerRid, SMSType = "CreateLogin" });
                                //AddSMSRequestToApiLog("CreateLogin", _customerRid);
                            }

                            //FUND_IN 改用CALL API 不放一個
                        }
                    }
                }
                catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("newTelebetBMCustomer", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 更新電投客人資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public UpdateTelebetCustomerRp UpdateTelebetCustomer(UpdateTelebetCustomerRt pRt) {
            UpdateTelebetCustomerRp _rp = new UpdateTelebetCustomerRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
            List<GetCustomer_ByRowID_WebApiResult> _custLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _SMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            bool _checkSuccess = true;
            bool _telSMSHasUpdate = false;

            if (pRt.RowID == 0 || (pRt.pRatio < 0 || pRt.pRatio > 100)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    XElement pXML = null;
                    long? _rtnRowId = -1;

                    using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                        _cust = _dc.GetCustomer_ByRowID_WebApi(pRt.RowID).FirstOrDefault();
                        if (_cust == null) {
                            _checkSuccess = false;
                            _errCode = (int)SCMv3ErrorCode.ERR_CUST_NOT_FOUND;
                            _errMsg = SCMv3ErrorCode.ERR_CUST_NOT_FOUND.ToString();
                        }

                        if (_checkSuccess) {
                            if (_cust.wTelbSMS != pRt.pCustTelSms && !string.IsNullOrEmpty(pRt.pCustTelSms)) {
                                _telSMSHasUpdate = true;
                            }

                            _cust.wTelbSMS = string.IsNullOrEmpty(pRt.pCustTelSms) ? _cust.wTelbSMS : pRt.pCustTelSms;
                            _cust.wCustCName = string.IsNullOrEmpty(pRt.pCustCName) ? _cust.wCustCName : pRt.pCustCName;
                            _cust.wStatus = pRt.pStatus;
                            _cust.wTelbWrittenLang = string.IsNullOrEmpty(pRt.pSMSLangCd) ? _cust.wTelbWrittenLang : pRt.pSMSLangCd;
                            _cust.wTelbNotifyAgent = string.IsNullOrEmpty(pRt.pTelbNotifyAgent) ? _cust.wTelbNotifyAgent : pRt.pTelbNotifyAgent;
                            _cust.wTelbBPlayRatio = pRt.pRatio;
                            _cust.wTelbCreditType = string.IsNullOrEmpty(pRt.pTelbCreditType) ? _cust.wTelbCreditType : pRt.pTelbCreditType; ;
                            _cust.wRemark = pRt.pCustRemark;
                            _cust.wIsTelbPremiumAcc = pRt.pIsTelbPremiumAcc;

                            _custLst.Add(_cust);

                            if (_telSMSHasUpdate) {
                                //update UsrSMSTel
                                List<GetUsrSMSTel_ByUser_WebApiResult> GetUsrSMSTel_ByUser_TelbResult = _dc.GetUsrSMSTel_ByUser_WebApi("", pRt.RowID).ToList();

                                GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();

                                string _tempTel = "";
                                string[] _telList = null;
                                List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                                Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                                foreach (Match match in _regex.Matches(pRt.pCustTelSms)) {
                                    _tempTel = pRt.pCustTelSms.Replace(match.Value, match.Value + "-");
                                    _tempTel = _tempTel.Replace("--", "-");
                                    _tempTel = _tempTel.Replace(" ", "");
                                    _tempTel = _tempTel.Replace("+", "");
                                    _telList = _tempTel.Split('-');
                                }
                                if (_telList.Count() == 2) {
                                    _newSMSTelByUser.RecordState = "I";
                                    _newSMSTelByUser.RowID = 0;
                                    _newSMSTelByUser.wCustomerRid = pRt.RowID;
                                    _newSMSTelByUser.wType = "CUST";
                                    _newSMSTelByUser.wDialCode = _telList[0];
                                    _newSMSTelByUser.wTel = _telList[1];
                                    _newSMSTelByUser.wSMSGrp = "SMS_GRP_TELEBET";
                                    /************************
                                       R#41019, OP#14874 Bug 戶口電話區號更改 
                                       這個參數要重新傳入 2017-12-20
                                      **********************************/
                                    _newSMSTelByUser.wCountryCode = "";//要傳的參數
                                    _SMSTelByUserLst.Add(_newSMSTelByUser);
                                }
                                //Delete Old record.
                                foreach (var item in GetUsrSMSTel_ByUser_TelbResult) {
                                    item.RecordState = "D";
                                    _SMSTelByUserLst.Add(item);
                                }

                            }

                            string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(_custLst).InnerXml;
                            string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(_SMSTelByUserLst, "DataSet", "UsrSMSTelRecord").InnerXml;

                            pXML = XElement.Parse(_pXMLStr);
                            pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                            _dc.SetCustomer(pXML, 'U', 33, "", 'Y', ref _rtnRowId, ref _errCode, ref _errMsg);

                            if (_errCode == (int)SCMv3ErrorCode.NoError) {
                                _rp.RowID = _cust.RowID;
                                _rp.TelbCustomerID = _cust.wTelbCustomerID;
                                _rp.TelbCustomerNumID = _cust.wTelbCustomerNumID;
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("updateTelebetCustomer", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 加減點數報表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTelebetCreditTranRp GetTelebetCreditTran(GetTelebetCreditTranRt pRt) {
            GetTelebetCreditTranRp _rp = new GetTelebetCreditTranRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<SCM_GetTelebetCreditTranResult> _lst = new List<SCM_GetTelebetCreditTranResult>();
                    _lst = _dc.SCM_GetTelebetCreditTran(pRt.pAgentCodeIn, pRt.pUpLvlCustomerRid, pRt.pTelbCustomerID, pRt.pTelbCreditType, pRt.pActionType, pRt.pFromDate, pRt.pToDate, pRt.pPlatform, pRt.pPageNo, pRt.pPageSize).ToList();

                    if (_lst.Any()) {
                        _rp.TotRecCount = _lst.Select(s => s.TotRecCount).FirstOrDefault() ?? 0;
                        _rp.TotCustWinLossAmt = _lst.Select(s => s.TotCustWinLossAmt).FirstOrDefault() ?? 0;
                        _rp.TotAgentWinLossAmt = _lst.Select(s => s.TotAgentWinLossAmt).FirstOrDefault() ?? 0;
                        _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<GetTelebetCreditTranData>()).ToList();
                    }
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getTelebetCreditTran", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 代理資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentDetailsRp GetAgentDetails(GetAgentDetailsRt pRt) {
            GetAgentDetailsRp _rp = new GetAgentDetailsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCode_Old)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SCM_GetAgentByAgentCode_OldResult> _lst = new List<SCM_GetAgentByAgentCode_OldResult>();
                        _lst = _dc.SCM_GetAgentByAgentCode_Old(pRt.pAgentCode_Old, ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentDetailsRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("getAgentDetails", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// GetCurrencyListByDate
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCurrFxRateListRp GetCurrFxRateList(GetCurrFxRateListRt pRt) {
            GetCurrFxRateListRp _rp = new GetCurrFxRateListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.Type)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<GetCurrFxRateListResult> _lst = new List<GetCurrFxRateListResult>();
                        _lst = _dc.GetCurrFxRateList(pRt.Type, pRt.YearMth, pRt.Date).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<GetCurrFxRateListData>()).ToList();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetCurrFxRateList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 帳房資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCageDetailsRp GetCageDetails(GetCageDetailsRt pRt) {
            GetCageDetailsRp _rp = new GetCageDetailsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUsrId)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SCM_GetUsrByUsrIdResult> _lst = new List<SCM_GetUsrByUsrIdResult>();
                        _lst = _dc.SCM_GetUsrByUsrId(pRt.pUsrId, ref _errCode, ref _errMsg).ToList();

                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetCageDetailsRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("getCageDetails", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 錢包出入數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTelebetWalletTranRp GetTelebetWalletTran(GetTelebetWalletTranRt pRt) {
            GetTelebetWalletTranRp _rp = new GetTelebetWalletTranRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<SCM_GetTelebetWalletTranResult> _lst = new List<SCM_GetTelebetWalletTranResult>();
                    _lst = _dc.SCM_GetTelebetWalletTran(pRt.pAgentCode, pRt.pCurrCode, pRt.pFDate, pRt.pTDate, "",pRt.pGameType, pRt.pPageNumber, pRt.pPageSize).ToList();

                    if (_lst.Any()) {
                        _rp.TotRecCount = _lst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                        _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<TelebetWalletTranData>()).ToList();
                    }
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("getTelebetWalletTran", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region Member Site Call
        /// <summary>
        /// 客人登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetCustLoginRp TelebetCustLogin(TelebetCustLoginRt pRt) {
            TelebetCustLoginRp _rp = new TelebetCustLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    SCM_TelbCustLoginResult _result = new SCM_TelbCustLoginResult();
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        List<SCM_ActionCustLoginResult> _lst = new List<SCM_ActionCustLoginResult>();
                        SCM_ActionCustLoginResult _custLoginData = new SCM_ActionCustLoginResult();
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        _lst = _dc.SCM_ActionCustLogin(pRt.LoginID, _symCrpt.Encrypt(pRt.LoginPW), pRt.ByPassLogin, ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)SCMv3ErrorCode.NoError) {
                            _custLoginData = _lst.FirstOrDefault();

                            _rp = _dc.SCM_GetTelbCustInfoByCustomerRID(_custLoginData.RowID).FirstOrDefault().CastWithPropertyNames<TelebetCustLoginRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("telebetCustLogin", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? JsonConvert.SerializeObject(_rp) : JsonConvert.SerializeObject(new SCMv3Exception(_errCode, _errMsg)), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V2 客人部份提取
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetFundOutRp TelebetFundOut(TelebetFundOutRt pRt) {
            TelebetFundOutRp _rp = new TelebetFundOutRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    // make sure pCustCurTableBal correct with game hist
                    // calculate withdrawing win amount or capital amount
                    _dc.MTB_ActionTelebetFundOut(pRt.pAdmissionID, pRt.pRefRID, pRt.pCustCurTableBal, pRt.pFundOutAmt, 10, 0, Guid.NewGuid().ToString(), ref _errCode, ref _errMsg);
                    //if (_errCode == (int)SCMv3ErrorCode.NoError) {
                    //    _dc.MTB_ActionTelebetFundOutProcess(pRt.pAdmissionID, pRt.pRefRID, 0, Guid.NewGuid().ToString(), ref _errCode, ref _errMsg);
                    //}
                }

            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetFundOut", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? JsonConvert.SerializeObject(_rp) : JsonConvert.SerializeObject(new SCMv3Exception(_errCode, _errMsg)), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V1,V2 客人離場
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetExitRp TelebetExit(TelebetExitRt pRt) {
            TelebetExitRp _rp = new TelebetExitRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    // make sure pCustCurTableBal correct with game hist
                    // insert checkout table
                    _dc.MTB_ActionTelebetExit(pRt.pAdmissionID, pRt.pRefRID, pRt.pCustCurTableBal, pRt.pTableNo, 10, 0, Guid.NewGuid().ToString(), ref _errCode, ref _errMsg);

                    if (_errCode == (int)SCMv3ErrorCode.NoError) {
                        List<SCM_GetTelbCustInfoByAdmissionIDResult> _lst = new List<SCM_GetTelbCustInfoByAdmissionIDResult>();
                        _lst = _dc.SCM_GetTelbCustInfoByAdmissionID(pRt.pAdmissionID).ToList();
                        if (_lst.Any()) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<TelebetExitRp>();
                        }
                    }
                }

            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetExit", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? JsonConvert.SerializeObject(_rp) : JsonConvert.SerializeObject(new SCMv3Exception(_errCode, _errMsg)), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V1 客人要求買點數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetFundInRequestRp TelebetFundInRequest(TelebetFundInRequestRt pRt) {
            TelebetFundInRequestRp _rp = new TelebetFundInRequestRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _telebetTranDtlRID = 0;
            try {
                if (pRt.pZoneCD != ""
                    && pRt.pAdmissionID > 0
                    && !string.IsNullOrEmpty(pRt.pAgentCodeIn)
                    && pRt.pCustomerRID != 0
                    && !string.IsNullOrEmpty(pRt.pCurrCode)
                    && pRt.pAmount > 0
                    && pRt.pRefRID > 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.MTB_ActionTelebetFundInRequest(pRt.pZoneCD, pRt.pAdmissionID, pRt.pAgentCodeIn, pRt.pCustomerRID, pRt.pCurrCode, pRt.pAmount, pRt.pRefRID, 0, ref _errCode, ref _errMsg, ref _telebetTranDtlRID);

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.TelebetTranDtlRowID = _telebetTranDtlRID ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetFundInRequest", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V2 客人要求買點數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public EasybetFundInRequestRp EasybetFundInRequest(EasybetFundInRequestRt pRt) {
            EasybetFundInRequestRp _rp = new EasybetFundInRequestRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _telebetTranDtlRID = 0;
            try {
                if (pRt.pZoneCD != ""
                    && pRt.pAdmissionID > 0
                    && !string.IsNullOrEmpty(pRt.pAgentCodeIn)
                    && pRt.pCustomerRID != 0
                    && !string.IsNullOrEmpty(pRt.pCurrCode)
                    && pRt.pAmount > 0
                    && pRt.pRefRID > 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.MTB_ActionEasybetFundInRequest(pRt.pZoneCD, pRt.pAdmissionID, pRt.pAgentCodeIn, pRt.pCustomerRID, pRt.pCurrCode, pRt.pAmount, pRt.pRefRID, 0, ref _errCode, ref _errMsg, ref _telebetTranDtlRID);

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.TelebetTranDtlRowID = _telebetTranDtlRID ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("easybetFundInRequest", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// V2 點數轉移去 V1 玩法
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetFundInFromEasyBetRp TelebetFundInFromEasyBet(TelebetFundInFromEasyBetRt pRt) {
            TelebetFundInFromEasyBetRp _rp = new TelebetFundInFromEasyBetRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _telebetTranDtlRID = 0;

            int _defaultMainCompNo = int.Parse(ConfigurationManager.AppSettings["DefaultMainCompNo"].ToString());

            try {
                if (pRt.pAdmissionIDFrom > 0
                    && pRt.pAmount > 0
                    && pRt.pRefRID > 0) {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        // 2023-07-24 Osborn add pGameType, 雙錢包的遊戲類型
                        _dc.MTB_ActionTelebetFundInFromEasyBet(pRt.pAdmissionIDFrom, pRt.pAdmissionIDTo, pRt.pAmount, pRt.pCustCurTableBalFrom, pRt.pCustCurTableBalTo, pRt.pRefRID, _defaultMainCompNo, 0, Guid.NewGuid().ToString(),pRt.pGameType, ref _telebetTranDtlRID, ref _errCode, ref _errMsg);

                        if (_errCode == (int)SCMv3ErrorCode.NoError) {
                            _rp.TelebetTranDtlRowID = _telebetTranDtlRID ?? 0;
                        }
                    }
                } else {
                    _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("telebetFundInFromEasyBet", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? JsonConvert.SerializeObject(_rp) : JsonConvert.SerializeObject((new SCMv3Exception(_errCode, _errMsg))), _errCode == 0 ? 200 : 400, 0, pRt.pAdmissionIDFrom.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// SYNC 投注記錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SyncGameHistRp SyncGameHistory(SyncGameHistRt pRt) {
            DateTime _now = DateTime.UtcNow;
            List<SyncGameHistModel> _result = new List<SyncGameHistModel>();
            SyncGameHistRp _rp = new SyncGameHistRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            List<SetTelebetGameHistModel> _spXMLParamLst = new List<SetTelebetGameHistModel>();
            string _pXMLSting = string.Empty;

            if (pRt == null || !pRt.pDataList.Any() || pRt.pDataList.Where(q => q.AdmissionID <= 0).Any()) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    int _defaultMainCompNo = int.Parse(ConfigurationManager.AppSettings["DefaultMainCompNo"].ToString());

                    foreach (var _data in pRt.pDataList) {
                        _spXMLParamLst.Add(new SetTelebetGameHistModel() {
                            ZoneCd = _data.ZoneCd,
                            // 暫時見 UTC format 就當係 +0800, 上左幾日後可以改番完全跟 timezone 做 translate
                            TranDateTime = (_data.TranDateTime.Kind == DateTimeKind.Utc ? _data.TranDateTime : _data.TranDateTime.ToUniversalTime().AddHours(8)).ToString(Share.WebAPI.Global.Constants.ConstantString.STR_DATETIME_LONG),
                            AdmissionID = _data.AdmissionID,
                            TranTypeCd = _data.TranTypeCd,
                            // 2023-07-21 Osborn add, 雙錢包需要的遊戲類型, e.g. BA, NN
                            wGameType = _data.GameTypeCd,
                            BetAmt = _data.BetAmt,
                            BetResult = _data.BetResult,
                            WinlossAmt = _data.TranTypeCd == "BH" ? _data.CashChipAmt + _data.NNChipAmt : 0,
                            CashChipAmt = _data.CashChipAmt,
                            NNChipAmt = _data.NNChipAmt,
                            SwitchZoneCount = _data.SwitchZoneCount,

                            ImportRID = _data.ImportRID,
                            FundInRID = _data.FundInRID,
                            HasSeat = _data.HasSeat,

                            UpdBy = _data.UpdBy,
                            RecordState = _data.Action == "C" ? "D" : "I"
                        });
                    }

                    _pXMLSting = Transform.ToXML<SetTelebetGameHistModel>(_spXMLParamLst).InnerXml;

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        var _spResult = _dc.SetTelebetGameHist(XElement.Parse(_pXMLSting), _defaultMainCompNo, 0, Guid.NewGuid().ToString(), 'Y', ref _errCode, ref _errMsg);
                        if (_errCode == 0) {
                            //_rp.wData = (from x in _spResult select new SyncGameHistModel() {
                            //    RowID = x.RowID ?? 0
                            //}).ToList();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("syncGameHistory", _now, JsonConvert.SerializeObject(pRt), _errCode == 0 ? "" : JsonConvert.SerializeObject(new SCMv3Exception(_errCode, _errMsg)), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// SCM 轉場館
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ChangeZoneRp ChangeZone(ChangeZoneRt pRt) {
            ChangeZoneRp _rp = new ChangeZoneRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            List<SetTelebetChageZoneModel> _spXMLParamLst = new List<SetTelebetChageZoneModel>();
            string _pXMLSting = string.Empty;

            int _defaultMainCompNo = int.Parse(ConfigurationManager.AppSettings["DefaultMainCompNo"].ToString());

            if (pRt == null || pRt.AdmissionID <= 0 || string.IsNullOrEmpty(pRt.ToZoneCd)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    _spXMLParamLst.Add(new SetTelebetChageZoneModel() {
                        RowID = 0,
                        CrtTimestamp = Utils.Now,
                        AdmissionID = pRt.AdmissionID,
                        FromZoneCD = pRt.FromZoneCd,
                        ToZoneCD = pRt.ToZoneCd,
                        TableCheckOutAmt = pRt.CustCurTableBal,
                        RecordState = "I"
                    });

                    _pXMLSting = Transform.ToXML<SetTelebetChageZoneModel>(_spXMLParamLst).InnerXml;

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        var _spResult = _dc.SetTelebetChangeZone(XElement.Parse(_pXMLSting), _defaultMainCompNo, 0, Guid.NewGuid().ToString(), 'Y', ref _errCode, ref _errMsg);
                        if (_errCode == 0) {
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("ChangeZone", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.AdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        /// <summary>
        /// 設定客人登入密碼
        /// </summary>
        /// <param name="pRt"></param>
        public SetCustomerLoginPwRp SetCustomerLoginPw(SetCustomerLoginPwRt pRt) {
            SetCustomerLoginPwRp _rp = new SetCustomerLoginPwRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pCustomerRID == 0 || string.IsNullOrWhiteSpace(pRt.pOldPassword) || string.IsNullOrWhiteSpace(pRt.pNewPassword)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        _dc.SCM_SetCustomerLoginPw(pRt.pCustomerRID, _symCrpt.Encrypt(pRt.pOldPassword), _symCrpt.Encrypt(pRt.pNewPassword), ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("setCustomerLoginPw", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(""), _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 海外現場路紙機收本金/輸贏數/離枱數
        /// <summary>
        /// 海外現場路紙機收本金/輸贏數/離枱數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetPitGamingInfoRp SetPitGamingInfo(SetPitGamingInfoRt pRt) {
            SetPitGamingInfoRp _rp = new SetPitGamingInfoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.pDataList == null || pRt.pDataList.Where(s => s.AdmissionID <= 0 || string.IsNullOrEmpty(s.RecType)).Any()) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPitGamingInfoModel>(pRt.pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_SetPitGamingInfo(pXML, 0, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("setPitGamingInfo", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 電投/好E投實時下水監察訊息(E城)
        /// <summary>
        /// 電投/好E投實時下水監察訊息
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TelebetMonitoringSMSRp TelebetMonitoringSMS(TelebetMonitoringSMSRt pRt) {
            TelebetMonitoringSMSRp _rp = new TelebetMonitoringSMSRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || string.IsNullOrEmpty(pRt.GamingType) || string.IsNullOrEmpty(pRt.ConditionType) || pRt.AdmissionID == 0 || string.IsNullOrEmpty(pRt.CustID)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    XElement pXML = null;
                    List<TelebetMonitoringSMSRt> _lst = new List<TelebetMonitoringSMSRt>();
                    _lst.Add(pRt);
                    string _pXMLStr = Transform.ToXML<TelebetMonitoringSMSRt>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_GenTeleBetMonitoringSMS(pXML, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("telebetMonitoringSMS", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.AdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 營運電投轉枱追蹤訊息(E城)
        /// <summary>
        /// 營運電投轉枱追蹤訊息
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public OpTelebetMonitoringSMSRp OpTelebetMonitoringSMS(OpTelebetMonitoringSMSRt pRt) {
            OpTelebetMonitoringSMSRp _rp = new OpTelebetMonitoringSMSRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.AdmissionID == 0 || string.IsNullOrEmpty(pRt.TableNo) || pRt.SeatID == 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_OpTeleBetMonitoringSMS("TRANSTABLE", pRt.AdmissionID, pRt.TableNo, 0, pRt.SeatID);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("opTelebetMonitoringSMS", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, pRt.AdmissionID.ToString());
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 第一口電投訊息(E城)
        /// <summary>
        /// 第一口電投訊息
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public StartTeleBettingSMSRp StartTeleBettingSMS(StartTeleBettingSMSRt pRt) {
            StartTeleBettingSMSRp _rp = new StartTeleBettingSMSRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.CustomerRID <= 0 || pRt.CapitalAmt <= 0 || string.IsNullOrEmpty(pRt.Gunner)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_StartTeleBettingSMS(pRt.CustomerRID, pRt.CapitalAmt, pRt.Gunner, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("startTeleBettingSMS", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 重發密碼（代理戶口/電投戶口）（E城)
        /// <summary>
        /// 重發密碼（代理戶口/電投戶口）（E城）/ 重設密碼(代理戶口/電投戶口)（E城）/ 新增客人(代理戶口/電投戶口)（E城）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ResendPasswordRp ResendPassword(ResendPasswordRt pRt) {
            ResendPasswordRp _rp = new ResendPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.CustomerRID <= 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    //Send SMS to Customer
                    SendTelebetSMS(new SendTelebetSMSRt() { CustomerRID = pRt.CustomerRID, SMSType = "ResendPw" });

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("resendPassword", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 代理登入密碼（代理戶口）（E城）
        /// <summary>
        /// 代理登入密碼（代理戶口）（E城）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ResetPasswordRp ResetPassword(ResetPasswordRt pRt) {
            ResetPasswordRp _rp = new ResetPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);

            if (pRt == null || string.IsNullOrEmpty(pRt.UserType) || !((pRt.UserType == "AGENT" && !string.IsNullOrEmpty(pRt.AgentCodeIn)) || ((pRt.UserType == "CUST" || pRt.UserType == "FOLL") && pRt.CustomerRID > 0))) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    if (pRt.UserType == "AGENT") {
                        using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                            GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pRt.AgentCodeIn).FirstOrDefault();

                            if (_agent != null) {
                                int _rndInt;
                                string _wWebPassword = "";
                                _rndInt = _rnd1.Next(100000, 999999);
                                // Action Code
                                _wWebPassword = _rndInt.ToString();
                                // Encrypt
                                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                                _agent.wWebPassword = _symCrpt.Encrypt(_wWebPassword);
                                _agent.wIsSysTelbPw = 'Y';

                                //Update mAgent
                                List<GetAgent_ByKeyResult> _agentLst = new List<GetAgent_ByKeyResult>();
                                _agentLst.Add(_agent);

                                XElement pXML = null;
                                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_agentLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);

                                _dc.SetAgentUpdate("", ref _errCode, ref _errMsg, 33, "U", pXML, true, null, null);

                                if (_errCode == 0) {
                                    //Send SMS to Agent.
                                    using (SCM_SUNERPDataContext _sunerpDc = new SCM_SUNERPDataContext(__cs)) {
                                        _sunerpDc.CommandTimeout = 45;

                                        _sunerpDc.SCM_TelbAgentResetWebPasswordSMS(pRt.AgentCodeIn, ref _errCode, ref _errMsg);
                                    }

                                }
                            } else {
                                _errCode = (int)SCMv3ErrorCode.ERR_AGENT_NOT_FOUND;
                                _errMsg = SCMv3ErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                            }
                        }
                    } else if (pRt.UserType == "CUST") {
                        using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                            GetCustomer_ByRowID_WebApiResult _cust = _dc.GetCustomer_ByRowID_WebApi(pRt.CustomerRID).FirstOrDefault();
                            if (_cust != null) {
                                int _rndInt;
                                string _actionCode = "";
                                string _encrptActionCode = "";

                                int _rndInt_shadowPw;
                                string _shadowPw = "";
                                string _encrptShadowPw = "";

                                long? _rtnRowId = -1;

                                _rndInt = _rnd1.Next(100000, 999999);
                                _actionCode = _rndInt.ToString();
                                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _encrptActionCode = _symCrpt.Encrypt(_actionCode);

                                //Set value in mcustomer
                                _cust.wTelbPw = _encrptActionCode;
                                _cust.wIsSysTelbPw = 'Y';

                                //check shadow account
                                if (_cust.wIsTelbet == 'Y' && string.IsNullOrEmpty(_cust.wTelbShadowLoginID)) {
                                    _cust.wIsSetShadowPw = "Y";
                                    //Create Shadow password.
                                    _rndInt_shadowPw = _rnd1.Next(100000, 999999);
                                    _shadowPw = _rndInt_shadowPw.ToString();
                                    _encrptShadowPw = _symCrpt.Encrypt(_shadowPw);
                                    _cust.wTelbShadowLoginPw = _encrptShadowPw;
                                }

                                List<GetCustomer_ByRowID_WebApiResult> _custLst = new List<GetCustomer_ByRowID_WebApiResult>();
                                _custLst.Add(_cust);

                                XElement pXML = null;
                                string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(_custLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);

                                _dc.SetCustomer(pXML, 'U', 33, "", 'N', ref _rtnRowId, ref _errCode, ref _errMsg);

                                if (_errCode == 0) {
                                    //Send SMS to Customer
                                    SendTelebetSMS(new SendTelebetSMSRt() { CustomerRID = _cust.RowID, SMSType = "ResetPw" });
                                    //AddSMSRequestToApiLog("ResetPw", _cust.RowID);
                                }
                            } else {
                                _errCode = (int)SCMv3ErrorCode.ERR_CUST_NOT_FOUND;
                                _errMsg = SCMv3ErrorCode.ERR_CUST_NOT_FOUND.ToString();
                            }

                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("resetPassword", _now, JsonConvert.SerializeObject(pRt), string.Empty, _errCode == 0 ? 200 : 400, 0, "");
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region Private Function
        private void InspectError(int? pErrCd, string pErrMsg) {
            if (pErrCd != (int)SCMv3ErrorCode.NoError)
                throw new SCMv3Exception(pErrCd, pErrMsg);
        }
        // 2023-11-30 Osborn fix, HBet 要求回傳登入密碼
        private long NewTelCust(SetCustomerRt pRt,string specificLoginPw,ref string loginPw, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                    _dc.CommandTimeout = 45;
                    XElement pXML = null;
                    //wTelbCustomer 電投客人
                    foreach (var row in pRt.pCustomerData) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                        if (row.wIsSetPassword == "Y") {
                            //byte[] _rndByte = new byte[4];
                            int _rndInt;
                            int _genCount = 0;
                            string _actionCode = "";
                            string _encrptActionCode = "";
                            // 2023-11-30 Osborn fix, 如果沒有特別指定登入密碼, 就用亂數產生一組
                            if (string.IsNullOrEmpty(specificLoginPw)) {
                                _rndInt = _rnd1.Next(100000, 999999);
                                _actionCode = _rndInt.ToString();
                                loginPw = _actionCode;
                            }
                            else {
                                _actionCode = specificLoginPw;
                                loginPw = _actionCode;
                            }
                            _genCount = _genCount + 1;
                            // Check Existed
                            _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                            row.wTelbPw = _encrptActionCode;

                        }
                        if (row.wIsSetShadowPw == "Y") {
                            string _shadowPw = _rnd1.Next(100000, 999999).ToString();
                            row.wTelbShadowLoginPw = _symCrpt.Encrypt(_shadowPw);
                        }
                        GetSysTable_ByItemCodeResult _sendSmsResult = _dc.GetSysTable_ByItemCode("IS_ENABLE_SMS_AGENT_WEBPW").FirstOrDefault();
                        string _sendSMSRight = _sendSmsResult != null ? _sendSmsResult.wValue : "";
                    }
                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(pRt.pCustomerData).InnerXml;
                    string _pXMLStr_UsrSMSGroupSet_Telb = Transform.ToXML<GetUsrSMSGroupSet_WebApiResult>(pRt.pUsrSMSGroupSetData, "DataSet", "UsrSMSGroupSetRecord").InnerXml;
                    string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(pRt.pUsrSMSTel_ByUserData, "DataSet", "UsrSMSTelRecord").InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSGroupSet_Telb));
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                    _dc.SetCustomer(pXML, 'I', 33, "", 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);

                    if (pErrCode == null || pErrCode == 0) {
                        if (string.IsNullOrEmpty(pMsg)) {
                            pMsg = "OK";
                        } else if (pMsg.ToUpper() == "OK") {
                            pMsg = "OK";
                        }
                    }
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("NewTelebetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void AddSMSRequestToApiLog(string pSMSType, long pCustomerRid) {
            string _smsProviderUrl = "";
            using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                _smsProviderUrl = _dc.SCM_GetSysTable_ByItemCode("SMS_TELB_PROVIDER_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
            }
            Dictionary<string, string> _dictInt = new Dictionary<string, string>();

            // Internal SMS
            _dictInt.Add("systemId", "ACSRollex");
            _dictInt.Add("licenseKey", "4f59dbc7-f478-46a7-8090-cecd80532b0a");
            _dictInt.Add("apiName", "SendTelebetSMS");
            _dictInt.Add("smsType", pSMSType);
            _dictInt.Add("customerRid", pCustomerRid.ToString());

            string populatedEndPoint = Utils.CreateFormattedPostRequest(_dictInt);
            WriteApiLog(33, "sms_TelbRequest", _smsProviderUrl, populatedEndPoint.ToString(), "O", "Rollex", String.Empty, pCustomerRid, "O", DateTime.UtcNow.AddHours(8), "");

        }

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (SCMDataContext _dc = new SCMDataContext(__csMary)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        private void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey) {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-mtb-" + Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "SCMV3",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid,
                    AdditionalKey = pAdditionalKey
                };

                Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }

        private void SendTelebetSMS(SendTelebetSMSRt pRt) {
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.CustomerRID <= 0 || string.IsNullOrEmpty(pRt.SMSType)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (SCM_SUNERPDataContext _dc = new SCM_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.SCM_SendTelebetSMS(pRt.CustomerRID, pRt.SMSType, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }
        }

        #endregion

    }
}
