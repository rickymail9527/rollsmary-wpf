using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext;
using RollsMary.Data.RequestModels.Poker;
using System;
using System.Collections.Generic;
using System.Linq;

using System.Xml.Linq;

namespace RollsMary.Data.Infos.Poker {
    public class PokerInfo {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;




        public List<GetPokerTran_ByRowIDResult> GetPokerTran_ByRowID(GetPokerTran_ByRowIDRt pRt, ref string pMsg) {
            List<GetPokerTran_ByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTran_ByRowID("", pRt.pPokerTranRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTran_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetProcessPokerAddCapitalRequestResult> SetProcessPokerAddCapitalRequest(SetProcessPokerAddCapitalRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessPokerAddCapitalRequestResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pPokerAddCapitalXML = null;
                    string _pPokerXMLStr = Transform.ToXML<PokerAddCapitalItem>(pRt.PokerAddCapitalList).InnerXml;
                    pPokerAddCapitalXML = XElement.Parse(_pPokerXMLStr);
                    _rtnList = _dc.SetProcessPokerAddCapitalRequest(pPokerAddCapitalXML, pRt.MainCompNo, 0, null, ref pErrCode, ref pMsg).ToList();


                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerAddCapitalRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetPokerTranResult> SetPokerTran(SetPokerTranRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetPokerTranResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    XElement pPokerXML = null;
                    string _pPokerXMLStr = Transform.ToXML<setPokerTranItem>(pRt.pLst).InnerXml;
                    pPokerXML = XElement.Parse(_pPokerXMLStr);
                    _rtnList = _dc.SetPokerTran(pPokerXML, pRt.pCompNo, 0, null, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerTran", _ex);
                throw new Exception(_ex.Message);
            }

        }



        public List<SetProcessPokerTranResult> SetProcessPokerTran(SetProcessPokerTranRt pRt, ref int? pErrCode, ref string pMsg) {

            List<SetProcessPokerTranResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pPokerXML = null;
                    string _pPokerXMLStr = Transform.ToXML<SetProcessPokerTranPokerItem>(pRt.PokerTranPokerItemLst).InnerXml;
                    pPokerXML = XElement.Parse(_pPokerXMLStr);

                    XElement pPlayerXML = null;
                    string _pPlayerXMLStr = Transform.ToXML<SetProcessPokerTranPlayerItem>(pRt.PokerTranPlayerItemLst).InnerXml;
                    pPlayerXML = XElement.Parse(_pPlayerXMLStr);


                    _rtnList = _dc.SetProcessPokerTran(pPokerXML, pPlayerXML, 0, 0, null, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }                
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerTran", _ex);
                throw new Exception(_ex.Message);
            }




        }


        public List<GetPokerInsuranceTranResult> GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt, ref string pMsg) {
            List<GetPokerInsuranceTranResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerInsuranceTran("", pRt.pPokerTranRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerInsuranceTran", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<GetPokerSettlementTranResult> GetPokerSettlementTran(GetPokerSettlementTranRt pRt, ref string pMsg) {
            List<GetPokerSettlementTranResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerSettlementTran("", pRt.pPokerTranRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerSettlementTran", _ex);
                throw new Exception(_ex.Message);
            }


        }


        public List<GetPokerTranAgentLstbyFilterResult> GetPokerTranAgentLstbyFilter(GetPokerTranAgentLstbyFilterRt pRt, ref string pMsg) {
            List<GetPokerTranAgentLstbyFilterResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentLstbyFilter(pRt.pAgentCodeIn, pRt.pTranAgentRecStatus, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentLstbyFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }





        public List<GetPokerInsuranceRatioResult> GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt, ref string pMsg) {
            List<GetPokerInsuranceRatioResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerInsuranceRatio("", pRt.pPokerTranRID, 0, pRt.pStatus).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerInsuranceRatio", _ex);
                throw new Exception(_ex.Message);
            }


        }



        public List<GetPokerTranLstResult> GetPokerTranLst(GetPokerTranLstRt pRt, ref string pMsg) {
            List<GetPokerTranLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranLst(pRt.pAgentCodeIn, pRt.pTranAgentRecStatus, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public GetPokerInsuranceTranDtlResult GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt, ref string pMsg) {
            GetPokerInsuranceTranDtlResult _rtn = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetPokerInsuranceTranDtl(pRt.pPokerInsTranRID, pRt.pPokerInsTranDtlRID, pRt.pRecStatus).ToList().FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerInsuranceTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GenPokerInsuranceRatioResult> GenPokerInsuranceRatioLst(GenPokerInsuranceRatioLstRt pRt, ref string pMsg) {
            List<GenPokerInsuranceRatioResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GenPokerInsuranceRatio(pRt.pPokerTranRid, "").ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GenPokerInsuranceRatioLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetPokerInsuranceTran_ByInsTranRIDResult GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt, ref string pMsg) {
            GetPokerInsuranceTran_ByInsTranRIDResult _rtn = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetPokerInsuranceTran_ByInsTranRID("", pRt.pPokerInsTranRID).ToList().FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerInsuranceTran_ByInsTranRID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerInsuranceTranitem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerInsuranceTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerInsuranceTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerInsuranceRatioItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerInsuranceRatio(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerInsuranceRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranAgentLstResult> GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt, ref string pMsg) {
            List<GetPokerTranAgentLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentLst("", pRt.pPokerTranRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranCentreRequestResult> GetPokerTranCentreRequest(GetPokerTranCentreRequestRt pRt, ref string pMsg) {
            List<GetPokerTranCentreRequestResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranCentreRequest(pRt.pCompNo).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranCentreRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranCentreRequestByRowIDResult> GetPokerTranCentreRequestByRowID(GetPokerTranCentreRequestByRowIDRt pRt, ref string pMsg) {
            List<GetPokerTranCentreRequestByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerTranCentreRequestByRowID(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranCentreRequestByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLAgentLst = null;
                    string _pXMLAgentLstStr = Transform.ToXML<AgentListItem>(pRt.pAgentList).InnerXml;
                    pXMLAgentLst = XElement.Parse(_pXMLAgentLstStr);

                    XElement pXMLInsRatioLst = null;
                    if (pRt.pInsRatioList != null) {
                        string _pXMLInsRatioLstStr = Transform.ToXML<InsRatioItem>(pRt.pInsRatioList).InnerXml;
                        pXMLInsRatioLst = XElement.Parse(_pXMLInsRatioLstStr);
                    }


                    _dc.SetProcessPokerSettlement(pRt.pPokerTranRID, "", pRt.pPokerInsTranRID, pRt.pPokerInsBalChipAmt, pXMLAgentLst, pXMLInsRatioLst, pRt.pActionType, pRt.pMainCompNo, pRt.pUpdBy, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerSettlement", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranCentreResponse_ByRowIDResult> GetPokerTranCentreResponse_ByRowID(GetPokerTranCentreResponse_ByRowIDRt pRt) {
            List<GetPokerTranCentreResponse_ByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerTranCentreResponse_ByRowID(pRt.pPokerTranCentreRID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerTranCentreResponse_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerTranCentreApproval(SetPokerTranCentreApprovalRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetPokerTranCentreApproval(pRt.pRowid, pRt.pStatus, pRt.pCapitalCashAmt, pRt.pFundAmt, pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerTranCentreApproval", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GenPokerCommRateResult> GenPokerCommRate(GenPokerCommRateRt pRt) {
            List<GenPokerCommRateResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GenPokerCommRate(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GenPokerCommRate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerCommSet(SetPokerCommSetRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerCommSetItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerCommSet(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerCommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerInsuranceTranDtlItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerInsuranceTranDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerInsuranceTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }


    }

}
