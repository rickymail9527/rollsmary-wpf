using AcsFabric.Data.Helper;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.SMS;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.DataContext.SUNVIPDataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using RollsMary.Share.Models;
using System.Transactions;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNVIPController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }


        #region TipsTran 水錢系統 API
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

                        foreach (Option currency in VIPCurrencyLst.Options) {
                            _rp.wLst_currency.Add(new GetTipsOptionLstDataModel {
                                wCode = currency.Title,
                                wName = currency.wDescr,
                                wSorting = Convert.ToInt32(currency.KeyID)
                            });
                        }

                        _rp.wLst_paymentMethod.AddRange(_result.Where(item => item.wType == "PAYMENTMETHOD").Select(item => item.CastWithPropertyNames<GetTipsOptionLstDataModel>()));
                        _rp.wLst_region.AddRange(_result.Where(item => item.wType == "REGION").Select(item => item.CastWithPropertyNames<GetTipsOptionLstDataModel>()));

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
                _rp.wMessage = "No Input Data";
                return Json(_rp);
            }

            if (pRt.pLocation == null || pRt.pCurrencyCode == null || pRt.pAmount == 0 || pRt.pPaymentMethod == null ||
                pRt.pPaymentMethod == null || pRt.pManagerRemark == null || pRt.pManagerUsrId == 0 || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Please fill in the required fields";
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
                wStatus = pRt.pStatus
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

            if(AgentList.Count == 0) {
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

            if(pRt.pRowID == null) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Row ID cannot be null";
                return Json(_rp);
            }

            if (pRt.pRowID == 0 || pRt.pRefInvoiceNo == null || pRt.pRefCurrencyCode == null || pRt.pRefAmount == 0 || pRt.pDepositorRemark == null ||
                pRt.pDepositorUsrId == 0 || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Please fill in the required fields";
                return Json(_rp);
            }


            int? errorCode = 0;
            string errorMsg = "";

            XElement pXML = null;
            string _pXMLStr = "";
            SetTipsTranResult _TipsTranResult;
            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    GetTipsTranResult _Orgdata = _dc.GetTipsTran(pRt.pRowID, 0, null, null, 'C').FirstOrDefault(); //only allow closed record to update
                    if(_Orgdata == null) {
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
                    _Orgdata.wStatus = pRt.pStatus;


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
                _rp.wMessage = "usrId/fromDate/toDate cannnot be null";
                return Json(_rp);
            }


            int? errorCode = 0;
            string errorMsg = "";

            XElement pXML = null;
            string _pXMLStr = "";

            try {
                using (var _dc = new SUNVIPDataContext(__cs_API)) {

                    List<GetTipsTranFilterResult> TipsTranFilter_result = _dc.GetTipsTranFilter(pRt.pUsrID, pRt.pFromDate, pRt.pToDate, pRt.pStatus).ToList();
                    
                    foreach (GetTipsTranFilterResult tipsTranFilter in TipsTranFilter_result) {

                        List<AgentLstFilterDataModel> AgentDataList = new List<AgentLstFilterDataModel>();
                        List<UsrLstFilterDataModel> usrDataList = new List<UsrLstFilterDataModel>();

                        if (tipsTranFilter.wAgentLst != null) {
                            List<string> AgentLst = tipsTranFilter.wAgentLst.Split(',').ToList();
                            foreach (string AgentCodeIn in AgentLst) {
                                GetAgent_ByKeyResult AgentData = _dc.GetAgent_ByKey(AgentCodeIn).FirstOrDefault();
                                if (AgentData != null) {
                                    AgentLstFilterDataModel AgentDataConvert = new AgentLstFilterDataModel() {
                                        pAgentCodeIn = AgentData.wAgentCodeIn,
                                        pAgentCodeDisplay = AgentData.wAgentCode_Display,
                                        pName = AgentData.wCName,
                                        pNickName = AgentData.wNickName
                                    };
                                    AgentDataList.Add(AgentDataConvert);
                                }
                            }
                        }
                        if (tipsTranFilter.wUserLst != null) {
                            List<string> UsrLst = tipsTranFilter.wUserLst.Split(',').ToList();
                            foreach (string UsrRowID in UsrLst) {
                                GetUsr_ByRowIDResult UsrData = _dc.GetUsr_ByRowID(long.Parse(UsrRowID)).FirstOrDefault();
                                if (UsrData != null) {
                                    UsrLstFilterDataModel UsrDataConvert = new UsrLstFilterDataModel() {
                                        pUsrID = UsrData.RowID,
                                        pUsrCName = UsrData.wCName,
                                        pUsrEName = UsrData.wName
                                    };
                                    usrDataList.Add(UsrDataConvert);
                                }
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

        #region 在場接觸記錄 API
        public char InTouchStatusConverter(string status) {
            Dictionary<string, char> status_dict = new Dictionary<string, char>();
            status_dict.Add("NOT_TOUCHED",'N'); //未接觸
            status_dict.Add("TOUCHED", 'T'); //已接觸
            status_dict.Add("DONTDISTURB", 'D'); //不便打擾
            status_dict.Add("LEFT", 'L'); //已離場

            if (status_dict.ContainsKey(status)) {
                return status_dict[status];
            } else return ' ';
        }


        //1.5 setVIPRollTranInTouchRecord 新建/修改在場接觸記錄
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
                _rp.wMessage = "Please fill in the required fields";
                return Json(_rp);
            }

            GetVIPRollTranInTouchResult InTouchData = new GetVIPRollTranInTouchResult() {
                RowID = pRt.pRowID ?? 0,
                wLatitude = pRt.pLatitude,
                wLongitude = pRt.pLongitude,
                wPublicIP = pRt.pPublicIP,
                wRollTranNo = pRt.pRollTranNo.ToString(),
                // wSeq = pRt.seq
                wCurDateTime = pRt.pRecordDatetime,
                wRemark = pRt.pRemark,
                wStatus = InTouchStatusConverter(pRt.pStatus),
                wUpdDt = pRt.pRecordDatetime,
                wUpdBy = pRt.pUpdUsrId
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


                    SUNVIP_SetVIPRollTranInTouchRecordResult result =  _dc.SUNVIP_SetVIPRollTranInTouchRecord(pXML, pAgentXML, pStaffXML, InsertUpdate_Mode,ref errorCode, ref errorMsg).FirstOrDefault();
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

        public char ServiceStatusConverter(string status) {
            Dictionary<string, char> status_dict = new Dictionary<string, char>();
            status_dict.Add("PROCESS", 'P'); //處理中
            status_dict.Add("COMPLETE", 'C'); //已完成
            status_dict.Add("CANCEL", 'D'); //已取消

            if (status_dict.ContainsKey(status)) {
                return status_dict[status];
            } else return ' ';
        }

        //1.6 setVIPServiceRecord 新增/修改服務項目記錄
        [HttpPost]
        public JsonResult<setVIPServiceRecordRp> setVIPServiceRecord([FromBody]setVIPServiceRecordRt pRt) {
            setVIPServiceRecordRp _rp = new setVIPServiceRecordRp();
            _rp.wResult = new ResultDataModel();

            XElement pXML = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;
            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";

            if (pRt.pLatitude == 0 || pRt.pLongitude == 0 || pRt.pPublicIP == null || pRt.pRollTranNo == 0 || pRt.pRecordDatetime == DateTime.MinValue ||
                pRt.pAgentCodeIn == 0 ||pRt.pInTouchAgentIdentityList == null || 
                pRt.pInTouchType == null || pRt.pServicesCategory == null || pRt.pServicesSubCategory == null || pRt.pCompNo == 0 ||
                pRt.pRemark == null || pRt.pStatus == null || pRt.pStaffList == null || pRt.pRollTranNo == 0 || pRt.pUpdUsrId == 0) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = "Please fill in the required fields";
                return Json(_rp);
            }

            GetVIPServiceResult VIPServiceData = new GetVIPServiceResult() {
                RowID = pRt.pRowID ?? 0,
                wCompNo = pRt.pCompNo,
                wLatitude = pRt.pLatitude,
                wLongitude = pRt.pLongitude,
                wPublicIP = pRt.pPublicIP,
                wAgentCodeIn = pRt.pAgentCodeIn.ToString(),
                wInTouchType = pRt.pInTouchType,
                wServiceCategory = pRt.pServicesCategory,
                wServiceSubCategory = pRt.pServicesSubCategory,
                wRollTranNo = pRt.pRollTranNo.ToString(),
                wCurDateTime = pRt.pRecordDatetime,
                wRemark = pRt.pRemark,
                wStatus = ServiceStatusConverter(pRt.pStatus),
                wUpdDt = pRt.pRecordDatetime,
                wUpdBy = pRt.pUpdUsrId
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

            if(AgentLst.Count == 0) {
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

                    _pXMLStr = Transform.ToXML(AgentLst).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(StaffLst).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    SUNVIP_SetVIPServiceRecordResult result = _dc.SUNVIP_SetVIPServiceRecord(pXML, pAgentXML, pStaffXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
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

        #endregion

    }

}