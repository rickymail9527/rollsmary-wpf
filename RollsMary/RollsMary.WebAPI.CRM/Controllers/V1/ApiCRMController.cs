using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.WebAPI.CRM.Models;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.CRM.Controllers.V1 {

    public class ApiCRMController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //  AccountOverview2015
        [HttpPost]
        public CRM_AgentSummaryLst AccountOverview2015(CRM_AgentRt _rp) {
            CRM_AgentSummaryLst _rtn = new CRM_AgentSummaryLst();
            List<CRM_AgentSummary> _list = new List<CRM_AgentSummary>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.AgentId) && String.IsNullOrEmpty(_rp.AgentCode)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId or AgentCode; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<CRM_GetAgentSummaryResult> _resultLst = _webApiInfo.CRM_GetAgentSummary(_rp, ref __errMsg);

                    foreach (CRM_GetAgentSummaryResult _m in _resultLst) {
                        _list.Add(new CRM_AgentSummary() {
                            AgentId = _m.wAgentCodeIn,
                            Currency = _m.wCurrCode,
                            CurrentChipTranB = _m.wBAmount,
                            CurrentFreezeCredit = _m.wHoldChipAmt,
                            CurrentChipTranI = _m.wIAmount,
                            CurrentMarker = _m.wIOUAmount,
                            ExpenseThisMonth = _m.wExpAmount,
                            ExpenseLastMonth = _m.wExpAmountPrvMth,
                            ExpensePast2Month = _m.wExpAmountPrv2Mth,
                            RollingThisMonth = _m.wRollingAmount,
                            RollingLastMonth = _m.wRollingAmountPrvMth,
                            RollingPast2Month = _m.wRollingAmountPrv2Mth
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Account&Contact2015
        [HttpPost]
        public CRM_AgentInfo AccountContact2015(CRM_AgentRt _rp) {
            CRM_AgentInfo _rtn = new CRM_AgentInfo();
            List<CRM_AgentInfo_Auth> _auth = new List<CRM_AgentInfo_Auth>();
            List<CRM_AgentRemarkHis> _rem = new List<CRM_AgentRemarkHis>();
            List<CRM_UsrSMSTel> _smstel = new List<CRM_UsrSMSTel>();
            GetCRMAgentCodeInRt _AgentCodeInRt = new GetCRMAgentCodeInRt();

            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.AgentId) && String.IsNullOrEmpty(_rp.AgentCode)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId or AgentCode; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {

                    var Task1 = new Task<CRM_GetAgentInfoResult>(() => _webApiInfo.CRM_GetAgentInfo(_rp, ref __errMsg));
                    var Task2 = new Task<List<CRM_GetAgentInfo_AuthResult>>(() => _webApiInfo.CRM_GetAgentInfo_Auth(_rp, ref __errMsg));
                    var Task3 = new Task<List<CRM_GetUsrSMSTelResult>>(() => _webApiInfo.CRM_GetUsrSMSTel(_AgentCodeInRt, ref __errMsg));
                    var Task4 = new Task<List<CRM_GetAgentRemarkHisResult>>(() => _webApiInfo.CRM_GetAgentRemarkHis(_rp, ref __errMsg));

                    Task1.Start();
                    Task2.Start();
                    Task3.Start();
                    Task4.Start();

                    Task.WaitAll(Task1, Task2, Task3, Task4);

                    CRM_GetAgentInfoResult _info = Task1.Result;
                    List<CRM_GetAgentInfo_AuthResult> _authLst = Task2.Result;
                    List<CRM_GetUsrSMSTelResult> _smsTelLst = Task3.Result;
                    List<CRM_GetAgentRemarkHisResult> _remLst = Task4.Result;

                    if (_info == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Information Not Found by AgentId or AgentCode ";
                        _isValid = false;
                        return _rtn;
                    }
                    _rtn.AgentId = _info.wAgentCodeIn;
                    _rtn.AgentCode = _info.wAgentCode;
                    _rtn.AgentCodeOld = _info.wAgentCode_Old;
                    _rtn.AgentCode_Src = _info.wAgentCode_Src;
                    _rtn.ParentAgentId = _info.wLvlAgentCodeIn;
                    _rtn.IsShareholder = (_info.wIsShare ?? 'N').ToString();
                    _rtn.AgentName = _info.wAgentCName;
                    _rtn.AccountType = _info.wAccountType;
                    _rtn.AgentTiers = _info.wAgentTiers;
                    _rtn.AgentType = _info.wAgentType;
                    _rtn.LevelType = _info.wLevelType;
                    // _rtn.Type = "玩" + (_info.wRatioGambler ?? 0).ToString() + "% | " + ((_info.wRatioGambler ?? 0) == 0 ? 0 : 100 - (_info.wRatioGambler ?? 0)).ToString() + "%代";
                    _rtn.Type = _info.wType;
                    _rtn.CreatedOn = _info.wCreateDate;
                    _rtn.LastUpdated = _info.wUpdDt;
                    _rtn.CompanyNo = _info.wCompNo;
                    _rtn.Status = _info.wStatus;
                    _rtn.AgentLevel = _info.wAgentLevel;
                    _rtn.ExpenseAutoTransfer = (char)_info.wExpAutoTransfer;
                    _rtn.CardType = _info.wCardType;
                    _rtn.CardNo = _info.wCardNo;
                    _rtn.CardExpiryDate = _info.wCardExpiryDate;
                    _rtn.Nationality = _info.wNationality;
                    _rtn.Province = _info.wProvince;
                    _rtn.BirthDate = _info.wBirthDate;
                    _rtn.Address = _info.wAddress;



                    foreach (CRM_GetAgentInfo_AuthResult _m in _authLst) {
                        _auth.Add(new CRM_AgentInfo_Auth() {
                            //AgentCodeIn = _m.wAgentCodeIn,
                            ContactId = _m.RowID,
                            AuthIdentity = _m.wAuthIdentity,
                            eName = _m.wAgentEName,
                            cName = _m.wAgentCName,
                            Nickname = _m.wNickName,
                            Phone = _m.wTel,
                            SMS = _m.wTelSMS,
                            RollingPhone = _m.wTelSMS_Roll,
                            IdType = _m.wIDType,
                            IdNo = _m.wIDNo,
                            IdExpiryDate = _m.wIDExpireDate,
                            SpokenLang = _m.wSpokenLang,
                            WrittenLang = _m.wWrittenLang,
                            Sex = _m.wSex,
                            DateOfBirth = _m.wBirthDate,
                            AuComm = _m.wAuComm,
                            AuShopping = _m.wAuShopping,
                            AuIOU = _m.wAuIOU,
                            AuRoom = _m.wAuRoom,
                            AuTicket = _m.wAuTicket,
                            AuExp = _m.wAuExp,
                            AuStore = _m.wAuStore,
                            AuOther = _m.wAuOther,
                            AuOtherRemark = _m.wAuOtherRemark,
                            ContactStatus = _m.wContactStatus
                        });
                    }
                    _rtn.contact = _auth;
                    _AgentCodeInRt.pAgentCodeIn = _rtn.AgentId;

                    foreach (CRM_GetUsrSMSTelResult _m in _smsTelLst) {
                        _smstel.Add(new CRM_UsrSMSTel() {
                            SMSGrp = _m.wSMSGrp,
                            Tel = _m.wTel,
                            DialCode = _m.wDialCode
                        });
                    }
                    _rtn.smstel = _smstel;


                    foreach (CRM_GetAgentRemarkHisResult _m in _remLst) {
                        _rem.Add(new CRM_AgentRemarkHis() {
                            DescId = _m.RowID,
                            DescDetail = _m.wRemark,
                            DescCreatedOn = _m.wCurDateTime,
                            DescOwner = _m.wUpdByCName,
                            DescStatus = _m.wRemarkStatus
                        });
                    }
                    _rtn.desc = _rem;

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //  AccountPointBal2015
        [HttpPost]
        public CRM_AgentExpDrinkLst AccountPointBal2015(CRM_GetExpDrinkRt _rp) {
            CRM_AgentExpDrinkLst _rtn = new CRM_AgentExpDrinkLst();
            List<CRM_AgentExpDrink> _list = new List<CRM_AgentExpDrink>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.AgentId)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId;";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    long _rowID;
                    long.TryParse(_rp.AgentId, out _rowID);
                    List<CRM_GetExpDrinkResult> _resultLst = _webApiInfo.CRM_GetExpDrink(_rp, ref __errMsg);

                    foreach (CRM_GetExpDrinkResult _m in _resultLst) {
                        _list.Add(new CRM_AgentExpDrink() {
                            AgentId = _rowID,
                            Currency = _m.wCurrCode,
                            PointsCommon = _m.wDrinkShare ?? 0,
                            PointsWynn = _m.wDrinkNonShare ?? 0,
                            PointsBonus = _m.wBonusPoints ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //  SyncExpense2015
        [HttpPost]
        public CRM_ExpenSync SyncExpense2015(CRM_SetExpRt _rp) {
            CRM_ExpenSync _rtn = new CRM_ExpenSync();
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
                    if (String.IsNullOrEmpty(_rp.RefSysId)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: RefSysId;";
                        _isValid = false;
                    }
                    //if (_rp.RefAmount == 0) {
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += "Missing parameter: RefAmount;";
                    //    _isValid = false;
                    //}
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {

                    // long _rowID;
                    // long.TryParse(_rp.AgentId, out _rowID);
                    long? _sRowID = 0;
                    int? _sErrCode = 0;
                    string _sErrMsg = "";
                    List<CRM_SetExpTranResult> _resultLst = _webApiInfo.CRM_SetExpTran(_rp, ref __errMsg, ref _sRowID, ref _sErrCode, ref _sErrMsg);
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

        //  Get GetAgentBalRollingMth
        [HttpPost]
        public CRM_AgentBalRollingMthLst AgentBalRollingMth(CRM_GetAgentBalRollingMthRt _rp) {
            CRM_AgentBalRollingMthLst _rtn = new CRM_AgentBalRollingMthLst();
            List<CRM_AgentBalRollingMth> _list = new List<CRM_AgentBalRollingMth>();

            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.StartDateTime == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Start DateTime;";
                        _isValid = false;
                    }
                    if (_rp.EndDateTime == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: End DateTime;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters: Start DateTime and End DateTime;";
                    _isValid = false;
                }
                if (_isValid) {

                    List<CRM_GetAgentBalRollingMthResult> _resultLst = _webApiInfo.CRM_GetAgentBalRollingMth(_rp, ref __errMsg);
                    foreach (CRM_GetAgentBalRollingMthResult _m in _resultLst) {
                        _list.Add(new CRM_AgentBalRollingMth() {
                            YearMth = _m.wYearMth,
                            AgentCodeIn = _m.wAgentCodeIn,
                            CompNo = _m.wCompNo,
                            CurrCode = _m.wCurrCode,
                            Rolling = _m.wRolling,
                            RollingHKD = _m.wRollingHKD,
                            RollingKey = _m.wRollingKey,
                            RollingKeyHKD = _m.wRollingKeyHKD,
                            RollingClosed = _m.wRollingClosed,
                            RollingClosedHKD = _m.wRollingClosedHKD,
                            RollingInstantSettled = _m.wRollingInstantSettled,
                            RollingInstantSettledHKD = _m.wRollingInstantSettledHKD,
                            RollingBPlay = _m.wRollingBPlay,
                            RollingBPlayHKD = _m.wRollingBPlayHKD
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        /*-------------*/
    }
}
