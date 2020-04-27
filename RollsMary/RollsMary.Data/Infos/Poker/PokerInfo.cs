using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext;
using RollsMary.Data.RequestModels.Poker;
using RollsMary.Share;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Poker {
    public class PokerInfo {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;

        public List<GetPokerAgentRollDtl_ByRowIDResult> GetPokerAgentRollDtl_ByRowID(GetPokerAgentRollDtl_ByRowIDRt pRt, ref string pMsg) {
            List<GetPokerAgentRollDtl_ByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerAgentRollDtl_ByRowID(pRt.pPokerAgentRollRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerAgentRollDtl_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<GetPokerAgentRollLstResult> GetPokerAgentRollLst(GetPokerAgentRollLstRt pRt, ref string pMsg) {
            List<GetPokerAgentRollLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerAgentRollLst(pRt.pCompNo, pRt.pCageCodeIn).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerAgentRollLst", _ex);
                throw new Exception(_ex.Message);
            }


        }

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

        public List<SetProcessPokerAgentRollResult> SetProcessPokerAgentRollRequest(SetProcessPokerAgentRollRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessPokerAgentRollResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pPokerAddCapitalXML = null;
                    string _pPokerXMLStr = Transform.ToXML<PokerAgentRollItem>(pRt.PokerAgentRollList).InnerXml;
                    pPokerAddCapitalXML = XElement.Parse(_pPokerXMLStr);
                    _rtnList = _dc.SetProcessPokerAgentRoll(pPokerAddCapitalXML, pRt.MainCompNo, 0, null, ref pErrCode, ref pMsg).ToList();


                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerAgentRollRequest", _ex);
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


                    _rtnList = _dc.SetProcessPokerTran(pPokerXML, pPlayerXML, pRt.bMainCompNo, 0, null, ref pErrCode, ref pMsg).ToList();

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

        public List<GetTableResult> GetTable(GetTableRt pRt, ref string pMsg) {
            var _rtnList = new List<GetTableResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTable(pRt.pCompNo, pRt.pCageCodeIn, pRt.pTableCName, pRt.pRoomCName, pRt.pStatus, pRt.pPageSize, pRt.pPageNumber).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTable", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        //public List<GetPokerInsuranceTranResult> GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt, ref string pMsg) {
        //    List<GetPokerInsuranceTranResult> _rtnList = null;
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


        //            _rtnList = _dc.GetPokerInsuranceTran("", pRt.pPokerTranRID).ToList();

        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetPokerInsuranceTran", _ex);
        //        throw new Exception(_ex.Message);
        //    }


        //}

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


                    _rtnList = _dc.GetPokerTranAgentLstbyFilter(pRt.pAgentCodeIn, pRt.pTranAgentRecStatus, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage, pRt.pTableCodeIn).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentLstbyFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }





        //public List<GetPokerInsuranceRatioResult> GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt, ref string pMsg) {
        //    List<GetPokerInsuranceRatioResult> _rtnList = null;
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


        //            _rtnList = _dc.GetPokerInsuranceRatio("", pRt.pPokerTranRID, 0, pRt.pStatus).ToList();

        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetPokerInsuranceRatio", _ex);
        //        throw new Exception(_ex.Message);
        //    }


        //}



        public List<GetPokerTranLstResult> GetPokerTranLst(GetPokerTranLstRt pRt, ref string pMsg) {
            List<GetPokerTranLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranLst(pRt.pAgentCodeIn, pRt.pTranAgentRecStatus, pRt.pCompNo, "", pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage, pRt.pTableCodeIn).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        //public GetPokerInsuranceTranDtlResult GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt, ref string pMsg) {
        //    GetPokerInsuranceTranDtlResult _rtn = null;
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            //  _rtn = _dc.GetPokerInsuranceTranDtl(pRt.pPokerInsTranRID, pRt.pPokerInsTranDtlRID, pRt.pRecStatus).ToList().FirstOrDefault();
        //            _rtn = _dc.GetPokerInsuranceTranDtl("", pRt.pPokerInsTranRID, "", pRt.pRecStatus).ToList().FirstOrDefault();
        //        }
        //        pMsg = "OK";
        //        return _rtn;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetPokerInsuranceTranDtl", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}
        //public List<GetPokerInsuranceTranDtl_byInsRIDResult> GetPokerInsuranceTranDtl_byInsRID(GetPokerInsuranceTranDtl_byInsRIDRt pRt, ref string pMsg) {
        //    List<GetPokerInsuranceTranDtl_byInsRIDResult> _rtn = null;
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            //  _rtn = _dc.GetPokerInsuranceTranDtl(pRt.pPokerInsTranRID, pRt.pPokerInsTranDtlRID, pRt.pRecStatus).ToList().FirstOrDefault();
        //            _rtn = _dc.GetPokerInsuranceTranDtl_byInsRID(pRt.pPokerInsTranRID).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtn;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetPokerInsuranceTranDtl_byInsRID", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}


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

        //public GetPokerInsuranceTran_ByInsTranRIDResult GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt, ref string pMsg) {
        //    GetPokerInsuranceTran_ByInsTranRIDResult _rtn = null;
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtn = _dc.GetPokerInsuranceTran_ByInsTranRID("", pRt.pPokerInsTranRID).ToList().FirstOrDefault();
        //        }
        //        pMsg = "OK";
        //        return _rtn;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("GetPokerInsuranceTran_ByInsTranRID", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public string SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt, ref int? pErrCode, ref string pMsg) {
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<PokerInsuranceTranitem>(pRt.pLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);
        //            _dc.SetPokerInsuranceTran(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return pMsg;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetPokerInsuranceTran", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public string SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt, ref int? pErrCode, ref string pMsg) {
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<PokerInsuranceRatioItem>(pRt.pLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);
        //            _dc.SetPokerInsuranceRatio(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return pMsg;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetPokerInsuranceRatio", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetPokerTranAgentLstResult> GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt, ref string pMsg) {
            List<GetPokerTranAgentLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentLst("", pRt.pPokerTranRID, 0, 0, "", true, false).ToList();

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
                    if (pRt.pAgentList != null) {
                        string _pXMLAgentLstStr = Transform.ToXML<SetProcessPokerTranAgentItem>(pRt.pAgentList).InnerXml;
                        pXMLAgentLst = XElement.Parse(_pXMLAgentLstStr);
                    }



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
                    _rtnList = _dc.GetPokerTranCentreResponse_ByRowID(pRt.pPokerTranCentreRID, pRt.pAgentCodeIn, pRt.pCardCode, pRt.pRecType, pRt.pCompNo, pRt.pCageCodeIn).ToList();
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
                    _dc.SetPokerTranCentreApproval(pRt.pRowid, pRt.pStatus, pRt.pCapitalCashAmt, pRt.pNoCommAmt, pRt.pFundAmt, pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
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
                    _rtnList = _dc.GenPokerCommRate(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pIncludeDownLv).ToList();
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

        //public string SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
        //    try {
        //        using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<PokerInsuranceTranDtlItem>(pRt.pLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);
        //            _dc.SetPokerInsuranceTranDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return pMsg;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetPokerInsuranceTranDtl", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}


        public string SetProcessPokerInsuranceTranDtl(SetProcessPokerInsuranceTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessPokerInsuranceTranDtlItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetProcessPokerInsuranceTranDtl(pRt.pPokerTranRID, "", pXML, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg).ToList().FirstOrDefault();
                    //_dc.SetProcessPokerInsuranceTranDtl(, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerInsuranceTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetPokerChipAmtAndLeaveAmtTypeResult> GetPokerChipAmtAndLeaveAmtType(ref string pMsg) {
            List<GetPokerChipAmtAndLeaveAmtTypeResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetPokerChipAmtAndLeaveAmtType().ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerChipAmtAndLeaveAmtTypeResult", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public List<GetPokerTranAgentCapitalLstResult> GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt, ref string pMsg) {
            List<GetPokerTranAgentCapitalLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentCapitalLst("", pRt.pPokerTranRID, 0, 0).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentCapitalLst", _ex);
                throw new Exception(_ex.Message);
            }


        }

        public string SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLAgentLst = null;
                    XElement pXMLChipAmtLst = null;
                    XElement pXMLTableChipAmtLst = null;

                    string _pXMLAgentLstStr = Transform.ToXML<SetProcessPokerTranAgentItem>(pRt.pAgentList).InnerXml;
                    pXMLAgentLst = XElement.Parse(_pXMLAgentLstStr);

                    if (pRt.pChipAmtList != null) {
                        string _pXMLChipAmtLst = Transform.ToXML<AmtItem>(pRt.pChipAmtList).InnerXml;
                        pXMLChipAmtLst = XElement.Parse(_pXMLChipAmtLst);
                    }
                    if (pRt.pTableChipAmtList != null) {
                        string _pXMLtableChipAmtLst = Transform.ToXML<AmtItem>(pRt.pTableChipAmtList).InnerXml;
                        pXMLTableChipAmtLst = XElement.Parse(_pXMLtableChipAmtLst);
                    }

                    _dc.SetProcessPokerTranAgent(pRt.PokerTranRID, pRt.PokaiAppRID, pRt.pTableRID, pRt.pRecStage, pXMLAgentLst, pXMLChipAmtLst, pXMLTableChipAmtLst, null, pRt.bMainCompNo, 0, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerTranAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerReserveLstResult> GetPokerReserveLst(GetPokerReserveLstRt pRt) {
            List<GetPokerReserveLstResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerReserveLst("", pRt.pPokerTranRID, pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCageCodeIn, pRt.pGameType, pRt.pPokerDate, pRt.pPokerTranRecStage, pRt.pTableCodeIn).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerReserveLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerReserveWithPokerNickName(SetPokerReserveWithPokerNickNameRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerReserveItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerReserveWithPokerNickName(pXML, pRt.PokerAgentCodeIn, pRt.PokerNickName, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerReserve", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetProcessPokerAgentRoll(SetProcessPokerAgentRollRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLAgentLst = null;

                    string _pXMLAgentLstStr = Transform.ToXML<PokerAgentRollItem>(pRt.PokerAgentRollList).InnerXml;

                    pXMLAgentLst = XElement.Parse(_pXMLAgentLstStr);

                    _dc.SetProcessPokerAgentRoll(pXMLAgentLst, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerTranAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerCompanyLstResult> GetPokerCompanyLst(ref string pMsg) {
            List<GetPokerCompanyLstResult> _rtnList = new List<GetPokerCompanyLstResult>();

            try {
                using (PokerDataContext _dc = new PokerDataContext(connectionString)) {
                    _rtnList = _dc.GetPokerCompanyLst().ToList();
                }
                pMsg = "OK";

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerCompanyLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerCommRateByAgentCodeInResult> GetPokerCommRateByAgentCodeIn(GetPokerCommRateByAgentCodeInRt pRt) {
            List<GetPokerCommRateByAgentCodeInResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerCommRateByAgentCodeIn(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerCommRateByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetPokerAgentRollSMSPreview(GetPokerAgentRollSMSPreviewRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (PokerDataContext _dc = new PokerDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode("SMS_API_URL").ToList().FirstOrDefault().wValue;
                    _syncURL += "/ApiSMS/v1/Preview";
                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(pRt), "PokerAgentRollSMSPreview", 10000, true, "PostDataToRESTSimple");

                    if (!_res.StartsWith("[Err]")) {

                        _rtn = _res;

                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerAgentRollSMSPreview", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetPokerAgentRollSendSMSResult(GetPokerAgentRollSendSMSResultRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (PokerDataContext _dc = new PokerDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode("SMS_API_URL").ToList().FirstOrDefault().wValue;
                    _syncURL += "/ApiSMS/v1/Send";
                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(pRt), "PokerAgentRollSendSMSResult", 5000, true, "PostDataToRESTSimple");

                    if (!_res.StartsWith("[Err]")) {

                        _rtn = _res;

                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetPokerAgentRollSendSMSResult", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string SetPokerAgentRoll(SetPokerAgentRollRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPokerAgentRollItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerAgentRoll(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerAgentRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerSettleItemSetResult> GetPokerSettleItemSet(GetPokerSettleItemSetRt pRt, ref string pMsg) {
            List<GetPokerSettleItemSetResult> _rtnList = new List<GetPokerSettleItemSetResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerSettleItemSet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pRollTypeCode,
                        pRt.pCurrCode, pRt.pType, pRt.pStatus, pRt.pAgentCodeIn, pRt.pAgentSrcMode, pRt.pAgentCName, pRt.pAgentEName, pRt.pTel,
                        pRt.pLang, pRt.pOpenFrDate, pRt.pOpenToDate, pRt.pCommRate, pRt.pRollingOnly, pRt.pLineGrp).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerSettleItemSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetPokerSettleItemSetResult> SetPokerSettleItemSet(SetPokerSettleItemSetRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            List<SetPokerSettleItemSetResult> _rtnList = new List<SetPokerSettleItemSetResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPokerSettleItemSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetPokerSettleItemSet(pXML, pRt.pCompNo, pRt.pLineGrp, pRt.pUpdBy, ref pRtnRecRID, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerSettleItemSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByCodeResult> GetAgentByCode(GetAgentByCodeRt pRt, ref string pMsg) {
            List<GetAgentByCodeResult> _rtnList = new List<GetAgentByCodeResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByCode(pRt.pAgentCode, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetPokerCardCodeResult GetPokerCardCode(GetPokerCardCodeRt pRt, ref string pMsg) {
            GetPokerCardCodeResult _rtnList = new GetPokerCardCodeResult();
            try {

                XElement pXMLUsingCardCodeLst = null;
                if (pRt.pUsingCardCodeXML != null) {


                    string _pXMLXMLUsingCardCodeLstStr = Transform.ToXML<UsingCardCode>(pRt.pUsingCardCodeXML).InnerXml;
                    pXMLUsingCardCodeLst = XElement.Parse(_pXMLXMLUsingCardCodeLstStr);
                }
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerCardCode(pRt.pCompNo, pRt.pAgentCodeIn, pXMLUsingCardCodeLst).FirstOrDefault();


                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerCardCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public void SetPokerSettleItemSet_Special(SetPokerSettleItemSet_SpecialRt pRt, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetPokerSettleItemSet_Special(pRt.pLocationGrp, pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pUpdBy, pRt.pUpdDt);
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerSettleItemSet_Special", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerAgentRollDtl_ByAgentCodeInResult> GetPokerAgentRollDtl_ByAgentCodeIn(GetPokerAgentRollDtl_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetPokerAgentRollDtl_ByAgentCodeInResult> _rtnList = new List<GetPokerAgentRollDtl_ByAgentCodeInResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerAgentRollDtl_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerAgentRollDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetPokerAgentRollManagementLstResult> GetPokerAgentRollManagementLst(GetPokerAgentRollManagementLstRt pRt, ref string pMsg) {
            List<GetPokerAgentRollManagementLstResult> _rtnList = new List<GetPokerAgentRollManagementLstResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerAgentRollManagementLst(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pStartDate, pRt.pEndDate, pRt.pRefNo, pRt.pStatus, pRt.pPageSize, pRt.pPageNum, pRt.pCurrCode, pRt.pRefTranNo).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerAgentRollManagementLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetPokerLevelResult> GetPokerLevel(GetPokerLevelRt pRt, ref string pMsg) {
            List<GetPokerLevelResult> _rtnList = new List<GetPokerLevelResult>();
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPokerLevel(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerLevel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetPokerNewsResult> GetPokerNews(GetPokerNewsRt pRt, ref string pMsg) {
            List<GetPokerNewsResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerNews(pRt.pPokerNewsRID, pRt.pPokerTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerNews", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerNewsByRowIDResult> GetPokerNewsByRowID(GetPokerNewsByRowIDRt pRt, ref string pMsg) {
            List<GetPokerNewsByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerNewsByRowID(pRt.pPokerNewsRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerNewsByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerNewsContentResult> GetPokerNewsContent(GetPokerNewsContentRt pRt, ref string pMsg) {
            List<GetPokerNewsContentResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerNewsContent(pRt.pPokerNewsContentRID, pRt.pPokerNewsRID, pRt.pLang).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerNewsContent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerNewsContentByRowIDResult> GetPokerNewsContentByRowID(GetPokerNewsContentByRowIDRt pRt, ref string pMsg) {
            List<GetPokerNewsContentByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerNewsContentByRowID(pRt.pPokerNewsContentRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerNewsContentByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerNewsGroupResult> GetPokerNewsGroup(GetPokerNewsGroupRt pRt, ref string pMsg) {
            List<GetPokerNewsGroupResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerNewsGroup(pRt.pRowID, pRt.pPokerNewsRID, pRt.pGroup).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerNewsGroup", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public SetProcessPokerNewsResult SetProcessPokerNews(SetProcessPokerNewsRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                SetProcessPokerNewsResult _rtnList = new SetProcessPokerNewsResult();
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pPokerNewsXML = null;
                    if (pRt.pPokerNewsInfoData != null) {
                        string _pPokerNewsXMLStr = Transform.ToXML<GetPokerNewsResult>(pRt.pPokerNewsInfoData).InnerXml;
                        pPokerNewsXML = XElement.Parse(_pPokerNewsXMLStr);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pPokerNewsContentXML = null;
                    if (pRt.pPokerNewsContentInfoData != null) {
                        string _pPokerNewsContentXMLStr = Transform.ToXML<GetPokerNewsContentResult>(pRt.pPokerNewsContentInfoData).InnerXml;
                        pPokerNewsContentXML = XElement.Parse(_pPokerNewsContentXMLStr);
                    }
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pPokerNewsGroupXML = null;
                    if (pRt.pPokerNewsGroupInfoData != null) {
                        string _pPokerNewsGroupXMLStr = Transform.ToXML<GetPokerNewsGroupResult>(pRt.pPokerNewsGroupInfoData).InnerXml;
                        pPokerNewsGroupXML = XElement.Parse(_pPokerNewsGroupXMLStr);
                    }

                    _rtnList = _dc.SetProcessPokerNews(pPokerNewsXML, pPokerNewsContentXML, pPokerNewsGroupXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessPokerNews", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerAgentResult> GetPokerAgent(GetPokerAgentRt pRt, ref string pMsg) {
            List<GetPokerAgentResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPokerAgent(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerAgentGroup", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public string SetPokerAgent(SetPokerAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<PokerAgentItem>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerAgent(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranLstWithProvisionalResult> GetPokerTranLstWithProvisional(GetPokerTranLstWithProvisionalRt pRt, ref string pMsg) {
            List<GetPokerTranLstWithProvisionalResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranLstWithProvisional(pRt.pCompNo, pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage, pRt.pTableCodeIn).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranLstWithProvisional", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerBetLimitSetByRowIDResult> GetPokerBetLimitSetByRowID(GetPokerBetLimitSetByRowIDRt pRt, ref string pMsg) {
            List<GetPokerBetLimitSetByRowIDResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerBetLimitSetByRowID(pRt.pPokerBetLimitRID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerBetLimitSetByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranAgentLstWithProvisionalbyFilterResult> GetPokerTranAgentLstWithProvisionalbyFilter(GetPokerTranAgentLstWithProvisionalbyFilterRt pRt, ref string pMsg) {
            List<GetPokerTranAgentLstWithProvisionalbyFilterResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentLstWithProvisionalbyFilter(pRt.pAgentCodeIn, pRt.pTranAgentRecStatus, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, pRt.pCurrCode, pRt.pRecStage, pRt.pTableCodeIn).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentLstWithProvisionalbyFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerProvisionalAgent(SetPokerProvisionalAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPokerProvisionalAgentResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetPokerProvisionalAgent(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerProvisionalAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPokerTranAgentLstForPlaceV2Result> GetPokerTranAgentLstForPlaceV2(GetPokerTranAgentLstForPlaceV2Rt pRt, ref string pMsg) {
            List<GetPokerTranAgentLstForPlaceV2Result> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    _rtnList = _dc.GetPokerTranAgentLstForPlaceV2(pRt.pPokerTranRID, pRt.pTableRID, pRt.pCompNo, pRt.pCageCodeIn, pRt.pPokerDate).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPokerTranAgentLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetPitTranCustList_PokerResult> GetPitTranCustList_Poker(GetPitTranCustList_PokerRt pRt, ref string pMsg) {
            List<GetPitTranCustList_PokerResult> _rtnList = null;
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPitTranCustList_Poker(0, "", "", pRt.pAgentCodeIn).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GenPokerCommRate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetPokerRollingCentreResponse(SetPokerRollingCentreResponseRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (PokerDataContext _dc = new PokerDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetPokerRollingCentreResponse(pRt.BatchGuid, pRt.UUID, pRt.RecType, pRt.Amount, pRt.IsCheckOut, pRt.UpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerRollingCentreResponse", _ex);
                throw new Exception(_ex.Message);
            }
        }


    }
}
