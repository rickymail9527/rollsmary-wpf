using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.BPlayDataContext;
using RollsMary.Data.RequestModels.BPlay;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.BPlay {

    public class BPlayInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        //Get
        public List<GetBPlaySetResult> GetBPlaySet(GetBPlaySetRt pRt, ref string pMsg) {
            List<GetBPlaySetResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _rtnList = _dc.GetBPlaySet(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayTranDtlResult> GetBPlayTranDtl(GetBPlayTranDtlRt pRt, ref string pMsg) {
            List<GetBPlayTranDtlResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _rtnList = _dc.GetBPlayTranDtl(
                        pRt.pRowID,
                        pRt.pAgentCodeIn,
                        pRt.pBPlayTranRefNo,
                        pRt.pStartDate,
                        pRt.pEndDate,
                        pRt.pSettleDate,
                        pRt.pStatusBPlay,
                        pRt.pGameSite,
                        pRt.pRollTranYearMth,
                        pRt.pLineGrp,
                        pRt.pCageCodeIn,
                        pRt.bPageSize,
                        pRt.bPageNum
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayTranAgentResult> GetBPlayTranAgent(GetBPlayRt pRt, ref string pMsg) {
            List<GetBPlayTranAgentResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _rtnList = _dc.GetBPlayTranAgent(pRt.pBPlayTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCapitalTran_BPlayResult> GetCapitalTran_BPlay(GetBPlayRt pRt, ref string pMsg) {
            List<GetCapitalTran_BPlayResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetCapitalTran_BPlay(pRt.pBPlayRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetIOUTran_BPlayResult> GetIOUTran_BPlay(GetBPlayRt pRt, ref string pMsg) {
            List<GetIOUTran_BPlayResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetIOUTran_BPlay(pRt.pBPlayRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayTranSettleResult> GetBPlayTranSettle(GetBPlayRt pRt, ref string pMsg) {
            List<GetBPlayTranSettleResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetBPlayTranSettle(pRt.pBPlayRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayTranDtlInOutResult> GetBPlayTranDtlInOut(GetBPlayRt pRt, ref string pMsg) {
            List<GetBPlayTranDtlInOutResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetBPlayTranDtlInOut(pRt.pBPlayTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayCommResult> GetBPlayComm(GetBPlayCommRt pRt, ref string pMsg) {
            List<GetBPlayCommResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    var aa = _dc.GetBPlayComm(pRt.pCompNo,
                        pRt.bCageCodeIn,
                        pRt.pCapitalType,
                        pRt.pCustType,
                        pRt.pAgentRatio,
                        pRt.pCurDateTime,
                        pRt.pChipCode,
                        pRt.pCurrCode,
                        pRt.pPlayType,
                        pRt.pAgentCodeIn,
                        pRt.pIsSecretPlay
                        );
                    _rtnList = _dc.GetBPlayComm(pRt.pCompNo,
                        pRt.bCageCodeIn,
                        pRt.pCapitalType,
                        pRt.pCustType,
                        pRt.pAgentRatio,
                        pRt.pCurDateTime,
                        pRt.pChipCode,
                        pRt.pCurrCode,
                        pRt.pPlayType,
                        pRt.pAgentCodeIn,
                        pRt.pIsSecretPlay
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentBalResult> GetAgentBal(GetAgentBal_BPlay pRt, ref string pMsg) {
            List<GetAgentBalResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetAgentBal(pRt.pAgentCodeIn,
                        pRt.pCompNo,
                        pRt.pCurrCode
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptBPlayConfirmSheetResult> GetRptBPlayConfirmSheet(GetRptBPlayConfirmSheetRt pRt, ref string pMsg) {
            List<GetRptBPlayConfirmSheetResult> _rtnLst = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetRptBPlayConfirmSheet(pRt.pRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRollTran_BPlayResult> GetRollTran_BPlay(GetBPlayRt pRt, ref string pMsg) {
            List<GetRollTran_BPlayResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetRollTran_BPlay(pRt.pBPlayTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetBPlayIOURowIDResult> GetBPlayIOURowID(GetBPlayIOURowIDRt pRt, ref string pMsg) {
            List<GetBPlayIOURowIDResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetBPlayIOURowID(pRt.pGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTransferAllTran_BPlayResult> GetTransferAllTran_BPlay(GetTransferAllTran_BPlayRt pRt, ref string pMsg) {
            List<GetTransferAllTran_BPlayResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext()) {
                    _rtnList = _dc.GetTransferAllTran_BPlay(pRt.pGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //Set
        public List<SetBPlaySetResult> SetBPlaySet(SetBPlaySetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetBPlaySetResult> _rtnLst = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBPlaySetResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetBPlaySet(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetBPlayResult> SetBPlay(SetBPlayRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetBPlayResult> _rtnLst = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML_BPlayTranDtl = null;
                    XElement pXML_BPlayTranAgent = null;
                    XElement pXML_BPlayTranDtlInOut = null;

                    string _pXMLStr_BPlayTranDtl = Transform.ToXML<GetBPlayTranDtlResult>(pRt.pBPlayTranDtl_Lst).InnerXml;
                    string _pXMLStr_BPlayTranAgent = Transform.ToXML<GetBPlayTranAgentResult>(pRt.pBPlayTranAgent_Lst).InnerXml;
                    string _pXMLStr_BPlayTranDtlInOut = Transform.ToXML<GetBPlayTranDtlInOutResult>(pRt.pBPlayTranDtlInOut_Lst).InnerXml;

                    pXML_BPlayTranDtl = XElement.Parse(_pXMLStr_BPlayTranDtl);
                    pXML_BPlayTranAgent = XElement.Parse(_pXMLStr_BPlayTranAgent);
                    pXML_BPlayTranDtlInOut = XElement.Parse(_pXMLStr_BPlayTranDtlInOut);

                    _rtnLst = _dc.SetBPlay(pXML_BPlayTranDtl, pXML_BPlayTranAgent, pXML_BPlayTranDtlInOut, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _rtnLst != null && _rtnLst.Count > 0 && pRt.pBPlayModelExtend != null) {
                        if (pRt.pBPlayModelExtend.pFlowCd == "SCMv3_BPlay") {
                            using (DataContext.SUNERP.BPlaytContext.BPlayDataContext _sunerpDc = new DataContext.SUNERP.BPlaytContext.BPlayDataContext(SUNERPConnectionString)) {
                                List<DataContext.SUNERP.BPlaytContext.GetTelebetTranPlayTypeInfoByTelebetTranDtlRIDResult> _playTypeInfoList = _sunerpDc.GetTelebetTranPlayTypeInfoByTelebetTranDtlRID(pRt.pBPlayModelExtend.pTelebetTranDtlRowID).ToList();
                                if (_playTypeInfoList != null && _playTypeInfoList.Count > 0) {
                                    

                                    string _BPlayRefNo = _rtnLst.Select(s => s.BPlayRefNo).FirstOrDefault();

                                    if (!string.IsNullOrEmpty(_BPlayRefNo)) {
                                        List<TelebetTranPlayTypeInfo> _TelebetTranPlayTypeInfoLst = new List<TelebetTranPlayTypeInfo>();
                                        if (!_playTypeInfoList.Where(s => s.PlayType == "BPLAY").Any()) {//不存在才添加
                                            DataContext.SUNERP.BPlaytContext.GetTelebetTranPlayTypeInfoByTelebetTranDtlRIDResult _playTypeInfo = _playTypeInfoList.FirstOrDefault();
                                            if (_playTypeInfo != null) {
                                                _TelebetTranPlayTypeInfoLst.Add(new TelebetTranPlayTypeInfo {
                                                    RowID = 0,
                                                    AdmissionID = _playTypeInfo.AdmissionID,
                                                    PlayType = "BPLAY",
                                                    RefNo = _BPlayRefNo,
                                                    RecordState = "I"
                                                });
                                            }
                                        } else {
                                            DataContext.SUNERP.BPlaytContext.GetTelebetTranPlayTypeInfoByTelebetTranDtlRIDResult _BPlayTypeInfo = _playTypeInfoList.Where(s => s.PlayType == "BPLAY").FirstOrDefault();//一個入場編號只會一張B數單，每次修改的機會比較少，所以直接update了
                                            if (_BPlayTypeInfo != null && _BPlayTypeInfo.RowID > 0 && (_BPlayTypeInfo.RefNo != _BPlayRefNo || _BPlayTypeInfo.BPlayRatio != _BPlayTypeInfo.Ratio)) { //B數單號變了，或者B數單的佔成和TelebetTran的Ratio不同，就需要update
                                                _TelebetTranPlayTypeInfoLst.Add(new TelebetTranPlayTypeInfo {
                                                    RowID = _BPlayTypeInfo.RowID ?? 0,
                                                    AdmissionID = _BPlayTypeInfo.AdmissionID,
                                                    PlayType = "BPLAY",
                                                    RefNo = _BPlayRefNo,
                                                    RecordState = "U"
                                                });
                                            }
                                        }


                                        if (_TelebetTranPlayTypeInfoLst.Count > 0) {
                                            XElement pXML = null;
                                            string _pXMLStr = Transform.ToXML<TelebetTranPlayTypeInfo>(_TelebetTranPlayTypeInfoLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _sunerpDc.SetProcessTelebetTranPlayTypeInfo(pXML, pRt.bMainCompNo, 0, "", 'N', ref pErrCode, ref pMsg);
                                        }
                                    }
                                    

                                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                        //2019-03-18 封頂數需要call api:
                                        try {
                                            string _SCMEndPoint = _dc.GetSysTable().Where(w => w.wItemCode == "SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                                            Api.RequestModels.MemberMaxWinLimitRt _rt = new Api.RequestModels.MemberMaxWinLimitRt();
                                            _rt.admissionId = _playTypeInfoList[0].AdmissionID;
                                            _rt.maxWinLimit = pRt.pBPlayTranDtl_Lst[0].wCapLimitAmt.Value;

                                            Share.Utils.CallApi(_SCMEndPoint, "/api/v3/common/memberMaxWinLimit", _rt, 5000, Share.Utils.CallApiMethod.PUT);
                                        } catch (Exception) {
                                            //如果call api失敗之後不要影響原先的操作
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetBPlaySettleResult> SetBPlaySettle(SetBPlaySettleRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetBPlaySettleResult> _rtnLst = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.SetBPlaySettle(pRt.bMainCompNo, pRt.pRefNo, pRt.pSettleDate, pRt.pIsSettle, pRt.pIsReGen, pRt.pIsDelete, pRt.pUpdBy, pRt.pIsByPassMthComm, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetBPlayExchangeResult> SetBPlayExchange(SetBPlayExchangeRt pRt, ref int? pErrCode, ref string pMsg, ref string pGuid, ref char? pIsRtnTable, ref XElement pRtnTable) {
            List<SetBPlayExchangeResult> _rtnLst = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.SetBPlayExchange(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pBPlayTranRID, pRt.pCompNo, pRt.bCageCodeIn, pRt.bCounter, pRt.pUpdBy, pRt.pAuthBy, pRt.pRunInsert, ref pErrCode, ref pMsg, ref pGuid, ref pIsRtnTable, ref pRtnTable).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranDtlResult> GetTelebetTranDtl(GetTelebetTranDtlRt pRt, ref string pMsg) {

            List<GetTelebetTranDtlResult> _rtnList = null;
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTelebetTranDtl(pRt.pRowID, pRt.pTelebetTranRid).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetTelebetTranDtl(SetTelebetTranDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = null;

            if (pRt == null || pRt.pData == null) {
                throw new Exception(Share.Resources.Lang.global_msgInvalidInputData);
            }

            pRt.pData.wCageCodeIn = pRt.bCageCodeIn;

            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    List<GetTelebetTranDtlResult> _lst = new List<GetTelebetTranDtlResult>();
                    _lst.Add(pRt.pData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranDtlResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);


                    _dc.SetTelebetTranDtl(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTelebetTranDtl", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetBPlaySettleItemSetResult> GetBPlaySettleItemSet(GetBPlaySettleItemSetRt pRt, ref string pMsg) {
            List<GetBPlaySettleItemSetResult> _rtnList = new List<GetBPlaySettleItemSetResult>();
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBPlaySettleItemSet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pCapitalType, pRt.pCustType, pRt.pPlayTypeCode, pRt.pChipCode,
                        pRt.pCurrCode, pRt.pType, pRt.pStatus, pRt.pAgentCodeIn, pRt.pAgentSrcMode, pRt.pAgentCName, pRt.pAgentEName, pRt.pTel,
                        pRt.pLang, pRt.pOpenFrDate, pRt.pOpenToDate, pRt.pCommRate, pRt.pDrinkRate, pRt.pRollingOnly, pRt.pLineGrp).ToList();

                    pMsg = "OK";

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlementSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string SetBPlaySettleItemSet(SetBPlaySettleItemSetRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBPlaySettleItemSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetBPlaySettleItemSet(pXML, pRt.pCompNo, pRt.pLineGrp, pRt.pUpdBy, ref pRtnRecRID, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipResult> GetChip(GetChipRt pRt, ref string pMsg) {
            List<GetChipResult> _rtnList = new List<GetChipResult>();
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetChip(pRt.pCompNo, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChip", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetAgentByCodeResult> GetAgentByCode(GetAgentByCodeRt pRt, ref string pMsg) {
            List<GetAgentByCodeResult> _rtnList = new List<GetAgentByCodeResult>();
            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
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

        public List<GetBPlayTranCommRateHistoryResult> GetBPlayTranCommRateHistory(GetBPlayTranCommRateHistoryRt pRt, ref string pMsg) {
            List<GetBPlayTranCommRateHistoryResult> _rtnLst = null;

            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetBPlayTranCommRateHistory(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBPlayTranCommRateHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayTranCommRateHistoryLstResult> GetBPlayTranCommRateHistoryLst(GetBPlayTranCommRateHistoryLstRt pRt, ref string pMsg) {
            List<GetBPlayTranCommRateHistoryLstResult> _rtnLst = null;

            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetBPlayTranCommRateHistoryLst(pRt.pRefNo, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBPlayTranCommRateHistoryLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetBPlayTranCommRateHistoryResult> SetBPlayTranCommRateHistory(SetBPlayTranCommRateHistoryRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetBPlayTranCommRateHistoryResult> _rtnLst = null;

            try {
                using (BPlayDataContext _dc = new BPlayDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetBPlayTranCommRateHistoryResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetBPlayTranCommRateHistory(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetBPlayTranCommRateHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BPlaytContext.GetBPlayAgentProfileExtResult> GetBPlayAgentProfileExt(GetBPlayAgentProfileExtRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.BPlaytContext.GetBPlayAgentProfileExtResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.BPlaytContext.BPlayDataContext _dc = new DataContext.SUNERP.BPlaytContext.BPlayDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBPlayAgentProfileExt(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }

                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBPlayAgentProfileExt", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.BPlaytContext.CheckCanBPlayMaxRatioResult> CheckCanBPlayMaxRatio(CheckCanBPlayMaxRatioRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.BPlaytContext.CheckCanBPlayMaxRatioResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.BPlaytContext.BPlayDataContext _dc = new DataContext.SUNERP.BPlaytContext.BPlayDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<CheckCanBPlayMaxRatioModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.CheckCanBPlayMaxRatio(pXML).ToList();
                    pMsg = "OK";
                }

                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckCanBPlayMaxRatio", _ex);
                throw new Exception(_ex.Message);
            }

        }
    }
}