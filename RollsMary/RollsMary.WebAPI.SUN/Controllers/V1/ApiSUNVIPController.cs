using AcsFabric.Data.Helper;
using RollsMary.Share;
using RollsMary.Share.CRM.Utils;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.CRMReportService;
using RollsMary.WebAPI.SUN.DataContext.SUNVIPDataContext;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.IMService;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUNVIP;
using RollsMary.WebAPI.SUN.Service.CRMReport;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNVIPController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        // im db
        public string __cs_IM_API = ConfigurationManager.ConnectionStrings["IMApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["IMApiConnectionString"].ConnectionString;

        public string __cs_API_SUNERP = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        #region 水錢系統
        // 1.1 GetTipsOptionList 一個option list 的API for 水錢系統
        [HttpPost]
        public JsonResult<GetTipsOptionListRp> GetTipsOptionList() {
            GetTipsOptionListRp _rp = new GetTipsOptionListRp();
            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNVIP_GetTipsOptionLstResult> _result = _dc.SUNVIP_GetTipsOptionLst().ToList();
                    if (_result != null) {
                        _rp.wLst_currency = new List<GetTipsOptionLstDataModel>();
                        _rp.wLst_paymentMethod = new List<GetTipsOptionLstDataModel>();
                        _rp.wLst_region = new List<GetTipsOptionLstDataModel>();
                        _rp.wLst_status = new List<GetTipsOptionLstDataModel>();

                        foreach (Option currency in VIPCurrencyLst.Options) {
                            _rp.wLst_currency.Add(new GetTipsOptionLstDataModel {
                                wCode = currency.Title,
                                wName = currency.wDescr,
                                wSorting = Convert.ToInt32(currency.KeyID)
                            });
                        }

                        _rp.wLst_paymentMethod.AddRange(_result.Where(item => item.wType == "PAYMENTMETHOD").Select(item => item.CastWithPropertyNames<GetTipsOptionLstDataModel>()));
                        _rp.wLst_region.AddRange(_result.Where(item => item.wType == "REGION").Select(item => item.CastWithPropertyNames<GetTipsOptionLstDataModel>()));
                        _rp.wLst_status.AddRange(_result.Where(item => item.wType == "VIP_TIPSTATUS").Select(item => item.CastWithPropertyNames<GetTipsOptionLstDataModel>()));

                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        //1.2 SetTipsTran 建立/修改水錢單記錄 ([apiSet].[SUNVIP_SetTipsTran] )
        [HttpPost]
        public JsonResult<SetTipsTranRecordRp> SetTipsTran([FromBody]SetTipsTranRecordRt pRt) {
            SetTipsTranRecordRp _rp = new SetTipsTranRecordRp();

            if (pRt == null) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }
            if (pRt.pLocation == null || pRt.pCurrencyCode == null || pRt.pAmount == 0 || pRt.pPaymentMethod == null ||
                pRt.pPaymentMethod == null || pRt.pManagerRemark == null || pRt.pManagerUsrId == 0 || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            char status = ConvertTipsTranStatusToChar(pRt.pStatus).GetValueOrDefault();
            if (status == '0') {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Status Invalid";
                return Json(_rp);
            }

            _rp.wResult = new ResultDataModel();

            int? errorCode = 0;
            string errorMsg = "";

            //SetTipsTranResult _rtn_TipsTran = null;
            //SetTipsTranDtlResult _rtn_TipsTranDtl = null;

            XElement pXML = null;
            XElement pXMLStaffAgentLst = null;

            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';

            GetTipsTranResult TipsTran = new GetTipsTranResult() {
                RowID = pRt.pRowID ?? 0,
                wRegion = pRt.pLocation,
                wCompNo = 0, //no use empty
                wCageCodeIn = "", //no use empty
                wDate = DateTime.Now,
                wShift = ' ', //no use empty
                wCurDateTime = DateTime.Now,
                wCrtBy = pRt.pManagerUsrId,
                wCurrCode_Org = pRt.pCurrencyCode,
                wAmount_Org = pRt.pAmount,
                wPayMethod = pRt.pPaymentMethod,
                wRemark_Org = pRt.pManagerRemark,
                wRefNo = string.Empty,
                wCurrCode = string.Empty,
                wAmount = 0,
                wRemark = string.Empty,
                wTranDateTime = null,
                wTranBy = null,
                wUpdBy = pRt.pUpdUsrId,
                wUpdDt = DateTime.Now,
                wStatus = status
            };

            //agentList
            List<GetTipsTranDtlResult> AgentList = new List<GetTipsTranDtlResult>();
            if (pRt.pAgentList != null) {
                foreach (AgentLstDataModel AgentCodeIn in pRt.pAgentList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        wType = "AGENT",
                        wAgentCodeIn = AgentCodeIn.wAgentCodeIn.ToString()
                    };
                    AgentList.Add(TipsTranDtl);
                }
            }

            if (AgentList.Count == 0) {
                GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                    RowID = -1,
                    wType = "AGENT",
                    wAgentCodeIn = ""
                };
                AgentList.Add(TipsTranDtl);
            }



            //Staff List
            List<GetTipsTranDtlResult> StaffList = new List<GetTipsTranDtlResult>();
            if (pRt.pStaffList != null) {
                foreach (StaffLstDataModel StaffAgentCodeIn in pRt.pStaffList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        wType = "STAFF",
                        wUsrRID = StaffAgentCodeIn.wUsrID
                    };
                    StaffList.Add(TipsTranDtl);
                }
            }

            if (StaffList.Count == 0) {
                GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                    RowID = -1,
                    wType = "STAFF",
                    wUsrRID = 0
                };
                StaffList.Add(TipsTranDtl);
            }



            if (pRt.pRowID != null) InsertUpdate_Mode = 'U';

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<GetTipsTranResult> TipsTranLst = new List<GetTipsTranResult>();
                    TipsTranLst.Add(TipsTran);
                    _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    List<GetTipsTranDtlResult> TipsTranStaffAgentLst = new List<GetTipsTranDtlResult>();
                    TipsTranStaffAgentLst.AddRange(AgentList);
                    TipsTranStaffAgentLst.AddRange(StaffList);
                    _pXMLStr = Transform.ToXML(TipsTranStaffAgentLst).InnerXml;
                    pXMLStaffAgentLst = XElement.Parse(_pXMLStr);


                    SUNVIP_SetTipsTranResult result = _dc.SUNVIP_SetTipsTran(pXML, pXMLStaffAgentLst, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    if (errorCode != 0) throw new Exception(errorMsg);
                    _rp.wResult.wRowid = result.RowID.GetValueOrDefault();

                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }



        //1.3 SetTipsTran_AfterDeposit 針對水錢單記錄做更新存錢記錄
        [HttpPost]
        public JsonResult<SetTipsTran_AfterDepositRp> SetTipsTran_AfterDeposit([FromBody]SetTipsTran_AfterDepositRt pRt) {
            SetTipsTran_AfterDepositRp _rp = new SetTipsTran_AfterDepositRp();
            _rp.wResult = new ResultDataModel();

            if (pRt.pRowID == null) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            if (pRt.pRowID == 0 || pRt.pRefInvoiceNo == null || pRt.pRefCurrencyCode == null || pRt.pRefAmount == 0 || pRt.pDepositorRemark == null ||
                pRt.pDepositorUsrId == 0 || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            char status = ConvertTipsTranStatusToChar(pRt.pStatus).GetValueOrDefault();
            if (status == '0') {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Status Invalid";
                return Json(_rp);
            }


            int? errorCode = 0;
            string errorMsg = "";

            XElement pXML = null;
            string _pXMLStr = "";
            SetTipsTranResult _TipsTranResult;
            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    GetTipsTranResult _Orgdata = _dc.GetTipsTran(pRt.pRowID, 0, null, null, 'O').FirstOrDefault(); //only allow closed record to update
                    if (_Orgdata == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = "Row ID not found";
                        return Json(_rp);
                    }
                    //update original data 
                    _Orgdata.RowID = pRt.pRowID.GetValueOrDefault();
                    _Orgdata.wRefNo = pRt.pRefInvoiceNo;
                    _Orgdata.wCurrCode = pRt.pRefCurrencyCode;
                    _Orgdata.wAmount = pRt.pRefAmount;
                    _Orgdata.wRemark = pRt.pDepositorRemark;
                    _Orgdata.wTranDateTime = DateTime.Now;
                    _Orgdata.wTranBy = pRt.pDepositorUsrId;
                    _Orgdata.wUpdBy = pRt.pUpdUsrId;
                    _Orgdata.wUpdDt = DateTime.Now;
                    _Orgdata.wStatus = status;


                    List<GetTipsTranResult> TipsTranLst = new List<GetTipsTranResult>();
                    TipsTranLst.Add(_Orgdata);

                    _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _TipsTranResult = _dc.SetTipsTran(pXML, 'U', ref errorCode, ref errorMsg).FirstOrDefault();
                    if (errorCode != 0) throw new Exception(errorMsg);
                    _rp.wResult.wRowid = _TipsTranResult.RowID.GetValueOrDefault();
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);

        }

        //1.4 GetTipsTranFilter (By User get 相關水錢單記錄)
        [HttpPost]
        public JsonResult<GetTipsTranFilterRp> GetTipsTranFilter([FromBody]GetTipsTranFilterRt pRt) {
            GetTipsTranFilterRp _rp = new GetTipsTranFilterRp();
            _rp.wResult = new List<GetTipsTranFilterDataModel>();

            if (pRt.pUsrID == null || pRt.pFromDate == DateTime.MinValue || pRt.pToDate == DateTime.MinValue) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }


            int? errorCode = 0;
            string errorMsg = "";

            XElement pXML = null;
            string _pXMLStr = "";

            char? status = ConvertTipsTranStatusToChar(pRt.pStatus);
            if (status == null) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Status Invalid";
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    List<SUNVIP_GetTipsTranFilterResult> TipsTranFilter_result = _dc.SUNVIP_GetTipsTranFilter(pRt.pUsrID, pRt.pFromDate, pRt.pToDate, status).ToList();

                    foreach (SUNVIP_GetTipsTranFilterResult tipsTranFilter in TipsTranFilter_result.GroupBy(a => a.RowID).Select(a => a.First())) {

                        List<AgentLstFilterDataModel> AgentDataList = new List<AgentLstFilterDataModel>();
                        List<UsrLstFilterDataModel> usrDataList = new List<UsrLstFilterDataModel>();


                        List<SUNVIP_GetTipsTranFilterResult> agentData = new List<SUNVIP_GetTipsTranFilterResult>();
                        agentData = TipsTranFilter_result.Where(a => a.RowID == tipsTranFilter.RowID && a.wdtl_type == "AGENT").ToList();

                        List<SUNVIP_GetTipsTranFilterResult> staffData = new List<SUNVIP_GetTipsTranFilterResult>();
                        staffData = TipsTranFilter_result.Where(a => a.RowID == tipsTranFilter.RowID && a.wdtl_type == "STAFF").ToList();


                        if (agentData.Count != 0) {
                            foreach (SUNVIP_GetTipsTranFilterResult agent in agentData) {
                                AgentLstFilterDataModel AgentDataConvert = new AgentLstFilterDataModel() {
                                    pAgentCodeIn = agent.wdtl_Agent_wAgentCodeIn,
                                    pAgentCodeDisplay = agent.wdtl_Agent_wAgentCode_Display,
                                    pName = agent.wdtl_Agent_wCName,
                                    pNickName = agent.wdtl_Agent_wNickName
                                };
                                AgentDataList.Add(AgentDataConvert);
                            }
                        }

                        if (staffData.Count != 0) {
                            foreach (SUNVIP_GetTipsTranFilterResult staff in staffData) {
                                UsrLstFilterDataModel UsrDataConvert = new UsrLstFilterDataModel() {
                                    pUsrID = staff.wdtl_Usr_RowID ?? 0,
                                    pUsrCName = staff.wdtl_Usr_wCName,
                                    pUsrEName = staff.wdtl_Usr_wName
                                };
                                usrDataList.Add(UsrDataConvert);
                            }
                        }

                        GetTipsTranFilterDataModel data = new GetTipsTranFilterDataModel() {
                            wRowid = tipsTranFilter.RowID,
                            wLocation = tipsTranFilter.wRegion,
                            wLocationName = tipsTranFilter.wRegionTitle,
                            pAgentList = AgentDataList,
                            pStaffList = usrDataList,
                            pCurrencyCode = tipsTranFilter.wCurrCode_Org,
                            pAmount = tipsTranFilter.wAmount_Org,
                            pPaymentMethod = tipsTranFilter.wPaymentMethod,
                            pPaymentMethodName = tipsTranFilter.wPaymentMethodName,
                            pManagerRemark = tipsTranFilter.wRemark_Org,
                            pManagerUsrId = tipsTranFilter.wCrtBy,
                            pManagerCName = tipsTranFilter.wCrtByCName,
                            pManagerEName = tipsTranFilter.wCrtByName,
                            pRefInvoiceNo = tipsTranFilter.wRefNo,
                            pRefCurrCode = tipsTranFilter.wCurrCode,
                            pRefAmount = tipsTranFilter.wAmount,
                            pDepositorRemark = tipsTranFilter.wRemark,
                            pDepsitorUsrID = tipsTranFilter.wTranBy.GetValueOrDefault(),
                            pDepsitorEName = tipsTranFilter.wTranByName,
                            pDepsitorCName = tipsTranFilter.wTranByCName,
                            pCreateDatetime = tipsTranFilter.wCurDateTime,
                            pUpdateDatetime = tipsTranFilter.wUpdDt,
                            pUpdUsrId = tipsTranFilter.wUpdBy,
                            pStatus = tipsTranFilter.wStatus
                        };

                        _rp.wResult.Add(data);
                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);

        }

        #endregion

        public List<SUNMD_GetVIPLiveOnSiteRollTranListResult> SUNMD_GetVIPLiveOnSiteRollTranList(int? pCompNo, long? pUsrId, string pRollTranNo) {
            List<SUNMD_GetVIPLiveOnSiteRollTranListResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs_API_SUNERP)) {
                _dc.CommandTimeout = 1200;
                result = _dc.SUNMD_GetVIPLiveOnSiteRollTranList(pCompNo, pUsrId ?? 0, pRollTranNo).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> SUNMD_GetVIPLiveOnSiteRollTranList_Label(int? pCompNo, long? pUsrId, string pRollTranNo) {
            List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPLiveOnSiteRollTranList_Label(pCompNo, pUsrId ?? 0, pRollTranNo).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow(int? pCompNo, long? pUsrId, string pRollTranNo) {
            List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow(pCompNo, pUsrId ?? 0, pRollTranNo).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> SUNMD_GetVIPRollTranInTouchList_Identity(string pRollTranNo) {
            List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPRollTranInTouchList_Identity(pRollTranNo).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPRollTranInTouchList_StaffResult> SUNMD_GetVIPRollTranInTouchList_Staff(string pRollTranNo) {
            List<SUNMD_GetVIPRollTranInTouchList_StaffResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPRollTranInTouchList_Staff(pRollTranNo).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPRollTranInTouchListResult> SUNMD_GetVIPRollTranInTouchList(string pRollTranNo) {
            List<SUNMD_GetVIPRollTranInTouchListResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPRollTranInTouchList(pRollTranNo).ToList();
            }

            return result;
        }



        [HttpPost]
        public JsonResult<GetVIPLiveOnSiteRollTranListRp> GetVIPLiveOnSiteRollTranList(GetVIPLiveOnSiteRollTranListRt pRt) {



            GetVIPLiveOnSiteRollTranListRp _rp = new GetVIPLiveOnSiteRollTranListRp();
            List<GetVIPLiveOnSiteRollTranListModel> _Model = new List<GetVIPLiveOnSiteRollTranListModel>();

            bool _isValid = true;
            try {

                if (pRt != null) {


                    if ((pRt.pCompNo ?? 0) == 0) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: compno; ";
                        _isValid = false;
                    }



                } else {

                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranListResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList(pRt.pCompNo, 0, "").ToList());
                    var Task2 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList_Label(pRt.pCompNo, 0, "").ToList());
                    var Task3 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow(pRt.pCompNo, 0, "").ToList());


                    Task1.Start();
                    Task2.Start();
                    Task3.Start();


                    Task.WaitAll(Task1, Task2, Task3);

                    List<SUNMD_GetVIPLiveOnSiteRollTranListResult> _lst = Task1.Result;
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> _lst_Label = Task2.Result;
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> _lst_Follow = Task3.Result;


                    foreach (var item in _lst) {
                        _Model.Add(new GetVIPLiveOnSiteRollTranListModel {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCodeDisplay = item.wAgentCode_Display,
                            wAgentCName = item.wAgentCName,
                            wAgentLevel = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key == item.wAccountType).Select(x => x.Title).FirstOrDefault(),
                            wAgentType = Share.Global.OptionLst.AgentIdentityDtlLst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault(),
                            wCompCName = item.wCompCName,
                            wCompNo = item.wCompNo ?? 0,
                            wCurrCode = item.wCurrCode,

                            wInDateTime = item.wInDateTime.Value,
                            wNickName = item.wNickName,
                            wOutDateTime = item.wOutDateTime,
                            wRolling = item.wTotalRolling ?? 0,
                            wRollingKey = item.wRollingKey ?? 0,
                            wTranNo = item.wTranNo,
                            wWinLoss = item.wWinLoss ?? 0,
                            wInTouchStatus = item.wInTouchStatus,
                            wAgentIdLst = GetVIPLiveOnSiteRollTranList_Label(_lst_Label, item.wAgentCodeIn),
                            wAgentFollowLst = GetVIPLiveOnSiteRollTranList_AgentFollow(_lst_Follow, item.wAgentCodeIn),



                        });

                    }

                    _rp.wLst = _Model;

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";
                }

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        private List<GetVIPLiveOnSiteRollTranListModel_Agent> GetVIPLiveOnSiteRollTranList_Label(List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> pRst, string pAgentCodeIn) {

            List<GetVIPLiveOnSiteRollTranListModel_Agent> _Model_Agent = new List<GetVIPLiveOnSiteRollTranListModel_Agent>();

            foreach (var item in pRst.Where(x => x.wAgentCodeIn == pAgentCodeIn)) {
                _Model_Agent.Add(new GetVIPLiveOnSiteRollTranListModel_Agent {
                    wAgentType = item.wType,
                    wAgentTypeName = item.wLabelTitle,
                    wDeptCode = item.wDeptCode_CRM

                });
            }

            return _Model_Agent;
        }

        private List<GetVIPLiveOnSiteRollTranListModel_AgentFollow> GetVIPLiveOnSiteRollTranList_AgentFollow(List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> pRst, string pAgentCodeIn) {

            List<GetVIPLiveOnSiteRollTranListModel_AgentFollow> _Model_Agent = new List<GetVIPLiveOnSiteRollTranListModel_AgentFollow>();

            foreach (var item in pRst.Where(x => x.wAgentCodeIn == pAgentCodeIn)) {
                _Model_Agent.Add(new GetVIPLiveOnSiteRollTranListModel_AgentFollow {
                    wCName = item.wCName,
                    wIsMainInCharge = item.wIsMainInCharge ?? 'N',
                    wName = item.wName,
                    wTeamName = item.wTeamName,
                    wEmpNo = item.wUsrId,
                    wADAccount = item.wADAccount
                });
            }

            return _Model_Agent;
        }


        [HttpPost]
        public JsonResult<GetVIPRollTranInTouchListRp> GetVIPRollTranInTouchList(GetVIPRollTranInTouchListRt pRt) {
            GetVIPRollTranInTouchListRp _rp = new GetVIPRollTranInTouchListRp();
            List<GetVIPRollTranInTouchListModel> _Model = new List<GetVIPRollTranInTouchListModel>();

            bool _isValid = true;
            try {

                if (pRt != null) {


                    if (string.IsNullOrEmpty(pRt.pTranNo)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: rollTranNo; ";
                        _isValid = false;
                    }



                } else {

                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranListResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList(0, 0, pRt.pTranNo).ToList());
                    var Task2 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList_Label(0, 0, pRt.pTranNo).ToList());
                    var Task3 = new Task<List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult>>(() => SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollow(0, 0, pRt.pTranNo).ToList());
                    var Task4 = new Task<List<SUNMD_GetVIPRollTranInTouchList_IdentityResult>>(() => SUNMD_GetVIPRollTranInTouchList_Identity(pRt.pTranNo).ToList());
                    var Task5 = new Task<List<SUNMD_GetVIPRollTranInTouchList_StaffResult>>(() => SUNMD_GetVIPRollTranInTouchList_Staff(pRt.pTranNo).ToList());
                    var Task6 = new Task<List<SUNMD_GetVIPRollTranInTouchListResult>>(() => SUNMD_GetVIPRollTranInTouchList(pRt.pTranNo).ToList());


                    Task1.Start();
                    Task2.Start();
                    Task3.Start();
                    Task4.Start();
                    Task5.Start();
                    Task6.Start();


                    Task.WaitAll(Task1, Task2, Task3, Task4, Task5, Task6);

                    List<SUNMD_GetVIPLiveOnSiteRollTranListResult> _lst = Task1.Result;
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_LabelResult> _lst_Label = Task2.Result;
                    List<SUNMD_GetVIPLiveOnSiteRollTranList_AgentFollowResult> _lst_Follow = Task3.Result;
                    List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> _lst_Identity = Task4.Result;
                    List<SUNMD_GetVIPRollTranInTouchList_StaffResult> _lst_Staff = Task5.Result;
                    List<SUNMD_GetVIPRollTranInTouchListResult> _lst_Touch = Task6.Result;


                    foreach (var item in _lst) {
                        _Model.Add(new GetVIPRollTranInTouchListModel {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCodeDisplay = item.wAgentCode_Display,
                            wAgentCName = item.wAgentCName,
                            wAgentLevel = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key == item.wAccountType).Select(x => x.Title).FirstOrDefault(),
                            wAgentType = Share.Global.OptionLst.AgentIdentityDtlLst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault(),
                            wCompCName = item.wCompCName,
                            wCompNo = item.wCompNo ?? 0,
                            wCurrCode = item.wCurrCode,
                            wCurDateTime = item.wCurDateTime,
                            wInDateTime = item.wInDateTime.Value,
                            wNickName = item.wNickName,
                            wOutDateTime = item.wOutDateTime,
                            wRolling = item.wTotalRolling ?? 0,
                            wRollingKey = item.wRollingKey ?? 0,
                            wTranNo = item.wTranNo,
                            wWinLoss = item.wWinLoss ?? 0,
                            wInTouchStatus = item.wInTouchStatus,
                            wInTouchStatusDesc = item.wInTouchStatusDesc,
                            wAgentIdLst = GetVIPLiveOnSiteRollTranList_Label(_lst_Label, item.wAgentCodeIn),
                            wAgentFollowLst = GetVIPLiveOnSiteRollTranList_AgentFollow(_lst_Follow, item.wAgentCodeIn),
                            wInTouchLst = GetVIPRollTranInTouchListModel_TouchLst(_lst_Touch, _lst_Identity, _lst_Staff)

                        });

                    }

                    _rp.wLst = _Model;

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";
                }

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        private List<GetVIPRollTranInTouchListModel_TouchLst> GetVIPRollTranInTouchListModel_TouchLst(List<SUNMD_GetVIPRollTranInTouchListResult> p_lst_Touch,
            List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> p_lst_Identity, List<SUNMD_GetVIPRollTranInTouchList_StaffResult> p_lst_Staff) {

            List<GetVIPRollTranInTouchListModel_TouchLst> _Model = new List<GetVIPRollTranInTouchListModel_TouchLst>();

            foreach (var item in p_lst_Touch) {
                _Model.Add(new Models.GetVIPRollTranInTouchListModel_TouchLst {
                    RowId = item.RowID,
                    wRemark = item.wRemark,
                    wStatus = item.wStatus,
                    wStatusName = item.wStatusName,
                    wUpdDatetime = item.wUpdDt,
                    wUpdUsrCName = item.wUpdCName,
                    wUpdUsrEmpNo = item.wUpdUsrId,
                    wUpdUsrId = item.wUpdBy,
                    wUpdUsrEName = item.wUpdName,
                    wInTouchAgentIdentityLst = GetVIPRollTranInTouchListModel_InTouchAgentIdentityLst(item.RowID, p_lst_Identity),
                    wStaffLst = GetVIPRollTranInTouchListModel_InTouchAgentIdentityLst(item.RowID, p_lst_Staff)

                });
            }

            return _Model;
        }

        private List<GetVIPRollTranInTouchListModel_InTouchAgentIdentityList> GetVIPRollTranInTouchListModel_InTouchAgentIdentityLst(long pRowID, List<SUNMD_GetVIPRollTranInTouchList_IdentityResult> p_lst_Identity) {
            List<GetVIPRollTranInTouchListModel_InTouchAgentIdentityList> _Model = new List<GetVIPRollTranInTouchListModel_InTouchAgentIdentityList>();

            foreach (var item in p_lst_Identity.Where(x => x.RowID == pRowID)) {
                _Model.Add(new GetVIPRollTranInTouchListModel_InTouchAgentIdentityList {
                    wInTouchAgentIdentity = item.wAuthIdentity,
                    wInTouchAgentIdentityName = item.wAuthIdentity == "BOSS" ? Lang.txtBoss : item.wTitle
                });
            }


            return _Model;

        }

        private List<GetVIPRollTranInTouchListModel_StaffList> GetVIPRollTranInTouchListModel_InTouchAgentIdentityLst(long pRowID, List<SUNMD_GetVIPRollTranInTouchList_StaffResult> p_lst_Staff) {
            List<GetVIPRollTranInTouchListModel_StaffList> _Model = new List<GetVIPRollTranInTouchListModel_StaffList>();

            foreach (var item in p_lst_Staff.Where(x => x.RowID == pRowID)) {
                _Model.Add(new GetVIPRollTranInTouchListModel_StaffList {
                    wUsrId = item.wUsrRID,
                    wUsrCName = item.wCName,
                    wUsrEName = item.wName,
                    wUsrEmpNo = item.wUsrId
                });
            }


            return _Model;

        }

        //2.4  GetVIPInTouchOptionSet
        [HttpPost]
        public JsonResult<GetVIPInTouchOptionSetListRp> GetVIPInTouchOptionSet() {
            var _rp = new GetVIPInTouchOptionSetListRp();

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNMD_GetVIPTouchOptionResult> _result = _dc.SUNMD_GetVIPTouchOption().ToList();
                    if (_result != null) {
                        _rp.wCompLst = new List<OptionLstModel>();
                        _rp.wFloorStatusLst = new List<OptionLstModel>();
                        _rp.wInTouchAgentIdentityLst = new List<OptionLstModel>();
                        _rp.wInTouchStatusLst = new List<OptionLstModel>();
                        _rp.wRegionLst = new List<GetVIPInTouchOptionSetListModel_region>();

                        _rp.wCompLst = GetTouchOption(_result, "COMP", "");
                        _rp.wFloorStatusLst = GetTouchOption(_result, "FLOOR_STATUS", "");
                        _rp.wInTouchAgentIdentityLst = GetTouchOption(_result, "ACCT_AUTHTYPE", "");
                        _rp.wInTouchStatusLst = GetTouchOption(_result, "TOUCH_STATUS", "");


                        List<GetVIPInTouchOptionSetListModel_region> _regionlst = new List<GetVIPInTouchOptionSetListModel_region>();
                        foreach (var item in _result.Where(x => x.wType == "REGION")) {
                            _regionlst.Add(new GetVIPInTouchOptionSetListModel_region {
                                wCode = item.wCode,
                                wTitle = item.wTitle,
                                wSorting = item.wSeqNo ?? 0,
                                wLocLst = GetTouchOption(_result, "LOCATION", item.wCode)

                            });
                        }

                        _rp.wRegionLst = _regionlst;
                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }


        [HttpPost]
        public JsonResult<GetVIPServicesOptionSetRp> GetVIPServicesOptionSet() {
            var _rp = new GetVIPServicesOptionSetRp();

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNMD_GetVIPTouchOptionResult> _result = _dc.SUNMD_GetVIPTouchOption().ToList();
                    if (_result != null) {
                        _rp.wCompLst = new List<OptionLstModel>();
                        _rp.wInTouchAgentIdentityLst = new List<OptionLstModel>();
                        _rp.wInTouchTypeLst = new List<OptionLstModel>();
                        _rp.wServicesCategoryLst = new List<GetVIPServicesOptionSet_servicesCategory>();
                        _rp.wServiceRecordStatusLst = new List<OptionLstModel>();


                        _rp.wCompLst = GetTouchOption(_result, "COMP", "");
                        _rp.wInTouchAgentIdentityLst = GetTouchOption(_result, "ACCT_AUTHTYPE", "");
                        _rp.wInTouchTypeLst = GetTouchOption(_result, "TOUCH_TYPE", "");
                        _rp.wServiceRecordStatusLst = GetTouchOption(_result, "Serv_Status", "");

                        List<GetVIPServicesOptionSet_servicesCategory> _serviceslst = new List<GetVIPServicesOptionSet_servicesCategory>();
                        foreach (var item in _result.Where(x => x.wType == "Serv_Catgy")) {
                            _serviceslst.Add(new GetVIPServicesOptionSet_servicesCategory {
                                wCode = item.wCode,
                                wTitle = item.wTitle,
                                wSorting = item.wSeqNo ?? 0,
                                wSucCatLst = GetTouchOption(_result, "Serv_SubCatgy", item.wCode)

                            });
                        }

                        _rp.wServicesCategoryLst = _serviceslst;
                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        public List<OptionLstModel> GetTouchOption(List<SUNMD_GetVIPTouchOptionResult> pList, string pType, string pParentCode) {
            List<OptionLstModel> _rtn = new List<OptionLstModel>();
            foreach (var item in pList.Where(x => x.wType == pType && x.wParentCode == pParentCode)) {
                _rtn.Add(new OptionLstModel {
                    wCode = item.wCode,
                    wTitle = item.wTitle,
                    wSorting = item.wSeqNo ?? 0

                });
            }
            return _rtn;
        }


        [HttpPost]
        public JsonResult<GetVIPRealTimeWorkOptionSetRp> GetVIPRealTimeWorkOptionSet() {
            var _rp = new GetVIPRealTimeWorkOptionSetRp();

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNMD_GetVIPTouchOptionResult> _result = _dc.SUNMD_GetVIPTouchOption().ToList();
                    if (_result != null) {
                        _rp.wCompLst = new List<OptionLstModel>();
                        _rp.wLocationType = new List<OptionLstModel>();
                        _rp.wNonAgentJobTypeLst = new List<OptionLstModel>();
                        _rp.wRealTimeWorkTypeLst = new List<OptionLstModel>();
                        _rp.wBreakType = new List<OptionLstModel>();

                        _rp.wCompLst = GetTouchOption(_result, "COMP", "");
                        _rp.wLocationType = GetTouchOption(_result, "LOCATIONTYPE", "");
                        _rp.wNonAgentJobTypeLst = GetTouchOption(_result, "TOUCH_TYPE", "");
                        _rp.wRealTimeWorkTypeLst = GetTouchOption(_result, "NON_JOB_TYPE", "");
                        _rp.wBreakType = GetTouchOption(_result, "BREAK_TYPE", "");
                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        public char InTouchStatusConverter(string status) {
            Dictionary<string, char> status_dict = new Dictionary<string, char>();
            status_dict.Add("NOT_TOUCHED", 'N'); //未接觸
            status_dict.Add("TOUCHED", 'T'); //已接觸
            status_dict.Add("DONTDISTURB", 'D'); //不便打擾
            status_dict.Add("LEFT", 'L'); //已離場

            if (status_dict.ContainsKey(status)) {
                return status_dict[status];
            } else return ' ';
        }

        //2.1 setVIPRollTranInTouchRecord 新建/修改在場接觸記錄
        [HttpPost]
        public JsonResult<setVIPRollTranInTouchRecordRp> setVIPRollTranInTouchRecord([FromBody]setVIPRollTranInTouchRecordRt pRt) {
            setVIPRollTranInTouchRecordRp _rp = new setVIPRollTranInTouchRecordRp();
            _rp.wResult = new ResultDataModel();

            XElement pXML = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";


            if (pRt.pLatitude == 0 || pRt.pLongitude == 0 || pRt.pPublicIP == null || pRt.pRollTranNo == 0 || pRt.pRecordDatetime == DateTime.MinValue ||
                pRt.pInTouchAgentIdentityList == null || pRt.pRemark == null || pRt.pStatus == null || pRt.pStaffList == null || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            int compNo = pRt.pCompNo;

            if (compNo == 0) {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    GetCompNoByPublicIPLatLongResult CompNoResult = _dc.GetCompNoByPublicIPLatLong(pRt.pPublicIP, pRt.pLatitude, pRt.pLongitude).FirstOrDefault();
                    compNo = CompNoResult.wCompNo.GetValueOrDefault(); ;
                }
            }

            GetVIPRollTranInTouchResult InTouchData = new GetVIPRollTranInTouchResult() {
                RowID = pRt.pRowID ?? 0,
                wLatitude = pRt.pLatitude,
                wLongitude = pRt.pLongitude,
                wPublicIP = pRt.pPublicIP,
                wRollTranNo = pRt.pRollTranNo.ToString(),
                // wSeq = pRt.seq
                wRecordDatetime = pRt.pRecordDatetime,
                wCurDateTime = DateTime.Now,
                wRemark = pRt.pRemark,
                wStatus = InTouchStatusConverter(pRt.pStatus),
                wUpdDt = pRt.pRecordDatetime,
                wUpdBy = pRt.pUpdUsrId,
                wCompNo = compNo,
                wIsAPI = 'Y'
            };

            if (pRt.pRowID != null) InsertUpdate_Mode = 'U';

            //handle agent list
            List<GetVIPInTouchAgentIdentityResult> AgentLst = new List<GetVIPInTouchAgentIdentityResult>();
            foreach (InTouchAgentIdentityDataModel agent in pRt.pInTouchAgentIdentityList) {
                GetVIPInTouchAgentIdentityResult AgentData = new GetVIPInTouchAgentIdentityResult() {
                    RowID = 0, //can be ignore
                    wTableRid = 0, //can be ignore
                    wTableName = "eVIPRollTranInTouch",
                    wAuthIdentity = agent.pInTouchAgentIdentity
                };
                AgentLst.Add(AgentData);
            }

            if (AgentLst.Count == 0) {
                GetVIPInTouchAgentIdentityResult AgentData = new GetVIPInTouchAgentIdentityResult() {
                    RowID = -1, //can be ignore
                    wTableRid = 0, //can be ignore
                    wTableName = "eVIPRollTranInTouch",
                    wAuthIdentity = ""
                };
                AgentLst.Add(AgentData);
            }

            //handle staff lst
            List<GetVIPServiceStaffResult> StaffLst = new List<GetVIPServiceStaffResult>();
            foreach (StaffLstDataModel Staff in pRt.pStaffList) {
                GetVIPServiceStaffResult StaffData = new GetVIPServiceStaffResult() {
                    RowID = 0, //can be ignore
                    wTableRid = 0, //can be ignore
                    wTableName = "eVIPRollTranInTouch",
                    wUsrRID = Staff.wUsrID
                };
                StaffLst.Add(StaffData);
            }

            if (StaffLst.Count == 0) {
                GetVIPServiceStaffResult StaffData = new GetVIPServiceStaffResult() {
                    RowID = -1,
                    wTableRid = 0,
                    wTableName = "eVIPRollTranInTouch",
                    wUsrRID = 0
                };
                StaffLst.Add(StaffData);
            }


            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<GetVIPRollTranInTouchResult> InTouchLst = new List<GetVIPRollTranInTouchResult>();
                    InTouchLst.Add(InTouchData);

                    _pXMLStr = Transform.ToXML(InTouchLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(AgentLst).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(StaffLst).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    SUNVIP_SetVIPRollTranInTouchRecordResult result = _dc.SUNVIP_SetVIPRollTranInTouchRecord(pXML, pAgentXML, pStaffXML, compNo, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                    if (errorCode != 0) throw new Exception(errorMsg);
                    _rp.wResult.wRowid = result.RowID.GetValueOrDefault();
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        #region 服務項目記錄
        public char ServiceStatusConverter(string status) {
            Dictionary<string, char> status_dict = new Dictionary<string, char>();
            status_dict.Add("PROCESS", 'P'); //處理中
            status_dict.Add("COMPLETE", 'C'); //已完成
            status_dict.Add("CANCEL", 'D'); //已取消

            if (status_dict.ContainsKey(status)) {
                return status_dict[status];
            } else return ' ';
        }
        //2.2 setVIPServiceRecord 新增/修改服務項目記錄
        [HttpPost]
        public JsonResult<setVIPServiceRecordRp> setVIPServiceRecord([FromBody]setVIPServiceRecordRt pRt) {
            setVIPServiceRecordRp _rp = new setVIPServiceRecordRp();
            _rp.wResult = new ResultDataModel();

            XElement pXML = null;
            XElement pXML_Dtl = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";

            if (pRt.pLatitude == 0 || pRt.pLongitude == 0 || pRt.pPublicIP == null || pRt.pRecordDatetime == DateTime.MinValue ||
                pRt.pAgentCodeIn == 0 || pRt.pInTouchAgentIdentityList == null ||
                pRt.pInTouchType == null || pRt.pServicesCategory == null || pRt.pServicesSubCategory == null || pRt.pCompNo == 0 ||
                pRt.pRemark == null || pRt.pStatus == null || pRt.pStaffList == null || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            int compNo = pRt.pCompNo ?? 0;

            if (compNo == 0) {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    GetCompNoByPublicIPLatLongResult CompNoResult = _dc.GetCompNoByPublicIPLatLong(pRt.pPublicIP, pRt.pLatitude, pRt.pLongitude).FirstOrDefault();
                    compNo = CompNoResult.wCompNo.GetValueOrDefault(); ;
                }
            }

            GetVIPServiceResult VIPServiceData = new GetVIPServiceResult() {
                RowID = pRt.pRowID ?? 0,
                wCompNo = compNo,
                wLatitude = pRt.pLatitude,
                wLongitude = pRt.pLongitude,
                wPublicIP = pRt.pPublicIP,
                wAgentCodeIn = pRt.pAgentCodeIn.ToString(),
                wInTouchType = pRt.pInTouchType,
                wServiceCategory = pRt.pServicesCategory,
                wServiceSubCategory = pRt.pServicesSubCategory,
                wRollTranNo = pRt.pRollTranNo == 0 ? "" : pRt.pRollTranNo.ToString(),
                wCurDateTime = DateTime.Now,
                //  wRemark = pRt.pRemark,
                //  wStatus = ServiceStatusConverter(pRt.pStatus),
                wRecordDatetime = pRt.pRecordDatetime,
                wUpdDt = DateTime.Now,
                wUpdBy = pRt.pUpdUsrId,
                wIsCrossborder = pRt.pIsCrossborder,
                wIsAPI = 'Y',
                wUsrRid = pRt.pUpdUsrId,
                wStatus = 'A' //not necessary
            };

            GetVIPServiceDtlResult VIPServiceDtlData = new GetVIPServiceDtlResult() {
                RowID = 0,
                wVIPServiceRid = pRt.pRowID ?? 0,
                wStatus = ServiceStatusConverter(pRt.pStatus),
                wRemark = pRt.pRemark,
                wUpdBy = pRt.pUpdUsrId,
                wAuditLog = ""
            };


            if (pRt.pRowID != null) InsertUpdate_Mode = 'U';

            //handle agent list
            List<GetVIPInTouchAgentIdentityResult> AgentLst = new List<GetVIPInTouchAgentIdentityResult>();
            foreach (InTouchAgentIdentityDataModel agent in pRt.pInTouchAgentIdentityList) {
                GetVIPInTouchAgentIdentityResult AgentData = new GetVIPInTouchAgentIdentityResult() {
                    RowID = 0, //can be ignore
                    wTableRid = 0, //can be ignore
                    wTableName = "eVIPService",
                    wAuthIdentity = agent.pInTouchAgentIdentity
                };
                AgentLst.Add(AgentData);
            }

            if (AgentLst.Count == 0) {
                //dummy record for removing existing data
                GetVIPInTouchAgentIdentityResult AgentData = new GetVIPInTouchAgentIdentityResult() {
                    RowID = -1,
                    wTableRid = 0,
                    wTableName = "eVIPService",
                    wAuthIdentity = ""
                };
                AgentLst.Add(AgentData);
            }

            //handle staff list
            List<GetVIPServiceStaffResult> StaffLst = new List<GetVIPServiceStaffResult>();
            foreach (StaffLstDataModel Staff in pRt.pStaffList) {
                GetVIPServiceStaffResult StaffData = new GetVIPServiceStaffResult() {
                    RowID = 0, //can be ignore
                    wTableRid = 0, //can be ignore
                    wTableName = "eVIPService",
                    wUsrRID = Staff.wUsrID
                };
                StaffLst.Add(StaffData);
            }

            if (StaffLst.Count == 0) {
                //dummy record for removing existing data
                GetVIPServiceStaffResult StaffData = new GetVIPServiceStaffResult() {
                    RowID = -1,
                    wTableRid = 0,
                    wTableName = "eVIPService",
                    wUsrRID = 0
                };
                StaffLst.Add(StaffData);
            }

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    List<GetVIPServiceResult> VIPServiceLst = new List<GetVIPServiceResult>();
                    VIPServiceLst.Add(VIPServiceData);

                    _pXMLStr = Transform.ToXML(VIPServiceLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    List<GetVIPServiceDtlResult> VIPServiceDtlLst = new List<GetVIPServiceDtlResult>();
                    VIPServiceDtlLst.Add(VIPServiceDtlData);
                    _pXMLStr = Transform.ToXML(VIPServiceDtlLst).InnerXml;
                    pXML_Dtl = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(AgentLst).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(StaffLst).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    SUNVIP_SetVIPServiceRecordResult result = _dc.SUNVIP_SetVIPServiceRecord(pXML, pXML_Dtl,
                        pAgentXML, pStaffXML, compNo, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    if (errorCode != 0) throw new Exception(errorMsg);
                    _rp.wResult.wRowid = result.RowID.GetValueOrDefault();
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);

        }

        // 2.3 getVIPServiceRecordList 服務項目紀錄 List View : (by User 只出現過去30天的相關記錄 byRowId = 單一記錄) (POST, GET API, Name : getVIPServiceRecordList)
        [HttpPost]
        public JsonResult<GetVIPServiceRecordByUsrRp> getVIPServiceRecordList([FromBody]GetVIPServiceRecordByUsrRt pRt) {
            var _rp = new GetVIPServiceRecordByUsrRp();
            List<GetVIPServiceRecordByUsr_Detail> GetVIPServiceRecordByUsr_Detail_Lst = new List<GetVIPServiceRecordByUsr_Detail>();

            const string input_type_User = "USER";
            const string input_type_RowID = "ROWID";

            //input validation
            if (pRt.pType == input_type_User) {
                if (pRt.pUsrID == null) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                    return Json(_rp);
                }
            } else if (pRt.pType == input_type_RowID) {
                if (pRt.pRowID == null) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                    return Json(_rp);
                }
            } else {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_Wrong_Type;
                return Json(_rp);
            }


            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNVIP_GetVIPServiceRecordListResult> VIPServiceLst = _dc.SUNVIP_GetVIPServiceRecordList(pRt.pType, pRt.pUsrID, pRt.pRowID).ToList();
                    List<GetVIPServiceRecordByUsr_Detail> ServiceRecord = new List<GetVIPServiceRecordByUsr_Detail>();

                    foreach (SUNVIP_GetVIPServiceRecordListResult VIPService in VIPServiceLst) {
                        //handle agent identity
                        List<GetVIPInTouchAgentIdentityResult> AgentIdentityLst = _dc.GetVIPInTouchAgentIdentity(0, VIPService.RowID, "eVIPService").ToList();
                        List<InTouchAgentIdentityListModel> AgentIdentityList_Model = new List<InTouchAgentIdentityListModel>();
                        foreach (GetVIPInTouchAgentIdentityResult AgentIdentity in AgentIdentityLst) {
                            InTouchAgentIdentityListModel Agent = new InTouchAgentIdentityListModel() {
                                pInTouchAgentIdentity = AgentIdentity.wAuthIdentity,
                                pInTouchAgentIdentityName = AgentIdentity.wAuthIdentityCode
                            };
                            AgentIdentityList_Model.Add(Agent);
                        }

                        //handle staff lst
                        List<GetVIPServiceStaffResult> StaffLst = _dc.GetVIPServiceStaff(0, VIPService.RowID, "eVIPService").ToList();
                        List<StaffLstDetailDataModel> StaffList_Model = new List<StaffLstDetailDataModel>();
                        foreach (GetVIPServiceStaffResult staffData in StaffLst) {
                            StaffLstDetailDataModel staff = new StaffLstDetailDataModel() {
                                wUsrID = staffData.wUsrRID,
                                wUsrCName = staffData.wCName,
                                wUsrEName = staffData.wEName,
                                wUsrEmpNo = staffData.wUsrId
                            };
                            StaffList_Model.Add(staff);
                        }

                        //handle Audit Log
                        List<GetVIPServiceDtlResult> AuditLogLst = _dc.GetVIPServiceDtl(0, VIPService.RowID, null).ToList();
                        List<AuditLogDataModel> AuditLog_Model = new List<AuditLogDataModel>();
                        foreach (GetVIPServiceDtlResult AuditLogdata in AuditLogLst) {
                            string remark = "";

                            if (AuditLogdata.wAuditLog.Equals("更新狀態", StringComparison.InvariantCulture)) {
                                remark = AuditLogdata.wAuditLog + " | " + AuditLogdata.wStatusCName;
                            } else if (AuditLogdata.wAuditLog.Equals("新增服務項目記錄", StringComparison.InvariantCulture)) {
                                remark = AuditLogdata.wAuditLog;
                            } else if (AuditLogdata.wAuditLog.Equals("修改服務內容", StringComparison.InvariantCulture)) {
                                remark = AuditLogdata.wAuditLog;
                            }

                            AuditLogDataModel auditLog = new AuditLogDataModel() {
                                wRemark = remark,
                                wUpdateUsrId = AuditLogdata.wUpdBy.GetValueOrDefault(),
                                wUpdateUsrCName = AuditLogdata.wUpdByCName,
                                wUpdateUsrEName = AuditLogdata.wUpdByEName,
                                wUpdateDatetime = AuditLogdata.wUpdDt.GetValueOrDefault(),
                                wUpdateUsrEmpNo = AuditLogdata.wUsrId
                            };
                            AuditLog_Model.Add(auditLog);
                        }


                        GetVIPServiceRecordByUsr_Detail data = new GetVIPServiceRecordByUsr_Detail() {
                            pRowID = VIPService.RowID,
                            pRecordDatetime = VIPService.wRecordDatetime.GetValueOrDefault(),
                            pAgentCodeIn = VIPService.wAgentCodeIn,
                            pAgentCodeDisplay = VIPService.wAgentCode_Display,
                            pName = VIPService.wCName,
                            pNickName = VIPService.wNickName,
                            pInTouchAgentIdentityList = AgentIdentityList_Model,
                            pInTouchType = VIPService.wInTouchType,
                            pInTouchTypeName = VIPService.wInTouchTypeName,
                            pServicesCategory = VIPService.wServiceCategory,
                            pServicesCategoryName = VIPService.wServiceCategoryName,
                            pServicesSubCategory = VIPService.wServiceSubCategory,
                            pServicesSubCategoryName = VIPService.wServiceSubCategoryName,
                            pCompNo = VIPService.wCompNo ?? 0,
                            pXBR = VIPService.wIsCrossborder.GetValueOrDefault(),
                            pCompName = VIPService.wCompNName,
                            pRemark = VIPService.wRemark,
                            pStatus = VIPService.wStatusEName,
                            pStatusName = VIPService.wStatusCName,
                            pStaffList = StaffList_Model,
                            pAuditLogLst = AuditLog_Model,
                            pRollTranNo = VIPService.wRollTranNo,
                            pUpdUsrId = VIPService.wUpdUsrId ?? 0,
                            pUpdUsrEmpNo = VIPService.wUpdUsrEmpNo,
                            pUpdUsrCName = VIPService.wUpdUsrCName,
                            pUpdUsrEName = VIPService.wUpdUsrEName
                        };
                        ServiceRecord.Add(data);
                    }
                    _rp.GetVIPServiceRecordByUsr_Detail = ServiceRecord;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
                return Json(_rp);
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        #endregion

        #region 實時工作匯報
        // 3.1 setVIPRealTimeWorkRecord 新增/修改實時工作匯報記錄 : (POST, SET API, Name : setVIPRealTimeWorkRecord) /*create/edit services record*/
        [HttpPost]
        public JsonResult<setVIPRealTimeWorkRecordRp> setVIPRealTimeWorkRecord([FromBody]setVIPRealTimeWorkRecordRt pRt) {
            setVIPRealTimeWorkRecordRp _rp = new setVIPRealTimeWorkRecordRp();
            _rp.wResult = new ResultDataModel();
            XElement pXML = null;
            XElement pXML_Dtl = null;
            XElement pXML_Staff = null;
            XElement pXML_Agent = null;

            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";

            //input validation
            if (pRt.pLatitude == 0 || pRt.pLongitude == 0 || string.IsNullOrEmpty(pRt.pPublicIP) || pRt.pRecordDatetime == DateTime.MinValue
                || string.IsNullOrEmpty(pRt.pType) || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }


            if (pRt.pRowID != null) InsertUpdate_Mode = 'U';
            GetVIPRealTimeWorkResult realTimeWorkResult = new GetVIPRealTimeWorkResult() {
                RowID = pRt.pRowID ?? 0,
                wLatitude = pRt.pLatitude,
                wLongitude = pRt.pLongitude,
                wPublicIP = pRt.pPublicIP,
                // wType = pRt.pType,
                wCurDateTime = DateTime.Now,
                wUpdDt = DateTime.Now,
                wUpdBy = pRt.pUpdUsrId,
                //wRecordDatetime = pRt.pRecordDatetime,
                wIsAPI = 'Y',
                wUsrRid = pRt.pUpdUsrId
            };


            List<GetVIPServiceStaffResult> ServiceStaffResult = new List<GetVIPServiceStaffResult>();
            foreach (StaffLst staff in pRt.pStaffLst) {
                GetVIPServiceStaffResult staffData = new GetVIPServiceStaffResult() {
                    RowID = 0,
                    wTableRid = pRt.pRowID ?? 0,
                    wTableName = "eVIPRealTimeWork",
                    wUsrRID = staff.wUsrID
                };
                ServiceStaffResult.Add(staffData);
            }

            //agent list
            List<GetVIPServiceAgentListResult> ServiceAgentResult = new List<GetVIPServiceAgentListResult>();


            GetVIPRealTimeWorkDtlResult realTimeWorkDtl = new GetVIPRealTimeWorkDtlResult();
            realTimeWorkDtl.wVIPRealTimeWorkRid = pRt.pRowID ?? 0;
            realTimeWorkDtl.wType = pRt.pType;
            realTimeWorkDtl.wRecordDatetime = pRt.pRecordDatetime;

            switch (pRt.pType) {
                case "BREAK":
                    if (pRt.pBreak == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wWorkType = pRt.pBreak.pType;
                    realTimeWorkDtl.wRemark = pRt.pBreak.pRemark;
                    break;
                case "ATTENDANCE":
                    if (pRt.pAttendance == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wCompNo = pRt.pAttendance.pCompNo;
                    realTimeWorkDtl.wRemark = pRt.pAttendance.pRemark;
                    break;
                case "MOVE":
                    if (pRt.pMove == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wLocationType = pRt.pMove.pLocationType;
                    realTimeWorkDtl.wLocationCompNo = pRt.pMove.pLocationCompNo;
                    realTimeWorkDtl.wLocationName = pRt.pMove.pLocationName;
                    realTimeWorkDtl.wToLocationType = pRt.pMove.pToLocationType;
                    realTimeWorkDtl.wToLocationCompNo = pRt.pMove.pToLocationCompNo;
                    realTimeWorkDtl.wToLocationName = pRt.pMove.pToLocationName;
                    realTimeWorkDtl.wRemark = pRt.pMove.pRemark;
                    break;
                case "NONAGENTJOB":
                    if (pRt.pNonAgentJob == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wLocationType = pRt.pNonAgentJob.pLocationType;
                    realTimeWorkDtl.wLocationCompNo = pRt.pNonAgentJob.pLocationCompNo;
                    realTimeWorkDtl.wLocationName = pRt.pNonAgentJob.pLocationName;
                    realTimeWorkDtl.wWorkType = pRt.pNonAgentJob.pType;
                    realTimeWorkDtl.wRemark = pRt.pNonAgentJob.pRemark;
                    break;
                case "MEET":
                    if (pRt.pMeet == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wAgentCodeIn = pRt.pMeet.pAgentCodeIn;
                    realTimeWorkDtl.wRemark = pRt.pMeet.pRemark;
                    if (!string.IsNullOrEmpty(pRt.pMeet.pAgentCodeIn)) {
                        GetVIPServiceAgentListResult AgentData = new GetVIPServiceAgentListResult() {
                            RowID = 0,
                            wTableRid = pRt.pRowID ?? 0,
                            wTableName = "eVIPRealTimeWorkDtl",
                            wAgentCodeIn = pRt.pMeet.pAgentCodeIn
                        };
                        ServiceAgentResult.Add(AgentData);
                    }
                    break;
                case "OTHER":
                    if (pRt.pOther == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wRemark = pRt.pOther.pRemark;
                    break;
                case "24HR":
                    if (pRt.pTwentyFourHr == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wAgentCodeIn = pRt.pTwentyFourHr.pAgentCodeIn;
                    realTimeWorkDtl.wRemark = pRt.pTwentyFourHr.pRemark;
                    if (!string.IsNullOrEmpty(pRt.pTwentyFourHr.pAgentCodeIn)) {
                        GetVIPServiceAgentListResult AgentData = new GetVIPServiceAgentListResult() {
                            RowID = 0,
                            wTableRid = pRt.pRowID ?? 0,
                            wTableName = "eVIPRealTimeWorkDtl",
                            wAgentCodeIn = pRt.pTwentyFourHr.pAgentCodeIn
                        };
                        ServiceAgentResult.Add(AgentData);
                    }
                    break;
                case "ONSITE":
                    if (pRt.pOnsite == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                        return Json(_rp);
                    }
                    realTimeWorkDtl.wCompNo = pRt.pOnsite.pCompNo;
                    realTimeWorkDtl.wRemark = pRt.pOnsite.pRemark;
                    break;
            }

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    List<GetVIPRealTimeWorkResult> RealTimeWorkLst = new List<GetVIPRealTimeWorkResult>();
                    RealTimeWorkLst.Add(realTimeWorkResult);
                    _pXMLStr = Transform.ToXML(RealTimeWorkLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    List<GetVIPRealTimeWorkDtlResult> RealTimeWorkDtl_Lst = new List<GetVIPRealTimeWorkDtlResult>();
                    RealTimeWorkDtl_Lst.Add(realTimeWorkDtl);
                    _pXMLStr = Transform.ToXML(RealTimeWorkDtl_Lst).InnerXml;
                    pXML_Dtl = XElement.Parse(_pXMLStr);

                    //dummy record
                    if (ServiceStaffResult.Count == 0) {
                        ServiceStaffResult.Add(new GetVIPServiceStaffResult {
                            RowID = -1,
                            wTableRid = pRt.pRowID ?? 0,
                            wTableName = "eVIPRealTimeWork",
                            wUsrRID = 0
                        });
                    }
                    _pXMLStr = Transform.ToXML(ServiceStaffResult).InnerXml;
                    pXML_Staff = XElement.Parse(_pXMLStr);

                    //dummy record
                    if (ServiceAgentResult.Count == 0) {
                        ServiceAgentResult.Add(new GetVIPServiceAgentListResult {
                            RowID = -1,
                            // wTableRid = pRt.pRowID ?? 0,
                            wTableRid = 0, //< ---TableRid = Dtl Row ID, which cannot found in this method, therefore, SP will update the tableRID value.
                            wTableName = "eVIPRealTimeWorkDtl",
                            wAgentCodeIn = ""
                        });
                    }
                    _pXMLStr = Transform.ToXML(ServiceAgentResult).InnerXml;
                    pXML_Agent = XElement.Parse(_pXMLStr);

                    SUNVIP_SetVIPRealTimeWorkRecordResult result = _dc.SUNVIP_SetVIPRealTimeWorkRecord(pXML, pXML_Dtl, pXML_Staff, pXML_Agent, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();


                    if (errorCode != 0) throw new Exception(errorMsg);
                    _rp.wResult.wRowid = result.RowID.GetValueOrDefault();

                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        //3.2 實時工作匯報 List View : (by User 只出現最近48小時的相關記錄 byRowId = 單一記錄)  (POST, GET API, Name : getVIPRealTimeWorkRecordList) 
        [HttpPost]
        public JsonResult<getVIPRealTimeWorkRecordListRp> getVIPRealTimeWorkRecordList([FromBody]getVIPRealTimeWorkRecordListRt pRt) {
            getVIPRealTimeWorkRecordListRp _rp = new getVIPRealTimeWorkRecordListRp();
            List<VIPRealTimeWorkRecordListResultDataModel> result = new List<VIPRealTimeWorkRecordListResultDataModel>();

            //input validation
            const string input_type_User = "USER";
            const string input_type_RowID = "ROWID";
            if (pRt.pType == input_type_User) {
                if (pRt.pUsrID == null) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                    return Json(_rp);
                }
            } else if (pRt.pType == input_type_RowID) {
                if (pRt.pRowID == null) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                    return Json(_rp);
                }
            } else {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_Wrong_Type;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNVIP_GetVIPRealTimeWorkRecordListResult> WorkRecordLst = _dc.SUNVIP_GetVIPRealTimeWorkRecordList(pRt.pType, pRt.pUsrID, pRt.pRowID).ToList();

                    foreach (SUNVIP_GetVIPRealTimeWorkRecordListResult WorkRecord in WorkRecordLst) {
                        //handle staff lst
                        List<GetVIPServiceStaffResult> StaffLst = _dc.GetVIPServiceStaff(0, WorkRecord.RowID, "eVIPRealTimeWork").ToList();
                        List<StaffLstDetailDataModel> StaffList_Model = new List<StaffLstDetailDataModel>();
                        foreach (GetVIPServiceStaffResult staffData in StaffLst) {
                            StaffLstDetailDataModel staff = new StaffLstDetailDataModel() {
                                wUsrID = staffData.wUsrRID,
                                wUsrCName = staffData.wCName,
                                wUsrEName = staffData.wEName
                            };
                            StaffList_Model.Add(staff);
                        }

                        VIPRealTimeWorkRecordListResultDataModel data = new VIPRealTimeWorkRecordListResultDataModel() {
                            wRecordDatetime = WorkRecord.wRecordDatetime,
                            wRowID = WorkRecord.RowID,
                            wType = WorkRecord.wType,
                            wTypeName = WorkRecord.wTypeCName,
                            wStaffLst = StaffList_Model,
                            wUpdUsrId = WorkRecord.wUpdUsrId,
                            wUpdUsrEmpNo = WorkRecord.wUpdUsrEmpNo,
                            wUpdUsrCName = WorkRecord.wUpdUsrCName,
                            wUpdUsrEName = WorkRecord.wUpdUsrEName

                        };

                        switch (WorkRecord.wType) {
                            case "BREAK":
                                data.wBreak = new Break();
                                data.wBreak.pType = WorkRecord.wWorkType;
                                data.wBreak.pTypeName = WorkRecord.wWorkTypeCName;
                                data.wBreak.pRemark = WorkRecord.wRemark;
                                break;
                            case "ATTENDANCE":
                                data.wAttendance = new Attendance();
                                data.wAttendance.pCompNo = WorkRecord.wCompNo;
                                data.wAttendance.pCompCName = WorkRecord.wCompCName;
                                data.wAttendance.pRemark = WorkRecord.wRemark;
                                break;
                            case "MOVE":
                                data.wMove = new Move();
                                data.wMove.pLocationType = WorkRecord.wLocationType;
                                data.wMove.pLocationCompNo = WorkRecord.wLocationCompNo;
                                data.wMove.pLocationName = WorkRecord.wLocationName;
                                data.wMove.pToLocationType = WorkRecord.wToLocationType;
                                data.wMove.pToLocationCompNo = WorkRecord.wToLocationCompNo;
                                data.wMove.pToLocationName = WorkRecord.wToLocationName;
                                data.wMove.pRemark = WorkRecord.wRemark;
                                break;
                            case "NONAGENTJOB":
                                data.wNonAgentJob = new NonAgentJob();
                                data.wNonAgentJob.pLocationType = WorkRecord.wLocationType;
                                data.wNonAgentJob.pLocationCompNo = WorkRecord.wLocationCompNo;
                                data.wNonAgentJob.pLocationName = WorkRecord.wLocationName;
                                data.wNonAgentJob.pType = WorkRecord.wWorkType;
                                data.wNonAgentJob.pTypeName = WorkRecord.wWorkTypeCName;
                                data.wNonAgentJob.pRemark = WorkRecord.wRemark;
                                break;
                            case "MEET":
                                data.wMeet = new Meet();
                                data.wMeet.pAgentCodeIn = WorkRecord.wAgentCodeIn;
                                data.wMeet.pAgentCodeDisplay = WorkRecord.wAgentCode_Display;
                                data.wMeet.pName = WorkRecord.wAgentCName;
                                data.wMeet.pNickName = WorkRecord.wAgentNickName;
                                data.wMeet.pRemark = WorkRecord.wRemark;
                                break;
                            case "OTHER":
                                data.wOther = new Other();
                                data.wOther.pRemark = WorkRecord.wRemark;
                                break;
                            case "24HR":
                                data.wTwentyFourHr = new TwentyFourHr();
                                data.wTwentyFourHr.pAgentCodeIn = WorkRecord.wAgentCodeIn;
                                data.wTwentyFourHr.pAgentCodeDisplay = WorkRecord.wAgentCode_Display;
                                data.wTwentyFourHr.pName = WorkRecord.wAgentCName;
                                data.wTwentyFourHr.pNickName = WorkRecord.wAgentNickName;
                                data.wTwentyFourHr.pRemark = WorkRecord.wRemark;
                                break;
                            case "ONSITE":
                                data.wOnsite = new Onsite();
                                data.wOnsite.pCompNo = WorkRecord.wCompNo;
                                data.wOnsite.pCompCName = WorkRecord.wCompCName;
                                data.wOnsite.pRemark = WorkRecord.wRemark;
                                break;
                        }
                        result.Add(data);
                    }
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
                _rp.wResult = result;
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }
        #endregion

        #region 場館客人分報介面
        //4.1 主檢視目前跟user 相關的介面各場館客人分報介面 :   (POST, GET API, Name : getVIPLiveCompStageList)
        [HttpPost]
        public JsonResult<getVIPLiveCompStageListRp> getVIPLiveCompStageList([FromBody]getVIPLiveCompStageListRt pRt) {
            getVIPLiveCompStageListRp _rp = new getVIPLiveCompStageListRp();
            List<VIPLiveCompStageDataModel> resultLst = new List<VIPLiveCompStageDataModel>();

            //input validation
            if (pRt == null || pRt.pUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = MsgLang.err_InputFieldValue_Missing;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    List<SUNVIP_GetVIPLiveCompStageListResult> LiveCompStageLst = _dc.SUNVIP_GetVIPLiveCompStageList(pRt.pUsrId).ToList();
                    List<SUNVIP_GetCompOnDutyVIPStaffResult> CompOnDutyVIPStaffLst = _dc.SUNVIP_GetCompOnDutyVIPStaff().ToList();

                    foreach (SUNVIP_GetVIPLiveCompStageListResult LiveCompStage in LiveCompStageLst) {
                        List<OnDutyVipStaffDataModel> OnDutyVipStaff = new List<OnDutyVipStaffDataModel>();
                        foreach (SUNVIP_GetCompOnDutyVIPStaffResult CompOnDutyVIPStaff in CompOnDutyVIPStaffLst) {
                            if (CompOnDutyVIPStaff.wCompNo == LiveCompStage.wCompNo) {
                                OnDutyVipStaffDataModel staff = new OnDutyVipStaffDataModel() {
                                    wStaffEName = CompOnDutyVIPStaff.wStaffEName,
                                    wStatus = CompOnDutyVIPStaff.wStatus
                                };
                                OnDutyVipStaff.Add(staff);
                            }
                        }

                        VIPLiveCompStageDataModel resultData = new VIPLiveCompStageDataModel() {
                            wCompNo = LiveCompStage.wCompNo.GetValueOrDefault(),
                            wCompName = LiveCompStage.wCompCName,
                            wLocation = LiveCompStage.wLocation,
                            wLocationName = LiveCompStage.wLocationCName,
                            wRegion = LiveCompStage.wRegion,
                            wRegionName = LiveCompStage.wRegionCName,
                            wCountByPerson = LiveCompStage.wCountByPerson.GetValueOrDefault(),
                            wCountByTeam = LiveCompStage.wCountByTeam.GetValueOrDefault(),
                            OnDutyVipStaff = OnDutyVipStaff
                        };
                        resultLst.Add(resultData);
                    }
                }
                _rp.wResult = resultLst;
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }
        #endregion

        public List<SUNMD_GetVIPLiveStaffMonitorListResult> SUNMD_GetVIPLiveStaffMonitorList(long? pUsrRId) {
            List<SUNMD_GetVIPLiveStaffMonitorListResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPLiveStaffMonitorList(pUsrRId).ToList();
            }

            return result;
        }

        public List<SUNMD_GetVIPTouchOptionResult> SUNMD_GetVIPTouchOption() {
            List<SUNMD_GetVIPTouchOptionResult> result = null;

            using (SUNVIPDataContext _dc = new SUNVIPDataContext(__cs)) {
                result = _dc.SUNMD_GetVIPTouchOption().ToList();
            }

            return result;
        }

        //4.2 員工工作匯報1.13  GetVIPLiveStaffMonitorList 
        [HttpPost]
        public JsonResult<getVIPLiveStaffMonitorListRp> GetVIPLiveStaffMonitorList(getVIPLiveStaffMonitorListRt pRt) {
            getVIPLiveStaffMonitorListRp _rp = new getVIPLiveStaffMonitorListRp();
            List<VIPLiveStaffMonitorListResultDataModel> _Model = new List<VIPLiveStaffMonitorListResultDataModel>();

            bool _isValid = true;
            try {

                if (pRt != null) {

                    if (pRt.pUsrID == null) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: usrId; ";
                        _isValid = false;
                    }

                } else {

                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SUNMD_GetVIPLiveStaffMonitorListResult>>(() => SUNMD_GetVIPLiveStaffMonitorList(pRt.pUsrID ?? 0).ToList());
                    var Task2 = new Task<List<SUNMD_GetVIPTouchOptionResult>>(() => SUNMD_GetVIPTouchOption().ToList());

                    Task1.Start();
                    Task2.Start();

                    Task.WaitAll(Task1, Task2);

                    List<SUNMD_GetVIPLiveStaffMonitorListResult> _lst = Task1.Result;
                    List<SUNMD_GetVIPTouchOptionResult> _lst_Label = Task2.Result;



                    foreach (var item in _lst) {
                        VIPLiveStaffMonitorListResultDataModel _DataModel = new VIPLiveStaffMonitorListResultDataModel();

                        _DataModel.wRecordDatetime = item.wCurDateTime;
                        _DataModel.wUsrRId = item.wUsrRID;
                        _DataModel.wUsrId = item.wUsrId;
                        _DataModel.wUsrCName = item.wCName;
                        _DataModel.wUsrName = item.wName;
                        _DataModel.wIsOnDuty = item.wIsOnDuty;
                        _DataModel.wType = item.wType;
                        _DataModel.wTypeName = item.wTypeName;

                        switch (item.wType) {
                            case "BREAK":
                                _DataModel.wBreak = new Break();
                                _DataModel.wBreak.pType = item.wWorkType;
                                _DataModel.wBreak.pTypeName = _lst_Label.Where(x => x.wType == "BREAK_TYPE" && x.wCode == item.wWorkType).Select(x => x.wTitle).FirstOrDefault();
                                _DataModel.wBreak.pRemark = item.wRemark;
                                break;
                            case "ATTENDANCE":
                                _DataModel.wAttendance = new Attendance();
                                _DataModel.wAttendance.pCompNo = item.wCompNo.GetValueOrDefault();
                                _DataModel.wAttendance.pCompCName = item.wCompCName;
                                _DataModel.wAttendance.pRemark = item.wRemark;
                                break;
                            case "MOVE":
                                _DataModel.wMove = new Move();
                                _DataModel.wMove.pLocationType = item.wLocationType;
                                _DataModel.wMove.pLocationCompNo = item.wLocationCompNo.GetValueOrDefault();
                                _DataModel.wMove.pLocationName = item.wLocationName;
                                _DataModel.wMove.pToLocationType = item.wToLocationType;
                                _DataModel.wMove.pToLocationCompNo = item.wToLocationCompNo.GetValueOrDefault();
                                _DataModel.wMove.pToLocationName = item.wToLocationName;
                                _DataModel.wMove.pRemark = item.wRemark;
                                break;
                            case "NONAGENTJOB":
                                _DataModel.wNonAgentJob = new NonAgentJob();
                                _DataModel.wNonAgentJob.pLocationType = item.wLocationType;
                                _DataModel.wNonAgentJob.pLocationCompNo = item.wLocationCompNo.GetValueOrDefault();
                                _DataModel.wNonAgentJob.pLocationName = item.wToLocationName;
                                _DataModel.wNonAgentJob.pType = item.wWorkType;
                                _DataModel.wNonAgentJob.pTypeName = _lst_Label.Where(x => x.wType == "NON_JOB_TYPE" && x.wCode == item.wWorkType).Select(x => x.wTitle).FirstOrDefault();
                                _DataModel.wNonAgentJob.pRemark = item.wRemark;
                                break;
                            case "MEET":
                                _DataModel.wMeet = new Meet();
                                _DataModel.wMeet.pAgentCodeIn = item.wAgentCodeIn;
                                _DataModel.wMeet.pAgentCodeDisplay = item.wAgentCode_Display;
                                _DataModel.wMeet.pName = item.wAgentCName;
                                _DataModel.wMeet.pNickName = item.wNickName;
                                _DataModel.wMeet.pRemark = item.wRemark;
                                break;
                            case "OTHER":
                                _DataModel.wOther = new Other();
                                _DataModel.wOther.pRemark = item.wRemark;
                                break;
                            case "24HR":
                                _DataModel.wTwentyFourHr = new TwentyFourHr();
                                _DataModel.wTwentyFourHr.pAgentCodeIn = item.wAgentCodeIn;
                                _DataModel.wTwentyFourHr.pName = item.wAgentCName;
                                _DataModel.wTwentyFourHr.pAgentCodeDisplay = item.wAgentCode_Display;
                                _DataModel.wTwentyFourHr.pNickName = item.wNickName;
                                _DataModel.wTwentyFourHr.pRemark = item.wRemark;
                                break;
                            case "ONSITE":
                                _DataModel.wOnsite = new Onsite();
                                _DataModel.wOnsite.pCompNo = item.wCompNo.GetValueOrDefault();
                                _DataModel.wOnsite.pCompCName = item.wCompCName;
                                _DataModel.wOnsite.pRemark = item.wRemark;
                                break;
                        }
                        _Model.Add(_DataModel);
                    }

                    _rp.wResult = _Model;

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";
                }

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        #region 酒店房間管理
        // 5.1 酒店房間管理（取得目前相關的事件）
        [HttpGet]
        [HttpPost]
        public JsonResult<getDeptRoomRequestEventListRp> getDeptRoomRequestEventList() {
            var _rp = new getDeptRoomRequestEventListRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNCRM_GetDeptRoomEventLstResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNCRM_GetDeptRoomEventLst().ToArray();
                }

                _rp.wEventLst = _lst?.Select(item => new DeptRoomEventModel {
                    wEventRid = item.RowID,
                    wName = item.wName,
                    wCode = item.wCode,
                    wStartDate = item.wStartDate,
                    wEndDate = item.wEndDate,
                    wBookingStartDate = item.wBookingStartDate,
                    wBookingEndDate = item.wBookingEndDate
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.2 酒店房間管理（助理所負責的訂房記錄）
        [HttpPost]
        public JsonResult<getDeptRoomRequestRecordListRp> getDeptRoomRequestRecordList([FromBody]getDeptRoomRequestRecordListRt pRt) {
            var _rp = new getDeptRoomRequestRecordListRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _msg = string.Empty;
                SUNCRM_GetDeptRoomRequestLstResult[] _lst = null;
                GetDeptRoomRequestChatMessageResult[] _chatLst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNCRM_GetDeptRoomRequestLst(pRt.pEventRid, pRt.pFollowStaffRid, pRt.pDeptReqRoomRid, ref _msg).ToArray();
                }

                if (_msg != "OK") {
                    throw new Exception(_msg);
                } else {
                    var _reqSerializer = new XmlSerializer(typeof(DeptRoomReqModel));
                    var _repSerializer = new XmlSerializer(typeof(DeptRoomRepModel));
                    var _msgSerializer = new XmlSerializer(typeof(DeptRoomMsgModel));

                    var _reqLst = _lst?.Where(item => item.wType == "eDeptReqRoom").Select(item => {
                        return (DeptRoomReqModel)_reqSerializer.Deserialize(new StringReader(item.wData));
                    }).ToList();

                    var _repLst = _lst?.Where(item => item.wType == "eDeptRespRoom").Select(item => {
                        return (DeptRoomRepModel)_repSerializer.Deserialize(new StringReader(item.wData));
                    }).ToList();

                    if (_reqLst?.Count > 0) {
                        using (var _dc = new SUNVIPDataContext(__cs_IM_API)) {
                            var _xml = $"<DataSet>{string.Join("", _reqLst.Select(item => new { item.RowID, item.wRequestNo }).Distinct().Select(item => $"<Record RowID=\"{item.RowID}\" wRequestNo=\"{item.wRequestNo}\"/>"))}</DataSet>";
                            _chatLst = _dc.GetDeptRoomRequestChatMessage(XElement.Parse(_xml)).ToArray();
                        }
                    }

                    var _msgLst = _chatLst?.Where(item => item.wType == "eChat").Select(item => {
                        return (DeptRoomMsgModel)_msgSerializer.Deserialize(new StringReader(item.wData));
                    }).ToList();

                    if (_msgLst?.Count > 0) {
                        using (var _dc = new SUNVIPDataContext(__cs_API)) {
                            var _xml = $"<DataSet>{string.Join("", _msgLst.Select(item => item.wSender).Distinct().Select(item => $"<Record wSender=\"{item}\"/>"))}</DataSet>";
                            var _usrLst = _dc.SUNCRM_GetDeptRoomRequestChatMessageUsr(XElement.Parse(_xml)).ToArray();

                            _msgLst.ForEach(item => {
                                item.wSenderName = _usrLst?.FirstOrDefault(x => x.wSenderEmpNo == item.wSender)?.wSenderName;
                                item.wSenderEmpNo = _usrLst?.FirstOrDefault(x => x.wSenderEmpNo == item.wSender)?.wSenderEmpNo;
                                item.wSenderDept = _usrLst?.FirstOrDefault(x => x.wSenderEmpNo == item.wSender)?.wSenderDept;
                                item.wSenderDeptName = _usrLst?.FirstOrDefault(x => x.wSenderEmpNo == item.wSender)?.wSenderDeptName;
                            });
                        }
                    }

                    _reqLst?.ForEach(item => {
                        item.wDeptRoomRepLst = _repLst?.Where(x => x.wRequestNo == item.wRequestNo).ToArray();
                        item.wDeptRoomMsgLst = _msgLst?.Where(x => x.wRequestNo == item.wRequestNo).ToArray();
                    });

                    _rp.wLst = _reqLst?.ToArray();
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.3 酒店房間管理（"CS確認"/"CS更正"時, VIP and MD 助理才可以更新狀態）
        [HttpPost]
        public JsonResult<setDeptRoomResponeStatusRp> setDeptRoomResponeStatus([FromBody]setDeptRoomResponeStatusRt pRt) {
            var _rp = new setDeptRoomResponeStatusRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);

                var _xml = $"<Record wDeptRespRoomRid=\"{pRt.pDeptRespRoomRid}\" wDeptStatus=\"{pRt.pDeptStatus}\" wRemark=\"{pRt.pRemark?.Replace("<", "&lt;").Replace(">", "&gt;")}\" wUpdBy=\"{pRt.pUpdBy}\" />";

                using (var _dc = new SUNVIPDataContext(__cs)) {
                    var _result = _dc.SUNCRM_SetDeptRoomResponse(XElement.Parse(_xml), ref _errCode, ref _errMsg).FirstOrDefault();

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wSuccess = !(_errCode > 0);
                    _rp.wMessage = _errMsg;
                    _rp.wRoomRespone = !_rp.wSuccess ? null : new DeptRoomResponeModel { RowID = _result?.wDeptRespRoomRid ?? 0 };

                    if (_rp.wSuccess && _result != null && !string.IsNullOrWhiteSpace(pRt.pRemark)) {
                        var _requestNo = _result.wRequestNo;
                        var _deptCd_CRM = _result.wCRM_Dept;
                        var _userId = _result.wUsrId;
                        var _userCName = _result.wUsrName;
                        var _message = pRt.pRemark;

                        // 發IM
                        SendMessage(_requestNo, _deptCd_CRM, _userId, _userCName, _message);
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        private async void SendMessage(string requestNo, string deptCd, string userId, string userCName, string message) {
            var xmpp = XMPPChatService.GetSingleton();
            var nickname = deptCd + "_" + userId + "_" + userCName + "_sun";//加上_sun区别resource name，能够mary，sun同时在线
            var isSuccess = await xmpp.Login(userId, XMPPHelper.LoginKey);
            if (!isSuccess) {
                await XMPPHelper.CreateUser(userId, XMPPHelper.LoginKey);
                xmpp = XMPPChatService.GetSingleton();
                isSuccess = await xmpp.Login(userId, XMPPHelper.LoginKey);
            }

            if (isSuccess) {
                await xmpp.EnterRoom(nickname, XMPPHelper.RoomId_Prefix + requestNo);
                isSuccess = await xmpp.SendGroupChatMessage(message);
                xmpp.Logout();
            }

            if (isSuccess) {
                try {
                    this.SendSunPeopleIMMessage(new SendSunPeopleIMMessageRt { pRequestNo = requestNo, pSender = userId });
                } catch { }
            }
        }

        // 5.4 酒店房間管理（狀態）
        [HttpGet]
        [HttpPost]
        public JsonResult<getDeptRoomOptionSetRp> getDeptRoomOptionSet() {
            var _rp = new getDeptRoomOptionSetRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNCRM_GetDeptRoomOptionLstResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNCRM_GetDeptRoomOptionLst().ToArray();
                }

                var _fiterLst = new Func<SUNCRM_GetDeptRoomOptionLstResult[], string, DeptRoomOptionModel[]>((lst, type) => {
                    return lst.Where(item => item.wType == type).Select(item => new DeptRoomOptionModel {
                        wCode = item.wCode,
                        wTitle = item.wTitle,
                        wSeqNo = item.wSeqNo
                    }).ToArray();
                });

                if (_lst?.Length > 0) {
                    _rp.wDeptStatusLst = _fiterLst(_lst, "DeptStatus");
                    _rp.wResponeStatusLst = _fiterLst(_lst, "ResponeStatus");
                    _rp.wRequestStatusLst = _fiterLst(_lst, "RequestStatus");
                    _rp.wAgentLevelLst = _fiterLst(_lst, "AgentLevel");
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.5 酒店房间报表
        [HttpPost]
        public JsonResult<GetDeptRoomSummaryReportRp> GetDeptRoomSummaryReport([FromBody]GetDeptRoomSummaryReportRt pRt) {
            var _rp = new GetDeptRoomSummaryReportRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _params = string.Empty;
                if (pRt != null) {
                    _params += "pReport=SUNCRM_GETDEPTROOMSUMMARYRPT&";
                    _params += $"{nameof(pRt.pADAccount)}={pRt.pADAccount}&";
                    _params += $"{nameof(pRt.pRegion)}={pRt.pRegion}&";
                    _params += $"{nameof(pRt.pLongRoom)}={pRt.pLongRoom}&";
                    _params += $"{nameof(pRt.pHotelRID)}={pRt.pHotelRID}&";
                    _params += $"{nameof(pRt.pStartDate)}={pRt.pStartDate}&";
                    _params += $"{nameof(pRt.pEndDate)}={pRt.pEndDate}";
                }

                var _repository = new CRMReportRepository();
                var _token = _repository.GetAccessToken(new GetAccessTokenRt { pParam = _params });
                if (_token?.msg == "OK") {
                    var _rpt = _repository.GetExcelReport(new GetExcelReportRt { wReportToken = _token.bToken });

                    if (_rpt?.msg == "OK") {
                        if (_rpt.pData?.Length > 0) {
                            _rp.wResult = Convert.ToBase64String(_rpt.pData);
                        }
                    } else {
                        if (_rpt != null) {
                            _rp.wCode = _rpt.ErrCode ?? 999;
                            _rp.wSuccess = false;
                            _rp.wMessage = _rpt.msg;
                        }
                    }
                } else {
                    if (_token != null) {
                        _rp.wCode = _token.ErrCode ?? 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = _token.msg;
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.6 OP#33064，特別日子對比SMS
        [HttpPost]
        public JsonResult<GetAgentRollingRoomCntSMSRp> GetAgentRollingRoomCntSMS([FromBody]GetAgentRollingRoomCntSMSRt pRt) {
            var _rp = new GetAgentRollingRoomCntSMSRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _errCode = default(int?);
                var _errMsg = default(string);
                SUNCRM_GetAgentRollingRoomCntSMSResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNCRM_GetAgentRollingRoomCntSMS(pRt == null ? null : XElement.Parse(Xml.Serializer(pRt)), ref _errCode, ref _errMsg).ToArray();
                }

                if (!string.IsNullOrWhiteSpace(_errMsg)) {
                    _rp.wCode = _errCode ?? 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _errMsg;
                } else {
                    if (_lst?.Length > 0 && !string.IsNullOrWhiteSpace(_lst[0].wValue)) {
                        var _sb = new StringBuilder(_lst[0].wValue);
                        var _solarDates = Regex.Matches(_lst[0].wValue, @"\d{4}-\d{2}-\d{2}");
                        foreach (var date in _solarDates) {
                            _sb.Replace(date.ToString(), ChineseCalendar.GetLunarDay(DateTime.Parse(date.ToString())));
                        }

                        _rp.wResult = _sb.ToString();
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.7 ChatBox Image
        [HttpPost]
        public JsonResult<GetDeptRoomRequestChatImageRp> GetDeptRoomRequestChatImage([FromBody]GetDeptRoomRequestChatImageRt pRt) {
            var _rp = new GetDeptRoomRequestChatImageRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                GetDeptRoomRequestChatImageResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_IM_API)) {
                    _lst = _dc.GetDeptRoomRequestChatImage(pRt?.pFileStreamID).ToArray();
                }

                if (_lst?.Length > 0)
                    _rp.wResult = Convert.ToBase64String(_lst[0].wFileData.ToArray());
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.8 Send SunPeople IM Message
        [HttpPost]
        public JsonResult<SendSunPeopleIMMessageRp> SendSunPeopleIMMessage([FromBody]SendSunPeopleIMMessageRt pRt) {
            var _rp = new SendSunPeopleIMMessageRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _xml = $"<DataSet><Record wRequestNo=\"{pRt?.pRequestNo}\" wUserId=\"{pRt?.pSender}\"/></DataSet>";

                using (var _dc = new SUNVIPDataContext(__cs)) {
                    _dc.SUNVIP_SetSunPeopleIMMessage(XElement.Parse(_xml));
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 5.9 OP#36993, 新增房價API
        [HttpPost]
        public JsonResult<GetDeptRoomPriceRp> GetDeptRoomPrice([FromBody]GetDeptRoomPriceRt pRt) {
            var _rp = new GetDeptRoomPriceRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                var _lst = default(SUNCRM_GetDeptRoomPriceResult[]);

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNCRM_GetDeptRoomPrice(pRt.pDeptRespRoomRID, ref _errCode, ref _errMsg).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wSuccess = !(_errCode > 0);
                _rp.wMessage = _errMsg;
                _rp.wResult = !_rp.wSuccess ? null : _lst?.Select(item => new GetDeptRoomPriceResult {
                    wDate = item.wDate,
                    wCurrCode = item.wCurrCode,
                    wPrice = item.wPrice,
                    wRoomQty = item.wRoomQty,
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
        #endregion

        #region 訂務需求
        // 6.1 新增訂務需求
        [HttpPost]
        public JsonResult<SetRequestOrderRp> SetRequestOrder([FromBody]SetRequestOrderRt pRt) {
            var _rp = new SetRequestOrderRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            if (pRt != null) {
                try {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    SUNVIP_ActionReqBookingResult[] _lst = null;

                    using (var _dc = new SUNVIPDataContext(__cs)) {
                        _lst = _dc.SUNVIP_ActionReqBooking(XElement.Parse(Xml.Serializer(new[] { pRt })), 'I', 'Y', 0, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wSuccess = !(_errCode > 0);
                    _rp.wMessage = _errMsg;
                    _rp.wReqBookingRid = !_rp.wSuccess ? 0 : (_lst?.FirstOrDefault()?.RowID ?? 0);
                } catch (Exception e) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = e.Message;
                }
            }

            return Json(_rp);
        }

        // 6.2 取消訂單
        [HttpPost]
        public JsonResult<VoidRequestOrderRp> VoidRequestOrder([FromBody]VoidRequestOrderRt pRt) {
            var _rp = new VoidRequestOrderRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            if (pRt != null) {
                try {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    SUNVIP_ActionReqBookingResult[] _lst = null;

                    using (var _dc = new SUNVIPDataContext(__cs)) {
                        _lst = _dc.SUNVIP_ActionReqBooking(XElement.Parse(Xml.Serializer(new[] { pRt })), 'D', 'Y', 0, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wSuccess = !(_errCode > 0);
                    _rp.wMessage = _errMsg;
                } catch (Exception e) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = e.Message;
                }
            }

            return Json(_rp);
        }

        // 6.3 訂務列表
        [HttpPost]
        public JsonResult<GetRequestOrderListRp> GetRequestOrderList([FromBody]GetRequestOrderListRt pRt) {
            var _rp = new GetRequestOrderListRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNVIP_GetReqBookingLstResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNVIP_GetReqBookingLst(XElement.Parse(Xml.Serializer(pRt ?? new GetRequestOrderListRt { }))).ToArray();
                }

                if (_lst?.Length > 0) {
                    var _dataSetXML = XElement.Parse("<DataSet />");
                    var _hotelXML = XElement.Parse("<HotelLst />");
                    foreach (var hotel in _lst.Where(item => item.wBookingType == "HOTEL")) {
                        _hotelXML.Add(hotel.wValue);
                    }

                    _dataSetXML.Add(_hotelXML);

                    var _serializer = new XmlSerializer(typeof(GetRequestOrderListRp));
                    var _result = ((GetRequestOrderListRp)_serializer.Deserialize(new StringReader(_dataSetXML.ToString())));

                    _rp.HotelLst = _result.HotelLst;
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 6.4 訂務需求類型、狀態、酒店、MD,VIP,CS員工
        [HttpGet]
        [HttpPost]
        public JsonResult<GetRequestOrderOptionListRp> GetRequestOrderOptionList([FromBody]GetRequestOrderOptionListRt pRt) {
            var _rp = new GetRequestOrderOptionListRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };

            try {
                SUNVIP_GetReqBookingOptionLstResult[] _lst = null;

                using (var _dc = new SUNVIPDataContext(__cs_API)) {
                    _lst = _dc.SUNVIP_GetReqBookingOptionLst(pRt?.pLangCd).ToArray();
                }

                if (_lst?.Length > 0) {
                    var _serializer = new XmlSerializer(typeof(GetRequestOrderOptionListRp));
                    var _result = ((GetRequestOrderOptionListRp)_serializer.Deserialize(new StringReader(_lst[0].wValue.ToString())));

                    _rp.wBookingTypeLst = _result.wBookingTypeLst;
                    _rp.wBookingStatusLst = _result.wBookingStatusLst;
                    _rp.wHotelLst = _result.wHotelLst;
                    _rp.wUserLst = _result.wUserLst;
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
        #endregion

        public char? ConvertTipsTranStatusToChar(string pStatus) {
            switch (pStatus) {
                case "OPEN":
                    return 'O';
                case "CANCEL":
                    return 'D';
                case "CLOSE":
                    return 'C';
                case null:
                    return ' '; //display all record
                case "":
                    return ' '; //display all record
                default:
                    return null;

            }
        }

        //public string ConvertTipsTranStatusToDescription(char pStatus) {
        //    switch (pStatus) {
        //        case 'O':
        //            return "OPEN";
        //        case 'D':
        //            return "CANCEL";
        //        case 'C':
        //            return "CLOSE";
        //        default:
        //            return "";

        //    }
        //}


    }
}
