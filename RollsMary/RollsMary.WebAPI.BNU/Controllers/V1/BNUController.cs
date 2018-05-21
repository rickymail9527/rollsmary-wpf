//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share;
using RollsMary.WebAPI.BNU.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Http;
using RollsMary.WebAPI.BNU.Service;
using RollsMary.WebAPI.BNU.DataContext;

namespace RollsMary.WebAPI.BNU.Controllers.V1 {
    public class BNUController : ApiController {
        Service.BNUWebApiInfo __webApiInfo = new Service.BNUWebApiInfo();
        string __licenseKey = "7052D879-E848-4FFF-A6D5-1A705A9C2324";
        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        [HttpPost]
        public PushDataResultModel NewCardResult([FromBody]NewCardRt pRt) {
            PushDataResultModel _rtn = new PushDataResultModel();
            if (pRt.licenseKey == __licenseKey) {
                if (pRt.formId == 0 || pRt.agentCodeIn == "" || pRt.status == "" || pRt.memberNo == "" || pRt.result == "") {
                    _rtn.errCode = "1000";
                    _rtn.errReason = "Data Missing";
                    _rtn.result = "fail";
                } else {
                    List<SetAgentCardApplicationResult> _lst = new List<SetAgentCardApplicationResult>();
                    int? _ErrCode = 0;
                    string _ErrMsg = "";
                    long? _formId = 0;

                    GetAgentCardApplication_ByRowIDResult _agentCardApplication = new GetAgentCardApplication_ByRowIDResult();
                    _agentCardApplication = __webApiInfo.GetAgentCardApplication_ByRowID(pRt.formId).FirstOrDefault();

                    if (_agentCardApplication != null) {
                        _agentCardApplication.wStatus = pRt.status == "A" ? 'A' : 'R';
                        _agentCardApplication.wCreditAmt = pRt.credit;
                        _agentCardApplication.wCardCodeIn = string.IsNullOrEmpty(pRt.memberNo) ? "" : pRt.memberNo;
                        _agentCardApplication.wMainCardCodeIn = string.IsNullOrEmpty(pRt.memberNo) ? "" : pRt.memberNo;
                        _agentCardApplication.wRemark = pRt.reason;
                        _lst = __webApiInfo.SetAgentCardApplication(new RollsMary.WebAPI.BNU.Models.RequestModel.SetAgentCardApplicationRt
                        {
                            pAgentCardApplicationData = new List<GetAgentCardApplication_ByRowIDResult> { _agentCardApplication
                     }, bActionType = 'U',
                            bMainCompNo = 95
                        }, ref _ErrCode, ref _ErrMsg);
                        if (_ErrCode == 0) {
                            if (pRt.result == "success") {
                                GetAgentCard_ByCardCodeInResult _agentCard = new GetAgentCard_ByCardCodeInResult();
                                _agentCard.wAgentCodeIn = _agentCardApplication.wAgentCodeIn;
                                _agentCard.wBirthDay = _agentCardApplication.wBirthDay;
                                _agentCard.wCardCodeIn = _agentCardApplication.wCardCodeIn;
                                _agentCard.wCardNo = _agentCardApplication.wCardCodeIn;
                                _agentCard.wCardPass = "";
                                _agentCard.wCardGroup = "BNU";
                                _agentCard.wCName_First = _agentCardApplication.wCName_First;
                                _agentCard.wCName_Last = _agentCardApplication.wCName_Last;
                                _agentCard.wCompNo = _agentCardApplication.wCompNo;
                                _agentCard.wCreditAmt = _agentCardApplication.wCreditAmt;
                                _agentCard.wCreditType = "";
                                _agentCard.wEName_First = _agentCardApplication.wEName_First;
                                _agentCard.wEName_Last = _agentCardApplication.wEName_Last;
                                _agentCard.wIdNo = _agentCardApplication.wIdNo;
                                _agentCard.wIsReceive = 'N';
                                _agentCard.wMainCardCodeIn = _agentCardApplication.wMainCardCodeIn;
                                _agentCard.wRemark = _agentCardApplication.wRemark;
                                _agentCard.wShowComm = 'N';
                                _agentCard.wShowDeposit = 'N';
                                _agentCard.wShowDepositCard = 'N';
                                _agentCard.wShowDrink = 'N';
                                _agentCard.wShowExp = 'N';
                                _agentCard.wShowIOU = 'N';
                                _agentCard.wShowIOU_DnLv = 'N';
                                _agentCard.wShowRoll = 'N';
                                _agentCard.wShowRoll_DnLv = 'N';
                                _agentCard.wStatus = 'A';
                                _agentCard.wTelCountryCode = _agentCardApplication.wTelCountryCode;
                                _agentCard.wTelNo = _agentCardApplication.wTelNo;
                                _agentCard.wType = "30";
                                _agentCard.wUpdBy = _agentCardApplication.wUpdBy;
                                _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                                List<SetAgentCardResult> _agentCardLst = new List<SetAgentCardResult>();
                                _agentCardLst = __webApiInfo.SetAgentCard_BNU(new RollsMary.WebAPI.BNU.Models.RequestModel.SetAgentCard_BNURt
                                {
                                    wLst = new List<GetAgentCard_ByCardCodeInResult> {_agentCard
                                        }, bActionType = 'I',
                                    bMainCompNo = 95
                                }, ref _ErrCode, ref _ErrMsg);
                                if (_ErrCode == 0) {
                                    _rtn.result = "success";
                                } else {
                                    _rtn.result = "fail";
                                }
                                _rtn.errCode = _ErrCode.ToString();
                                _rtn.errReason = _ErrMsg;
                            } else {
                                _rtn.result = "success";
                            }
                        } else {
                            _rtn.result = "fail";
                        }
                        _rtn.errCode = _ErrCode.ToString();
                        _rtn.errReason = _ErrMsg;
                    } else {
                        _rtn.errCode = "2000";
                        _rtn.errReason = "Invalid Form";
                        _rtn.result = "fail";
                    }
                }

                return _rtn;
            } else {
                return new PushDataResultModel { errCode = "999", errReason = "INVALID_TOKEN", result = "fail" };
            }
        }

        [HttpPost]
        public PushDataResultModel ChangeCreditResult([FromBody]CreditChangeRt pRt)
        {
            PushDataResultModel _rtn = new PushDataResultModel();
            if (pRt.licenseKey == __licenseKey)
            {
                if (pRt.formId == 0 || pRt.agentCodeIn == "" || pRt.memberNo == "" || pRt.result == "")
                {
                    _rtn.errCode = "1000";
                    _rtn.errReason = "Data Missing";
                    _rtn.result = "fail";
                }
                else
                {
                    List<SetAgentCardApplicationResult> _lst = new List<SetAgentCardApplicationResult>();
                    int? _ErrCode = 0;
                    string _ErrMsg = "";
                    long? _formId = 0;

                    GetAgentCardApplication_ByRowIDResult _agentCardApplication = new GetAgentCardApplication_ByRowIDResult();
                    _agentCardApplication = __webApiInfo.GetAgentCardApplication_ByRowID(pRt.formId).FirstOrDefault();
                    if (_agentCardApplication != null)
                    {

                        _agentCardApplication.wStatus = pRt.result == "success" ? 'A' : 'R';
                        _agentCardApplication.wCreditAmt = pRt.credit;
                        //_agentCardApplication.wCardCodeIn = pRt.memberNo;
                        _agentCardApplication.wRemark = pRt.reason;
                        _agentCardApplication.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst = __webApiInfo.SetAgentCardApplication(new RollsMary.WebAPI.BNU.Models.RequestModel.SetAgentCardApplicationRt
                        {
                            pAgentCardApplicationData = new List<GetAgentCardApplication_ByRowIDResult> {_agentCardApplication
                     },
                            bActionType = 'U',
                            bMainCompNo = 95
                        }, ref _ErrCode, ref _ErrMsg);
                        if (_ErrCode == 0)
                        {
                            if (pRt.result == "success")
                            {
                                GetAgentCard_ByCardCodeInResult _agentCard = new GetAgentCard_ByCardCodeInResult();
                                _agentCard = __webApiInfo.GetAgentCard_ByCardCodeIn(pRt.memberNo, pRt.agentCodeIn).FirstOrDefault();
                                if (_agentCard != null)
                                {
                                    _agentCard.wCreditAmt = pRt.credit;
                                    _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                                    List<SetAgentCardResult> _agentCardLst = new List<SetAgentCardResult>();
                                    _agentCardLst = __webApiInfo.SetAgentCard_BNU(new RollsMary.WebAPI.BNU.Models.RequestModel.SetAgentCard_BNURt
                                    {
                                        wLst = new List<GetAgentCard_ByCardCodeInResult> {_agentCard
                                    },
                                        bActionType = 'U',
                                        bMainCompNo = 95
                                    }, ref _ErrCode, ref _ErrMsg);
                                    if (_ErrCode == 0)
                                    {
                                        _rtn.result = "success";
                                    }
                                    else
                                    {
                                        _rtn.result = "fail";
                                    }
                                    _rtn.errCode = _ErrCode.ToString();
                                    _rtn.errReason = _ErrMsg;
                                }
                            }
                            else
                            {
                                _rtn.result = "fail";
                            }
                            _rtn.errCode = "4000";
                            _rtn.errReason = _ErrCode.ToString() + _ErrMsg;
                        }
                        else
                        {
                            _rtn.result = "success";
                        }
                    }
                    else
                    {
                        _rtn.errCode = "2000";
                        _rtn.errReason = "Invalid Form";
                        _rtn.result = "fail";
                    }
                }

                return _rtn;
            }
            else
            {
                return new PushDataResultModel { errCode = "999", errReason = "INVALID_TOKEN", result = "fail" };
            }
        }

        [HttpPost]
        public PushDataResultModel UpdateCardProfile([FromBody]CardProfileRt pRt)
        {
            PushDataResultModel _rtn = new PushDataResultModel();
            GetAgentCard_ByCardCodeInResult _agentCard = new GetAgentCard_ByCardCodeInResult();
            if (pRt.licenseKey == __licenseKey)
            {
                if (pRt.agentCodeIn == "" || pRt.status == "" || pRt.memberNo == "")
                {
                    _rtn.errCode = "1000";
                    _rtn.errReason = "Data Missing";
                    _rtn.result = "fail";
                }
                else
                {
                    List<SetAgentCardResult> _lst = new List<SetAgentCardResult>();
                    int? _ErrCode = 0;
                    string _ErrMsg = "";
                    long? _formId = 0;
                    _agentCard = __webApiInfo.GetAgentCard_ByCardCodeIn(pRt.memberNo, pRt.agentCodeIn).FirstOrDefault();
                    if (_agentCard != null)
                    {
                        _agentCard.wBirthDay = pRt.birthday;
                        _agentCard.wEName_First = pRt.firstName;
                        //_agentCard.w  = pRt.gender;
                        _agentCard.wIdNo = pRt.idNo;
                        _agentCard.wEName_Last = pRt.lastName;
                        //_agentCard.wnamepRt.nameOnCard;
                        _agentCard.wStatus = pRt.status.First();
                        _agentCard.wTelCountryCode = pRt.telCountryCode;
                        _agentCard.wTelNo = pRt.telNum;
                        _agentCard.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _lst = __webApiInfo.SetAgentCard_BNU(new Models.RequestModel.SetAgentCard_BNURt
                        {
                            wLst = new List<GetAgentCard_ByCardCodeInResult> {_agentCard
                     },
                            bActionType = 'U',
                            bMainCompNo = 95
                        }, ref _ErrCode, ref _ErrMsg);
                        if (_ErrCode == 0)
                        {
                            GetAgentCardApplication_ByRowIDResult _agentCardApplication = new GetAgentCardApplication_ByRowIDResult();
                            _agentCardApplication = __webApiInfo.GetAgentCardApplication_ByCardCodeIn(pRt.memberNo, 'A', 'A').Select(s => s.CastWithPropertyNames<GetAgentCardApplication_ByRowIDResult>()).FirstOrDefault();
                            if (_agentCardApplication != null)
                            {
                                _agentCardApplication.wNameOnCard = pRt.nameOnCard;
                                _agentCardApplication.wGender = pRt.gender.First();
                                List<SetAgentCardApplicationResult> _agentCardApplicationLst = new List<SetAgentCardApplicationResult>();
                                _agentCardApplicationLst = __webApiInfo.SetAgentCardApplication(new RollsMary.WebAPI.BNU.Models.RequestModel.SetAgentCardApplicationRt
                                {
                                    pAgentCardApplicationData = new List<GetAgentCardApplication_ByRowIDResult> {_agentCardApplication
                                    },
                                    bActionType = 'U',
                                    bMainCompNo = 95
                                }, ref _ErrCode, ref _ErrMsg);
                                if (_ErrCode == 0)
                                {
                                    _rtn.result = "success";
                                }
                                else
                                {
                                    _rtn.result = "fail";
                                }
                                _rtn.errCode = _ErrCode.ToString();
                                _rtn.errReason = _ErrMsg;
                            }
                        }
                        else
                        {
                            _rtn.result = "fail";
                        }
                        _rtn.errCode = _ErrCode.ToString();
                        _rtn.errReason = _ErrMsg;
                    }
                    else
                    {
                        _rtn.errCode = "3000";
                        _rtn.errReason = "Invalid Agent Card";
                        _rtn.result = "fail";
                    }
                }

                return _rtn;
            }
            else
            {
                return new PushDataResultModel { errCode = "999", errReason = "INVALID_TOKEN", result = "fail" };
            }
        }

        [HttpPost]
        public PushDataResultModel SyncExpense(Models.RequestModel.BNU_SetExpRt pRt)
        {
            PushDataResultModel _rtn = new PushDataResultModel();
            bool _isValid = true;
            try
            {
                //checking parameters
                if (pRt != null)
                {
                    if (String.IsNullOrEmpty(pRt.agentCodeIn))
                    {
                        _rtn.result = "fail";
                        _rtn.errCode = "1000";
                        _rtn.errReason += "Missing parameter: AgentId;";
                        _isValid = false;
                    }
                    if (pRt.compNo == 0)
                    {
                        _rtn.result = "fail";
                        _rtn.errCode = "1000";
                        _rtn.errReason += "Missing parameter: CompNo;";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.btmSysId))
                    {
                        _rtn.result = "fail";
                        _rtn.errCode = "1000";
                        _rtn.errReason += "Missing parameter: RefSysId;";
                        _isValid = false;
                    }
                }
                else if (pRt == null)
                {
                    _rtn.result = "fail";
                    _rtn.errCode = "1000";
                    _rtn.errReason += "Missing parameter: All parameters;";
                    _isValid = false;
                }
                if (_isValid)
                {

                    // long _rowID;
                    // long.TryParse(_rp.AgentId, out _rowID);
                    long? _sRowID = 0;
                    int? _sErrCode = 0;
                    string _sErrMsg = "";
                    List<BNU_SetExpTranResult> _resultLst = __webApiInfo.BNU_SetExpTran(pRt, ref _sRowID, ref _sErrCode, ref _sErrMsg);
                    if (_sErrCode == 0)
                    {
                        _rtn.acsId = _sRowID ?? 0;
                        _rtn.result = "success";
                        _rtn.errReason = "";

                    }
                    else
                    {
                        _rtn.acsId = 0;
                        _rtn.result = "fail";
                        _rtn.errCode = "4000";
                        _rtn.errReason = _sErrMsg;
                    }
                }

            }
            catch (Exception ex)
            {
                _rtn.acsId = 0;
                _rtn.result = "fail";
                _rtn.errCode = "4000";
                _rtn.errReason = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);
            }
            return _rtn;
        }

    }
}