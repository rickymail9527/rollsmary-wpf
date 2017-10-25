using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.WebAPI.SUN.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.Linq;
using System.Web.Http;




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

        [HttpPost]
        public string GetVersion() {

            return "V1";

        }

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
                    _list = _webApiInfo.SUNCRM_GetAgentCodeIn(agent_query_key, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }

                    foreach (SUNCRM_GetAgentCodeInResult _m in _list) {
                        _rtn.agent_list.Add(new AgentcodeInLst() {
                            wAgentCodeIn = _m.wAgentCodeIn,
                            wAgentCode_Display = _m.wAgentCode_Display,
                            wCName = _m.wCName

                        });

                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }



            return _rtn;
        }

        #region GetAgentProfile
        [HttpPost]//1.2 GetAgentProfile
        public GetAgentProfileModel GetAgentProfile(string token, string user_id, string agent_codein) {
            GetAgentProfileModel _rtn = new GetAgentProfileModel();
            List<SUNCRM_GetAgentProfileResult> SUNCRM_GetAgentProfileResultLst = new List<SUNCRM_GetAgentProfileResult>();
            List<SUNCRM_GetAgentFollowResult> SUNCRM_GetAgentFollowResultLst = new List<SUNCRM_GetAgentFollowResult>();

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
                    SUNCRM_GetAgentProfileResultLst = _webApiInfo.SUNCRM_GetAgentProfile(agent_codein, ref __errMsg);
                    if (SUNCRM_GetAgentProfileResultLst == null || SUNCRM_GetAgentProfileResultLst.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }

                    SUNCRM_GetAgentFollowResultLst = _webApiInfo.SUNCRM_GetAgentFollow(agent_codein, ref __errMsg);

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
                        _rtn.wagent_identity_detail_tag = _m.wAgent_identity == "S" ? Getagent_identity_detail_tag(_m.wAgent_identity) : Getagent_identity_detail_tag(_m.wAgent_identity_dtl);
                        _rtn.wAgentTypeAp = _m.wAgentTypeAP == "AGENT" ? "A" : "P";
                        _rtn.wagent_type_tag = Getagent_type_tag(agent_codein);
                        _rtn.wIsDirectCreditAcc = _m.wIsDirectCreditAcc;
                        _rtn.wSex = _m.wSex;
                        _rtn.wlang1 = _m.wLang1;
                        _rtn.wNationality = _m.wNationality;
                        _rtn.wBirthDate = _m.wBirthDate;
                        _rtn.wCreateDate = _m.wCreateDate;
                        _rtn.wIsNewRegistered = _m.wIsNewRegistered;
                        _rtn.wRelationAc = _m.wRelationAc;
                        _rtn.wLastHLDate = _m.wLastHLDate;
                        _rtn.wagent_representative_list = Getagent_representative_list(agent_codein);
                        _rtn.wUpAgentCode_Display = _m.wUpAgentCode_Display;
                        _rtn.wUpCName = string.IsNullOrEmpty(_m.wUpNickName) ? _m.wUpCName : _m.wUpNickName;
                        _rtn.wHiddenBoss = _m.wMDBossName;
                        _rtn.wHiddenBossPhoto = wBossPhoto;

                    }

                }



            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;

        }

        private byte[] GetPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            List<byte[]> wByteFileLst;
            byte[] wBytePhoto;
            string __errMsg = String.Empty;
            List<GetDocumentByCategoryTypeResult> LstDCTR = _webApiInfo.GetDocumentByCategoryType(
                new Data.RequestModels.WebApi.GetDocumentByCategoryTypeRt() {
                    pCategory = pCatgory,
                    pRefRID = pRefID,
                    pType = pType,
                    bPageNum = pPageNum ?? 1,
                    bPageSize = pPageSize ?? 20
                }, ref __errMsg);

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

            rtn.wAccountTypeName = AgentAccountTypeLst.Options.Where(w => w.Key == pAccountType).Select(s => s.Title).FirstOrDefault() ?? "";
            rtn.wbg_color = CRMAgentAccountTypeLst.Options.Where(x => x.Key == pAccountType).Select(s => s.Title).FirstOrDefault() ?? "#fefefe";
            rtn.wtxt_color = CRMAgentAccountTypeLst.Options.Where(x => x.Key == pAccountType).Select(s => s.wDescr).FirstOrDefault() ?? "#000000";

            return rtn;
        }

        private List<agent_type_tag> Getagent_type_tag(string pAgentCodeIn) {
            string msg = "";
            List<agent_type_tag> list = new List<Models.agent_type_tag>();
            List<SUNCRM_GetAgentType_tagsResult> rst = new List<SUNCRM_GetAgentType_tagsResult>();
            rst = _webApiInfo.SUNCRM_GetAgentType_tags(pAgentCodeIn, ref msg).ToList();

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
            //rtn.wbg_color = getbgcolor(pAgentIdentity);
            //rtn.wtxt_color = gettxtcolor(pAgentIdentity);
            rtn.wbg_color = CRMAgentAccountTypeLst.Options.Where(x => x.Key == pAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "#fefefe";
            rtn.wtxt_color = CRMAgentAccountTypeLst.Options.Where(x => x.Key == pAgentIdentity).Select(s => s.wDescr).FirstOrDefault() ?? "#000000";
            return rtn;

        }

        private agent_identity_detail_tag Getagent_identity_detail_tag(string pAgent_identity_dtl) {
            agent_identity_detail_tag rtn = new agent_identity_detail_tag();
            rtn.wAccountTypeName = AgentIdentityDtlLst.Options.Where(w => w.Key == pAgent_identity_dtl).Select(s => s.Title).FirstOrDefault() ?? "";
            //rtn.wbg_color = getbgcolor(pAgent_identity_dtl);
            //rtn.wtxt_color = gettxtcolor(pAgent_identity_dtl);
            rtn.wbg_color = AgentIdentityDtlLst.Options.Where(x => x.Key == pAgent_identity_dtl).Select(s => s.wDescr).FirstOrDefault() ?? "";
            rtn.wtxt_color = "fefefe";

            return rtn;

        }

        private List<agent_representative_list> Getagent_representative_list(string pAgentCodeIn) {
            string msg = "";
            List<agent_representative_list> list = new List<agent_representative_list>();
            List<SUNCRM_GetAgentFollowResult> rst = new List<SUNCRM_GetAgentFollowResult>();


            rst = _webApiInfo.SUNCRM_GetAgentFollow(pAgentCodeIn, ref msg).ToList();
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
                    _list = _webApiInfo.SUNCRM_GetAgentImage(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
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

            return _rtn;
        }


        #region GetAgentPerformance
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
                    _list = _webApiInfo.SUNCRM_GetAgentPerformance(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }



                    foreach (SUNCRM_GetAgentPerformanceResult _m in _list) {
                        //_rtn.AgentPerformanceLst.Add(new AgentPerformanceLst() {
                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wmonthly_rolling_list = Getmonthly_rolling_list(agent_codein, _m.wAgentTypeAP);
                        _rtn.wAgentTypeAp = _m.wAgentTypeAP == "AGENT" ? "A" : "P";
                        _rtn.wHighestRollgHKD = _m.wHighestRollgHKD;
                        _rtn.wAvgRollingHKD = _m.wAvgRollingHKD;
                        _rtn.wCreditRollingRatio = _m.wCreditRollingRatio;
                        _rtn.wActivePeriodInDays = _m.wActivePeriodInDays;
                        _rtn.wWinLossRatio = _m.wWinLossRatio ?? 0;
                        _rtn.wWinLossRatioLastMth = _m.wWinLossRatioLastMth ?? 0;
                        _rtn.wIsHighDepositCredit = _m.wIsHighDepositCredit;
                        _rtn.wIsSeniorAc = _m.wIsSeniorAc;
                        _rtn.wIsSPappCredit = _m.wIsSPappCredit;


                        //});
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }


            return _rtn;
        }

        public List<monthly_rolling_list> Getmonthly_rolling_list(string pAgentCodeIn, string pAgentTypeAP) {

            string msg = "";
            List<monthly_rolling_list> list = new List<monthly_rolling_list>();
            List<SUNCRM_GetAgentPerformance_RollingResult> rst = new List<SUNCRM_GetAgentPerformance_RollingResult>();
            rst = _webApiInfo.SUNCRM_GetAgentPerformance_Rolling(pAgentCodeIn, pAgentTypeAP, ref msg).ToList();

            foreach (SUNCRM_GetAgentPerformance_RollingResult _m in rst) {
                list.Add(new monthly_rolling_list() {
                    wRollingHKD = _m.wRollingHKD ?? 0,
                    wYearMth = _m.wYearMth

                });
            }

            return list;


        }

        #endregion GetAgentPerformance

        #region GetAgentCredit
        [HttpPost]//1.5 GetAgentCredit
        public AgentCreditModel GetAgentCredit(string token, string user_id, string agent_codein) {

            AgentCreditModel _rtn = new AgentCreditModel();
            List<SUNCRM_GetAgentCreditResult> _list = new List<SUNCRM_GetAgentCreditResult>();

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
                    _list = _webApiInfo.SUNCRM_GetAgentCredit(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }



                    foreach (SUNCRM_GetAgentCreditResult _m in _list) {
                        //_rtn.AgentCreditLst_CRM.Add(new AgentCreditLst_CRM() {
                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wIsHighDeposit = _m.wIsHighDeposit;
                        _rtn.wcommission_condition_tags = Getcommission_condition_tags(_m.wCommCondition);
                        _rtn.wTtlRealOutStanding = _m.wTtlRealOutStanding ?? 0;
                        _rtn.wTtlRealOutStanding_N = _m.wTtlRealOutStanding_N ?? 0;
                        _rtn.wTtlRealOutStanding_OD = _m.wTtlRealOutStanding_OD ?? 0;
                        _rtn.wcredit_tags = Getcredit_tags(agent_codein);



                        //});

                    }

                }


            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }

        public commission_condition_tags Getcommission_condition_tags(string pCommCondition) {
            commission_condition_tags lst = new commission_condition_tags();
            lst.wCommCondition = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.Title).FirstOrDefault() ?? "";
            lst.wbg_color = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.wDescr).FirstOrDefault() ?? "";
            lst.wtxt_color = CommissionConditionTypeLst.Options.Where(w => w.Key == pCommCondition).Select(s => s.wDescr).FirstOrDefault() ?? "";
            //lst.wbg_color = getbgcolor(pCommCondition);
            //lst.wtxt_color = gettxtcolor(pCommCondition);

            return lst;

        }

        public List<credit_tags> Getcredit_tags(string pAgentCodeIn) {

            string msg = "";
            List<credit_tags> lst = new List<credit_tags>();
            List<SUNCRM_GetAgentCredit_tagsResult> rst = new List<SUNCRM_GetAgentCredit_tagsResult>();
            rst = _webApiInfo.SUNCRM_GetAgentCredit_tags(pAgentCodeIn, ref msg).ToList();

            foreach (SUNCRM_GetAgentCredit_tagsResult _m in rst) {
                lst.Add(new credit_tags() {
                    wTitle = _m.wTitle,
                    wbg_color = _m.wBGColor,
                    wtxt_color = _m.wTextColor

                });
            }


            return lst;
        }

        #endregion GetAgentCredit

        #region GetAgentCheckin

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
                    _list = _webApiInfo.SUNCRM_GetAgentCheckIn(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    foreach (SUNCRM_GetAgentCheckInResult _m in _list) {

                        _rtn.wAgentCodeIn = _m.wAgentCodeIn;
                        _rtn.wActivePeriodInDays = _m.wActivePeriodInDays ?? 0;
                        //_rtn.wAvgCheckinPeriodInDays = _m.wAvgCheckinPeriodInDays??0;
                        _rtn.wAvgCheckinStayInDays = _m.wAvgCheckinStayInDays ?? 0;
                        _rtn.wAvgCheckinAmountHKD = _m.wAvgCheckinAmountHKD ?? 0;
                        _rtn.wCheckinCnt = _m.wCheckinCnt ?? 0;
                        _rtn.wcheckin_status_tags = Getcheckin_status_tags(agent_codein);
                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }

        public List<checkin_status_tags> Getcheckin_status_tags(string pAgentCodeIn) {
            string msg = "";
            List<checkin_status_tags> lst = new List<checkin_status_tags>();
            List<SUNCRM_GetAgentCheckIn_tagsResult> rst = new List<SUNCRM_GetAgentCheckIn_tagsResult>();
            rst = _webApiInfo.SUNCRM_GetAgentCheckIn_tags(pAgentCodeIn, ref msg).ToList();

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

        #region GetAgentGamingProducts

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
                    _list = _webApiInfo.SUNCRM_GetAgentGamingProducts(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }




                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wproduct_dataset = Getproduct_dataset(_list);
                    _rtn.wproduct_detail_dataset = Getproduct_detail_dataset(agent_codein);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }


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
            rst = _webApiInfo.SUNCRM_GetAgentWinLossDtl(pAgentCodeIn, ref msg).ToList();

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
                    _list = _webApiInfo.SUNCRM_GetAgentExpenses(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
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

                    }
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }


        #region GetAgentLastActivity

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
                    _list = _webApiInfo.SUNCRM_GetAgentLastActivity(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }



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
                        _rtn.wwLastCheckinWinLossHKD = _m.wLastCheckinWinLossHKD ?? 0;

                    }

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }
        #endregion GetAgentLastActivity


        #region GetAgentCheckinActivities

        [HttpPost]//1.10 GetAgentCheckinActivities
        public AgentCheckinActivitiesModel GetAgentCheckinActivities(string token, string user_id, string agent_codein) {

            AgentCheckinActivitiesModel _rtn = new AgentCheckinActivitiesModel();
            List<SUNCRM_GetAgentCheckinActivitiesResult> _list = new List<SUNCRM_GetAgentCheckinActivitiesResult>();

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
                    _list = _webApiInfo.SUNCRM_GetAgentCheckinActivities(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }

                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wactivities = Getactivitiestag(_list);
                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }


        public List<activitiestag> Getactivitiestag(List<SUNCRM_GetAgentCheckinActivitiesResult> rst) {

            string msg = "";
            List<activitiestag> lst = new List<activitiestag>();

            foreach (SUNCRM_GetAgentCheckinActivitiesResult _m in rst) {

                lst.Add(new activitiestag() {

                    wAgentCName = _m.wAgentCName,
                    wAgentCodeIn = _m.wAgentCodeIn,
                    wAgentCode_Display = _m.wAgentCode_Display,
                    wAgentType = _m.wAgentType,
                    wCapitalAmt = _m.wCapitalAmt ?? 0,
                    wcapital_remark = Getcapital_remark(_m.wAgentCodeIn),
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

        public List<capital_remark> Getcapital_remark(string pAgentCodeIn) {

            string msg = "";
            List<capital_remark> lst = new List<capital_remark>();
            List<SUNCRM_GetAgentCheckinActivitiesDtlResult> rst = new List<SUNCRM_GetAgentCheckinActivitiesDtlResult>();
            rst = _webApiInfo.SUNCRM_GetAgentCheckinActivitiesDtl(pAgentCodeIn, ref msg).ToList();

            foreach (SUNCRM_GetAgentCheckinActivitiesDtlResult _m in rst) {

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
                    _list = _webApiInfo.SUNCRM_GetAgentFavoriteVIPHotel(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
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
                        _rtn.wHotelCheckin_R1 = _m.wHotelCheckin_R1;
                        _rtn.wHotelCheckin_R2 = _m.wHotelCheckin_R2;
                        _rtn.wHotelCheckin_R3 = _m.wHotelCheckin_R3;
                        _rtn.wHotelCheckin_R4 = _m.wHotelCheckin_R4;
                        _rtn.wHotelCheckin_R5 = _m.wHotelCheckin_R5;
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

            return _rtn;
        }

        #region GetAgentTreeView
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
                    _list = _webApiInfo.SUNCRM_GetAgentTreeView(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wsub_agent_list = Getsub_agent_list(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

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
                    wAgentType = _m.wAgentType,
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

        #region GetAgentSchedule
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
                    _list = _webApiInfo.SUNCRM_GetAgentSchedule(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wtask_list = Gettask_list(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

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
                    wSet = GetTaskSet(_m.wDatetime, _m.wStatus)

                });
            }


            return lst;
        }

        public string GetTaskSet(DateTime? pDatetime, string pStatus) {
            string rtn = "";
            DateTime Before24DateTime = DateTime.Now.AddHours(-24);
            DateTime After24DateTime = DateTime.Now.Date.AddHours(24);

            if (pDatetime < Before24DateTime && pStatus == "COMPLETED") {
                rtn = "P";
            } else if (pDatetime <= After24DateTime && pDatetime >= Before24DateTime) {
                rtn = "C";
            } else if (pDatetime > After24DateTime) {
                rtn = "F";
            }

            return rtn;
        }


        #endregion

        #region GetAgentComment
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
                    _list = _webApiInfo.SUNCRM_GetAgentComment(agent_codein, type, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.comment_list = Getcomment_list(_list, type);


                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }

        private List<comment_list> Getcomment_list(List<SUNCRM_GetAgentCommentResult> rst, string pType) {

            string msg = "";
            List<comment_list> lst = new List<comment_list>();

            foreach (SUNCRM_GetAgentCommentResult _m in rst) {

                lst.Add(new comment_list() {
                    wComplaintStatus = _m.wComplaintStatus,
                    wContent = _m.wContent,
                    wCrtBy = _m.wCrtBy,
                    wCrtDt = _m.wCrtDt,
                    wSubject = _m.wSubject,
                    wType = pType,
                    wUpdBy = _m.wUpdBy,
                    wUpdCName = _m.wUpdCName,
                    rowId = _m.RowID
                });
            }


            return lst;
        }

        #endregion GetAgentComment

        #region GetAgentComment
        [HttpPost]//1.15 GetAgentMeetUp
        public AgentMeetUpModel GetAgentMeetUp(string token, string user_id, string agent_codein) {

            AgentMeetUpModel _rtn = new AgentMeetUpModel();
            List<SUNCRM_GetAgentMeetUpResult> _list = new List<SUNCRM_GetAgentMeetUpResult>();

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
                    _list = _webApiInfo.SUNCRM_GetAgentMeetUp(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = GetMeetUpCommentlist(_list, agent_codein);
                    //_rtn.comment_list = Getcomment_list(_list, type);


                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }
        //string pAgentCodeIn, string pCategory, string pSubject

        private List<MeetUpComment> GetMeetUpCommentlist(List<SUNCRM_GetAgentMeetUpResult> rst, string pAgentCodeIn) {

            string msg = "";
            List<MeetUpComment> lst = new List<MeetUpComment>();
            List<SUNCRM_GetAgentMeetUpDtlResult> DtlList = new List<SUNCRM_GetAgentMeetUpDtlResult>();

            DtlList = _webApiInfo.SUNCRM_GetAgentMeetUpDtl(pAgentCodeIn, ref __errMsg);

            foreach (SUNCRM_GetAgentMeetUpResult _m in rst) {

                lst.Add(new MeetUpComment() {
                    wCategory = _m.wCategory,
                    wCrtByName = _m.wCrtByName,
                    wCrtDt = _m.wCrtDt,
                    wStatus = "",
                    wSubject = _m.wSubject,
                    wUpdByName = _m.wUpdByName,
                    wUpdDt = _m.wUpdDt,
                    wfollow_list = GetMeetUpCommentFollowlist(DtlList.Where(x => x.wSubject.Equals(_m.wSubject) && x.wCategory.Equals(_m.wCategory)).ToList())


                });
            }


            return lst;
        }

        private List<MeetUpCommentFollow> GetMeetUpCommentFollowlist(List<SUNCRM_GetAgentMeetUpDtlResult> rst) {

            string msg = "";
            List<MeetUpCommentFollow> lst = new List<MeetUpCommentFollow>();


            foreach (SUNCRM_GetAgentMeetUpDtlResult _m in rst) {

                lst.Add(new MeetUpCommentFollow() {
                    wComment = _m.wComment,
                    wCrtByName = _m.wCrtByName,
                    wCrtDt = _m.wCrtDt

                });
            }


            return lst;
        }

        #endregion GetAgentMeetUp

        #region GetAgentPreferenceAndInterest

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
                    _list = _webApiInfo.SUNCRM_GetAgentPreferenceAndInterest(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = Getdataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }

        private List<AgentPreferenceAndInterestdataset> Getdataset(List<SUNCRM_GetAgentPreferenceAndInterestResult> rst) {

            string msg = "";
            List<AgentPreferenceAndInterestdataset> lst = new List<AgentPreferenceAndInterestdataset>();

            var wMainCatLst = rst.Select
                (x => new {
                    x.wMainCat, x.wMainCatName, x.wCat, x.wCatName, x.wCatIsNegative
                }).Distinct().ToList();


            foreach (var item in wMainCatLst) {


                lst.Add(new AgentPreferenceAndInterestdataset() {

                    wMainCat = item.wMainCat,
                    wMainCatName = item.wMainCatName,
                    wCat = item.wCat,
                    wCatName = item.wCatName,
                    wCatIsNagative = item.wCatIsNegative,
                    wcatgorySet = GetcatgorySet(rst.Where(x => x.wMainCat.Equals(item.wMainCat)
                                                        && x.wCat.Equals(item.wCat)
                                                        && x.wCatIsNegative.Equals(item.wCatIsNegative)
                                                        ).ToList())

                });

            }



            return lst;
        }

        private List<AgentPreferenceAndInterestcatgorySet> GetcatgorySet(List<SUNCRM_GetAgentPreferenceAndInterestResult> rst) {

            string msg = "";
            List<AgentPreferenceAndInterestcatgorySet> lst = new List<AgentPreferenceAndInterestcatgorySet>();

            var SubList = rst.Select
                (x => new {
                    x.wSubCat, x.wSubCatName
                }).Distinct().ToList();


            foreach (var item in SubList) {


                lst.Add(new AgentPreferenceAndInterestcatgorySet() {

                    wSubCatName = item.wSubCatName,

                    wsubcategorySet = GetsubcategorySet(rst.Where(x => x.wSubCat.Equals(item.wSubCat)).ToList())

                });

            }


            return lst;
        }

        private List<AgentPreferenceAndInterestsubcategorySet> GetsubcategorySet(List<SUNCRM_GetAgentPreferenceAndInterestResult> rst) {

            string msg = "";
            List<AgentPreferenceAndInterestsubcategorySet> lst = new List<AgentPreferenceAndInterestsubcategorySet>();

            foreach (SUNCRM_GetAgentPreferenceAndInterestResult _m in rst) {

                lst.Add(new AgentPreferenceAndInterestsubcategorySet() {
                    wItemCode = _m.wItemCode,
                    wItemName = _m.wItemName,
                    wSeqNo = _m.wSeqNo

                });
            }


            return lst;
        }

        #endregion

        #region GetAgentShoppingRecord

        [HttpPost] //1.16 GetAgentShoppingRecord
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
                    _list = _webApiInfo.SUNCRM_GetAgentShoppingRecord(agent_codein, ref __errMsg);
                    if (_list == null || _list.Count() == 0) {
                        _rtn.Code = ErrorCode;
                        _rtn.Message = ", Record Not Found";
                        return _rtn;
                    }


                    _rtn.wAgentCodeIn = agent_codein;
                    _rtn.wdataset = GetAgentShoppingdataset(_list);

                }

            } catch (Exception ex) {
                _rtn.Code = ErrorCode;
                _rtn.Message = ex.Message;
            }

            return _rtn;
        }

        private List<AgentShoppingRecordDataset> GetAgentShoppingdataset(List<SUNCRM_GetAgentShoppingRecordResult> rst) {

            string msg = "";
            List<AgentShoppingRecordDataset> lst = new List<AgentShoppingRecordDataset>();

            var wMainCatLst = rst.Select
                (x => new {
                    x.wOrderDateTime, x.wPurchaseOrderNo, x.wWarehouseName,
                    x.wStatus, x.wUpdDt, x.wUpdByName
                }).Distinct().ToList();


            foreach (var item in wMainCatLst) {


                lst.Add(new AgentShoppingRecordDataset() {

                    wOrderDateTime = item.wOrderDateTime,
                    wWarehouseName = item.wWarehouseName,
                    wPurchaseOrderNo = item.wPurchaseOrderNo,
                    wStatus = item.wStatus,
                    wUpdByName = item.wUpdByName,
                    wUpdDt = item.wUpdDt,
                    wItemList = GetAgentShoppingRecordItemList(rst.Where(x => x.wPurchaseOrderNo.Equals(item.wPurchaseOrderNo)
                                                                && x.wOrderDateTime.Equals(item.wOrderDateTime)
                                                                && x.wWarehouseName.Equals(item.wOrderDateTime)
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


    }
}