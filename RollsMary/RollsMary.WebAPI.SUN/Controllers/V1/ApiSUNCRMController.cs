using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Configuration;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNCRMController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        private int? __errNo = 0;
        private decimal __amtBase = 10000;
        NameValueCollection __valCollect = new NameValueCollection();
        private string SuccessCode = "01";
        private string ErrorCode = "02";
        private string Success = "SUCCESS";
        private string Error = "ERROR";
        private string __logStringFormat = "Result:{0} {1}, Parameters: token: {2}, user_id: {3}, agent_codein: {4}";
        public static string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static string __cs_api_sunerp = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public SUNCRMDataContext _dc = new SUNCRMDataContext(__cs);
        public SUNCRMDataContext _dc_api = new SUNCRMDataContext(__cs_api);
        public SUNCRMDataContext _dc_api_sunerp = new SUNCRMDataContext(__cs_api_sunerp);

        [HttpPost]
        public string GetVersion() {

            return "V1";

        }

        #region 1.0 GetUsr

        [HttpPost]//1.0 GetUsr
        public GetUsrModel GetUsr(string wActionCode, string wADAccount, string wAgentCodeIn = "") {

            GetUsrModel _rtn = new GetUsrModel() { wResult = "false" };
            List<SUNCRM_GetUsrResult> _list = new List<SUNCRM_GetUsrResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            try {
                //checking parameters
                if (string.IsNullOrEmpty(wActionCode)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: wActionCode; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetUsr(_symCrpt.Encrypt(wActionCode), wAgentCodeIn).ToList();

                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    } else {
                        _rtn.wCName = _list.FirstOrDefault().wCName;
                        _rtn.wUsrId = _list.FirstOrDefault().wUsrId;
                        _rtn.wResult = _list.FirstOrDefault().has_permission;
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETUSR", "VIEW",
                string.Format("Result:{0} {1}, Parameters: wActionCode: {2}, wADAccount: {3}, ReturnResult: {4}", _rtn.Code, _rtn.Message,
                    string.IsNullOrEmpty(wActionCode) ? "--" : _symCrpt.Encrypt(wActionCode),
                    wADAccount, _rtn.ToString()
                ));
            return _rtn;
        }
        #endregion

        #region 1.1 GetAgentcodein

        [HttpPost]//1.1 GetAgentcodein
        public AgentcodeInLstModel GetAgentcodein(string token, string user_id, string agent_query_key) {

            AgentcodeInLstModel _rtn = new AgentcodeInLstModel();
            List<SUNCRM_GetAgentCodeInResult> _list = new List<SUNCRM_GetAgentCodeInResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_query_key)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_query_key; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentCodeIn(agent_query_key, user_id, "Y").ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    foreach (SUNCRM_GetAgentCodeInResult _m in _list) {
                        _rtn.agent_list.Add(new AgentcodeInLst() {
                            wAgentCodeIn = _m.wAgentCodeIn,
                            wAgentCode_Display = _m.wAgentCode_Display,
                            wCName = _m.wCName,
                            wMDBOSS_CName = _m.wMDBOSS_CName,
                            wIsResponsibleAgent = _m.wIsResponsibleAgent
                        });

                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTCODEIN", "VIEW",
                string.Format("Result:{0} {1}, Parameters: token: {2}, user_id: {3}, agent_query_key: {4}", _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_query_key) ? "--" : agent_query_key));
            return _rtn;
        }
        #endregion

        #region 1.2 GetAgentProfile
        [HttpPost]//1.2 GetAgentProfile
        public GetAgentProfileModel GetAgentProfile(string token, string user_id, string agent_codein) {
            GetAgentProfileModel _rtn = new GetAgentProfileModel();
            List<SUNCRM_GetAgentProfileResult> SUNCRM_GetAgentProfileResultLst = new List<SUNCRM_GetAgentProfileResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {

                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    SUNCRM_GetAgentProfileResultLst = _dc_api.SUNCRM_GetAgentProfile(agent_codein).ToList();


                    if (SUNCRM_GetAgentProfileResultLst == null || SUNCRM_GetAgentProfileResultLst.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    foreach (SUNCRM_GetAgentProfileResult _m in SUNCRM_GetAgentProfileResultLst) {
                        byte[] wBossPhoto = null;
                        if (!string.IsNullOrEmpty(_m.wMDBossCodeIn)) {
                            wBossPhoto = GetPhoto(Convert.ToInt64(_m.wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                        }

                        //_rtn.agent_profile.Add(new GetAgentProfileLst() {
                        _rtn.wAgentcode_display = _m.wAgentCode_Display;
                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wCName = _m.wCName;
                        _rtn.wNickName = _m.wNickName;
                        _rtn.wAccountType = _m.wAccountType;
                        _rtn.wagent_level_name_tag = Getagent_level_name_tag(_m.wAccountType);
                        _rtn.wagent_identity_tag = Getagent_identity_tag(_m.wAgent_identity);
                        _rtn.wagent_identity_detail_tag = Getagent_identity_detail_tag(_m.wAgent_identity_dtl);
                        _rtn.wAgentTypeAp = _m.wAgentTypeAP == "AGENT" ? "A" : "P";
                        _rtn.wagent_type_tag = Getagent_type_tag(agent_codein);
                        _rtn.wIsDirectCreditAcc = _m.wIsDirectCreditAcc;
                        _rtn.wSex = (char)_m.wSex;
                        _rtn.wlang1 = _m.wLang1;
                        _rtn.wNationality = _m.wNationality;
                        _rtn.wBirthDate = _m.wBirthDate;
                        _rtn.wCreateDate = (DateTime)_m.wCreateDate;
                        _rtn.wIsNewRegistered = _m.wIsNewRegistered.ToString();
                        _rtn.wRelationAc = _m.wRelationAc;
                        _rtn.wLastHLDate = _m.wLastHLDate;
                        _rtn.wagent_representative_list = Getagent_representative_list(agent_codein);
                        _rtn.wUpAgentCodeIn = _m.wUpAgentCodeIn;
                        _rtn.wUpAgentCode_Display = _m.wUpAgentCode_Display;
                        _rtn.wUpCName = _m.wUpCName;
                        _rtn.wUpNickName = _m.wUpNickName;
                        _rtn.wHiddenBoss = _m.wMDBossName;
                        _rtn.wIOUContractNo = _m.wIOUContractNo;
                        _rtn.wHiddenBossPhoto = wBossPhoto;
                    }
                }
            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTPROFILE", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;

        }

        private byte[] GetPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            List<byte[]> wByteFileLst;
            byte[] wBytePhoto;
            string __errMsg = String.Empty;

            List<GetDocumentByCategoryTypeResult> LstDCTR = new List<GetDocumentByCategoryTypeResult>();


            LstDCTR = _dc_api.GetDocumentByCategoryType(pRefID, pCatgory, pType, pPageSize, pPageNum).ToList();


            wByteFileLst = new System.Collections.Generic.List<byte[]>();
            if (LstDCTR.Count() > 0) {
                foreach (GetDocumentByCategoryTypeResult wResult in LstDCTR) {
                    Binary bin = wResult.wFileData;
                    wByteFileLst.Add(bin.ToArray());
                }

                wBytePhoto = wByteFileLst[0];

                return wBytePhoto;
            }

            return null;
        }

        private agent_level_name_tag Getagent_level_name_tag(string pAccountType) {

            agent_level_name_tag rtn = new agent_level_name_tag();

            rtn.wAccountTypeName = AgentAccountTypeLst.Options_All.Where(w => w.Key == pAccountType).Select(s => s.Title).FirstOrDefault() ?? "";
            rtn.wbg_color = CRMAgentAccountTypeLst.OptionsAllColor.Where(x => x.Key == pAccountType).Select(s => s.Title).FirstOrDefault() ?? "#fefefe";
            rtn.wtxt_color = CRMAgentAccountTypeLst.OptionsAllColor.Where(x => x.Key == pAccountType).Select(s => s.wDescr).FirstOrDefault() ?? "#000000";

            return rtn;
        }

        private List<agent_type_tag> Getagent_type_tag(string pAgentCodeIn) {
            List<agent_type_tag> list = new List<Models.agent_type_tag>();
            List<SUNCRM_GetAgentType_tagsResult> rst = new List<SUNCRM_GetAgentType_tagsResult>();


            rst = _dc_api.SUNCRM_GetAgentType_tags(pAgentCodeIn).ToList();


            foreach (SUNCRM_GetAgentType_tagsResult _m in rst) {
                list.Add(new agent_type_tag() {
                    wTitle = _m.wTitle,
                    wbg_color = _m.wBGColor,
                    wtxt_color = _m.wTextColor

                });
            }

            return list;

        }

        private agent_identity_tag Getagent_identity_tag(string pAgentIdentity) {
            agent_identity_tag rtn = new agent_identity_tag();
            rtn.wAccountTypeName = AgentIdentifyLst.Options.Where(w => w.Key == pAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "";
            rtn.wbg_color = AgentIdentifyLst.ColorOptions.Where(x => x.Key == pAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "";
            rtn.wtxt_color = AgentIdentifyLst.ColorOptions.Where(x => x.Key == pAgentIdentity).Select(s => s.wDescr).FirstOrDefault() ?? "";
            return rtn;

        }

        private agent_identity_detail_tag Getagent_identity_detail_tag(string pAgent_identity_dtl) {
            agent_identity_detail_tag rtn = new agent_identity_detail_tag();
            rtn.wAccountTypeName = AgentIdentityDtlLst.Options.Where(w => w.Key == pAgent_identity_dtl).Select(s => s.Title).FirstOrDefault() ?? "";
            rtn.wbg_color = AgentIdentityDtlLst.Options.Where(x => x.Key == pAgent_identity_dtl).Select(s => s.wDescr).FirstOrDefault() ?? "";
            rtn.wtxt_color = "fefefe";

            return rtn;

        }

        private List<agent_representative_list> Getagent_representative_list(string pAgentCodeIn) {
            string msg = "";
            List<agent_representative_list> list = new List<agent_representative_list>();
            List<SUNCRM_GetAgentFollowResult> rst = new List<SUNCRM_GetAgentFollowResult>();


            rst = _dc_api.SUNCRM_GetAgentFollow(pAgentCodeIn).ToList();



            if (rst.Count > 0) {
                var TeamDeptList = (from x in rst
                                    select new {
                                        wDeptRid = x.wDeptRid,
                                        wDeptName = x.wDeptName,
                                        wTeamRid = x.wTeamRid,
                                        wTeamName = x.wTeamName
                                    }).Distinct().OrderBy(x => x.wDeptRid).ThenBy(y => y.wDeptRid);

                foreach (var TeamDeptitem in TeamDeptList) {
                    List<members> memberlst = new List<members>();
                    //load member
                    foreach (SUNCRM_GetAgentFollowResult rstItem
                        in rst.Where(x => x.wDeptRid.Equals(TeamDeptitem.wDeptRid) && x.wTeamRid.Equals(TeamDeptitem.wTeamRid))
                        ) {


                        memberlst.Add(new members() {
                            wUsrCName = rstItem.wUsrCName,
                            wPhone = rstItem.wPhone,
                            wIsMainInCharge = rstItem.wIsMainInCharge,
                            wIsMDTranFollow = rstItem.wIsMDTranFollow,

                        });
                    }
                    //Add to List
                    list.Add(new agent_representative_list() {
                        wDeptName = TeamDeptitem.wDeptName,
                        wTeamName = TeamDeptitem.wTeamName,
                        wMembers = memberlst

                    });

                }
            }

            return list;
        }
        #endregion GetAgentProfile

        #region 1.3 GetAgentImage

        [HttpPost]//1.3 GetAgentImage
        public AgentImageModel GetAgentImage(string token, string user_id, string agent_codein) {

            AgentImageModel _rtn = new AgentImageModel();
            List<SUNCRM_GetAgentImageResult> _list = new List<SUNCRM_GetAgentImageResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codeIn; ";
                    _isValid = false;
                }

                if (_isValid) {


                    _list = _dc_api.SUNCRM_GetAgentImage(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }



                    foreach (SUNCRM_GetAgentImageResult _m in _list) {
                        //_rtn.image_list.Add(new AgentImageLst() {
                        _rtn.wDocName = _m.wDocName;
                        _rtn.wFileData = _m.wFileData;
                        _rtn.wType = _m.wType;
                        _rtn.wwDocExt = _m.wDocExt;
                        //});
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTIMAGE", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }
        #endregion

        #region 1.4 GetAgentPerformance
        [HttpPost]//1.4 GetAgentPerformance
        public AgentPerformanceModel GetAgentPerformance(string token, string user_id, string agent_codein) {

            AgentPerformanceModel _rtn = new AgentPerformanceModel();
            List<SUNCRM_GetAgentPerformanceResult> _list = new List<SUNCRM_GetAgentPerformanceResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_query_key; ";
                    _isValid = false;
                }

                if (_isValid) {


                    _list = _dc_api.SUNCRM_GetAgentPerformance(agent_codein).ToList();



                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }



                    foreach (SUNCRM_GetAgentPerformanceResult _m in _list) {
                        //_rtn.AgentPerformanceLst.Add(new AgentPerformanceLst() {
                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wmonthly_rolling_list = Getmonthly_rolling_list(agent_codein, _m.wAgentTypeAP);
                        _rtn.wAgentTypeAp = _m.wAgentTypeAP == "AGENT" ? "A" : "P";
                        _rtn.wHighestRollgHKD = _m.wHighestRollgHKD ?? 0;
                        _rtn.wAvgRollingHKD = _m.wAvgRollingHKD ?? 0;
                        _rtn.wCreditRollingRatio = _m.wCreditRollingRatio ?? 0;
                        _rtn.wActivePeriodInDays = _m.wActivePeriodInDays ?? 0;
                        _rtn.wWinLossRatio = _m.wWinLossRatio ?? 0;
                        _rtn.wWinLossRatioLastMth = _m.wWinLossRatioLastMth ?? 0;
                        _rtn.wIsHighDepositCredit = _m.wIsHighDepositCredit.ToString();
                        _rtn.wIsSeniorAc = _m.wIsSeniorAc.ToString();
                        _rtn.wIsSPappCredit = _m.wIsSPappCredit.ToString();


                        //});
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTPERFORMANCE", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public List<monthly_rolling_list> Getmonthly_rolling_list(string pAgentCodeIn, string pAgentTypeAP) {

            string msg = "";
            List<monthly_rolling_list> list = new List<monthly_rolling_list>();
            List<SUNCRM_GetAgentPerformance_RollingResult> rst = new List<SUNCRM_GetAgentPerformance_RollingResult>();


            //_list = _dc.SUNCRM_GetAgentPerformance(agent_codein).ToList();
            rst = _dc_api.SUNCRM_GetAgentPerformance_Rolling(pAgentCodeIn, pAgentTypeAP).ToList();

            foreach (SUNCRM_GetAgentPerformance_RollingResult _m in rst) {
                list.Add(new monthly_rolling_list() {
                    wRollingHKD = _m.wRollingHKD ?? 0,
                    wYearMth = _m.wYearMth

                });
            }

            return list;


        }

        #endregion GetAgentPerformance

        #region 1.5 GetAgentCredit

        public List<SUNCRM_GetAgentCreditResult> SUNCRM_GetAgentCredit(string pAgentCodeIn) {
            List<SUNCRM_GetAgentCreditResult> result = null;
            using (SUNCRMDataContext dc = new SUNCRMDataContext(__cs_api)) {
                result = dc.SUNCRM_GetAgentCredit(pAgentCodeIn).ToList();
            }
            return result;
        }

        public List<SUNCRM_GetAgentCredit_tagsResult> SUNCRM_GetAgentCredit_tags(string pAgentCodeIn) {
            List<SUNCRM_GetAgentCredit_tagsResult> result = null;
            using (SUNCRMDataContext dc = new SUNCRMDataContext(__cs_api)) {
                result = dc.SUNCRM_GetAgentCredit_tags(pAgentCodeIn).ToList();
            }
            return result;
        }


        [HttpPost]//1.5 GetAgentCredit
        public AgentCreditModel GetAgentCredit(string token, string user_id, string agent_codein) {

            AgentCreditModel _rtn = new AgentCreditModel();
            List<SUNCRM_GetAgentCreditResult> _list = new List<SUNCRM_GetAgentCreditResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            List<SUNCRM_GetAgentCredit_tagsResult> task_SUNCRM_GetAgentCredit_tags_Result = new List<SUNCRM_GetAgentCredit_tagsResult>();

            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    var task_SUNCRM_GetAgentCredit = new Task<List<SUNCRM_GetAgentCreditResult>>(() => SUNCRM_GetAgentCredit(agent_codein));
                    var task_SUNCRM_GetAgentCredit_tags = new Task<List<SUNCRM_GetAgentCredit_tagsResult>>(() => SUNCRM_GetAgentCredit_tags(agent_codein));

                    task_SUNCRM_GetAgentCredit.Start();
                    task_SUNCRM_GetAgentCredit_tags.Start();
                    Task.WaitAll(task_SUNCRM_GetAgentCredit, task_SUNCRM_GetAgentCredit_tags);
                    _list = task_SUNCRM_GetAgentCredit.Result;

                    task_SUNCRM_GetAgentCredit_tags_Result = task_SUNCRM_GetAgentCredit_tags.Result;
                }



                if (_list == null || _list.Count() == 0) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = ", Record Not Found";
                }

                foreach (SUNCRM_GetAgentCreditResult _m in _list) {
                    _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                    _rtn.wIsHighDeposit = _m.wIsHighDeposit.ToString();
                    _rtn.wcommission_condition_tags = Getcommission_condition_tags(_m.wCommCondition);
                    _rtn.wTtlRealOutStanding = _m.wTtlRealOutStanding ?? 0;
                    _rtn.wTtlRealOutStanding_N = _m.wTtlRealOutStanding_N ?? 0;
                    _rtn.wTtlRealOutStanding_OD = _m.wTtlRealOutStanding_OD ?? 0;
                    _rtn.wcredit_tags = Getcredit_tags(task_SUNCRM_GetAgentCredit_tags_Result);
                    _rtn.preset_credit_amount_HKD = _m.wCreditCapitalAmt ?? 0;

                }
            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTCREDIT", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public commission_condition_tags Getcommission_condition_tags(string pCommCondition) {
            commission_condition_tags lst = new commission_condition_tags();
            lst.wCommCondition = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.Title).FirstOrDefault() ?? "";
            lst.wbg_color = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.wDescr).FirstOrDefault() ?? "";
            lst.wtxt_color = "FFFFFF";

            return lst;

        }

        public commission_condition_tags_v2 Getcommission_condition_tags_V2(string pCommCondition) {
            commission_condition_tags_v2 lst = new commission_condition_tags_v2();
            lst.wCommCondition = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.Title).FirstOrDefault() ?? "";
            lst.wbg_color = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.wDescr).FirstOrDefault() ?? "";
            lst.wtxt_color = "FFFFFF";

            return lst;

        }

        public List<credit_tags> Getcredit_tags(List<SUNCRM_GetAgentCredit_tagsResult> pRst) {

            List<credit_tags> lst = new List<credit_tags>();

            foreach (SUNCRM_GetAgentCredit_tagsResult _m in pRst) {
                lst.Add(new credit_tags() {
                    wTitle = _m.wTitle,
                    wbg_color = _m.wBGColor,
                    wtxt_color = _m.wTextColor

                });
            }


            return lst;
        }

        #endregion GetAgentCredit

        #region 1.6 GetAgentCheckin

        [HttpPost]//1.6 GetAgentCheckin
        public AgentCheckinModel GetAgentCheckin(string token, string user_id, string agent_codein) {

            AgentCheckinModel _rtn = new AgentCheckinModel();
            List<SUNCRM_GetAgentCheckInResult> _list = new List<SUNCRM_GetAgentCheckInResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentCheckIn(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    foreach (SUNCRM_GetAgentCheckInResult _m in _list) {

                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wActivePeriodInDays = _m.wActivePeriodInDays ?? 0;
                        //_rtn.wAvgCheckinPeriodInDays = _m.wAvgCheckinPeriodInDays??0;
                        _rtn.wAvgCheckinStayInDays = _m.wAvgCheckinStayInDays ?? 0;
                        _rtn.wAvgCheckinAmountHKD = _m.wAvgCheckinAmountHKD ?? 0;
                        _rtn.wCheckinCnt = _m.wCheckinCnt;
                        _rtn.wcheckin_status_tags = Getcheckin_status_tags(agent_codein);
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTCHECKIN", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public List<checkin_status_tags> Getcheckin_status_tags(string pAgentCodeIn) {
            string msg = "";
            List<checkin_status_tags> lst = new List<checkin_status_tags>();
            List<SUNCRM_GetAgentCheckIn_tagsResult> rst = new List<SUNCRM_GetAgentCheckIn_tagsResult>();

            rst = _dc_api_sunerp.SUNCRM_GetAgentCheckIn_tags(pAgentCodeIn).ToList();


            foreach (SUNCRM_GetAgentCheckIn_tagsResult _m in rst) {

                lst.Add(new checkin_status_tags() {
                    wTitle = _m.wTitle,
                    wBGColor = _m.wBGColor,
                    wTextColor = _m.wTextColor

                });
            }


            return lst;

        }

        #endregion GetAgentCheckin

        #region 1.7 GetAgentGamingProducts

        [HttpPost]//1.7 GetAgentGamingProducts
        public GetAgentGamingProductsModel GetAgentGamingProducts(string token, string user_id, string agent_codein) {

            GetAgentGamingProductsModel _rtn = new GetAgentGamingProductsModel();
            List<SUNCRM_GetAgentGamingProductsResult> _list = new List<SUNCRM_GetAgentGamingProductsResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentGamingProducts(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wproduct_dataset = Getproduct_dataset(_list);
                    _rtn.wproduct_detail_dataset = Getproduct_detail_dataset(agent_codein);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETGAMINGPRODUCTS", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public List<product_dataset> Getproduct_dataset(List<SUNCRM_GetAgentGamingProductsResult> rst) {
            string msg = "";
            List<product_dataset> lst = new List<product_dataset>();

            foreach (SUNCRM_GetAgentGamingProductsResult _m in rst) {

                lst.Add(new product_dataset() {
                    wHasAPlay = _m.wHasAPlay ?? ' ',
                    wHasBPlay = _m.wHasBPlay ?? ' ',
                    wHasCNY = _m.wHasCNY ?? ' ',
                    wHasLocation = _m.wHasLocation ?? ' ',
                    wHasOperate = _m.wHasOperate ?? ' ',
                    wHasTelb = _m.wHasTelb ?? ' ',
                    wLocation = _m.wLocation
                });
            }


            return lst;
        }

        public List<product_detail_dataset> Getproduct_detail_dataset(string pAgentCodeIn) {
            string msg = "";
            List<product_detail_dataset> lst = new List<product_detail_dataset>();
            List<SUNCRM_GetAgentWinLossDtlResult> rst = new List<SUNCRM_GetAgentWinLossDtlResult>();

            rst = _dc_api.SUNCRM_GetAgentWinLossDtl(pAgentCodeIn).ToList();


            foreach (SUNCRM_GetAgentWinLossDtlResult _m in rst) {

                lst.Add(new product_detail_dataset() {
                    wCurrCode = _m.wCurrCode,
                    wLocation = _m.wLocation,
                    wType = _m.wType,
                    wWinLossRatio = _m.wWinLossRatio ?? 0,
                    wWinLossRatio_LastMth = _m.wWinLossRatio_LastMth ?? 0


                });
            }


            return lst;
        }

        #endregion GetAgentGamingProducts

        #region 1.8 GetAgentExpenses

        [HttpPost]//1.8 GetAgentExpenses
        public AgentExpensesModel GetAgentExpenses(string token, string user_id, string agent_codein) {

            AgentExpensesModel _rtn = new AgentExpensesModel();
            List<SUNCRM_GetAgentExpensesResult> _list = new List<SUNCRM_GetAgentExpensesResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentExpenses(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    foreach (SUNCRM_GetAgentExpensesResult _m in _list) {

                        _rtn.wAgentCodeIn = agent_codein;
                        _rtn.wAmountHKD_eat = _m.wAmountHKD_eat ?? 0;
                        _rtn.wAmountHKD_entertain = _m.wAmountHKD_entertain ?? 0;
                        _rtn.wAmountHKD_shop = _m.wAmountHKD_shop ?? 0;
                        _rtn.wAmountHKD_stay = _m.wAmountHKD_stay ?? 0;
                        _rtn.wAmountHKD_tran = _m.wAmountHKD_tran ?? 0;
                        _rtn.wAvgExpAmtHKD = _m.wAvgExpAmtHKD ?? 0;
                        _rtn.wSuggestRefuneAmtHKD = _m.wSuggestRefuneAmtHKD ?? 0;
                        _rtn.wThisMonthSuggestRefuneAmtHKD = _m.wThisMonthSuggestRefuneAmtHKD ?? 0;

                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTEXPENSES", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));

            return _rtn;
        }
        #endregion

        #region 1.9 GetAgentLastActivity

        [HttpPost]//1.9 GetAgentLastActivity
        public AgentLastActivityModel GetAgentLastActivity(string token, string user_id, string agent_codein) {

            AgentLastActivityModel _rtn = new AgentLastActivityModel();
            List<SUNCRM_GetAgentLastActivityResult> _list = new List<SUNCRM_GetAgentLastActivityResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api_sunerp.SUNCRM_GetAgentLastActivity(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    };



                    foreach (SUNCRM_GetAgentLastActivityResult _m in _list) {

                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wCheckinTimesAll = _m.wCheckinTimesAll ?? 0;
                        _rtn.wCheckinTimesLastYear = _m.wCheckinTimesLastYear ?? 0;
                        _rtn.wCRMCompAmtHKD = _m.wCRMCompAmtHKD ?? 0;
                        _rtn.wCRMCompTimes = _m.wCRMCompTimes ?? 0;
                        _rtn.wDWTimesLastYear = _m.wDWTimesLastYear ?? 0;
                        _rtn.wLastCheckinDays = _m.wLastCheckinDays ?? 0;
                        _rtn.wLastCheckinAmtHKD = _m.wLastCheckinAmtHKD ?? 0;
                        _rtn.wLastCheckinDt = _m.wLastCheckinDt;
                        _rtn.wlast_transaction_action_tag = new last_transaction_action_tag() {
                            wLastTranAction_BGColor = _m.wLastTranAction_BGColor,
                            wLastTranAction_TextColor = _m.wLastTranAction_TextColor,
                            wLastTranAction_Title = _m.wLastTranAction_Title
                        };
                        _rtn.wRollingHKDAll = _m.wRollingHKDAll ?? 0;
                        _rtn.wRollingHKDLastYear = _m.wRollingHKDLastYear ?? 0;
                        _rtn.wWinLossHKDAll = _m.wWinLossHKDAll ?? 0;
                        _rtn.wWinLossHKDLastYear = _m.wWinLossHKDLastYear ?? 0;
                        _rtn.wLastTranDt = _m.wLastTranDt;
                        _rtn.wLastCheckinWinLossHKD = _m.wLastCheckinWinLossHKD ?? 0;
                        _rtn.wLastCheckinRollingHKD = _m.wLastCheckinRollingHKD ?? 0;

                    }

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTLASTACTIVITY", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));

            return _rtn;
        }
        #endregion GetAgentLastActivity

        #region 1.10 GetAgentCheckinActivities

        public List<SUNCRM_GetAgentCheckinActivitiesResult> SUNCRM_GetAgentCheckinActivities(string pAgentCodeIn) {
            List<SUNCRM_GetAgentCheckinActivitiesResult> task_SUNCRM_GetAgentCheckinActivities = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api_sunerp)) {
                task_SUNCRM_GetAgentCheckinActivities = _dc.SUNCRM_GetAgentCheckinActivities(pAgentCodeIn).ToList();
            }
            return task_SUNCRM_GetAgentCheckinActivities;
        }

        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> SUNCRM_GetAgentCheckinActivitiesDtl(string pAgentCodeIn) {
            List<SUNCRM_GetAgentCheckinActivitiesDtlResult> task_SUNCRM_GetAgentCheckinActivitiesDtl = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api_sunerp)) {
                task_SUNCRM_GetAgentCheckinActivitiesDtl = _dc.SUNCRM_GetAgentCheckinActivitiesDtl(pAgentCodeIn).ToList();
            }
            return task_SUNCRM_GetAgentCheckinActivitiesDtl;
        }

        [HttpPost]//1.10 GetAgentCheckinActivities
        public AgentCheckinActivitiesModel GetAgentCheckinActivities(string token, string user_id, string agent_codein) {

            AgentCheckinActivitiesModel _rtn = new AgentCheckinActivitiesModel();
            List<SUNCRM_GetAgentCheckinActivitiesResult> _list = new List<SUNCRM_GetAgentCheckinActivitiesResult>();
            List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _list2 = new List<SUNCRM_GetAgentCheckinActivitiesDtlResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    var task_SUNCRM_GetAgentCheckinActivities = new Task<List<SUNCRM_GetAgentCheckinActivitiesResult>>(() => SUNCRM_GetAgentCheckinActivities(agent_codein));
                    task_SUNCRM_GetAgentCheckinActivities.Start();

                    var task_SUNCRM_GetAgentCheckinActivitiesDtl = new Task<List<SUNCRM_GetAgentCheckinActivitiesDtlResult>>(() => SUNCRM_GetAgentCheckinActivitiesDtl(agent_codein));
                    task_SUNCRM_GetAgentCheckinActivitiesDtl.Start();

                    Task.WaitAll(task_SUNCRM_GetAgentCheckinActivities, task_SUNCRM_GetAgentCheckinActivitiesDtl);

                    _list = task_SUNCRM_GetAgentCheckinActivities.Result;
                    _list2 = task_SUNCRM_GetAgentCheckinActivitiesDtl.Result;

                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wactivities = Getactivitiestag(_list, _list2);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETCHECKINACTIVITIES", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }


        public List<activitiestag> Getactivitiestag(List<SUNCRM_GetAgentCheckinActivitiesResult> rst, List<SUNCRM_GetAgentCheckinActivitiesDtlResult> rst2) {

            List<activitiestag> lst = new List<activitiestag>();

            foreach (SUNCRM_GetAgentCheckinActivitiesResult _m in rst) {

                lst.Add(new activitiestag() {

                    wAgentCName = _m.wAgentCName,
                    wAgentCodeIn = _m.wAgentCodeIn,
                    wAgentCode_Display = _m.wAgentCode_Display,
                    wAgentType = _m.wAgentType == "AGENT" ? "A" : "P",
                    wCapitalAmt = _m.wCapital,
                    wcapital_remark = Getcapital_remark(rst2, _m.wCustWinLossTranRID),
                    wCompCName = _m.wCompCName,
                    wCompNo = _m.wCompNo,
                    wCurrCode = _m.wCurrCode,
                    wCurrCodeCName = _m.wCurrCodeCName,
                    wCustCName = _m.wCustCName,
                    wCustCnt = _m.wCustCnt ?? 0,
                    wEndTime = _m.wEndTime,
                    wIsBPlay = _m.wIsBPlay,
                    wIsOperate = _m.wIsOperate,
                    wIsTelb = _m.wIsTelb,
                    wRolling = _m.wRolling ?? 0,
                    wStartTime = _m.wStartTime,
                    wWinLoss = _m.wWinLoss ?? 0

                });
            }


            return lst;

        }

        public List<capital_remark> Getcapital_remark(List<SUNCRM_GetAgentCheckinActivitiesDtlResult> rst2, long pCustWinLossTranRID) {

            List<capital_remark> lst = new List<capital_remark>();

            foreach (SUNCRM_GetAgentCheckinActivitiesDtlResult _m in rst2.Where(q => q.wCustWinLossTranRID == pCustWinLossTranRID)) {

                lst.Add(new capital_remark() {

                    wAction = _m.wAction,
                    wDate = _m.wDate,
                    wRemark = _m.wRemark,
                    wTime = _m.wTime

                });
            }


            return lst;
        }

        #endregion GetAgentCheckinActivities

        #region 1.11 GetAgentFavoriteVIPHotel

        [HttpPost] //1.11 GetAgentFavoriteVIPHotel
        public AgentFavoriteVIPHotelModel GetAgentFavoriteVIPHotel(string token, string user_id, string agent_codein) {

            AgentFavoriteVIPHotelModel _rtn = new AgentFavoriteVIPHotelModel();
            List<SUNCRM_GetAgentFavoriteVIPHotelResult> _list = new List<SUNCRM_GetAgentFavoriteVIPHotelResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentFavoriteVIPHotel(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    foreach (SUNCRM_GetAgentFavoriteVIPHotelResult _m in _list) {

                        _rtn.wAgentCodeIn = agent_codein;
                        _rtn.wCheckin_R1 = _m.wCheckin_R1 ?? 0;
                        _rtn.wCheckin_R2 = _m.wCheckin_R2 ?? 0;
                        _rtn.wCheckin_R3 = _m.wCheckin_R3 ?? 0;
                        _rtn.wCheckin_R4 = _m.wCheckin_R4 ?? 0;
                        _rtn.wCheckin_R5 = _m.wCheckin_R5 ?? 0;
                        _rtn.wCName_R1 = _m.wCName_R1;
                        _rtn.wCName_R2 = _m.wCName_R2;
                        _rtn.wCName_R3 = _m.wCName_R3;
                        _rtn.wCName_R4 = _m.wCName_R4;
                        _rtn.wCName_R5 = _m.wCName_R5;
                        _rtn.wHotelCheckin_R1 = _m.wHotelCheckin_R1 ?? 0;
                        _rtn.wHotelCheckin_R2 = _m.wHotelCheckin_R2 ?? 0;
                        _rtn.wHotelCheckin_R3 = _m.wHotelCheckin_R3 ?? 0;
                        _rtn.wHotelCheckin_R4 = _m.wHotelCheckin_R4 ?? 0;
                        _rtn.wHotelCheckin_R5 = _m.wHotelCheckin_R5 ?? 0;
                        _rtn.wHotelName_R1 = _m.wHotelName_R1;
                        _rtn.wHotelName_R2 = _m.wHotelName_R2;
                        _rtn.wHotelName_R3 = _m.wHotelName_R3;
                        _rtn.wHotelName_R4 = _m.wHotelName_R4;
                        _rtn.wHotelName_R5 = _m.wHotelName_R5;
                    }
                }
            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTFAVVIPHOTEL", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }
        #endregion

        #region 1.12 GetAgentSchedule
        [HttpPost]//1.12 GetAgentSchedule
        public AgentScheduleModel GetAgentSchedule(string token, string user_id, string agent_codein) {

            AgentScheduleModel _rtn = new AgentScheduleModel();
            List<SUNCRM_GetAgentScheduleResult> _list = new List<SUNCRM_GetAgentScheduleResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentSchedule(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wtask_list = Gettask_list(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTSCHEDULE", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<task_list> Gettask_list(List<SUNCRM_GetAgentScheduleResult> rst) {

            string msg = "";
            List<task_list> lst = new List<task_list>();

            foreach (SUNCRM_GetAgentScheduleResult _m in rst) {

                lst.Add(new task_list() {

                    wDatetime = _m.wDatetime,
                    wEndDatetime = _m.wEndDatetime,
                    wCategory = _m.wCategory,
                    wCategoryName = _m.wCategoryName,
                    wLocationName = _m.wLocationName,
                    wRemark = _m.wRemark,
                    wStatus = _m.wStatus,
                    wSet = _m.wSet

                });
            }


            return lst;
        }

        //public string GetTaskSet(DateTime? pDatetime, string pStatus) {
        //    string rtn = "";
        //    DateTime Before24DateTime = DateTime.Now.AddHours(-24);
        //    DateTime After24DateTime = DateTime.Now.Date.AddHours(24);

        //    if (pDatetime < Before24DateTime && pStatus == "COMPLETED") {
        //        rtn = "P";
        //    } else if (pDatetime <= After24DateTime && pDatetime >= Before24DateTime) {
        //        rtn = "C";
        //    } else if (pDatetime > After24DateTime) {
        //        rtn = "F";
        //    }

        //    return rtn;
        //}


        #endregion

        #region 1.13 GetAgentTreeView
        [HttpPost]//1.13 GetAgentTreeView
        public AgentTreeViewModel GetAgentTreeView(string token, string user_id, string agent_codein) {

            AgentTreeViewModel _rtn = new AgentTreeViewModel();
            List<SUNCRM_GetAgentTreeViewResult> _list = new List<SUNCRM_GetAgentTreeViewResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentTreeView(agent_codein).ToList();

                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wsub_agent_list = Getsub_agent_list(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTTREEVIEW", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<sub_agent_list> Getsub_agent_list(List<SUNCRM_GetAgentTreeViewResult> rst) {

            string msg = "";
            List<sub_agent_list> lst = new List<sub_agent_list>();

            foreach (SUNCRM_GetAgentTreeViewResult _m in rst) {

                lst.Add(new sub_agent_list() {

                    wAgentCodeIn = _m.wAgentCodeIn,
                    wAgentCode_Display = _m.wAgentCode_Display,
                    wAgentLevel = _m.wAgentLevel ?? 0,
                    wAgentType = _m.wAgentType == "AGENT" ? "A" : "P",
                    wCName = _m.wCName,
                    wSubAgentCnt_Agent = _m.wSubAgentCnt_Agent ?? 0,
                    wSubAgentCnt_Player = _m.wSubAgentCnt_Player ?? 0,
                    wUpAgentCodeIn = _m.wUpAgentCodeIn,
                    wUpAgentCode_Display = _m.wUpAgentCode_Display,
                    wUpCName = _m.wUpCName

                });
            }


            return lst;
        }

        #endregion GetAgentTreeView

        #region 1.14 GetAgentComment
        [HttpPost]//1.14 GetAgentComment
        public AgentCommentModel GetAgentComment(string token, string user_id, string agent_codein, string type) {

            AgentCommentModel _rtn = new AgentCommentModel();
            List<SUNCRM_GetAgentCommentResult> _list = new List<SUNCRM_GetAgentCommentResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (String.IsNullOrEmpty(type)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: type; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentComment(agent_codein, type).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.comment_list = Getcomment_list(_list, type);


                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTCOMMENT", "VIEW", string.Format("Result:{0} {1}, Parameters: token: {2}, user_id: {3}, agent_codein: {4}, type: {5}", _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein, string.IsNullOrEmpty(type) ? "--" : type));
            return _rtn;
        }

        private List<comment_list> Getcomment_list(List<SUNCRM_GetAgentCommentResult> rst, string pType) {

            string msg = "";
            List<comment_list> lst = new List<comment_list>();

            foreach (SUNCRM_GetAgentCommentResult _m in rst) {

                lst.Add(new comment_list() {
                    wRefNo = _m.wRefNo,
                    wStatus = _m.wStatus,
                    wContent = _m.wContent,
                    wCrtBy = _m.wCrtCName,
                    wCrtDt = _m.wCrtDt,
                    wSubject = _m.wSubject,
                    wType = _m.wType,
                    wUpdDt = _m.wUpdDt,
                    wUpdCName = _m.wUpdCName,
                    rowId = _m.RowID
                });
            }

            return lst;
        }

        #endregion GetAgentComment

        #region 1.15 GetAgentMeetUp

        public List<SUNCRM_GetAgentMeetUpV2Result> SUNCRM_GetAgentMeetUpV2(string agent_codein) {
            List<SUNCRM_GetAgentMeetUpV2Result> result = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api)) {
                result = _dc.SUNCRM_GetAgentMeetUpV2(agent_codein).ToList();
            }
            return result;
        }

        public List<SUNCRM_GetCRMContactResult> SUNCRM_GetCRMContact(string agent_codein) {
            List<SUNCRM_GetCRMContactResult> result = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api)) {
                result = _dc.SUNCRM_GetCRMContact(agent_codein).ToList();
            }
            return result;
        }

        [HttpPost, HttpGet]//1.15 GetAgentMeetUp       
        public AgentMeetUpModel GetAgentMeetUp(string token, string user_id, string agent_codein) {
            AgentMeetUpModel _rtn = new AgentMeetUpModel();

            List<SUNCRM_GetAgentMeetUpV2Result> _list = new List<SUNCRM_GetAgentMeetUpV2Result>();
            List<MeetUpComment_ColdCall> _coldCallList = new List<MeetUpComment_ColdCall>();
            List<MeetUpComment_Comp> _compList = new List<MeetUpComment_Comp>();
            List<MeetUpComment_MD_Contact> _mdContactList = new List<MeetUpComment_MD_Contact>();
            List<SUNCRM_GetCRMContactResult> _conLst = new List<SUNCRM_GetCRMContactResult>();
            List<MeetUpComment_CRM_Contact> _conDataLst = new List<MeetUpComment_CRM_Contact>();


            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }


                if (_isValid) {

                    var task_SUNCRM_GetAgentMeetUpV2 = new Task<List<SUNCRM_GetAgentMeetUpV2Result>>(() => SUNCRM_GetAgentMeetUpV2(agent_codein).ToList());
                    var task_SUNCRM_GetCRMContact = new Task<List<SUNCRM_GetCRMContactResult>>(() => SUNCRM_GetCRMContact(agent_codein).ToList());


                    //OP#17630 加新dataset:dating_dataset 20180330 branch: UAT_MDV2

                    task_SUNCRM_GetAgentMeetUpV2.Start();
                    task_SUNCRM_GetCRMContact.Start();


                    Task.WhenAll(task_SUNCRM_GetAgentMeetUpV2, task_SUNCRM_GetCRMContact);


                    _list = task_SUNCRM_GetAgentMeetUpV2.Result;
                    _conLst = task_SUNCRM_GetCRMContact.Result;
                    if ((_list == null || _list.Count() == 0) && (_conLst == null || _conLst.Count() == 0)) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wAgentCodeIn = agent_codein;
                    GetMeetUpCommentlist(_list, out _coldCallList, out _compList, out _mdContactList);
                    GetCRMContactList(_conLst, out _conDataLst);
                    _rtn.wColdCallDataset = _coldCallList;
                    _rtn.wCompDataset = _compList;
                    _rtn.wMDContactDataset = _mdContactList;
                    _rtn.wCRM_ContactDataset = _conDataLst;
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentMeetUpV2", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        //string pAgentCodeIn, string pCategory, string pSubject
        //Please replace SUNCRM_GetAgentMeetUp later
        private void GetMeetUpCommentlist(List<SUNCRM_GetAgentMeetUpV2Result> rst, out List<MeetUpComment_ColdCall> pColdCallLst, out List<MeetUpComment_Comp> pCompLst, out List<MeetUpComment_MD_Contact> pMDContactLst) {
            pColdCallLst = new List<MeetUpComment_ColdCall>();
            pCompLst = new List<MeetUpComment_Comp>();
            pMDContactLst = new List<MeetUpComment_MD_Contact>();

            var _mainMeetupLst = rst.Select(x => new {
                x.RowID,
                x.wType,
                x.wCategory,
                x.wSubCategory,
                x.wAgentType,
                x.wContactRemark,
                x.wOnSiteRemark,
                x.wUpdDt,
                x.wUpdByName,
                x.wIsReceived,
                x.wFollowByName,
                x.wRemark,
                x.wStatus
            }).Distinct().ToList();

            foreach (var _item in _mainMeetupLst) {
                switch (_item.wType) {
                    case "COLD_CALL":
                        pColdCallLst.Add(new MeetUpComment_ColdCall() {
                            RowID = _item.RowID,
                            wCategory = _item.wCategory,
                            wUpdDt = _item.wUpdDt,
                            wUpdByName = _item.wUpdByName,
                            wRemark = _item.wRemark
                        });
                        break;

                    case "COMP":
                        pCompLst.Add(new MeetUpComment_Comp() {
                            RowID = _item.RowID,
                            wCategory = _item.wCategory,
                            wSubCategory = _item.wSubCategory,
                            wUpdDt = _item.wUpdDt,
                            wUpdByName = _item.wUpdByName,
                            wIsReceived = _item.wIsReceived,
                            wRemark = _item.wRemark,
                            wStatus = _item.wStatus
                        });
                        break;

                    case "MD_CONTACT":
                        pMDContactLst.Add(new MeetUpComment_MD_Contact() {
                            RowID = _item.RowID,
                            wAgentType = _item.wAgentType,
                            wContactRemark = _item.wContactRemark,
                            wOnSiteRemark = _item.wOnSiteRemark,
                            wUpdDt = _item.wUpdDt,
                            wUpdByName = _item.wUpdByName,
                            wFollowByName = _item.wFollowByName,
                            //Please replace SUNCRM_GetAgentMeetUp later
                            wOptionList = GetMeetUpComment_MD_Contact_Option(rst.Where(x => x.RowID == _item.RowID && x.wType == "MD_CONTACT").ToList())
                        });
                        break;
                }
            }
        }

        private void GetCRMContactList(List<SUNCRM_GetCRMContactResult> rst, out List<MeetUpComment_CRM_Contact> pCRMContact) {
            pCRMContact = new List<MeetUpComment_CRM_Contact>();
            List<Option> _optLst = (from o in rst
                                    where o.wType == "O"
                                    select new Option() {
                                        Key = o.wCategoryCd,
                                        Title = o.wCategoryName
                                    }).ToList();

            pCRMContact = (from o in rst
                           where o.wType == "D"
                           select new MeetUpComment_CRM_Contact {
                               RowID = o.RowID,
                               wCategoryLst = GetCategoryLst(o.wCategoryCd, _optLst),
                               wContactStatus = o.wContactStatus,
                               wDateFrom = o.wDateFrom,
                               wDateTo = o.wDateTo,
                               wDeptCName = o.wDeptCName,
                               wLocation = o.wLocation,
                               wRefNo = o.wRefNo,
                               wRegionName = o.wRegionName,
                               wTitle = o.wTitle,
                               wUpdDt = o.wUpdDt,
                               wUpdByCName = o.wUpdByCName
                           }).ToList();

        }

        //Please replace SUNCRM_GetAgentMeetUp later
        private List<MeetUpComment_MD_Contact_Option> GetMeetUpComment_MD_Contact_Option(List<SUNCRM_GetAgentMeetUpV2Result> rst) {
            List<MeetUpComment_MD_Contact_Option> _lst = new List<MeetUpComment_MD_Contact_Option>();

            var _subList = rst.Select(x => new {
                x.wMDContactCategory,
                x.wMDContactOptionName,
                x.wMDContactValue
            });

            foreach (var _item in _subList) {
                _lst.Add(new MeetUpComment_MD_Contact_Option() {
                    wMDContactCategory = _item.wMDContactCategory,
                    wMDContactOptionName = _item.wMDContactOptionName,
                    wMDContactValue = _item.wMDContactValue
                });
            }

            return _lst;
        }

        private List<MeetUpComment_CRM_Contact_Category> GetCategoryLst(string categoryStrLst, List<Option> categoryOptionLst) {
            List<MeetUpComment_CRM_Contact_Category> _rtnlst = new List<MeetUpComment_CRM_Contact_Category>();
            List<string> codeStrLst = Regex.Split(categoryStrLst, ",").ToList();

            foreach (var item in codeStrLst) {
                if (!string.IsNullOrEmpty(item)) {
                    _rtnlst.Add(new MeetUpComment_CRM_Contact_Category() { wCategoryName = categoryOptionLst.Where(r => r.Key == item).Select(s => s.Title).FirstOrDefault() });
                }

            }
            return _rtnlst;
        }
        #endregion GetAgentMeetUp

        #region 1.16 GetAgentPreferenceAndInterest

        [HttpPost] //1.16 GetAgentPreferenceAndInterest
        public AgentPreferenceAndInterestModel GetAgentPreferenceAndInterest(string token, string user_id, string agent_codein) {

            AgentPreferenceAndInterestModel _rtn = new AgentPreferenceAndInterestModel();
            List<SUNCRM_GetAgentPreferenceAndInterestResult> _list = new List<SUNCRM_GetAgentPreferenceAndInterestResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentPreferenceAndInterest(agent_codein).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = Getdataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTPREFERENCE", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<AgentPreferenceAndInterestdataset> Getdataset(List<SUNCRM_GetAgentPreferenceAndInterestResult> rst) {

            string msg = "";
            List<AgentPreferenceAndInterestdataset> lst = new List<AgentPreferenceAndInterestdataset>();

            var wMainCatLst = rst.Select
                (x => new {
                    x.wCategory,
                    x.wCategoryName,
                    x.wIsNegative
                }).Distinct().ToList();


            foreach (var item in wMainCatLst) {


                lst.Add(new AgentPreferenceAndInterestdataset() {

                    wMainCat = item.wCategory,
                    wMainCatName = item.wCategoryName,
                    wIsNagative = item.wIsNegative,
                    wcatgorySet = GetcatgorySet(rst.Where(x => x.wCategory.Equals(item.wCategory) && x.wIsNegative.Equals(item.wIsNegative)).ToList())

                });

            }

            return lst;
        }

        private List<AgentPreferenceAndInterestcatgorySet> GetcatgorySet(List<SUNCRM_GetAgentPreferenceAndInterestResult> rst) {

            List<AgentPreferenceAndInterestcatgorySet> lst = new List<AgentPreferenceAndInterestcatgorySet>();

            var SubList = rst.Select
                (x => new {
                    x.wItemType,
                    x.wItemName,
                    x.wSeqNo
                }).Distinct().OrderBy(o => o.wSeqNo).ToList();


            foreach (var item in SubList) {

                lst.Add(new AgentPreferenceAndInterestcatgorySet() {
                    wItemCode = item.wItemType,
                    wItemName = item.wItemName,
                    wSeqNo = item.wSeqNo

                });

            }


            return lst;
        }


        #endregion

        #region 1.17 GetAgentShoppingRecord

        [HttpPost] //1.17 GetAgentShoppingRecord
        public AgentShoppingRecordModel GetAgentShoppingRecord(string token, string user_id, string agent_codein) {

            AgentShoppingRecordModel _rtn = new AgentShoppingRecordModel();
            List<SUNCRM_GetAgentShoppingRecordResult> _list = new List<SUNCRM_GetAgentShoppingRecordResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api.SUNCRM_GetAgentShoppingRecord(agent_codein, "zh-TW").ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = GetAgentShoppingdataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETSHOPPINGRECORD", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<AgentShoppingRecordDataset> GetAgentShoppingdataset(List<SUNCRM_GetAgentShoppingRecordResult> rst) {

            string msg = "";
            List<AgentShoppingRecordDataset> lst = new List<AgentShoppingRecordDataset>();

            var wMainCatLst = rst.Select
                (x => new {
                    x.wPurchaseDateTime,
                    x.wPurchaseLotNo,
                    x.wWarehouseName,
                    x.wStatus,
                    x.wUpdDt,
                    x.wUpdByName
                }).Distinct().ToList();


            foreach (var item in wMainCatLst) {


                lst.Add(new AgentShoppingRecordDataset() {

                    wOrderDateTime = item.wPurchaseDateTime,
                    wWarehouseName = item.wWarehouseName,
                    wPurchaseOrderNo = item.wPurchaseLotNo,
                    wStatus = item.wStatus,
                    wUpdByName = item.wUpdByName,
                    wUpdDt = item.wUpdDt,
                    wItemList = GetAgentShoppingRecordItemList(rst.Where(x => x.wPurchaseLotNo.Equals(item.wPurchaseLotNo)
                                                                && x.wPurchaseDateTime.Equals(item.wPurchaseDateTime)
                                                                && x.wWarehouseName.Equals(item.wWarehouseName)
                                                                && x.wStatus.Equals(item.wStatus)
                                                                && x.wUpdByName.Equals(item.wUpdByName)
                                                                && x.wUpdDt.Equals(item.wUpdDt)
                                                                ).ToList())
                });

            }

            return lst;
        }

        private List<AgentShoppingRecordItemList> GetAgentShoppingRecordItemList(List<SUNCRM_GetAgentShoppingRecordResult> rst) {

            string msg = "";
            List<AgentShoppingRecordItemList> lst = new List<AgentShoppingRecordItemList>();

            foreach (var item in rst) {


                lst.Add(new AgentShoppingRecordItemList() {

                    wItemName = item.wItemName,
                    wQty = item.wQty

                });
            }


            return lst;
        }


        #endregion

        #region 1.18 GetAgentPreferenceAndInterestV2

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> SUNCRM_GetAgentPreferenceAndInterestV2_Master() {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> result = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api)) {
                result = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Master().ToList();
            }
            return result;
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> SUNCRM_GetAgentPreferenceAndInterestV2_Details(string pAgentCodeIn) {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> result = null;
            using (SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api)) {
                result = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Details(pAgentCodeIn).ToList();
            }
            return result;
        }


        [HttpPost]//1.18 GetAgentPreferenceAndInterestV2
        public AgentPreferenceAndInterestV2Model GetAgentPreferenceAndInterestV2(string token, string user_id, string agent_codein) {
            AgentPreferenceAndInterestV2Model _rtn = new AgentPreferenceAndInterestV2Model();
            List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _list = new List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult>();
            List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _dtlList = new List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    var task_SUNCRM_GetAgentPreferenceAndInterestV2_Master = new Task<List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult>>(() => SUNCRM_GetAgentPreferenceAndInterestV2_Master());
                    var task_SUNCRM_GetAgentPreferenceAndInterestV2_Details = new Task<List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult>>(() => SUNCRM_GetAgentPreferenceAndInterestV2_Details(agent_codein));

                    task_SUNCRM_GetAgentPreferenceAndInterestV2_Master.Start();
                    task_SUNCRM_GetAgentPreferenceAndInterestV2_Details.Start();

                    Task.WhenAll(task_SUNCRM_GetAgentPreferenceAndInterestV2_Master, task_SUNCRM_GetAgentPreferenceAndInterestV2_Details);

                    _list = task_SUNCRM_GetAgentPreferenceAndInterestV2_Master.Result;
                    _dtlList = task_SUNCRM_GetAgentPreferenceAndInterestV2_Details.Result;


                    if (_list == null || _list.Count == 0 || _dtlList == null || _dtlList.Count == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = GetAgentPreferenceAndInterestV2(_list, _dtlList);
                }
            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentPreferenceAndInterestV2", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
               , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<List<AgentPreferenceAndInterestV2datasetModel>> GetAgentPreferenceAndInterestV2(List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> pMasterLst, List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> pDetailLst) {
            List<List<AgentPreferenceAndInterestV2datasetModel>> _datasetList = new List<List<AgentPreferenceAndInterestV2datasetModel>>();

            foreach (SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult _item in pDetailLst) {
                int _layer = 1;
                List<AgentPreferenceAndInterestV2datasetModel> _itemList = new List<AgentPreferenceAndInterestV2datasetModel>();

                _itemList.AddRange(GetAgentPreferenceAndInterestV2ItemList(pMasterLst, _item.wPreferenceCd, ref _layer));
                _itemList.Where(q => q.wCode == _item.wPreferenceCd).ToList().ForEach(q => q.wValue = _item.wValue);
                _datasetList.Add(_itemList);
            }

            return _datasetList;
        }

        private List<AgentPreferenceAndInterestV2datasetModel> GetAgentPreferenceAndInterestV2ItemList(List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> pMasterLst, string pPreferenceCd, ref int pLayer) {
            List<AgentPreferenceAndInterestV2datasetModel> _itemLst = new List<AgentPreferenceAndInterestV2datasetModel>();

            SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult _item = pMasterLst.Where(q => q.wPreferenceCd == pPreferenceCd).FirstOrDefault();
            if (!string.IsNullOrEmpty(_item?.wParentCd)) {
                //if (_item != null && !string.IsNullOrEmpty(_item.wParentCd))
                _itemLst.AddRange(GetAgentPreferenceAndInterestV2ItemList(pMasterLst, _item.wParentCd, ref pLayer));
                pLayer += 1;
            }
            if (_item != null)
                _itemLst.Add(GetAgentPreferenceAndInterestV2Item(_item, pLayer));

            return _itemLst;
        }

        private AgentPreferenceAndInterestV2datasetModel GetAgentPreferenceAndInterestV2Item(SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult pItem, int pLayer) {
            return new AgentPreferenceAndInterestV2datasetModel() {
                wLayer = pLayer,
                wCode = pItem.wPreferenceCd,
                wCName = pItem.wCName,
                wIsOthers = pItem.wIsOthers,
                wValue = "",
                wIsNegative = pItem.wIsNegative
            };
        }
        #endregion

        #region 1.19 SUNCRM_GetAgentScheduleByDate
        [HttpPost]//1.19 GetAgentScheduleByDate
        public AgentScheduleByDateModel GetAgentScheduleByDate(string token, string user_id, string agent_codein, DateTime? from_date, DateTime? to_date) {
            AgentScheduleByDateModel _rtn = new AgentScheduleByDateModel();
            List<SUNCRM_GetAgentScheduleByDateResult> _list = new List<SUNCRM_GetAgentScheduleByDateResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            int? pErrCode = 0;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _dc_api_sunerp.SUNCRM_GetAgentScheduleByDate(agent_codein, from_date, to_date, ref pErrCode, ref __errMsg).ToList();


                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    if (!_list.Any()) {
                        _rtn.wIsOnFloor = null;
                    } else {
                        _rtn.wIsOnFloor = char.Parse(_list.Select(s => s.wIsOnFloor).FirstOrDefault().ToString());
                    }
                    _rtn.wdataset = Get_category_list(_list);
                }
            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentScheduleByDate", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
               , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<AgentScheduleByDatedatasetModel> Get_category_list(List<SUNCRM_GetAgentScheduleByDateResult> rst) {
            List<AgentScheduleByDatedatasetModel> lst = new List<AgentScheduleByDatedatasetModel>();

            foreach (SUNCRM_GetAgentScheduleByDateResult _m in rst) {
                List<Models.RegionModel> regionLst = new List<Models.RegionModel>();
                string[] _regions = _m.wRegionCDLstStr.Split(',');
                foreach (string region in _regions) {
                    regionLst.Add(new Models.RegionModel { wRegion = region });
                }

                lst.Add(new AgentScheduleByDatedatasetModel() {

                    wCategoryType = _m.wCategoryType,
                    wCategoryDetailType = _m.wCategoryDetailType,
                    wDate = _m.wDate,
                    wStartDateTime = _m.wStartDateTime,
                    wEndDateTime = _m.wEndDateTime,
                    wCategoryName = _m.wCategoryName,
                    wLocationName = _m.wLocationName,
                    wRemark = _m.wRemark,
                    wStatus = _m.wStatus,
                    wRegionList = regionLst,
                    wTripTitle = _m.wTripTitle
                });
            }


            return lst;
        }
        #endregion

        #region 1.20 SUNCRM_GetIsAgentFollow
        [HttpPost]//1.20 GetAgentScheduleByDate
        public IsAgentFollowModel GetIsAgentFollow(string token, string user_id, string wADAccount, string wAgentCodeIn) {
            IsAgentFollowModel _rtn = new IsAgentFollowModel();
            SUNCRM_GetIsAgentFollowResult _result = new SUNCRM_GetIsAgentFollowResult();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(wAgentCodeIn)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: wAgentCodeIn; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _result = _dc_api.SUNCRM_GetIsAgentFollow(wADAccount, wAgentCodeIn).FirstOrDefault();


                    _rtn.wInput = new IsAgentFollowInputModel() {
                        wADAccount = wADAccount,
                        wAgentCodeIn = wAgentCodeIn
                    };

                    _rtn.wOutput = new IsAgentFollowOutputModel() {
                        wResult = (_result?.wMainInCharge != null).ToString().ToLower(),
                        wIsMainIncharge = _result?.wMainInCharge ?? 'N'
                    };
                }

            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }


            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetIsAgentFollow", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
               , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(wADAccount) ? "--" : wADAccount, string.IsNullOrEmpty(wAgentCodeIn) ? "--" : wAgentCodeIn));
            return _rtn;
        }
        #endregion 1.20 SUNCRM_GetIsAgentFollow

        #region 1.21 SUNCRM_GetAgentCreditHistory

        [HttpPost]//1.21 GetAgentCreditHistory
        public GetAgentCreditHistoryModel GetAgentCreditHistory(string token, string user_id, string agent_codein) {

            GetAgentCreditHistoryModel _rtn = new GetAgentCreditHistoryModel();


            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;

            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _rtn.wAgentCodeIn = agent_codein;

                    var task_Get_credit_preset_dataset = new Task<List<credit_preset_dataset>>(() => Get_credit_preset_dataset(agent_codein));
                    var task_Get_credit_dataset = new Task<List<credit_dataset>>(() => Get_credit_dataset(agent_codein));

                    task_Get_credit_preset_dataset.Start();
                    task_Get_credit_dataset.Start();

                    Task.WhenAll(task_Get_credit_preset_dataset, task_Get_credit_dataset);

                    _rtn.wDataSet_CreditPreset = task_Get_credit_preset_dataset.Result;
                    _rtn.wDataSet_CreditV2 = task_Get_credit_dataset.Result;

                    if ((_rtn.wDataSet_CreditPreset == null || _rtn.wDataSet_CreditPreset.Count() == 0)
                        && ((_rtn.wDataSet_CreditV2 == null || _rtn.wDataSet_CreditV2.Count() == 0))) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTCREDITHISTORY", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public List<credit_preset_dataset> Get_credit_preset_dataset(string pAgentCodeIn) {
            string msg = "";
            List<credit_preset_dataset> lst = new List<credit_preset_dataset>();

            List<SUNCRM_GetAgentCreditHistoryPresetResult> rst = new List<SUNCRM_GetAgentCreditHistoryPresetResult>();
            using (SUNCRMDataContext __dc_api = new SUNCRMDataContext(__cs_api)) {

                rst = __dc_api.SUNCRM_GetAgentCreditHistoryPreset(pAgentCodeIn).ToList();

                foreach (SUNCRM_GetAgentCreditHistoryPresetResult _m in rst) {

                    lst.Add(new credit_preset_dataset() {
                        RowNum = _m.RowNum ?? 0,
                        wCurrCode = _m.wCurrCode,
                        wCreditStartDate = _m.wCreditStartDate,
                        wCreditEndDate = _m.wCreditEndDate,
                        wRemark = _m.wRemark,
                        wCreditCapitalAmt = _m.wCreditCapitalAmt ?? 0
                    });
                }
            }
            return lst;
        }

        public List<credit_dataset> Get_credit_dataset(string pAgentCodeIn) {
            string msg = "";
            List<credit_dataset> _lst = new List<credit_dataset>();

            List<SUNCRM_GetAgentCreditHistoryResult> rst = new List<SUNCRM_GetAgentCreditHistoryResult>();

            using (SUNCRMDataContext __dc_api = new SUNCRMDataContext(__cs_api)) {
                rst = __dc_api.SUNCRM_GetAgentCreditHistory(pAgentCodeIn).ToList();

                foreach (SUNCRM_GetAgentCreditHistoryResult _m in rst) {

                    _lst.Add(new credit_dataset() {
                        wCreditAmt = _m.wCreditAmt ?? 0,
                        wCashLoanAmt = _m.wCashLoanAmt ?? 0,
                        wCapitalAmt = _m.wCapitalAmt ?? 0,
                        wCreditCapitalAmt = _m.wCreditCapitalAmt ?? 0,
                        wMthInterestAmt = _m.wMthInterestAmt ?? 0,
                        wUpdDt = _m.wUpdDt,
                        wMasterCasinoCreditAmt = _m.wMasterCasinoCreditAmt ?? 0,
                        wRemark = _m.wRemark,
                        wURemark = _m.wURemark,
                        wForeignCapitalAmt = _m.wForeignCapitalAmt ?? 0,
                        wCurrCode = _m.wCurrCode,
                        wSetAmtDate = _m.wSetAmtDate
                    });
                }
            }
            return _lst;
        }

        #endregion SUNCRM_GetAgentCreditHistory



        #region 1.22 GetAgentActivityDate
        [HttpPost]//1.22 GetAgentActivityDate
        public AgentActivityDateModel GetAgentActivityDate(string token, string user_id, string agent_codein, DateTime date) {
            AgentActivityDateModel _rtn = new AgentActivityDateModel();
            SUNCRM_GetAgentActivityDateResult _data = new SUNCRM_GetAgentActivityDateResult();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            int? pErrCode = 0;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _data = _dc_api_sunerp.SUNCRM_GetAgentActivityDate(agent_codein, date, ref pErrCode, ref __errMsg).FirstOrDefault();


                    if (_data == null) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    } else {
                        _rtn.wLastGamingStartDate = _data.wLastGamingStartDate;
                        _rtn.wLastContactStartDate = _data.wLastContactStartDate;
                        _rtn.wLastBookingStartDate = _data.wLastBookingStartDate;
                        _rtn.wLastComplainStartDate = _data.wLastComplainStartDate;
                        _rtn.wNextGamingStartDate = _data.wNextGamingStartDate;
                        _rtn.wNextContactStartDate = _data.wNextContactStartDate;
                        _rtn.wNextBookingStartDate = _data.wNextBookingStartDate;
                        _rtn.wNextComplainStartDate = _data.wNextComplainStartDate;
                    }
                }
            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentScheduleByDate", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
               , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        #endregion 1.22 GetAgentActivityDate

        #region 1.23 GetAgetnListForSMS


        [HttpPost] //1.23 GetAgetnListForSMS
        public AgentListForSMSModel GetAgentListForSMS(string token, string user_id, string searchKeyword, string type = "DETAIL", string isAllowWildcardSearch = "Y") {
            AgentListForSMSModel _rtn = new AgentListForSMSModel();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;

            try {
                //checking parameters
                if (String.IsNullOrEmpty(searchKeyword)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_query_key; ";
                    _isValid = false;
                }

                /*
                    - "type":"CREDIT"
                    - "type":"SAVING"
                    - "type":"DETAIL" <-- (目前API 只做了這一種, 由於不想影響目前API的運作, 請把 "type":null 視為 "type":"DETAIL" 來處理)
                 */
                if (string.IsNullOrEmpty(type)) {
                    type = "DETAIL";
                }

                if (_isValid) {
                    SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api);

                    if (type == "CREDIT") {

                        var _agentListForSMS_Credit = _webApiInfo.SUNCRM_GetAgentListForSMS_Credit(type, searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg);
                        if (_agentListForSMS_Credit == null) {
                            _rtn.Code = ErrorCode;
                            _rtn.Message = ", Record Not Found";
                        }
                        _rtn.wProfile = GetAgentListForSMSModel_CREDIT(searchKeyword, _agentListForSMS_Credit).wProfile;


                    } else if (type == "SAVING") {
                        var task_SUNCRM_GetAgentListForSMS = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMSResult>>(() => _webApiInfo.SUNCRM_GetAgentListForSMS(searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg));
                        var task__SUNCRM_GetAgentListForSMS_Credit = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_CreditResult>>(() => _webApiInfo.SUNCRM_GetAgentListForSMS_Credit(type, searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg));

                        task_SUNCRM_GetAgentListForSMS.Start();
                        task__SUNCRM_GetAgentListForSMS_Credit.Start();
                        Task.WhenAll(task_SUNCRM_GetAgentListForSMS, task__SUNCRM_GetAgentListForSMS_Credit);
                        if (task_SUNCRM_GetAgentListForSMS.Result == null || task_SUNCRM_GetAgentListForSMS.Result.Count() == 0) {
                            _rtn.Code = ErrorCode;
                            _rtn.Message = ", Record Not Found";
                        }

                        _rtn.wProfile = GetAgentListForSMSModel_SAVING(searchKeyword, task_SUNCRM_GetAgentListForSMS.Result, task__SUNCRM_GetAgentListForSMS_Credit.Result).wProfile;


                    } else {
                        var task_SUNCRM_GetAgentListForSMS = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMSResult>>(() => _webApiInfo.SUNCRM_GetAgentListForSMS(searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg));
                        var task_SUNCRM_GetAgentListForSMS_Follow = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_FollowResult>>(() => _webApiInfo.SUNCRM_GetAgentListForSMS_Follow(searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg));
                        var task_SUNCRM_GetAgentListForSMS_Label = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_LabelResult>>(() => _webApiInfo.SUNCRM_GetAgentListForSMS_Label(searchKeyword, user_id, isAllowWildcardSearch, ref __errMsg));

                        task_SUNCRM_GetAgentListForSMS.Start();
                        task_SUNCRM_GetAgentListForSMS_Follow.Start();
                        task_SUNCRM_GetAgentListForSMS_Label.Start();
                        Task.WhenAll(task_SUNCRM_GetAgentListForSMS, task_SUNCRM_GetAgentListForSMS_Follow, task_SUNCRM_GetAgentListForSMS_Label);

                        if (task_SUNCRM_GetAgentListForSMS.Result == null || task_SUNCRM_GetAgentListForSMS.Result.Count() == 0) {
                            _rtn.Code = ErrorCode;
                            _rtn.Message = ", Record Not Found";
                        }

                        _rtn.wProfile = GetAgentListForSMSModel(searchKeyword, task_SUNCRM_GetAgentListForSMS.Result, task_SUNCRM_GetAgentListForSMS_Follow.Result, task_SUNCRM_GetAgentListForSMS_Label.Result).wProfile;
                    }

                    _dc.Dispose();
                }
            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGETNLISTFORSMS", "VIEW",
                string.Format("Result:{0} {1}, Parameters: token: {2}, user_id: {3}, agent_query_key: {4},type:{5}", _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(searchKeyword) ? "--" : searchKeyword, type));
            return _rtn;
        }

        public AgentListForSMSModel GetAgentListForSMSModel(string pSearchKeyWord, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMSResult> pListSUNCRM_GetAgentListForSMS, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_FollowResult> pListSUNCRM_GetAgentListForSMS_Follow, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_LabelResult> pListSUNCRM_GetAgentListForSMS_Label) {
            const string _fmt1 = "[{0}](rollsmary://{1})";
            const string _fmt2 = "{0}({1})";
            AgentListForSMSModel _rtn = new AgentListForSMSModel();
            _rtn.wProfile = new List<AgentListForSMSProfileModel>();

            pListSUNCRM_GetAgentListForSMS.ForEach(s => {
                AgentListForSMSCommentModel _commentObj = new AgentListForSMSCommentModel() {
                    wAgentCode_Display = string.Format(_fmt1, s.wAgentCode_Display, s.wAgentCodeIn),
                    wCName = string.IsNullOrEmpty(s.wNickName) ? s.wCName : string.Format(_fmt2, s.wCName, s.wNickName),
                    wMDBOSS_CName = string.IsNullOrEmpty(s.wMDBOSS_CName) ? null : string.IsNullOrEmpty(s.wMDBOSS_NickName) ? s.wMDBOSS_CName : string.Format(_fmt2, s.wMDBOSS_CName, s.wMDBOSS_NickName),
                    wAccountType = AgentAccountTypeLst.Options_All.Where(q => q.Key == s.wAccountType).Select(q => q.Title).FirstOrDefault() ?? string.Empty,
                    wAgentIdentity = AgentIdentityDtlV2Lst.Options.Where(q => q.Key == s.wAgentIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty,
                    wAgentLabel = GetAgentListForSMSLabel(s.wAgentCodeIn, pListSUNCRM_GetAgentListForSMS_Label),
                    wSex = SexOptLst.Options.Where(q => q.Key == s.wSex.ToString()).Select(q => q.Title).FirstOrDefault() ?? string.Empty,
                    wLang = LangOpLst.Options.Where(q => q.Key == s.wLang1).Select(q => q.Title).FirstOrDefault() ?? string.Empty,
                    wLvlAgentCodeIn_Display = string.Format(_fmt1, s.wLvlAgentCode_Display, s.wLvlAgentCodeIn),
                    wLvlCName = string.IsNullOrEmpty(s.wLvlNickName) ? s.wLvlCName : string.Format(_fmt2, s.wLvlCName, s.wLvlNickName),
                    wLvlMDBOSS_CName = string.IsNullOrEmpty(s.wLvlMDBOSS_CName) ? null : string.IsNullOrEmpty(s.wLvlMDBOSS_NickName) ? s.wLvlMDBOSS_CName : string.Format(_fmt2, s.wLvlMDBOSS_CName, s.wLvlMDBOSS_NickName),
                    wFollowUsr = GetAgentListForSMSFollowUser(s.wAgentCodeIn, pListSUNCRM_GetAgentListForSMS_Follow)
                };
                string _comment = JsonConvert.SerializeObject(_commentObj, Newtonsoft.Json.Formatting.None, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                _comment = _comment.Replace("\"", "").Replace("{", "").Replace("}", "").Replace(",", Environment.NewLine);

                _rtn.wProfile.Add(new AgentListForSMSProfileModel() {
                    wAgentCodeIn = s.wAgentCodeIn,
                    wComment = _comment
                });
            });

            return _rtn;
        }


        public AgentListForSMSModel GetAgentListForSMSModel_CREDIT(string pSearchKeyWord, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_CreditResult> pListAgentListForSMS_Credit) {
            const string _fmt1 = "[{0}](rollsmary://{1})";
            const string _fmt2 = "{0}({1})";
            string _amtFmt = "{0:###0.####} HKD" + Lang.txt10K;
            AgentListForSMSModel _rtn = new AgentListForSMSModel();
            _rtn.wProfile = new List<AgentListForSMSProfileModel>();
            pListAgentListForSMS_Credit.ForEach(s => {
                AgentListForSMS_CREDITCommentModel _commentObj = new AgentListForSMS_CREDITCommentModel {
                    wAgentCode_Display = string.Format(_fmt1, s.wAgentCodeIn_Display, s.wAgentCodeIn),
                    wCName = string.IsNullOrEmpty(s.wNickName) ? s.wCName : string.Format(_fmt2, s.wCName, s.wNickName),
                    wMDBOSS_CName = string.IsNullOrEmpty(s.wMDBOSS_CName) ? null : string.IsNullOrEmpty(s.wMDBOSS_NickName) ? s.wMDBOSS_CName : string.Format(_fmt2, s.wMDBOSS_CName, s.wMDBOSS_NickName),
                    wIsDirectCreditAcc = s.wIsDirectCreditAcc == 'Y' ? "是" : "否",
                    wCreditTotalinHKD = string.Format(_amtFmt, s.wCreditTotalinHKD / __amtBase),
                    wMarkerTotalinHKD = string.Format(_amtFmt, s.wMarkerTotalinHKD / __amtBase),
                    wCreditRemaininHKD = string.Format(_amtFmt, s.wCreditRemaininHKD / __amtBase),
                    wMarkerOverdueinHKD = string.Format(_amtFmt, s.wMarkerOverdueinHKD / __amtBase),
                    wMarkerNonSettleinHKD = string.Format(_amtFmt, s.wMarkerNonSettleinHKD / __amtBase),
                    wTempStoreinHKD = string.Format(_amtFmt, s.wTempStoreinHKD / __amtBase),
                    wMarkerCreditShareinHKD = string.Format(_amtFmt, s.wMarkerCreditShareinHKD / __amtBase),
                    wMarkerUinHKD = string.Format(_amtFmt, s.wMarkerUinHKD / __amtBase),
                    wMarkerPersonalinHKD = string.Format(_amtFmt, s.wMarkerPersonalinHKD / __amtBase),
                    wMarkerOperationinHKD = string.Format(_amtFmt, s.wMarkerOperationinHKD / __amtBase),
                    wMarkerOverseainHKD = string.Format(_amtFmt, s.wMarkerOverseainHKD / __amtBase)

                };
                string _comment = JsonConvert.SerializeObject(_commentObj, Newtonsoft.Json.Formatting.None, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                _comment = _comment.Replace("\"", "").Replace("{", "").Replace("}", "").Replace(",", Environment.NewLine);

                _rtn.wProfile.Add(new AgentListForSMSProfileModel() {
                    wAgentCodeIn = s.wAgentCodeIn,
                    wComment = _comment
                });

            });

            return _rtn;
        }

        public AgentListForSMSModel GetAgentListForSMSModel_SAVING(string pSearchKeyWord, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMSResult> pListSUNCRM_GetAgentListForSMS, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_CreditResult> pListAgentListForSMS_Credit) {
            const string _fmt1 = "[{0}](rollsmary://{1})";
            const string _fmt2 = "{0}({1})";
            AgentListForSMSModel _rtn = new AgentListForSMSModel();
            _rtn.wProfile = new List<AgentListForSMSProfileModel>();
            pListSUNCRM_GetAgentListForSMS.ForEach(s => {
                AgentListForSMS_SAVINGCommentModel _commentObj = new AgentListForSMS_SAVINGCommentModel {
                    wAgentCode_Display = string.Format(_fmt1, s.wAgentCode_Display, s.wAgentCodeIn),
                    wCName = string.IsNullOrEmpty(s.wNickName) ? s.wCName : string.Format(_fmt2, s.wCName, s.wNickName),
                    wMDBOSS_CName = string.IsNullOrEmpty(s.wMDBOSS_CName) ? null : string.IsNullOrEmpty(s.wMDBOSS_NickName) ? s.wMDBOSS_CName : string.Format(_fmt2, s.wMDBOSS_CName, s.wMDBOSS_NickName),
                    wTotalSavingAmountHKD = GetAgentListForSMSTotalSavingAmountHKD(s.wAgentCodeIn, pListAgentListForSMS_Credit),
                    wTotalSavingAmount = GetAgentListForSMSTotalSavingAmount(s.wAgentCodeIn, pListAgentListForSMS_Credit),
                };
                string _comment = JsonConvert.SerializeObject(_commentObj, Newtonsoft.Json.Formatting.None, new JsonSerializerSettings { NullValueHandling = NullValueHandling.Ignore });
                _comment = _comment.Replace("\"", "").Replace("{", "").Replace("}", "").Replace(",", Environment.NewLine);

                _rtn.wProfile.Add(new AgentListForSMSProfileModel() {
                    wAgentCodeIn = s.wAgentCodeIn,
                    wComment = _comment
                });

            });
            return _rtn;
        }
        public string GetAgentListForSMSLabel(string pAgentCodeIn, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_LabelResult> pListSUNCRM_GetAgentListForSMS_Label) {
            string _labelStr = string.Empty;

            if (pListSUNCRM_GetAgentListForSMS_Label != null && pListSUNCRM_GetAgentListForSMS_Label.Count > 0) {
                pListSUNCRM_GetAgentListForSMS_Label.Where(s => s.wAgentCodeIn == pAgentCodeIn).ToList().ForEach(s => {
                    _labelStr += "[";
                    switch (s.wLabel) {
                        case "ISDIRECTCREDITACC":
                            _labelStr += Lang.txtIsDirectCreditAcc;
                            break;
                        case "HIGHDEPOSIT":
                            _labelStr += Lang.global_txtAgentTypeHighDeposit;
                            break;
                        case "NEWACCOUNT":
                            _labelStr += Lang.global_txtAgentTypeNew;
                            break;
                        default:
                            _labelStr += AgentCagegoryOptLst.Options.Where(q => q.Key == s.wLabel).Select(q => q.Title).FirstOrDefault();
                            break;
                    };
                    _labelStr += "]";
                });
            }

            return _labelStr;
        }

        public string GetAgentListForSMSFollowUser(string pAgentCodeIn, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_FollowResult> pListSUNCRM_GetAgentListForSMS_Follow) {
            const string _fmt1 = "{0} - {1}";
            const string _fmt2 = "- {0} ({1}):{2}";
            List<string> _followUser = new List<string>();
            string _rtnStr = string.Empty;

            if (pListSUNCRM_GetAgentListForSMS_Follow != null && pListSUNCRM_GetAgentListForSMS_Follow.Count > 0) {
                pListSUNCRM_GetAgentListForSMS_Follow.Where(s => s.wAgentCodeIn == pAgentCodeIn).Select(s => new { s.wDeptRID, s.wDeptCName, s.wTeamRID, s.wTeamCName }).Distinct().ToList().ForEach(s => {
                    _followUser.Add(string.Format(_fmt1, s.wDeptCName, s.wTeamCName));
                    pListSUNCRM_GetAgentListForSMS_Follow.Where(q => q.wAgentCodeIn == pAgentCodeIn && q.wDeptRID == s.wDeptRID && q.wTeamRID == s.wTeamRID).ToList().ForEach(q => {
                        if (q.wUsrRID != null)
                            _followUser.Add(string.Format(_fmt2, q.wUsrCName, Lang.txtMain, q.wTel));
                    });
                });

                _rtnStr = "," + string.Join(",", _followUser);
            }


            return _rtnStr;
        }

        public string GetAgentListForSMSTotalSavingAmount(string pAgentCodeIn, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_CreditResult> pListSUNCRM_GetAgentListForSMS_Credit) {
            //string.Format("{0:####.####}{1}{2}", s.wTotalSavingAmount / __amtBase, s.wCurrCode, Lang.txt10K)
            string _fmt1 = "{0:###0.####}";
            string _fmt2 = "{0}{1}" + Lang.txt10K;
            List<string> _totalSavingAmount = new List<string>();
            string _rtnStr = string.Empty;
            if (pListSUNCRM_GetAgentListForSMS_Credit != null && pListSUNCRM_GetAgentListForSMS_Credit.Count > 0) {
                pListSUNCRM_GetAgentListForSMS_Credit.Where(s => s.wAgentCodeIn == pAgentCodeIn).ToList().ForEach(s => {
                    string _amtStr = string.Format(_fmt1, s.wTotalSavingAmount / __amtBase);
                    if (_amtStr != "0.0000" && _amtStr != "0") {
                        _totalSavingAmount.Add(string.Format(_fmt2, _amtStr, s.wCurrCode));
                    }

                });

                _rtnStr = "," + string.Join(",", _totalSavingAmount);
            }
            //else {
            //    _rtnStr = "0 HKD" + Lang.txt10K;
            //}


            return _rtnStr;
        }

        public string GetAgentListForSMSTotalSavingAmountHKD(string pAgentCodeIn, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentListForSMS_CreditResult> pListSUNCRM_GetAgentListForSMS_Credit) {
            //string.Format("{0:####.####}{1}{2}", s.wTotalSavingAmount / __amtBase, s.wCurrCode, Lang.txt10K)
            string _fmt1 = "{0:###0.####}";
            string _fmt2 = "{0}{1}" + Lang.txt10K;
            decimal? _totalSavingAmountHKD = 0;
            string _rtnStr = string.Empty;
            if (pListSUNCRM_GetAgentListForSMS_Credit != null && pListSUNCRM_GetAgentListForSMS_Credit.Count > 0) {
                _totalSavingAmountHKD = pListSUNCRM_GetAgentListForSMS_Credit.Where(s => s.wAgentCodeIn == pAgentCodeIn).ToList().Sum(s => s.wTotalSavingAmountHKD ?? 0);

                string _amtStr = string.Format(_fmt1, (_totalSavingAmountHKD ?? 0) / __amtBase);
                _rtnStr = "," + string.Format(_fmt2, _amtStr, "HKD");
            }

            return _rtnStr;
        }
        #endregion

        #region 1.24 GetAgentCreditV2
        [HttpPost] //GetAgentCreditV2
        public AgentCreditV2Model GetAgentCreditV2(string token, string user_id, string agent_codein) {

            AgentCreditV2Model _rtn = new AgentCreditV2Model();
            Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2Result _header = new Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2Result();
            List<Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2MthDtlResult> _dtlList = new List<Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2MthDtlResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {


                    var task_SUNCRM_GetAgentCreditV2 = new Task<Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2Result>(() => _webApiInfo.SUNCRM_GetAgentCreditV2(agent_codein, ref __errMsg));
                    var task_SUNCRM_GetAgentCreditV2MthDtl = new Task<List<Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2MthDtlResult>>(() => _webApiInfo.SUNCRM_GetAgentCreditV2MthDtl(agent_codein, ref __errMsg));

                    task_SUNCRM_GetAgentCreditV2.Start();
                    task_SUNCRM_GetAgentCreditV2MthDtl.Start();
                    Task.WaitAll(task_SUNCRM_GetAgentCreditV2, task_SUNCRM_GetAgentCreditV2MthDtl);

                    _header = task_SUNCRM_GetAgentCreditV2.Result;
                    _dtlList = task_SUNCRM_GetAgentCreditV2MthDtl.Result;

                    if (_header == null || _dtlList == null || _dtlList.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    } else {
                        _rtn.wAgentCodeIn = _header.wAgentCodein;
                        _rtn.wIOUContractNo = _header.wIOUContractNo;
                        _rtn.wCommission_condition_tags = Getcommission_condition_tags_V2(_header.wCommissionConditionType);
                        _rtn.wLastMonthTotalRollingAmountHKD = _header.wLastMonthTotalRollingAmountHKD ?? 0;
                        _rtn.wLastMonthAvgCheckInAmountHKD = _header.wLastMonthAvgCheckInAmountHKD ?? 0;
                        _rtn.wTotalCreditAmountHKD = _header.wTotalCreditAmountHKD ?? 0;
                        _rtn.wPresetCreditAmountHKD = _header.wPresetCreditAmountHKD ?? 0;

                        _rtn.wMasterExpiredMarker = new AgentCreditV2MarkerModel {
                            wMarkerAmonutHKD = _header.wAgentExpiredMarkerAmonutHKD ?? 0,
                            wOperationMarkerAmountHKD = _header.wAgentExpiredOperationMarkerAmountHKD ?? 0,
                            wOverseaMarkerAmountHKD = _header.wAgentExpiredOverseaMarkerAmountHKD ?? 0
                        };

                        _rtn.wMasterNonExpiredMarker = new AgentCreditV2MarkerModel {
                            wMarkerAmonutHKD = _header.wAgentNonExpiredMarkerAmonutHKD ?? 0,
                            wOperationMarkerAmountHKD = _header.wAgentNonExpiredOperationMarkerAmountHKD ?? 0,
                            wOverseaMarkerAmountHKD = _header.wAgentNonExpiredOverseaMarkerAmountHKD ?? 0
                        };

                        _rtn.wSubExpiredMarker = new AgentCreditV2MarkerModel {
                            wMarkerAmonutHKD = _header.wAgentDnExpiredMarkerAmonutHKD ?? 0,
                            wOperationMarkerAmountHKD = _header.wAgentDnExpiredOperationMarkerAmountHKD ?? 0,
                            wOverseaMarkerAmountHKD = _header.wAgentDnExpiredOverseaMarkerAmountHKD ?? 0
                        };

                        _rtn.wSubNonExpiredMarker = new AgentCreditV2MarkerModel {
                            wMarkerAmonutHKD = _header.wAgentDnNonExpiredMarkerAmonutHKD ?? 0,
                            wOperationMarkerAmountHKD = _header.wAgentDnNonExpiredOperationMarkerAmountHKD ?? 0,
                            wOverseaMarkerAmountHKD = _header.wAgentDnNonExpiredOverseaMarkerAmountHKD ?? 0
                        };

                        foreach (Data.DataContext.WebApiContext.SUNCRM_GetAgentCreditV2MthDtlResult _dtl in _dtlList) {
                            if (_rtn.wPastSixMonthsCreditDetail == null) _rtn.wPastSixMonthsCreditDetail = new List<AgentCreditV2MonthDtl>();
                            _rtn.wPastSixMonthsCreditDetail.Add(new AgentCreditV2MonthDtl {
                                wYear = _dtl.wYearMth.Substring(0, 4),
                                wMonth = _dtl.wYearMth.Substring(4, 2),
                                wHighestCreditSetAmountHKD = _dtl.wHighestCreditSetAmountHKD ?? 0,
                                wHighestCreditUseAmountHKD = _dtl.wHighestCreditUseAmountHKD ?? 0,
                                wMonthEndCreditAmountHKD = _dtl.wMonthEndCreditAmountHKD ?? 0,
                                wMonthEndExpiredMarkerAmountHKD = _dtl.wMonthEndExpiredMarkerAmountHKD ?? 0,
                                wMonthEndNonExpiredMarkerAmountHKD = _dtl.wMonthEndNonExpiredMarkerAmountHKD ?? 0,
                                wReturnMarkerAmountHKD = _dtl.wReturnMarkerAmountHKD ?? 0,
                                wCashReturnMarkerAmountHKD = _dtl.wCashReturnMarkerAmountHKD ?? 0,
                                wExpiredCount = _dtl.wExpiredCount ?? 0,
                                wRollingAndCreditRatio = _dtl.wRollingAndCreditRatio ?? 0,
                            });
                        }
                    }

                }


            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentCreditV2", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }
        #endregion

        #region 1.25 GetAgentPerformanceV2
        [HttpPost] //1.25 GetAgentPerformanceV2
        public AgentPerformanceV2Model GetAgentPerformanceV2(string token, string user_id, string agent_codein) {
            AgentPerformanceV2Model _rtn = new AgentPerformanceV2Model();
            List<Data.DataContext.WebApiContext.SUNCRM_GetAgentPerformanceV2Result> _lstAllData;
            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            int? pErrCode = 0;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {


                    _lstAllData = _webApiInfo.SUNCRM_GetAgentPerformanceV2(agent_codein, ref __errMsg);

                    if (_lstAllData == null || _lstAllData.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }
                    /*wType VARCHAR(15), --Value有 LST, ROLLING_DTL, CREDIT_DTL, LST代表本身的數據， DTL代表最近6個月的轉碼詳情， DTL代表最近6個月的批額詳情*/
                    Data.DataContext.WebApiContext.SUNCRM_GetAgentPerformanceV2Result _mainResult = _lstAllData.Where(s => s.wType == "LST").FirstOrDefault();

                    List<Data.DataContext.WebApiContext.SUNCRM_GetAgentPerformanceV2Result> _lstRollingDtl = _lstAllData.Where(s => s.wType == "ROLLING_DTL").ToList();
                    List<Data.DataContext.WebApiContext.SUNCRM_GetAgentPerformanceV2Result> _lstCreditDtl = _lstAllData.Where(s => s.wType == "CREDIT_DTL").ToList();
                    if (_mainResult != null) {
                        _rtn.wThisMonthWinLossRatio = _mainResult.wThisMonthWinLossRatio ?? 0;
                        _rtn.wThisMonthWinLossAmountHKD = _mainResult.wThisMonthWinLossAmountHKD ?? 0;
                        _rtn.wLastMonthWinLossRatio = _mainResult.wLastMonthWinLossRatio ?? 0;
                        _rtn.wLastMonthWinLossAmountHKD = _mainResult.wLastMonthWinLossAmountHKD ?? 0;
                        _rtn.wPastSixMonthsWinLossRatio = _mainResult.wPastSixMonthsWinLossRatio ?? 0;
                        _rtn.wPastSixMonthsWinLossAmountHKD = _mainResult.wPastSixMonthsWinLossAmountHKD ?? 0;
                        _rtn.wPastTwelveMonthsWinLossRatio = _mainResult.wPastTwelveMonthsWinLossRatio ?? 0;
                        _rtn.wPastTwelveMonthsWinLossAmountHKD = _mainResult.wPastTwelveMonthsWinLossAmountHKD ?? 0;
                        _rtn.wWinLossRatio = _mainResult.wWinLossRatio ?? 0;
                        _rtn.wWinLossAmountHKD = _mainResult.wWinLossAmountHKD ?? 0;

                        _rtn.wAvgPastSixMonthsRollingAmountHKD = _mainResult.wAvgPastSixMonthsRollingAmountHKD ?? 0;
                        _rtn.wAvgPastSixMonthsCheckInCount = _mainResult.wAvgPastSixMonthsCheckInCount ?? 0;
                        _rtn.wAvgPastSixMonthsCheckInAmountHKD = _mainResult.wAvgPastSixMonthsCheckInAmountHKD ?? 0;

                        _rtn.wAvgPastSixMonthsRollingAndCreditRatio = _mainResult.wAvgPastSixMonthsRollingAndCreditRatio ?? 0;
                        _rtn.wHasCredit = _mainResult.wHasCredit;
                        _rtn.wHasLargeDeposit = _mainResult.wHasLargeDeposit;
                        _rtn.wHasSpecialApprovedCredit = _mainResult.wHasSpecialApprovedCredit;
                        _rtn.wHasCreditExpired = _mainResult.wHasCreditExpired;
                        _rtn.wIsSeniorAccount = _mainResult.wIsSeniorAccount;
                        _rtn.wActivePeriodInDays = _mainResult.wActivePeriodInDays;
                        _rtn.wHasMacau = _mainResult.wHasMacau;
                        _rtn.wHasAustralia = _mainResult.wHasAustralia;
                        _rtn.wHasManila = _mainResult.wHasManila;
                        _rtn.wHasKorea = _mainResult.wHasKorea;
                        _rtn.wHasVietnam = _mainResult.wHasVietnam;
                        _rtn.wHasCambodia = _mainResult.wHasCambodia;
                        _rtn.wHasForeign = _mainResult.wHasForeign;
                        _rtn.wHasCNY = _mainResult.wHasCNY;

                        _rtn.wPastSixMonthsRollingDetail = new List<PastSixMonthsRollingDetailModel>();
                        _rtn.wPastSixMonthsCreditDetail = new List<PastSixMonthsCreditDetailModel>();

                        if (_lstRollingDtl != null && _lstRollingDtl.Count() > 0) {
                            foreach (var _rolling in _lstRollingDtl) {
                                _rtn.wPastSixMonthsRollingDetail.Add(new PastSixMonthsRollingDetailModel() {
                                    wLocation = _rolling.wLocation,
                                    wYear = _rolling.wYear,
                                    wMonth = _rolling.wMonth,
                                    wRollingAmountHKD = _rolling.wRollingAmountHKD ?? 0,
                                    wCheckInCount = _rolling.wCheckInCount ?? 0,
                                    wTotalCheckInAmountHKD = _rolling.wTotalCheckInAmountHKD ?? 0,
                                    wHighestCheckInAmountHKD = _rolling.wHighestCheckInAmountHKD ?? 0,
                                    wWinLossAmountHKD = _rolling.wCreditWinLossAmountHKD ?? 0
                                });
                            }
                        }

                        if (_lstCreditDtl != null && _lstCreditDtl.Count() > 0) {
                            foreach (var _credit in _lstCreditDtl) {
                                _rtn.wPastSixMonthsCreditDetail.Add(
                                    new PastSixMonthsCreditDetailModel() {
                                        wYear = _credit.wYear,
                                        wMonth = _credit.wMonth,
                                        wMonthEndCreditAmount = _credit.wMonthEndCreditAmount ?? 0
                                    }
                                    );
                            }
                        }


                    }





                }

            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GetAgentPerformanceV2", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
    , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }
        #endregion

        #region GetAgentGamingProductsV2
        [HttpPost]//1.26 GetAgentGamingProductsV2
        public GetAgentGamingProductsV2Model GetAgentGamingProductsV2(string token, string user_id, string agent_codein) {

            GetAgentGamingProductsV2Model _rtn = new GetAgentGamingProductsV2Model();
            List<Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult> _list = new List<Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    _list = _webApiInfo.SUNCRM_GetAgentRollingDtl(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wHasAustralia = 'N';
                    _rtn.wHasForeign = 'N';
                    _rtn.wHasKorea = 'N';
                    _rtn.wHasMacau = 'N';
                    _rtn.wHasManila = 'N';
                    _rtn.wHasVietnam = 'N';
                    _rtn.wHasCambodia = 'N';
                    _rtn.wHasCNY = 'N';

                    if (_list.Where(s => s.wLocation == "australia" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasAustralia = 'Y';
                    if (_list.Where(s => s.wLocation == "foreign" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasForeign = 'Y';
                    if (_list.Where(s => s.wLocation == "korea" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasKorea = 'Y';
                    if (_list.Where(s => s.wLocation == "macau" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasMacau = 'Y';
                    if (_list.Where(s => s.wLocation == "manila" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasManila = 'Y';
                    if (_list.Where(s => s.wLocation == "vietnam" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasVietnam = 'Y';
                    if (_list.Where(s => s.wLocation == "cambodia" && ((s.wHasRolling ?? 'N') == 'Y')).Any())
                        _rtn.wHasCambodia = 'Y';
                    if (_list.Where(s => ((s.wHasCNY ?? 'N') == 'Y')).Any())
                        _rtn.wHasCNY = 'Y';

                    _rtn.wLastSixMonthsProductDetail = GetLastSixMonthsProductDetail(_list.Where(s => s.wYearMth != "").ToList());
                    _rtn.wPastProductDetail = GetPastProductDetail(_list.Where(s => s.wYearMth == "").ToList());
                    //_rtn.wPastProductDetail = Getproduct_detail_dataset(agent_codein);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETGAMINGPRODUCTSV2", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        public List<lastSixMonthsProductDetail> GetLastSixMonthsProductDetail(List<Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult> rst) {
            string msg = "";
            List<lastSixMonthsProductDetail> lst = new List<lastSixMonthsProductDetail>();

            foreach (Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult _m in rst) {

                lst.Add(new lastSixMonthsProductDetail() {
                    wLocation = _m.wLocation,
                    wYear = _m.wYearMth.Substring(0, 4),
                    wMonth = _m.wYearMth.Substring(4, 2),
                    wRollingAHKD = _m.wRollingAPlayHKD ?? 0,
                    wRollingOperationAHKD = _m.wOperateAPlayHKD ?? 0,
                    wRollingTelebetAHKD = _m.wTelAPlayHKD ?? 0,
                    wRollingBHKD = _m.wRollingBPlayHKD ?? 0,
                    wRollingOperationBHKD = _m.wOperateBPlayHKD ?? 0,
                    wRollingTelebetBHKD = _m.wTelBPlayHKD ?? 0,
                    wRollingACNY = _m.wRollingAPlayCNY ?? 0,
                    wRollingOperationACNY = _m.wOperateAPlayCNY ?? 0,
                    wRollingTelebetACNY = _m.wTelAPlayCNY ?? 0,
                    wRollingBCNY = _m.wRollingBPlayCNY ?? 0,
                    wRollingOperationBCNY = _m.wOperateBPlayCNY ?? 0,
                    wRollingTelebetBCNY = _m.wTelBPlayCNY ?? 0,
                    wRollingEasyBetAHKD = _m.wEasyBetSettledAPlayHKD ?? 0,
                    wRollingEasyBetBHKD = _m.wEasyBetSettledBPlayHKD ?? 0,
                    wRollingEasyBetACNY = _m.wEasyBetSettledAPlayCNY ?? 0,
                    wRollingEasyBetBCNY = _m.wEasyBetSettledBPlayCNY ?? 0
                });
            }


            return lst;
        }

        public List<pastProductDetail> GetPastProductDetail(List<Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult> rst) {
            string msg = "";
            List<pastProductDetail> lst = new List<pastProductDetail>();

            foreach (Data.DataContext.WebApiContext.SUNCRM_GetAgentRollingDtlResult _m in rst) {

                lst.Add(new pastProductDetail() {
                    wLocation = _m.wLocation,
                    wRollingAHKD = _m.wRollingAPlayHKD ?? 0,
                    wRollingOperationAHKD = _m.wOperateAPlayHKD ?? 0,
                    wRollingTelebetAHKD = _m.wTelAPlayHKD ?? 0,
                    wRollingBHKD = _m.wRollingBPlayHKD ?? 0,
                    wRollingOperationBHKD = _m.wOperateBPlayHKD ?? 0,
                    wRollingTelebetBHKD = _m.wTelBPlayHKD ?? 0,
                    wRollingACNY = _m.wRollingAPlayCNY ?? 0,
                    wRollingOperationACNY = _m.wOperateAPlayCNY ?? 0,
                    wRollingTelebetACNY = _m.wTelAPlayCNY ?? 0,
                    wRollingBCNY = _m.wRollingBPlayCNY ?? 0,
                    wRollingOperationBCNY = _m.wOperateBPlayCNY ?? 0,
                    wRollingTelebetBCNY = _m.wTelBPlayCNY ?? 0,
                    wRollingEasyBetAHKD = _m.wEasyBetSettledAPlayHKD ?? 0,
                    wRollingEasyBetBHKD = _m.wEasyBetSettledBPlayHKD ?? 0,
                    wRollingEasyBetACNY = _m.wEasyBetSettledAPlayCNY ?? 0,
                    wRollingEasyBetBCNY = _m.wEasyBetSettledBPlayCNY ?? 0
                });
            }


            return lst;
        }

        #endregion GetAgentGamingProductsV2

        #region 1.27 GetAgentSavingHistory
        [HttpPost] //1.27 GetAgentSavingHistory
        public AgentSavingHistoryModel GetAgentSavingHistory(string token, string user_id, string agent_codein) {

            AgentSavingHistoryModel _rtn = new AgentSavingHistoryModel();
            List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryResult> _list = new List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryResult>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _list = _webApiInfo.SUNCRM_GetAgentSavingHistory(agent_codein, null, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wFreezeAmtHKD = GetAgentSavingHistory_TotalAmount("wFreezeAmtHKD", _list);
                    _rtn.wStoreCashChipHKD = GetAgentSavingHistory_TotalAmount("wStoreCashChipHKD", _list);
                    _rtn.wLst = GetAgentSavingHistorydataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETSAVINGHISTORY", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<AgentSavingHistoryList> GetAgentSavingHistorydataset(List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryResult> list) {

            List<AgentSavingHistoryList> _rtnLst = new List<AgentSavingHistoryList>();
            if (list != null && list.Count() > 0) {

                _rtnLst = (from o in list
                           where o.wRecordType == "RECORD"
                           select new AgentSavingHistoryList() {
                               wRowNum = o.wRowNum,
                               wAmount = o.wAmount,
                               wCurrencyCode = o.wCurrCode,
                               wDateTime = o.wCurDateTime,
                               wRelateAccount = o.wRelateAccount,
                               wType = o.wType
                           }).ToList();

                foreach (AgentSavingHistoryList item in _rtnLst) {
                    item.wBalanceDetailList = (from o in list
                                               where o.wRecordType == "BALANCE" && o.wRowNum == item.wRowNum
                                               select new BalanceDetailModel() {
                                                   wAmount = o.wAmount,
                                                   wCurrencyCode = o.wCurrCode,
                                               }).ToList();
                }

            }


            return _rtnLst;
        }

        private decimal GetAgentSavingHistory_TotalAmount(string pType, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryResult> list) {
            Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryResult _result = list.Where(s => s.wRecordType == pType).FirstOrDefault();
            return (_result == null) ? 0 : (_result.wAmount ?? 0);
        }

        #endregion

        #region 1.27 GetAgentSavingHistoryV2
        [HttpPost] //GetAgentSavingHistoryV2
        public AgentSavingHistoryV2Model GetAgentSavingHistoryV2(string token, string user_id, string agent_codein, DateTime? cutoff_date, int page_index) {

            AgentSavingHistoryV2Model _rtn = new AgentSavingHistoryV2Model();
            List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryV2Result> _list = new List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryV2Result>();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    int? total_page_num = 0;
                    _list = _webApiInfo.SUNCRM_GetAgentSavingHistoryV2(agent_codein, cutoff_date, page_index, 200, ref total_page_num, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    }

                    _rtn.wTotalPageNum = total_page_num;
                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wFreezeAmtHKD = GetAgentSavingHistoryV2_TotalAmount("wFreezeAmtHKD", _list);
                    _rtn.wStoreCashChipHKD = GetAgentSavingHistoryV2_TotalAmount("wStoreCashChipHKD", _list);
                    _rtn.wLst = GetAgentSavingHistoryV2dataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETSAVINGHISTORY", "VIEW", string.Format(__logStringFormat, _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein));
            return _rtn;
        }

        private List<AgentSavingHistoryList> GetAgentSavingHistoryV2dataset(List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryV2Result> list) {

            List<AgentSavingHistoryList> _rtnLst = new List<AgentSavingHistoryList>();
            if (list != null && list.Count() > 0) {

                _rtnLst = (from o in list
                           where o.wRecordType == "RECORD"
                           select new AgentSavingHistoryList() {
                               wRowNum = o.wRowNum,
                               wAmount = o.wAmount,
                               wCurrencyCode = o.wCurrCode,
                               wDateTime = o.wCurDateTime,
                               wRelateAccount = o.wRelateAccount,
                               wType = o.wType
                           }).ToList();

                foreach (AgentSavingHistoryList item in _rtnLst) {
                    item.wBalanceDetailList = (from o in list
                                               where o.wRecordType == "BALANCE" && o.wRowNum == item.wRowNum
                                               select new BalanceDetailModel() {
                                                   wAmount = o.wAmount,
                                                   wCurrencyCode = o.wCurrCode,
                                               }).ToList();
                }

            }


            return _rtnLst;
        }

        private decimal GetAgentSavingHistoryV2_TotalAmount(string pType, List<Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryV2Result> list) {
            Data.DataContext.WebApiContext.SUNCRM_GetAgentSavingHistoryV2Result _result = list.Where(s => s.wRecordType == pType).FirstOrDefault();
            return (_result == null) ? 0 : (_result.wAmount ?? 0);
        }


        #endregion

        #region 1.28 GetAgetnComplexSMS

        // [中央借貸] 戶口綜合分析訊息

        [HttpPost] //1.28 GetAgetnComplexSMS                   
        public AgentComplexSMSModel GetAgentComplexSMS(string token, string user_id, string agent_codein, string daterange) {
            AgentComplexSMSModel _rtn = new AgentComplexSMSModel();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;

            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;

                } else if (String.IsNullOrEmpty(daterange)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: daterange; ";
                    _isValid = false;
                }

                if (_isValid) {
                    SUNCRMDataContext _dc = new SUNCRMDataContext(__cs_api_sunerp);
                    List<SUNCRM_GetAgentComplexSMSResult> _rtnList = _dc.SUNCRM_GetAgentComplexSMS(agent_codein, daterange).ToList();
                    foreach (SUNCRM_GetAgentComplexSMSResult _rec in _rtnList) {
                        _rtn.agentListProfile.Add(new AgentComplexSMSLst() {
                            agentCode = _rec.wAgentCode_Old,
                            comment = _rec.wComment
                        });
                    }

                    _dc.Dispose();
                }

            } catch (Exception _ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = _ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGETNCOMPLEXSMS", "VIEW", string.Format("Result:{0} {1}, Parameters: token: {2}, agent_codein: {3}, daterange: {4} ",
                                                _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein, string.IsNullOrEmpty(daterange) ? "--" : daterange));

            return _rtn;
        }
        #endregion
        #region 1.29 GetAgentMDInfo
        [HttpGet]
        public List<GetEAgentMDLstResult> GetEAgentMDLst(string pAgentCodeIn)
        {
            List<GetEAgentMDLstResult> result = null;
            using (SUNCRMDataContext dc = new SUNCRMDataContext(__cs_api))
            {
                result = dc.GetEAgentMDLst(string.Empty, pAgentCodeIn, null, 0, 0, null, string.Empty).ToList();
            }
            return result;
        }
        [HttpGet]
        public List<GetEAgentMDCompInfoResult> GetEAgentMDCompInfo(long pRefRID)
        {
            List<GetEAgentMDCompInfoResult> result = null;
            using (SUNCRMDataContext dc = new SUNCRMDataContext(__cs_api))
            {
                result = dc.GetEAgentMDCompInfo(pRefRID).ToList();
            }
            return result;
        }
        [HttpGet]
        public List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfo(long pRefRID)
        {
            List<GetEAgentMDOtherInfoResult> result = null;
            using (SUNCRMDataContext dc = new SUNCRMDataContext(__cs_api))
            {
                result = dc.GetEAgentMDOtherInfo(pRefRID).ToList();
            }
            return result;
        }
        #endregion
        #region 資金流匯總數據
        [HttpPost]
        public AgentFundFlowSummaryModel GetAgentFundFlowSummary(string token, string user_id, string agent_codein, string month) {

            AgentFundFlowSummaryModel _rtn = new AgentFundFlowSummaryModel();
            SUNCRM_GetAgentFundFlowSummaryResult _result = new SUNCRM_GetAgentFundFlowSummaryResult();

            _rtn.Code = SuccessCode;
            _rtn.Message = Success;

            bool _isValid = true;
            try {
                //checking parameters
                if (String.IsNullOrEmpty(agent_codein)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: agent_codein; ";
                    _isValid = false;
                }
                if (String.IsNullOrEmpty(month)) {
                    _rtn.Code = ErrorCode;
                    _rtn.Message = "Missing parameter: month; ";
                    _isValid = false;
                }

                if (_isValid) {

                    _result = _dc_api.SUNCRM_GetAgentFundFlowSummary(agent_codein, month).FirstOrDefault();

                    if (_result == null) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                    } else {
                        _rtn = _result.CastWithPropertyNames<AgentFundFlowSummaryModel>();

                        _rtn.Code = SuccessCode;
                        _rtn.Message = Success;
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "APISUNCRM_GETAGENTFUNDFLOWSUMMARY", "VIEW",
                string.Format("Result:{0} {1}, Parameters: token: {2}, user_id: {3}, agent_codein: {4}, month: {5}", _rtn.Code, _rtn.Message, string.IsNullOrEmpty(token) ? "--" : token
                , string.IsNullOrEmpty(user_id) ? "--" : user_id, string.IsNullOrEmpty(agent_codein) ? "--" : agent_codein, string.IsNullOrEmpty(month) ? "--" : month));

            return _rtn;
        }

        #endregion

        #region Api Log
        public void SetUserEnquiryLog(UserEnquiryType pUserEnquiryType, string pPageName, string pActionType, string pActionDesc) {
            string pMsg = string.Empty;
            int? pErrCode = 0;

            try {
                List<SetUserEnquiryLogResult> _rtn = SetUserEnquiryLog(new List<Share.Models.UserEnquiryLogModel>() {
                    new Share.Models.UserEnquiryLogModel() {
                        wRecordType = pUserEnquiryType.ToString()
                        ,wComputerName = Share.Global.LoginInfo.wMachineName
                        ,wAgentCodeIn =  ""
                        ,wPage = "APISUNCRM"
                        ,wPageName = pPageName
                        ,wAction = pActionType
                        ,wImgType = ""
                        ,wCompNo = Share.Global.LoginInfo.wCompMainNo
                        ,wUserRID = 0
                        ,wDateTime = DateTime.UtcNow.AddHours(8)
                        ,wMacAddress = Share.Global.SysInfo.MacAddress
                        ,wActionDesc = pActionDesc
                    }
                }.ToList(), 'I', Share.Global.LoginInfo.wCompMainNo, "", ref pErrCode, ref pMsg);

            } catch (Exception ex) {
                throw ex;
            }
            #endregion


        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(List<Share.Models.UserEnquiryLogModel> pLst, char? pActionType, int? pMainCompNo, string pNonceToken, ref int? pErrCode, ref string pMsg) {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try {
                _dc.CommandTimeout = 180;
                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pLst).InnerXml;
                pXML = XElement.Parse(_pXMLStr);
                _rtnLst = _dc.SetUserEnquiryLog(pXML, pActionType, pMainCompNo, pNonceToken, ref pErrCode, ref pMsg).ToList();

                if (IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static bool IsOutputMessageOK(string pMsg, int? pErrCode = 0) {
            if (pErrCode == null || pErrCode == 0) {
                if (string.IsNullOrEmpty(pMsg)) {
                    return true;
                } else if (pMsg.ToUpper() == "OK") {
                    return true;
                }
            }

            return false;
        }

        #region CRM送禮特批 
        [HttpPost]
        public JsonResult<GetEventRp> GetEvent([FromBody]GetEventRt pRt) {
            var _rp = new GetEventRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNCRM_GetEventCodeLstResult[] _lst = null;

                using (var _dc = new SUNCRMDataContext(__cs_api)) {
                    _lst = _dc.SUNCRM_GetEventCodeLst(pRt?.pStartDate, pRt?.pEndDate, string.Empty).ToArray();
                }

                _rp.wEventLst = _lst?.Select(item => new EventCodeModel {
                    RowID = item.RowID,
                    wEventCode = item.wEventCode,
                    wEventName = item.wEventName
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpGet]
        [HttpPost]
        public JsonResult<GetGiftOptionListRp> GetGiftOptionList() {
            var _rp = new GetGiftOptionListRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNCRM_GetGiftOptionLstResult[] _lst = null;

                using (var _dc = new SUNCRMDataContext(__cs_api)) {
                    _lst = _dc.SUNCRM_GetGiftOptionLst().ToArray();
                }

                if (_lst?.Length > 0) {
                    // 扣數櫃台
                    _rp.wDebitCounterLst = _lst.Where(item => item.wType == "ServiceCounter").Select(item => new DebitCounterModel {
                        RowID = item.RowID,
                        wCode = item.wCode,
                        wName = item.wTitle,
                        wSeqNo = item.wSeqNo
                    }).ToArray();

                    // 送禮類別、副類別
                    _rp.wGiftTypeLst = _lst.Where(item => item.wType == "GIFT_TYPE").Select(item => new GiftTypeModel {
                        wCode = item.wCode,
                        wTitle = item.wTitle,
                        wSeqNo = item.wSeqNo,
                        wGiftSubTypeLst = _lst.Where(x => x.wType == "GIFT_SUB_TYPE" && x.wParent == item.wCode).Select(x => new GiftSubTypeModel {
                            wCode = x.wCode,
                            wTitle = x.wTitle,
                            wSeqNo = x.wSeqNo
                        }).ToArray()
                    }).ToArray();

                    // 貨幣
                    _rp.wGiftCurrencyLst = _lst.Where(item => item.wType == "Currency").Select(item => new GiftCurrencyModel {
                        wCode = item.wCode,
                        wTitle = item.wTitle,
                        wSeqNo = item.wSeqNo
                    }).ToArray();

                    // 送禮原因
                    _rp.wGiftReasonLst = _lst.Where(item => item.wType == "GIFT_REASON").Select(item => new GiftReasonModel {
                        wCode = item.wCode,
                        wTitle = item.wTitle,
                        wSeqNo = item.wSeqNo
                    }).ToArray();

                    // 部門
                    _rp.wGiftDeptLst = _lst.Where(item => item.wType == "Department").Select(item => new GiftDepartmentModel {
                        wDeptCd = item.wCode,
                        wCRMDeptCd = item.wShortCd,
                        wDeptName = item.wTitle,
                        wSeqNo = item.wSeqNo
                    }).ToArray();
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetGiftRp> GetGift([FromBody]GetGiftRt pRt) {
            var _rp = new GetGiftRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNCRM_GetGiftLstResult[] _lst = null;

                using (var _dc = new SUNCRMDataContext(__cs_api)) {
                    _lst = _dc.SUNCRM_GetGiftLst(pRt.pAgentCodeIn).ToArray();
                }

                _rp.wGiftLst = _lst?.Select(item => new GiftModel {
                    RowID = item.RowID,
                    wReqDeptCd = item.wReqDeptCd,
                    wReqStaffRid = item.wReqStaffRid,
                    wReqAgentCodeIn = item.wReqAgentCodeIn,
                    wDate = item.wDate,
                    wRecipient = item.wRecipient,
                    wCurrCode = item.wCurrCode,
                    wAmount = item.wAmount,
                    wType = item.wType,
                    wSubType = item.wSubType,
                    wIsReceived = item.wIsReceived,
                    wRemark = item.wRemark,
                    wEventCodeRid = item.wEventCodeRid,
                    wReasonCd = item.wReasonCd,
                    wDebitCounterRid = item.wDebitCounterRid,
                    wCost = item.wCost.GetValueOrDefault(),
                    wStatus = item.wStatus,
                    wCrtDt = item.wCrtDt,
                    wCrtBy = item.wCrtBy,
                    wUpdDt = item.wUpdDt,
                    wUpdBy = item.wUpdBy,
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<setGiftRp> setGift([FromBody]setGiftRt pRt) {
            var _rp = new setGiftRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                var _xml = Serializer(typeof(setGiftRt), pRt);

                using (var _dc = new SUNCRMDataContext(__cs_api)) {
                    var _result = _dc.SUNCRM_SetGift(XElement.Parse(_xml), ref _errCode, ref _errMsg).FirstOrDefault();

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wSuccess = !(_errCode > 0);
                    _rp.wMessage = _errMsg;
                    _rp.GiftResult = !_rp.wSuccess ? null : new ResultDataModel { RowID = _result?.RowID ?? 0 };
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        private string Serializer(Type type, object target) {
            var _ms = new MemoryStream();
            var _xml = new XmlSerializer(type);
            //序列化对象  
            _xml.Serialize(_ms, target);
            _ms.Position = 0;
            var _sr = new StreamReader(_ms);
            var _str = _sr.ReadToEnd();

            _sr.Dispose();
            _ms.Dispose();

            return _str;
        }
        #endregion

    }
}
