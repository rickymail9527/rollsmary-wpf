using AcsFabric.Data.Helper;
using RollsMary.WebAPI.LIMO.DataContext;
using RollsMary.WebAPI.LIMO.Models;
//using RollsMary.Data.RequestModels.WebApi;
//using RollsMary.Data.Helpers;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Helpers;
//using RollsMary.Data.RequestModels.WebApi;
//using RollsMary.Data.WS_CRM;
//using RollsMary.WebAPI.BNU.DataContext;
//using RollsMary.WebAPI.BNU.Models.RequestModel;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.LIMO.Service {
    public partial class LimoWebApiInfo {
        public LimoWebApiInfo() {
            // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;


        // LIMO 1.1 Sync Expense 
        public List<LIMO_SetExpTranResult> LIMO_SetExpTran(LIMO_SetExpRt pRt, ref string pMsg, ref long? pRowID, ref int? pErrCode, ref string pErrMsg) {
            List<LIMO_SetExpTranResult> _rtnList = new List<LIMO_SetExpTranResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString)) {
                    _rtnList = _dc.LIMO_SetExpTran(pRt.AcsId, pRt.LimoSysId, pRt.CompNo, pRt.AgentId, pRt.CustName, pRt.ExpDatetime, pRt.InvoiceDatetime, pRt.Currency,
                                    pRt.PaymentMethod, pRt.ExpAmount, pRt.RefAmount, pRt.ReferenceNo, pRt.CardNo, pRt.ExtUpdBy, pRt.Remark, pRt.AuthorizerName, pRt.ProgramCentreRID,
                                    ref pRowID, ref pErrCode, ref pErrMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // LIMO 2.1	Get Agent Summary
        public LIMO_GetAgentInfoResult LIMO_GetAgentInfo(LIMO_GetAgentRt pRt, ref string pMsg) {
            LIMO_GetAgentInfoResult _rtn = new LIMO_GetAgentInfoResult();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetAgentInfo("", pRt.agent_code).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        // LIMO 
        public List<LIMO_GetCustomerProfileResult> LIMO_GetCustomerProfile(LIMO_GetCustomerProfileRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfileResult> _rtn = new List<LIMO_GetCustomerProfileResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerProfile(pRt.FromDatetime, pRt.ToDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //1.4 Get Customer Profile By Agent Code In
        public List<LIMO_GetCustomerProfileByAgentCodeInResult> LIMO_GetCustomerProfileByAgentCodeInResult(LIMO_GetCustomerProfileByAgentCodeInRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfileByAgentCodeInResult> _rtn = new List<LIMO_GetCustomerProfileByAgentCodeInResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerProfileByAgentCodeIn(pRt.agent_codein, pRt.agent_code).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }



        public List<LIMO_GetCustomerProfile_TelResult> LIMO_GetCustomerProfile_Tel(LIMO_GetCustomerProfile_TelRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerProfile_TelResult> _rtn = new List<LIMO_GetCustomerProfile_TelResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<LIMO_GetCustomerProfile_Tel_Agent>(pRt.pAgentList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.LIMO_GetCustomerProfile_Tel(pXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerProfile_Tel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        // LIMO 
        public List<LIMO_GetCustomerDailyRollingResult> LIMO_GetCustomerDailyRolling(LIMO_GetCustomerDailyRollingRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerDailyRollingResult> _rtn = new List<LIMO_GetCustomerDailyRollingResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerDailyRolling(pRt.AgentId, pRt.StartDatetime).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetCustomerDailyRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }



        public List<LIMO_GetPointCommInfoResult> LIMO_GetPointCommInfo(LIMO_GetPointCommInfoRt pRt, ref string pMsg) {
            int? _rtnCode = 0;
            string _errMessage = string.Empty;
            string _yearMth = "";
            List<LIMO_GetPointCommInfoResult> _rtn = new List<LIMO_GetPointCommInfoResult>();
            List<SetMthEndInfoResult> _rtn_MthEndInfo = new List<SetMthEndInfoResult>();
            try {
                // Get 
                _yearMth = DateTime.UtcNow.AddHours(8).Year.ToString() + DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');

                using (LIMODBDataContext _dcLive = new LIMODBDataContext(connectionString)) {
                    _rtn_MthEndInfo = _dcLive.SetMthEndInfo(10, _yearMth, pRt.AgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, 1000001713, ref _rtnCode, ref _errMessage).ToList();

                    using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_rpt)) {
                        _rtn = _dc.LIMO_GetPointCommInfo(pRt.AgentCodeIn).ToList();
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetPointCommInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        //#endregion

        public List<LIMO_SetExpTran_UpdateResult> LIMO_SetExpTranUpdate(LIMO_SetExpTranUpdateRt pRt, ref string pMsg) {
            int? _errCode = -1;
            List<LIMO_SetExpTran_UpdateResult> _rt = new List<LIMO_SetExpTran_UpdateResult>();

            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;

                    List<LIMO_ExpTranUpdateModel> _lst = new List<LIMO_ExpTranUpdateModel>();
                    _lst.Add(new LIMO_ExpTranUpdateModel() { wRemark = pRt.Remark, wVoucherNo = pRt.ReferenceNo });

                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<LIMO_ExpTranUpdateModel>(_lst).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rt = _dc.LIMO_SetExpTran_Update(pRt.AcsId, pRt.LimoSysId, pRt.CompNo, _pXml, ref _errCode, ref pMsg).ToList();
                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rt;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_SetExpTranUpdate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int LIMO_SetProcessLimoOrder(LIMO_SetProcessLimoOrderRt pRt, ref string pMsg) {
            int? _errCode = -1;
            int _rtn = 0;
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString)) {
                    _dc.CommandTimeout = 180;
                    int? _mainCompNo;
                    List<LIMO_SetProcessLimoOrderBaseModel> _lst = new List<LIMO_SetProcessLimoOrderBaseModel>();
                    List<LIMO_SetProcessLimoOrderDtlModel> _dtlList = new List<LIMO_SetProcessLimoOrderDtlModel>();
                    if (pRt.wLimoOrderLst == null || pRt.wLimoOrderLst.Count() == 0) {
                        _rtn = 1001;
                        pMsg = "wLimoOrderLst 的參數為NULL";
                        return _rtn;
                    }
                    _lst = pRt.wLimoOrderLst.Cast<LIMO_SetProcessLimoOrderBaseModel>().ToList();
                    foreach (var item in pRt.wLimoOrderLst) {
                        if (item.wLimoOrderDtlLst != null && item.wLimoOrderDtlLst.Count() > 0) {
                            item.wLimoOrderDtlLst.ForEach(s => s.wCreateDateTime = item.wCreateDateTime);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            item.wLimoOrderDtlLst.ForEach(s => s.wUpdDt = item.wUpdDt);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            item.wLimoOrderDtlLst.ForEach(s => s.wUpdBy = item.wUpdBy);//LIMO那邊暫時沒有這個，所以直接用訂單的
                            _dtlList.AddRange(item.wLimoOrderDtlLst);
                        }
                    }
                    /*
                    _lst.Add(new LIMO_SetProcessLimoOrderModel() {
                        RowID = pRt.RowID,
                        wOrderID = pRt.wOrderID,
                        wAgentCodeIn = pRt.wAgentCodeIn,
                        wServiceTime = pRt.wServiceTime,
                        wStartDate = pRt.wStartDate,
                        wEndDate = pRt.wEndDate,
                        wPlateNo = pRt.wPlateNo,
                        wDomainCd = pRt.wDomainCd,
                        wPassengerLst = pRt.wPassengerLst,
                        wNumPassengers = pRt.wNumPassengers,
                        wStatus = pRt.wStatus,
                        wCreateDateTime = pRt.wCreateDateTime,
                        wUpdDt = pRt.wUpdDt,
                        wUpdBy = pRt.wUpdBy,
                        wRecordState = pRt.wRecordState
                    });
                    */

                    XElement _pXml;
                    XElement _pXmlLimoOrderDtl;
                    string _pXmlStr = Transform.ToXML<LIMO_SetProcessLimoOrderBaseModel>(_lst).InnerXml;
                    /*
                    if (pRt.wLimoOrderDtlLst == null) {
                        pRt.wLimoOrderDtlLst = new List<LIMO_SetProcessLimoOrderDtlModel>();
                    }
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wCreateDateTime = pRt.wCreateDateTime);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wUpdDt = pRt.wUpdDt);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    pRt.wLimoOrderDtlLst.ForEach(s => s.wUpdBy = pRt.wUpdBy);//LIMO那邊暫時沒有這個，所以直接用訂單的
                    */
                    string _pXmlLimoOrderDtlStr = Transform.ToXML<LIMO_SetProcessLimoOrderDtlModel>(_dtlList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _pXmlLimoOrderDtl = XElement.Parse(_pXmlLimoOrderDtlStr);
                    _mainCompNo = _lst.Select(s => s.wMainCompNo).FirstOrDefault();
                    _rtn = _dc.LIMO_SetProcessLimoOrder(_pXml, _pXmlLimoOrderDtl, 0, _mainCompNo, "", ref _errCode, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("LIMO_SetProcessLimoOrder", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public DateTime? LIMO_GetLimoOrderMaxUpdDt(ref string pMsg) {
            DateTime? _rtn = null;
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _dc.LIMO_GetLimoOrderMaxUpdDt(ref _rtn);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetLimoOrderMaxUpdDt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<LIMO_GetCustomerIdentityResult> LIMO_GetCustomerIdentity(LIMO_GetCustomerIdentityRt pRt, ref string pMsg) {
            List<LIMO_GetCustomerIdentityResult> _rtn = new List<LIMO_GetCustomerIdentityResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetCustomerIdentity(pRt.LstUpdDt).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetAgentIdentity", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<LIMO_GetServiceCounterResult> LIMO_GetServiceCounter(LIMO_GetServiceCounterRt pRt, ref string pMsg) {
            List<LIMO_GetServiceCounterResult> _rtn = new List<LIMO_GetServiceCounterResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.LIMO_GetServiceCounter(pRt.LstUpdDt).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetProgramCentreAgentResult> GetProgramCentreAgent(LIMO_GetProgramCentreAgentRt pRt, ref string pMsg) {
            List<GetProgramCentreAgentResult> _rtn = new List<GetProgramCentreAgentResult>();
            try {
                using (LIMODBDataContext _dc = new LIMODBDataContext(connectionString_api)) {
                    _rtn = _dc.GetProgramCentreAgent(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("LIMO_GetProgramCentreAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


    }
}
