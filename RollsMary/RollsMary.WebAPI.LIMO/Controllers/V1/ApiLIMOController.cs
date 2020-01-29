//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.LIMO.DataContext;
using RollsMary.WebAPI.LIMO.Models;
using RollsMary.WebAPI.LIMO.Service;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.LIMO.Controllers.V1 {

    public class ApiLIMOController : ApiController {
        LimoWebApiInfo _webApiInfo = new LimoWebApiInfo();
        private string __errMsg = string.Empty;
        private string __dtFormat = "yyyy-MM-dd HH:mm:ss";
        private string __dFormat = "yyyy-MM-dd";
        private string __dtFormat_detail = "yyyy-MM-dd HH:mm:ss.fff";
        private string __dtFormat_full = "yyyy-MM-dd HH:mm:ss.fffffff";

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //  1.1 SyncExpense
        [HttpPost]
        public LIMO_ExpenSync SyncExpense(LIMO_SetExpRt _rp) {
            LIMO_ExpenSync _rtn = new LIMO_ExpenSync();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.AgentId)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId;";
                        _isValid = false;
                    }
                    if (_rp.CompNo == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: CompNo;";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.LimoSysId)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: RefSysId;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: All parameters;";
                    _isValid = false;
                }
                if (_isValid) {

                    // long _rowID;
                    // long.TryParse(_rp.AgentId, out _rowID);
                    long? _sRowID = 0;
                    int? _sErrCode = 0;
                    string _sErrMsg = "";
                    List<LIMO_SetExpTranResult> _resultLst = _webApiInfo.LIMO_SetExpTran(_rp, ref __errMsg, ref _sRowID, ref _sErrCode, ref _sErrMsg);
                    if (_sErrCode == 0) {
                        _rtn.AcsId = _sRowID.ToString();
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";

                    } else {
                        _rtn.AcsId = "";
                        _rtn.wSuccess = false;
                        _rtn.wMsg = _sErrMsg;
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        // 2.1 Get Agent Summary
        [HttpPost]
        public LIMO_AgentInfo AgentSummary(LIMO_GetAgentRt _rp) {
            LIMO_AgentInfo _rtn = new LIMO_AgentInfo();

            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_code; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    LIMO_GetAgentInfoResult _info = _webApiInfo.LIMO_GetAgentInfo(_rp, ref __errMsg);
                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found by Agent Code ";
                        _isValid = false;
                        return _rtn;
                    }
                    _rtn.agent_rid = _info.wAgentCodeIn;
                    _rtn.agent_name = _info.wAgentCName;
                    _rtn.agent_tel = _info.wTel;
                    _rtn.agent_type = _info.wAccountType;
                    /*_rtn.agent_tiers = _info.wAgentTiers*/
                    ;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Get Customer Profile
        [HttpPost]
        public LIMO_CustomerProfileList GetCustomerProfile(LIMO_GetCustomerProfileRt _rp) {
            LIMO_CustomerProfileList _rtn = new LIMO_CustomerProfileList();
            _rtn.Data = new List<LIMO_CustomerProfileList.LIMO_CustomerProfile>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetCustomerProfileRt() { };
                    }
                    List<LIMO_GetCustomerProfileResult> _info = _webApiInfo.LIMO_GetCustomerProfile(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found by Date Rage ";
                        return _rtn;
                    }

                    //get Agent List
                    var _q =
                        from agentlist in _info
                        group agentlist by agentlist.AgentId into newGroup
                        where newGroup.Key != null
                        orderby newGroup.Key
                        select new { wAgentCodeIn = newGroup.Key };

                    List<LIMO_GetCustomerProfile_Tel_Agent> _agentlist = new List<LIMO_GetCustomerProfile_Tel_Agent>();
                    _q.ToList().ForEach(e => _agentlist.Add(e.CastWithPropertyNames<LIMO_GetCustomerProfile_Tel_Agent>()));

                    List<LIMO_GetCustomerProfile_TelResult> _info_Tel = _webApiInfo.LIMO_GetCustomerProfile_Tel(new LIMO_GetCustomerProfile_TelRt() { pAgentList = _agentlist }, ref __errMsg);


                    var _preAgent = new LIMO_CustomerProfileList.LIMO_CustomerProfile();

                    foreach (var _item in _info) {
                        // Check if it should create an new object
                        if (_item.AgentId != _preAgent.AgentId) {
                            var _temp = new LIMO_CustomerProfileList.LIMO_CustomerProfile {
                                AgentId = _item.AgentId,
                                AgentName = _item.AgentName,
                                AgentCode = _item.AgentCode,
                                AgentCodeOld = _item.AgentCodeOld,
                                AgentCodeSrc = _item.AgentCodeSrc,
                                LineGrp = _item.LineGrp,
                                Sex = _item.Sex.ToString(),
                                IsShareholder = _item.IsShareholder,
                                AgentLevel = _item.AgentLevel.GetValueOrDefault(),
                                MarketLevelType = _item.MarketLevelType,
                                StopExp = _item.StopExp.ToString(),
                                PhoneNo = _item.PhoneNo,
                                Status = _item.Status.ToString(),
                                //2019-01-31 因有OP#24942, OP#25336  bug， 爲避免出錯，時間加上毫秒 __dtFormat --> __dtFormat_detail
                                //2019-07-07 ____dtFormat_detail --> __dtFormat_full
                                UpdDatetime = ((DateTime)_item.UpdDatetime).ToString(__dtFormat_full),
                                AccountType = _item.wAccountType,
                                IsNewAccount = (System.DateTime.UtcNow.AddHours(8).Subtract((DateTime)_item.wCreateDate).Days < 15) ? "Y" : "N",
                                AuthType = _item.wType,
                                UpLvlAgentId = _item.wUpLvlAgentCodeIn,
                                CreateDate = ((DateTime)_item.wCreateDate).ToString(__dtFormat),
                                IsMarketingClient = _item.IsMarketingClient,
                                Country = _item.wCountry,
                                Province = _item.wProvince,
                                City = _item.wCity,
                                County = _item.wCounty,
                                Street = _item.wStreet,
                                IsPatron = _item.wIsPatron.ToString(),
                                HiddenBossName = _item.wHiddenBossName,
                                wAuthIdentity = _item.wAuthIdentity,
                                AgentType = _item.wAgentType,
                                MthendName = _item.wMthendName,
                                MthendSubname = _item.wMthendSubname,
                                MthendCode = _item.wMthendCode,
                                Arrears100Days = _item.wArrears100Days,
                                MembershipDueDateTime = (_item.wMembershipDueDateTime == null) ? null : ((DateTime)_item.wMembershipDueDateTime).ToString(__dtFormat_full),
                                MembershipLevelDueDateTime = (_item.wMembershipLevelDueDateTime == null) ? null : ((DateTime)_item.wMembershipLevelDueDateTime).ToString(__dtFormat_full),
                                BigPlayer1000 = _item.wBigPlayer1000,
                                BigPlayer3000 = _item.wBigPlayer3000,
                                BigPlayer5000 = _item.wBigPlayer5000,
                                AccountTypeName = _item.wAccountTypeName,
                                AccountTypeSubName = _item.wAccountTypeSubName,
                                IsAuthFreeCar = _item.wIsAuthFreeCar,
                                IsAuthChargedCar = _item.wIsAuthChargedCar,
                                DeFreezeGift = _item.wDeFreezeGift,
                                DeFreezeService = _item.wDeFreezeService,
                                FreezeGift = _item.wFreezeGift,
                                FreezeService = _item.wFreezeService,
                                RemarkHistoryList = new List<LIMO_CustomerProfileList.LIMO_CustomerProfile.RemarkHistory>(),
                                TelList = new List<LIMO_CustomerProfileList.LIMO_CustomerProfile.TelModel>()
                            };
                            if (_item.DescId != null) {
                                _temp.RemarkHistoryList.Add(new LIMO_CustomerProfileList.LIMO_CustomerProfile.RemarkHistory {
                                    DescId = _item.DescId,
                                    DescDetail = _item.DescDetail,
                                    DescCreatedOn = ((DateTime)_item.DescCreatedOn).ToString(__dtFormat),
                                    DescOwner = _item.DescOwner,
                                    DescStatus = _item.DescStatus,
                                    Location = _item.Location,
                                    ExpireDatetime = ((DateTime)(_item.ExpireDatetime ?? DateTime.MaxValue)).ToString(__dtFormat)
                                });
                            }
                            if (_info_Tel.Where(q => q.wAgentCodeIn == _item.AgentId).Count() > 0) {
                                foreach (var Telitem in _info_Tel.Where(q => q.wAgentCodeIn == _item.AgentId)) {
                                    _temp.TelList.Add(new LIMO_CustomerProfileList.LIMO_CustomerProfile.TelModel() {
                                        wAgentCodeIn = Telitem.wAgentCodeIn,
                                        wSMSGrp = Telitem.wSMSGrp,
                                        wDialCode = Telitem.wDialCode,
                                        wTel = Telitem.wTel,
                                        wSeq = Telitem.wSeq.GetValueOrDefault()
                                    });
                                }
                            }

                            _rtn.Data.Add(_temp);
                            _preAgent = _temp;
                        } else {
                            _preAgent.RemarkHistoryList.Add(new LIMO_CustomerProfileList.LIMO_CustomerProfile.RemarkHistory {
                                DescId = _item.DescId,
                                DescDetail = _item.DescDetail,
                                DescCreatedOn = ((DateTime)_item.DescCreatedOn).ToString(__dtFormat),
                                DescOwner = _item.DescOwner,
                                DescStatus = _item.DescStatus,
                                Location = _item.Location,
                                ExpireDatetime = ((DateTime)(_item.ExpireDatetime ?? DateTime.MaxValue)).ToString(__dtFormat)
                            });
                        }
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //1.4 Get Customer Profile By Agent Code In
        [HttpPost]
        public LIMO_CustomerProfileByAgentCodeInList GetCustomerProfileByAgentCodeIn(LIMO_GetCustomerProfileByAgentCodeInRt _rp) {
            LIMO_CustomerProfileByAgentCodeInList _rtn = new LIMO_CustomerProfileByAgentCodeInList();
            _rtn.Data = new List<LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetCustomerProfileByAgentCodeInRt() { };
                    }
                    List<LIMO_GetCustomerProfileByAgentCodeInResult> _info = _webApiInfo.LIMO_GetCustomerProfileByAgentCodeInResult(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found by Date Rage ";
                        return _rtn;
                    }

                    //get Agent List
                    var _q =
                        from agentlist in _info
                        group agentlist by agentlist.AgentId into newGroup
                        where newGroup.Key != null
                        orderby newGroup.Key
                        select new { wAgentCodeIn = newGroup.Key };

                    List<LIMO_GetCustomerProfile_Tel_Agent> _agentlist = new List<LIMO_GetCustomerProfile_Tel_Agent>();
                    _q.ToList().ForEach(e => _agentlist.Add(e.CastWithPropertyNames<LIMO_GetCustomerProfile_Tel_Agent>()));

                    List<LIMO_GetCustomerProfile_TelResult> _info_Tel = _webApiInfo.LIMO_GetCustomerProfile_Tel(new LIMO_GetCustomerProfile_TelRt() { pAgentList = _agentlist }, ref __errMsg);


                    var _preAgent = new LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile();

                    foreach (var _item in _info) {
                        // Check if it should create an new object
                        if (_item.AgentId != _preAgent.AgentId) {
                            var _temp = new LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile {
                                AgentId = _item.AgentId,
                                AgentName = _item.AgentName,
                                AgentCode = _item.AgentCode,
                                AgentCodeOld = _item.AgentCodeOld,
                                AgentCodeSrc = _item.AgentCodeSrc,
                                AgentType = _item.wAgentType,
                                LineGrp = _item.LineGrp,
                                Sex = _item.Sex.ToString(),
                                IsShareholder = _item.IsShareholder,
                                AgentLevel = _item.AgentLevel.GetValueOrDefault(),
                                MarketLevelType = _item.MarketLevelType,
                                StopExp = _item.StopExp.ToString(),
                                PhoneNo = _item.PhoneNo,
                                Status = _item.Status.ToString(),
                                //2019-01-31 因有OP#24942, OP#25336  bug， 爲避免出錯，時間加上毫秒 __dtFormat --> __dtFormat_detail
                                //2019-07-07 ____dtFormat_detail --> __dtFormat_full
                                UpdDatetime = ((DateTime)_item.UpdDatetime).ToString(__dtFormat_full),
                                AccountType = _item.wAccountType,
                                //AgentTeirs = _item.wAgentTiers,
                                IsNewAccount = (System.DateTime.UtcNow.AddHours(8).Subtract((DateTime)_item.wCreateDate).Days < 15) ? "Y" : "N",
                                AuthType = _item.wType,
                                UpLvlAgentId = _item.wUpLvlAgentCodeIn,
                                CreateDate = ((DateTime)_item.wCreateDate).ToString(__dtFormat),
                                IsMarketingClient = _item.IsMarketingClient,
                                Country = _item.wCountry,
                                Province = _item.wProvince,
                                City = _item.wCity,
                                County = _item.wCounty,
                                Street = _item.wStreet,
                                IsPatron = _item.wIsPatron.ToString(),
                                HiddenBossName = _item.wHiddenBossName,
                                wAuthIdentity = _item.wAuthIdentity,
                                MthendName = _item.wMthendName,
                                MthendSubname = _item.wMthendSubname,
                                MthendCode = _item.wMthendCode,
                                Arrears100Days = _item.wArrears100Days,
                                MembershipDueDateTime = (_item.wMembershipDueDateTime == null) ? null : ((DateTime)_item.wMembershipDueDateTime).ToString(__dtFormat_full),
                                MembershipLevelDueDateTime = (_item.wMembershipLevelDueDateTime == null) ? null : ((DateTime)_item.wMembershipLevelDueDateTime).ToString(__dtFormat_full),
                                BigPlayer1000 = _item.wBigPlayer1000,
                                BigPlayer3000 = _item.wBigPlayer3000,
                                BigPlayer5000 = _item.wBigPlayer5000,
                                AccountTypeName = _item.wAccountTypeName,
                                AccountTypeSubName = _item.wAccountTypeSubName,
                                IsAuthFreeCar = _item.wIsAuthFreeCar,
                                IsAuthChargedCar = _item.wIsAuthChargedCar,

                                DeFreezeGift = _item.wDeFreezeGift,
                                DeFreezeService = _item.wDeFreezeService,
                                FreezeGift = _item.wFreezeGift,
                                FreezeService = _item.wFreezeService,
                                RemarkHistoryList = new List<LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile.RemarkHistory>(),
                                TelList = new List<LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile.TelModel>()
                            };
                            if (_item.DescId != null) {
                                _temp.RemarkHistoryList.Add(new LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile.RemarkHistory {
                                    DescId = _item.DescId,
                                    DescDetail = _item.DescDetail,
                                    DescCreatedOn = ((DateTime)_item.DescCreatedOn).ToString(__dtFormat),
                                    DescOwner = _item.DescOwner,
                                    DescStatus = _item.DescStatus,
                                    Location = _item.Location,
                                    ExpireDatetime = ((DateTime)(_item.ExpireDatetime ?? DateTime.MaxValue)).ToString(__dtFormat)
                                });
                            }
                            if (_info_Tel.Where(q => q.wAgentCodeIn == _item.AgentId).Count() > 0) {
                                foreach (var Telitem in _info_Tel.Where(q => q.wAgentCodeIn == _item.AgentId)) {
                                    _temp.TelList.Add(new LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile.TelModel() {
                                        wAgentCodeIn = Telitem.wAgentCodeIn,
                                        wSMSGrp = Telitem.wSMSGrp,
                                        wDialCode = Telitem.wDialCode,
                                        wTel = Telitem.wTel,
                                        wSeq = Telitem.wSeq.GetValueOrDefault()
                                    });
                                }
                            }

                            _rtn.Data.Add(_temp);
                            _preAgent = _temp;
                        } else {
                            _preAgent.RemarkHistoryList.Add(new LIMO_CustomerProfileByAgentCodeInList.LIMO_CustomerByAgentCodeInProfile.RemarkHistory {
                                DescId = _item.DescId,
                                DescDetail = _item.DescDetail,
                                DescCreatedOn = ((DateTime)_item.DescCreatedOn).ToString(__dtFormat),
                                DescOwner = _item.DescOwner,
                                DescStatus = _item.DescStatus,
                                Location = _item.Location,
                                ExpireDatetime = ((DateTime)(_item.ExpireDatetime ?? DateTime.MaxValue)).ToString(__dtFormat)
                            });
                        }
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Get Customer Daily Rolling
        [HttpPost]
        public LIMO_CustomerDailyRollingList GetCustomerDailyRolling(LIMO_GetCustomerDailyRollingRt _rp) {
            LIMO_CustomerDailyRollingList _rtn = new LIMO_CustomerDailyRollingList();
            _rtn.Data = new List<LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetCustomerDailyRollingRt() { };
                    }
                    List<LIMO_GetCustomerDailyRollingResult> _info = _webApiInfo.LIMO_GetCustomerDailyRolling(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found";
                        return _rtn;
                    }

                    var _preAgentPeriod = new LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling();

                    foreach (var _item in _info) {
                        // Check if it should create an new object
                        if (_item.wAgentId != _preAgentPeriod.AgentId || _item.wPeriod != _preAgentPeriod.Period) {
                            var _temp = new LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling() {
                                AgentId = _item.wAgentId,
                                Period = _item.wPeriod,
                                RollHeadCount_Current = _item.wRollHeadCnt_Curr ?? 0,
                                RollHeadCount_LastMth = _item.wRollHeadCnt_LastMth ?? 0,
                                LocalRollingMth = _item.wLocalRollingMth,
                                ForeignRollingMth = _item.wForeignRollingMth,
                                RollList = new List<LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling.Rolling>()
                            };
                            if (_item.wDate != null) {
                                _temp.RollList.Add(new LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling.Rolling() {
                                    Date = ((DateTime)_item.wDate).ToString(__dFormat),
                                    RollHeadCount = _item.wRollHeadCnt ?? 0,
                                    LocalRolling = _item.wLocalRolling,
                                    ForeignRolling = _item.wForeignRolling,
                                    //2019-01-31 OP#24942, OP#25336  戶口轉碼數Limo & Mary不一致， 經check原因是時間少傳了最後毫秒fff
                                    //__dtFormat--> __dtFormat_detail
                                    //2019-07-07 ____dtFormat_detail --> __dtFormat_full
                                    UpdDatetime = ((DateTime)_item.wUpdDatetime).ToString(__dtFormat_full)
                                });
                            }
                            _rtn.Data.Add(_temp);
                            _preAgentPeriod = _temp;
                        } else {
                            _preAgentPeriod.RollList.Add(new LIMO_CustomerDailyRollingList.LIMO_CustomerDailyRolling.Rolling() {
                                Date = ((DateTime)_item.wDate).ToString(__dFormat),
                                RollHeadCount = _item.wRollHeadCnt ?? 0,
                                LocalRolling = _item.wLocalRolling,
                                ForeignRolling = _item.wForeignRolling,
                                //2019-01-31 OP#24942, OP#25336  戶口轉碼數Limo & Mary不一致， 經check原因是時間少傳了最後毫秒fff
                                //__dtFormat--> __dtFormat_detail
                                //2019-07-07 ____dtFormat_detail --> __dtFormat_full
                                UpdDatetime = ((DateTime)_item.wUpdDatetime).ToString(__dtFormat_full)
                            });
                        }
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Get Point Commission Information
        [HttpPost]
        public LIMO_GetPointCommInfoList GetPointCommInfo(LIMO_GetPointCommInfoRt _rp) {
            LIMO_GetPointCommInfoList _rtn = new LIMO_GetPointCommInfoList();
            _rtn.Data = new List<LIMO_GetPointCommInfoList.LIMO_PointCommInfo>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetPointCommInfoRt() { };
                    }
                    List<LIMO_GetPointCommInfoResult> _info = _webApiInfo.LIMO_GetPointCommInfo(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found";
                        return _rtn;
                    }

                    foreach (var _item in _info) {
                        // Check if it should create an new object
                        var _temp = new LIMO_GetPointCommInfoList.LIMO_PointCommInfo() {
                            Type = _item.wType,
                            CurrCode = _item.wCurrCode,
                            Amount_Share = _item.wAmount_Share ?? 0,
                            Amount_NonShare = _item.wAmount_NonShare ?? 0
                        };
                        _rtn.Data.Add(_temp);
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        public LIMO_ExpTranUpdate SetExpTran_Update(LIMO_SetExpTranUpdateRt _rp) {
            LIMO_ExpTranUpdate _rtn = new LIMO_ExpTranUpdate();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_SetExpTranUpdateRt();
                    }


                    var _info = _webApiInfo.LIMO_SetExpTranUpdate(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found";
                        return _rtn;
                    }
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }


            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        [HttpPost]
        public WsMsg SetProcessLimoOrder(LIMO_SetProcessLimoOrderRt _rp) {
            WsMsg _rtn = new WsMsg();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_SetProcessLimoOrderRt();
                    }


                    var _info = _webApiInfo.LIMO_SetProcessLimoOrder(_rp, ref __errMsg);
                    if (__errMsg == "OK") {
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMsg = __errMsg;
                    }
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }


            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        [HttpPost]
        public LIMO_GetLimoOrderMaxUpdDt GetLimoOrderMaxUpdDt() {
            LIMO_GetLimoOrderMaxUpdDt _rtn = new LIMO_GetLimoOrderMaxUpdDt();

            try {
                if (ModelState.IsValid) {
                    DateTime? _info = _webApiInfo.LIMO_GetLimoOrderMaxUpdDt(ref __errMsg);
                    if (__errMsg == "OK") {
                        ////2019-07-07 ____dtFormat_detail --> __dtFormat_full
                        _rtn.maxUpdDt = _info == null ? null : ((DateTime)_info).ToString(__dtFormat_full);
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    } else {
                        _rtn.maxUpdDt = null;
                        _rtn.wSuccess = false;
                        _rtn.wMsg = __errMsg;
                    }
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }


            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        //1.7 GetCustomerIdentity
        [HttpPost]
        public LIMO_GetCustomerIdentityList GetCustomerIdentity(LIMO_GetCustomerIdentityRt _rp) {
            LIMO_GetCustomerIdentityList _rtn = new LIMO_GetCustomerIdentityList();
            _rtn.Data = new List<LIMO_GetCustomerIdentityList.LIMO_GetCustomerIdentity>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetCustomerIdentityRt() { };
                    }
                    List<LIMO_GetCustomerIdentityResult> _info = _webApiInfo.LIMO_GetCustomerIdentity(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found";
                        return _rtn;
                    }

                    foreach (var _item in _info) {
                        // Check if it should create an new object
                        var _temp = new LIMO_GetCustomerIdentityList.LIMO_GetCustomerIdentity() {
                            RowID = _item.RowID,
                            AgentId = _item.wAgentCodeIn,
                            DeptRid = _item.wDeptRid,
                            Type = _item.wType,
                            Value = _item.wValue,
                            CurDateTime = ((DateTime)_item.wCurDateTime).ToString(__dtFormat_full),//2019-07-07 ____dtFormat_detail --> __dtFormat_full
                            UpdBy = _item.wUpdBy,
                            UpdDt = ((DateTime)_item.wUpdDt).ToString(__dtFormat_full),//2019-07-07 ____dtFormat_detail --> __dtFormat_full
                            Remark = _item.wRemark

                        };
                        _rtn.Data.Add(_temp);
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        public LIMO_GetServiceCounterList GetServiceCounter(LIMO_GetServiceCounterRt _rp) {
            LIMO_GetServiceCounterList _rtn = new LIMO_GetServiceCounterList();
            _rtn.Data = new List<LIMO_GetServiceCounterList.LIMO_GetServiceCounter>();

            try {
                if (ModelState.IsValid) {
                    if (_rp == null) {
                        _rp = new LIMO_GetServiceCounterRt() { };
                    }
                    List<LIMO_GetServiceCounterResult> _info = _webApiInfo.LIMO_GetServiceCounter(_rp, ref __errMsg);

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found";
                        return _rtn;
                    }

                    foreach (var _item in _info) {
                        var _temp = new LIMO_GetServiceCounterList.LIMO_GetServiceCounter() {
                            CounterCd = _item.CounterCd,
                            CounterName = _item.CounterName,
                            SeqNo = _item.SeqNo,
                            DateCreated = _item.DateCreated.ToString(__dtFormat_full),//2019-07-07 ____dtFormat_detail --> __dtFormat_full
                            CreatedBy = _item.CreatedBy,
                            DateUpdated = _item.DateUpdated.ToString(__dtFormat_full),//2019-07-07 ____dtFormat_detail --> __dtFormat_full
                            UpdatedBy = _item.UpdatedBy,
                            State = _item.State,
                            CompNo = _item.CompNo,
                            SmsRoomId = _item.SmsRoomId ?? 0
                        };
                        _rtn.Data.Add(_temp);
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                } else {
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Missing parameter";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);

            }

            return _rtn;
        }

        [HttpPost]
        public LIMO_GetProgramCentreAgentList GetProgramCentreAgent(LIMO_GetProgramCentreAgentRt _rt) {
            LIMO_GetProgramCentreAgentList _rtn = new LIMO_GetProgramCentreAgentList();
            _rtn.Data = new List<LIMO_GetProgramCentreAgentList.LIMO_GetProgramCentreAgent>();

            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.AgentCodeIn)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<GetProgramCentreAgentResult> _info = _webApiInfo.GetProgramCentreAgent(_rt, ref __errMsg);
                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found by Agent";
                        _isValid = false;
                        return _rtn;
                    }


                    foreach (var _item in _info) {
                        var _temp = new LIMO_GetProgramCentreAgentList.LIMO_GetProgramCentreAgent() {
                            RowID = _item.RowID,
                            RefNo = _item.RefNo,
                            ProgramName = _item.ProgramName,
                            RecStatus = _item.RecStatus
                        };
                        _rtn.Data.Add(_temp);
                    }
                    
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
    }
}
