using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.RoliPad.DataContext;
using RollsMary.WebAPI.RoliPad.Models;
using RollsMary.WebAPI.RoliPad.Models.RequestModels;
using RollsMary.WebAPI.RoliPad.Models.ResponseModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.RoliPad.Controllers.V1 {
    public class ApiIPADController : ApiController {
        public string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        [ActionName("GetVersion")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V1";
        }

        [ActionName("GetCompList")]
        [HttpGet]
        public JsonResult<GetCompListRp> GetCompList() {
            GetCompListRp _ret = new GetCompListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    List<RoliPad_GetCompListResult> _lst = new List<RoliPad_GetCompListResult>();
                    _lst = _dc.RoliPad_GetCompList(0).ToList();

                    _ret.wLst = _lst;
                    _ret.wSuccess = true;
                }

                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }

        [ActionName("StaffLogin")]
        [HttpPost]
        public JsonResult<GetStaffRp> RoliPadLogin([FromBody] GetLoginRt pRt) {
            GetStaffRp _ret = new GetStaffRp();
            int? __errCode = 0;
            string __errMsg = string.Empty;

            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = Share.Resources.Lang.wSalt;

            if (pRt != null) {
                pRt.pPassword = _hash.Encrypt(pRt.pPassword);
            }

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    RoliPad_LoginResult _lst = new RoliPad_LoginResult();
                    _lst = _dc.RoliPad_Login(pRt.pUsrName, pRt.pPassword, pRt.pCompNo, ref __errCode, ref __errMsg).FirstOrDefault();

                    switch (__errCode) {
                        case 1:
                            _ret.ThrowException(new Exception(ReturnMsg.LOGIN_ALLOW_STAFF_ONLY.ToString()));
                            break;
                        case 2:
                            _ret.ThrowException(new Exception(ReturnMsg.LOGIN_TOO_MANY_FAILURE.ToString()));
                            break;
                        case 3:
                            _ret.ThrowException(new Exception(ReturnMsg.LOGIN_INCORRECT_PASSWORD.ToString()));
                            break;
                        case 4:
                            _ret.ThrowException(new Exception(ReturnMsg.LOGIN_USER_NOT_FOUND.ToString()));
                            break;
                        case 0:
                            if (_lst != null) {
                                _ret.staff.wUsrRid = _lst.wUsrRid ?? 0;
                                _ret.staff.wLoginName = pRt.pUsrName;
                                _ret.staff.wRoleCd = _lst.wRoleCd;
                                _ret.staff.wDisplayName = _lst.wDisplayName;
                                _ret.staff.wTitle = _lst.wTitle;
                                _ret.staff.wCompNo = _lst.wCompNo ?? 0;
                                _ret.staff.wLineGrp = _lst.wLineGrp;
                                _ret.staff.wCageCodeIn = _lst.wCageCodeIn;
                                _ret.staff.wCurrCode = _lst.wCurrCode;
                                _ret.staff.wLineGrpCompCName = _lst.wLineGrpCompCName;
                                _ret.wSuccess = true;
                            }
                            break;
                    }
                }

                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }

        [ActionName("StaffLogout")]
        [HttpPost]
        public WsMsg RoliPadLogout([FromBody] GetLoginRt pRt) {
            WsMsg _ret = new WsMsg();

            try {
                // Rollex deleteObject zToken
                _ret.wSuccess = true;
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return _ret;
        }

        [ActionName("GetLookups")]
        [HttpPost]
        public JsonResult<GetLookupListRp> GetLookups([FromBody] GetLookupRt pRt) {
            GetLookupListRp _ret = new GetLookupListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    List<RoliPad_GetLookupListResult> _lst = new List<RoliPad_GetLookupListResult>();
                    _lst = _dc.RoliPad_GetLookupList(pRt.wType, pRt.wUsrLineGrp).ToList();

                    _ret.wLst = _lst;
                    _ret.wSuccess = true;
                }

                // may have nothing....
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }

        [ActionName("GetLookupLangs")]
        [HttpPost]
        public JsonResult<GetLookupListRp> GetLookupLangs([FromBody] GetLookupRt pRt) {
            GetLookupListRp _ret = new GetLookupListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    if (pRt.wLangCd == "ENG") {
                        List<RoliPad_GetLookUpLangListResult> _lu = _dc.RoliPad_GetLookUpLangList(pRt.wType, pRt.wUsrLineGrp, "", pRt.wLangCd, '2').ToList();
                        if (_lu.Any<RoliPad_GetLookUpLangListResult>()) {
                            List<RoliPad_GetLookupListResult> _u = new List<RoliPad_GetLookupListResult>();
                            foreach (var item in _lu) {
                                _u.Add(new RoliPad_GetLookupListResult {
                                    RowID = item.RowID,
                                    wType = item.wType,
                                    wCode = item.wCode,
                                    wSeqNo = item.wSeqNo,
                                    wTitle = item.wTitle,
                                    wDescr = item.wDescr,
                                    wActive = item.wActive,
                                    wUpdBy = item.wUpdBy,
                                    wUserLineGrp = item.wUserLineGrp,
                                    wParentCode = item.wParentCode,
                                    wLang = item.wLang,
                                    wCanEdit = 'N',
                                    wCanSelect = 'Y'
                                });
                            }

                            _ret.wLst = _u;
                        }
                    } else {
                        List<RoliPad_GetLookupListResult> _lst = new List<RoliPad_GetLookupListResult>();
                        _lst = _dc.RoliPad_GetLookupList(pRt.wType, pRt.wUsrLineGrp).ToList();

                        _ret.wLst = _lst;
                    }

                    _ret.wSuccess = true;
                    _ret.wMsg = "";
                }

                // may have nothing....
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }


        [ActionName("GetCountries")]
        [HttpGet]
        public JsonResult<GetCountryListRp> GetCountryList() {
            GetCountryListRp _ret = new GetCountryListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    List<RoliPad_GetCountryListResult> _lst = new List<RoliPad_GetCountryListResult>();
                    _lst = _dc.RoliPad_GetCountryList("").ToList();

                    _ret.wLst = _lst;
                    _ret.wSuccess = true;
                }

                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }


        [ActionName("GetCountryItemList")]
        [HttpPost]
        public JsonResult<GetCountryListRp> GetCountryItemList([FromBody] GetCountryItemListRt pRt) {
            GetCountryListRp _ret = new GetCountryListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    List<RoliPad_GetCountryItemListResult> _lst = new List<RoliPad_GetCountryItemListResult>();
                    _lst = _dc.RoliPad_GetCountryItemList(pRt.pItemStr, pRt.pType).ToList();

                    _ret.wItemLst = (from record in _lst
                                     select new GetCountryListRp.CountryModel() {
                                         RowID = record.RowID ?? 0,
                                         wCode = record.wCode,
                                         wTitle = record.wTitle,
                                         wTitle_Eng = record.wTitle_Eng,
                                         wLevel = record.wLevel ?? 0
                                     }).ToList();
                    _ret.wSuccess = true;
                }

                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }


        [ActionName("GetAddressItemList")]
        [HttpPost]
        public JsonResult<GetCountryListRp> GetAddressItemList([FromBody] GetCountryItemListRt pRt) {
            GetCountryListRp _ret = new GetCountryListRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    List<RoliPad_GetAddressItemListResult> _lst = new List<RoliPad_GetAddressItemListResult>();
                    _lst = _dc.RoliPad_GetAddressItemList(pRt.pItemStr, pRt.CountryCode, pRt.CountryDtlCode).ToList();

                    _ret.wItemLst = (from record in _lst
                                     select new GetCountryListRp.CountryModel() {
                                         RowID = record.RowID,
                                         wCode = record.wCode,
                                         wTitle = record.wTitle,
                                         wTitle_Eng = record.wTitle_Eng,
                                         wLevel = record.wLevel
                                     }).ToList();
                    _ret.wSuccess = true;
                }

                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }

        [ActionName("CheckActionCode")]
        [HttpPost]
        public JsonResult<GetStaffRp> CheckActionCode([FromBody] CheckAuthCodeRt pRt) {
            GetStaffRp _ret = new GetStaffRp();

            try {
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.Lang.wSalt;

                pRt.wActionCode = _symCrpt.Encrypt(pRt.wActionCode);

                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    RoliPad_CheckActionCodeResult _lst = new RoliPad_CheckActionCodeResult();
                    _lst = _dc.RoliPad_CheckActionCode(pRt.wActionCode).FirstOrDefault();

                    if (_lst != null) {
                        _ret.staff.wUsrRid = _lst.wUsrRid;
                        _ret.staff.wDisplayName = _lst.wDisplayName;
                        _ret.staff.wTitle = _lst.wTitle;
                        _ret.staff.wCompNo = _lst.wCompNo;
                        _ret.staff.wLineGrp = _lst.wLineGrp;
                        _ret.wSuccess = true;
                    } else {
                        _ret.ThrowException(new Exception(ReturnMsg.STAFF_ACTIONCODE_INCORRECT.ToString()));
                    }

                }
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }


        [ActionName("CheckAuthCode")]
        [HttpPost]
        public JsonResult<GetStaffRp> CheckAuthCode([FromBody] CheckAuthCodeRt pRt) {
            GetStaffRp _ret = new GetStaffRp();

            try {
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.Lang.wSalt;

                pRt.wActionCode = _symCrpt.Encrypt(pRt.wActionCode);

                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    RoliPad_CheckAuthCodeResult _lst = new RoliPad_CheckAuthCodeResult();
                    _lst = _dc.RoliPad_CheckAuthCode(pRt.wActionCode, pRt.wCompNo).FirstOrDefault();

                    if (_lst != null) {
                        _ret.staff.wUsrRid = _lst.wUsrRid ?? 0;
                        _ret.staff.wDisplayName = _lst.wDisplayName;
                        _ret.staff.wTitle = _lst.wTitle;
                        _ret.staff.wCompNo = _lst.wCompNo ?? 0;
                        _ret.staff.wLineGrp = _lst.wLineGrp;
                        _ret.wSuccess = true;
                    } else {
                        _ret.ThrowException(new Exception(ReturnMsg.STAFF_ACTIONCODE_INCORRECT.ToString()));
                    }

                }
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }

        //[ActionName("SaveAcctForm_V2")]
        //[HttpPost]

        //[ActionName("EditAcctForm_V2")]
        //[HttpPost]


        /*
            Old ver. : CheckAgentNoExist & CheckVLineAgentNoExist
            New ver. : 轉用Mary Api後, 改Rolipad, 唔用CheckVLineAgentNoExist, 用返CheckAgentNoExist
        */
        [ActionName("CheckAgentNoExist")]
        [HttpPost]
        public WsMsg CheckAgentNoExist([FromBody] CheckAgentExistCodeRt pRt) {
            WsMsg _ret = new WsMsg();
            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    _ret.wSuccess = _dc.RoliPad_CheckIsAgentCodeSrcDuplicate(pRt.wUpperAgentCodeIn, pRt.wGroupNo, pRt.wAgentNum).Any();
                }
                return _ret;
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return _ret;
        }


        [ActionName("CheckAgentCodeOldExist")]
        [HttpPost]
        public WsMsg CheckAgentCodeOldExist([FromBody] CheckAgentExistCodeRt pRt) {
            WsMsg _ret = new WsMsg();
            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    _ret.wSuccess = _dc.RoliPad_CheckAgentCodeOldExist(pRt.wAgentCode).Any();
                }
                return _ret;
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return _ret;
        }


        [ActionName("CheckGroupNoFormat")]
        [HttpPost]
        public WsMsg CheckGroupNoFormat([FromBody] CheckGroupNoFormatRt pRt) {
            WsMsg _ret = new WsMsg();
            try {
                Regex rg_numeric = new Regex("[0-9]");
                Regex rg_alpha = new Regex("[A-Z]");
                string _code = "";
                bool _isValidAgentCodeFormat = true;

                _code = pRt.wGroupNo.ToUpper().Trim();
                // Check Group No
                if (string.IsNullOrEmpty(_code))
                    _isValidAgentCodeFormat = false;
                else if (!Regex.IsMatch(_code, @"V[0-9][0-9][0-9]$"))                                               // Check 最左手面第一個位必須是 V
                    _isValidAgentCodeFormat = false;

                _ret.wSuccess = _isValidAgentCodeFormat;

                return _ret;
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return _ret;
        }


        [ActionName("SearchAgentByCode")]
        [HttpPost]
        public JsonResult<AgentRp> SearchAgentByCode([FromBody] GetAgentByCodeRt pRt) {
            AgentRp _ret = new AgentRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    RoliPad_GetAgentByCodeResult _lst = new RoliPad_GetAgentByCodeResult();
                    _lst = _dc.RoliPad_GetAgentByCode(pRt.wAgentCodeStr, pRt.wIsOnlyAgent ? 'Y' : 'N', pRt.wLoginName).FirstOrDefault();

                    if (_lst != null) {
                        if (_lst.wErrExceedMaxAgentLevel == "N") {
                            _ret.Agent.wUsrRid = _lst.wUsrRid;
                            _ret.Agent.wAgentCode = _lst.wAgentCode;
                            _ret.Agent.wAgentCode_Old = _lst.wAgentCode_Old;
                            _ret.Agent.wAgentCode_Src = _lst.wAgentCode_Src;
                            _ret.Agent.wAgentNo = _lst.wAgentNo;
                            _ret.Agent.wCName = _lst.wCName;
                            _ret.Agent.wEName = _lst.wEName;
                            _ret.Agent.wGroupNo = _lst.wGroupNo;
                            _ret.Agent.wShareGrp = _lst.wShareGrp;
                            _ret.Agent.wCompNo = _lst.wCompNo;
                            _ret.Agent.wUpLvlAgentCodeIn = _lst.wUpLvlAgentCodeIn;
                            _ret.Agent.wAgentCodeDisplay = _lst.wAgentCode_Display;
                            _ret.Agent.wAgentPhone = _lst.wTel;
                            _ret.Agent.wAgentCodeIn = _lst.wAgentCodeIn;
                            _ret.Agent.wAuthIdentity = _lst.wAuthIdentity;
                            _ret.Agent.wType = _lst.wType;
                            _ret.Agent.wNickName = _lst.wNickName;
                            _ret.Agent.wNationality = _lst.wNationality;
                            _ret.Agent.wAddress = _lst.wAddress;
                            _ret.Agent.wTel = _lst.wTel;
                            _ret.Agent.wLineGrp = _lst.wLineGrp;
                            _ret.Agent.wAgentLevel = _lst.wAgentLevel ?? 1;
                            _ret.Agent.wIsNewFormatLineGrp_V = _lst.wIsNewFormatLineGrp_V == "Y" ? true : false;
                            _ret.wSuccess = true;
                        } else {
                            _ret.wSuccess = false;
                            _ret.wMsg = Lang.txtErrExceedMaxAgentLevel;
                        }

                    } else {
                        _ret.ThrowException(new Exception(ReturnMsg.STAFF_ACTIONCODE_INCORRECT.ToString()));
                    }

                }
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }



        [ActionName("SearchAgentDtlByCode")]
        [HttpPost]
        public JsonResult<AgentDtlRp> SearchAgentDtlByCode([FromBody] GetAgentByCodeRt pRt) {
            AgentDtlRp _ret = new AgentDtlRp();

            try {
                using (IPadDataContext _dc = new IPadDataContext(connectionString)) {
                    RoliPad_GetAgentDtlByCodeResult _lst = new RoliPad_GetAgentDtlByCodeResult();
                    _lst = _dc.RoliPad_GetAgentDtlByCode(pRt.wAgentCodeStr).FirstOrDefault();

                    if (_lst != null) {
                        _ret.Agent.wUsrRid = _lst.RowID;
                        _ret.Agent.wAgentCode = _lst.wAgentCode;
                        _ret.Agent.wAgentCode_Old = _lst.wAgentCode_Old;
                        _ret.Agent.wAgentCode_Src = _lst.wAgentCode_Src;
                        _ret.Agent.wAgentNo = _lst.wAgentNo;
                        _ret.Agent.wCName = _lst.wCName;
                        _ret.Agent.wEName = _lst.wEName;
                        _ret.Agent.wGroupNo = _lst.wGroupNo;
                        _ret.Agent.wCompNo = _lst.wCompNo;
                        _ret.Agent.wUpLvlAgentCodeIn = _lst.wUpLvlAgentCodeIn;
                        _ret.Agent.wAgentCodeDisplay = _lst.wAgentCode_Display;

                        _ret.Agent.wAddress = _lst.wAddress;
                        _ret.Agent.wProvince = _lst.wProvince;
                        _ret.Agent.wCity = _lst.wCity;
                        _ret.Agent.wNationality = _lst.wNationality;
                        _ret.Agent.wPostalCode = _lst.wPostalCode;
                        _ret.Agent.wCounty = _lst.wCounty;

                        _ret.Agent.wOccupation = _lst.wOccupation;
                        _ret.Agent.wPost = _lst.wPost;
                        _ret.Agent.wAssetsReport = _lst.wAssetsReport;
                        _ret.Agent.wAgentCreateAmt = _lst.wAgentCreateAmt;

                        _ret.Agent.wIsNameCardProvided = (_lst.wIsNameCardProvided ?? 'N').ToString();
                        _ret.Agent.wIsBindingMobileSunApps = (_lst.wIsBindingMobileSunApps ?? 'N').ToString();


                        _ret.Agent.wRelation = _lst.wRelation;
                        _ret.Agent.wRelativeName = _lst.wRelativeName;
                        _ret.Agent.wRelativeDepartment = _lst.wRelativeDepartment;

                        _ret.Agent.wEmail = _lst.wEmail;

                        _ret.Agent.wExpAutoTransfer = _lst.wExpAutoPay.ToString();
                        _ret.Agent.wPlaceOfIssue = _lst.wPlaceOfIssue;
                        _ret.Agent.wIsQueProvided = _lst.wIsQueProvided;

                        _ret.wSuccess = true;
                        _ret.wMsg = "";

                    } else {
                        _ret.ThrowException(new Exception(ReturnMsg.CANNOT_FIND_AGENT.ToString()));
                    }

                }
                return Json(_ret);
            } catch (Exception _ex) {
                _ret.ThrowException(_ex);
            }

            return Json(_ret);
        }
        //[ActionName("SavePreferForm")]
        //[HttpPost]

        //[ActionName("GetPreferForm")]
        //[HttpPost]
    }
}