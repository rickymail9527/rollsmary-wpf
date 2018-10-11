using AcsFabric.Data.Helper;
using FaceProcess.Share.Models;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.WebApiOperateDbContext;
using RollsMary.Data.RequestModels.WebApiOperateDb;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Operate;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.WebApiOperateDb {
    public class WebApiOperateDbInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        public WebApiOperateDbInfo() {

        }

        public List<OPDB_GetValue_CheckBindingOperateRefNoResult> OPDB_GetValue_CheckBindingOperateRefNo(OPDB_GetValue_CheckBindingOperateRefNoRt pRt, ref string pMsg) {
            List<OPDB_GetValue_CheckBindingOperateRefNoResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_CheckBindingOperateRefNo(pRt.pOperateRefNo, pRt.pHoldAmt).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_CheckBindingOperateRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetOperateTranStatus_ByRefNoResult> OPDB_GetOperateTranStatus_ByRefNo(OPDB_GetValue_ByCodeKeyListRt pRt, ref string pMsg) {
            List<OPDB_GetOperateTranStatus_ByRefNoResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpCodeKeyModel>(pRt.pOpKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OPDB_GetOperateTranStatus_ByRefNo(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetOperateTranStatus_ByRefNo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetValue_GetAgentAnyTran(OPDB_GetValue_GetAgentAnyTranRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPDB_GetValue_GetAgentAnyTran(pRt.pAgentCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetAgentAnyTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_UpdateRollTranDtlOperateResult> OPDB_GetValue_UpdateRollTranDtlOperate(string pOperateRefNo, ref string pMsg) {
            try {
                List<OPDB_GetValue_UpdateRollTranDtlOperateResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.OPDB_GetValue_UpdateRollTranDtlOperate(pOperateRefNo).ToList();
                }
                pMsg = "OK";
                return _return;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_UpdateRollTranDtlOperate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetOperateRollingForCounterResult> OPDB_GetOperateRollingForCounter(OPDB_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            List<OPDB_GetOperateRollingForCounterResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetOperateRollingForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize, pRt.pXML, ref pMsg).ToList();
                    #region 與RollingInfo(GetOperateRollingForCounter)重複了
                    //if (_rtnList != null) {
                    //    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                    //    //mAgent
                    //    _keyList.AddRange(
                    //               (from o in _rtnList
                    //                group o by o.wAgentCodeIn into g
                    //                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                    //                );
                    //    //mAgent
                    //    _keyList.AddRange(
                    //               (from o in _rtnList
                    //                group o by o.wIntroducer into g
                    //                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                    //               );
                    //    //mUsr
                    //    _keyList.AddRange(
                    //         (from o in _rtnList
                    //          group o by o.wUpdBy into g
                    //          select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                    //        );



                    //    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                    //    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    //    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    //    List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                    //    if (pMsg == "OK") {
                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => {
                    //            var v = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault();
                    //            if (!String.IsNullOrWhiteSpace(v)) {
                    //                o.wAgentCName = v;
                    //            }
                    //        });
                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => {
                    //            var v = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault();
                    //            if (!String.IsNullOrWhiteSpace(v)) {
                    //                o.wAgentCode_Display = v;
                    //            }
                    //        });

                    //        //mAgent
                    //        _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());

                    //        //mUsr
                    //        _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                    //    }

                    //} 
                    #endregion
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetOperateRollingForCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetOperateRollingForCounterResult> OPDB_GetValue_GetOperateRollingForCounter(OPDB_GetValue_GetOperateRollingForCounterRt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetOperateRollingForCounterResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetValue_GetOperateRollingForCounter(pRt.pCompNo, pRt.pCageCodeIn, pRt.pDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetOperateRollingForCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public decimal? OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(OPDB_GetShiftRollingAmt_GetOperationCounterBalAuditRt pRt, ref string pMsg) {
            decimal? _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit(pRt.pCompNo, pRt.pDate, pRt.pShift, pRt.pExcludeAgentCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long? OPDB_GetOperateTranDtlRowID_GetCardCode(OPDB_GetOperateTranDtlRowID_GetCardCodeRt pRt, ref string pMsg) {
            long? _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetOperateTranDtlRowID_GetCardCode(pRt.pRefNo, ref _rtn);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetOperateTranDtlRowID_GetCardCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> OPDB_GetValue_GetOperateTranDtl_PLACE(OPDB_GetValue_GetOperateTranDtl_PLACERt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetOperateTranDtl_PLACEResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_GetOperateTranDtl_PLACE(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetOperateTranDtl_PLACE", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRollingLatest3MonthsResult> OPDB_GetValue_GetRollingLatest3Months(OPDB_GetValue_GetRollingLatest3MonthsRt pRt, ref string pMsg) {
            List<OPDB_GetValue_GetRollingLatest3MonthsResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OPDB_GetValue_GetRollingLatest3Months(pRt.pXML).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_GetRollingLatest3Months", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetReportOperateCompOptLst_REPORTResult> OPDB_GetReportOperateCompOptLst_REPORT(ref string pMsg) {
            List<OPDB_GetReportOperateCompOptLst_REPORTResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.OPDB_GetReportOperateCompOptLst_REPORT().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetReportOperateCompOptLst_REPORT", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetValue_SetPlaceQuitRollTran(OPDB_GetValue_SetPlaceQuitRollTranRt pRt, ref int? pCntProblemOperateStatusFirst, ref int? pCntProblemOperateStatusSecond, ref string pMessage, ref string pMsg) {
            int _rtn = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.OPDB_GetValue_SetPlaceQuitRollTran(pRt.pXML, pRt.bMainCompNo, pRt.pCompNo, pRt.pCustWinLoss, pRt.pUpdBy, pRt.bActionType, ref pCntProblemOperateStatusFirst, ref pCntProblemOperateStatusSecond, ref pMessage, ref pMsg);
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetValue_SetPlaceQuitRollTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_eRollTranRecordInsertXMLResult> OPDB_GetValue_eRollTranRecordInsertXML(OPDB_GetValue_eRollTranRecordInsertXMLRt pRt, ref string pMsg) {
            List<OPDB_GetValue_eRollTranRecordInsertXMLResult> _rtn = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _rtn = _dc.OPDB_GetValue_eRollTranRecordInsertXML(pRt.pRefNoOperate, pRt.pTranNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetValue_eRollTranRecordInsertXML", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(OPDB_GetCRMOperateOrForeignCountPeriod_ByAgentCodeInRt pRt, ref string pMsg) {
            List<OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeInResult> _rtnList = null;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _rtnList = _dc.OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OPDB_GetCntValidOpRefNo_SetTransferCentre(string pOperateRefNo) {
            int? _cntValidOpRefNo = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.OPDB_GetCntValidOpRefNo_SetTransferCentre(pOperateRefNo, ref _cntValidOpRefNo);
                }
                return _cntValidOpRefNo ?? 0;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("OPDB_GetCntValidOpRefNo_SetTransferCentre", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMOperateCompResult> GetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            try {
                List<GetRptMOperateCompResult> _rslt = null;
                using (WebApiOperateDbDataContext _spDbCtx = new WebApiOperateDbDataContext(connectionString)) {
                    _rslt = _spDbCtx.GetRptMOperateComp(pRowId, pCompGroup, pStatus, pIsoutside).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateWinLossCompResult> GetRptOperateWinLossComp(string pType, long pOperateCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType, string pCurrCodeType) {
            try {
                List<GetRptOperateWinLossCompResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType, pCurrCodeType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                       string pShowType, string pCurrCodeType, int? pIntroduceMode, long? pOperateCompRID) {
            try {
                List<GetRptOperateWinLossCustResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pCurrCodeType, pIntroduceMode, pOperateCompRID).ToList();

                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateCapitalByMonthlyResult> GetRptOperateCapitalByMonthly(string pAgentCodeIn, string pYearMth, DateTime? pFromDate, DateTime? pToDate, string pIsSummary, int? pIntroduceMode, long? pOperateCompRID) {
            try {
                List<GetRptOperateCapitalByMonthlyResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFromDate, pToDate, pIsSummary, pIntroduceMode, pOperateCompRID).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRptFollowerResult> OPDB_GetValue_GetRptFollower(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            try {
                List<OPDB_GetValue_GetRptFollowerResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.OPDB_GetValue_GetRptFollower(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OPDB_GetValue_GetRptSpecialMarkerResult> OPDB_GetValue_GetRptSpecialMarker(OPDB_GetValue_ByTableCodeKeyListRt pRt) {
            try {
                List<OPDB_GetValue_GetRptSpecialMarkerResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.OPDB_GetValue_GetRptSpecialMarker(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateCust_TopAnalysisResult> OPDB_GetRptOperateCust_TopAnalysis(OPDB_GetValue_GetRefNoRt pRt) {
            try {
                List<GetRptOperateCust_TopAnalysisResult> _return = null;
                using (WebApiOperateDbDataContext _db = new WebApiOperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpRefNoModel>(pRt.pOpRefNoList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _return = _db.GetRptOperateCust_TopAnalysis(_pXml).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OpCustBlackListModel> GetCustBlackList(GetCustBlackListRt pRt, ref string pMsg) {

            List<OpCustBlackListModel> _rtnLst = new List<OpCustBlackListModel>();
            List<GetCustBlackListResult> _backCustLst = new List<GetCustBlackListResult>();
            List<OpPersonIdentityModel> _perLst = new List<OpPersonIdentityModel>();
            List<OpCustBlackModel> _custLst = new List<OpCustBlackModel>();
            List<OpCustPhotoModel> _custPhotoLst = new List<OpCustPhotoModel>();
            List<GetCustPhotoByDocumentResult> _photoLst = new List<GetCustPhotoByDocumentResult>();
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    List<GetCustBlackListResult> _getCustLst = _dc.GetCustBlackList(pRt.pAgentCodeIn, pRt.pCust).ToList();

                    if (_getCustLst != null && _getCustLst.Count > 0) {
                        _custLst = (from o in _getCustLst
                                    select new OpCustBlackModel {
                                        AgentCodeIn = o.wAgentCodeIn,
                                        CustCName = o.wCustCName,
                                        CustomerID = o.RowID ?? 0,
                                        IsFromParam = "Y",
                                        NickName = o.wNickName
                                    }).ToList();

                        _backCustLst = _getCustLst.Where(r => r.wIsBlackList == 'Y').ToList();

                        //获取本地客人图片
                        List<GetCustBlackListResult> _custHavePhotoLst = (from o in _getCustLst
                                                                          where o.wHavephoto == 'Y'
                                                                          group o by o.RowID into g
                                                                          select new GetCustBlackListResult {
                                                                              RowID = g.Key
                                                                          }).ToList();
                        GetCustPhotoByDocumentRt _docRt = new GetCustPhotoByDocumentRt() {
                            pLst = _custHavePhotoLst
                        };
                        _photoLst = GetCustPhotoByDocument(_docRt, ref pMsg);

                        if (_backCustLst != null && _backCustLst.Count > 0) {

                            #region 識別並獲取相似客人
                            //识别
                            List<DetectFaceModel> _modelLst = new List<DetectFaceModel>();
                            if (_photoLst != null && _photoLst.Count() > 0) {
                                _custPhotoLst = (from o in _photoLst
                                                 select new OpCustPhotoModel {
                                                     CustomerID = o.wRefRID,
                                                     Photo = o.wFileDataByte
                                                 }).ToList();

                                foreach (byte[] _fileDataByte in _photoLst.Select(r => r.wFileDataByte).ToList()) {
                                    System.Drawing.Image _image = Utils.GetImageFrmByte(_fileDataByte);
                                    System.Drawing.Image _newImage = Utils.ScaleImage(_image, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE);
                                    byte[] _result = Utils.ImageToByteArray(_newImage);
                                    System.Drawing.Size _imageSize = Utils.GetImageSize(_result);
                                    DetectFaceModel _model = new DetectFaceModel() {
                                        image_byte_array = _result,
                                        image_width = _imageSize.Width,
                                        image_height = _imageSize.Height,
                                        max_image_size = 300
                                    };
                                    _modelLst.Add(_model);
                                }
                            }
                            if (_modelLst.Count > 0) {
                                foreach (DetectFaceModel _detectFaceModel in _modelLst) {
                                    string _errCode = string.Empty;
                                    GetDetectFaceRt _rt = new GetDetectFaceRt() {
                                        pDetectFaceModel = _detectFaceModel

                                    };
                                    List<OpFaceModel> _detectList = GetDetectFace(_rt, ref _errCode, ref pMsg);
                                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                        if (_detectList != null && _detectList.Count > 0) {
                                            List<string> _faceIdList = _detectList.Select(s => s.FaceId).ToList();
                                            GetIdentifyFaceListRt _perRt = new GetIdentifyFaceListRt() { pFaceIdList = _faceIdList };
                                            _perLst.AddRange(GetIdentifyFaceList(_perRt, ref pMsg));

                                        }
                                    }
                                }
                            }
                            //获取相似客人信息
                            if (_perLst.Count() > 0) {
                                //傳參數，從db找出Cust信息
                                List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                                _keyList.AddRange(
                                        (from p in _perLst
                                         group p by p.name into g
                                         select new OpTableCodeKeyModel() { wTableName = "eOperateTran_wRefNo", wKey = g.Key }).ToList()
                                    );
                                _keyList.AddRange(
                                        (from p in _perLst
                                         group p by p.person_guid into g
                                         select new OpTableCodeKeyModel() { wTableName = "eOperateTran_wFaceGroupGuid", wKey = g.Key }).ToList()
                                    );

                                XElement _pXml;
                                string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_keyList).InnerXml;
                                _pXml = XElement.Parse(_pXmlStr);

                                //获取相似客人信息
                                List<GetOperateTranInfo_IdentifyFaceResult> _infoList = _dc.GetOperateTranInfo_IdentifyFace(_pXml).ToList();
                                if (_infoList != null && _infoList.Count() > 0) {
                                    _custLst.AddRange(_infoList.Select(s => new OpCustBlackModel() { CustomerID = s.wCustomerRID ?? 0, CustCName = s.wCustCName, AgentCodeIn = s.wAgentCodeIn, IsFromParam = "N", NickName = s.wCustNickName }));
                                }
                            }
                            #endregion

                            List<OpCustBlackModel> _custInfo = (from o in _custLst
                                                                group o by new { o.AgentCodeIn, o.AgentDisplay, o.CustomerID, o.CustCName, o.IsFromParam, o.NickName } into g
                                                                select new OpCustBlackModel {
                                                                    AgentCodeIn = g.Key.AgentCodeIn,
                                                                    AgentDisplay = g.Key.AgentDisplay,
                                                                    CustCName = g.Key.CustCName,
                                                                    CustomerID = g.Key.CustomerID,
                                                                    IsFromParam = g.Key.IsFromParam,
                                                                    NickName = g.Key.NickName
                                                                }).ToList();
                            OpCustBlackListModel _opModel = new OpCustBlackListModel() {
                                wCustLst = _custInfo,
                                wPhotoLst = _custPhotoLst
                            };

                            _rtnLst.Add(_opModel);

                        }



                    } else {
                        pMsg = Lang.txtxFailedTofind + Lang.global_txtCustomer;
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
        public List<GetCustPhotoByDocumentResult> GetCustPhotoByDocument(GetCustPhotoByDocumentRt pRt, ref string pMsg) {
            var _rtnList = new List<GetCustPhotoByDocumentResult>();
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr = Transform.ToXML<GetCustBlackListResult>(pRt.pLst).InnerXml;
                    XElement pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetCustPhotoByDocument(pXML, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region OpApi

        public List<OPAPI_GetOpsCustBlackList_BetTranResult> OPAPI_GetOpsCustBlackList_BetTran(OPAPI_GetOpsCustBlackList_BetTranRt pRt, ref string pMsg) {
            var _rtnList = new List<OPAPI_GetOpsCustBlackList_BetTranResult>();
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr = Transform.ToXML<OPAPI_GetOpsCustBlackList_BetTranModel>(pRt.pLst).InnerXml;
                    XElement pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.OPAPI_GetOpsCustBlackList_BetTran(pXML).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public OPAPI_GetInvoiceInfoResult OPDB_GetInvoiceInfoResult(OPAPI_GetInvoiceInfoRt pRt, ref string pMsg) {
            try {
                OPAPI_GetInvoiceInfoResult _return = null;
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.OPAPI_GetInvoiceInfo(pRt.RefNo).FirstOrDefault();
                }
                pMsg = "OK";
                return _return;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// API 2.SetCustImage
        /// Parameters:
        ///- RefNo(e.g.YTA000001)
        ///- CustNo(e.g.001010000010)
        ///-  ImageBytes jpg in byte[])
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public bool OPAPI_SetCustImage(OPAPI_SetCustImageRt pRt, ref string pMsg) {

            System.Drawing.Size _imageSize = Utils.GetImageSize(pRt.ImageBytes);
            GetDetectFaceRt _rt = new GetDetectFaceRt();
            _rt.bMainCompNo = 10;
            _rt.pDetectFaceModel = new DetectFaceModel() {
                image_byte_array = pRt.ImageBytes,
                image_width = _imageSize.Width,
                image_height = _imageSize.Height,
                max_image_size = 300
            };
            string _code = null;

            List<OpFaceModel> _result = GetDetectFace(_rt, ref _code, ref pMsg);
            if (_result != null && _result.Count() > 0) {
                SetOperateTranFace(pRt.RefNo, _result, ref pMsg);
                if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                    return true;
                }
            } else {
                pMsg = "圖片識別不出" + pMsg;
            }

            return false;
        }

        /// <summary>
        /// 保存face圖,如果是eOperateTran->wFaceGroupGuid有值 ，則調用add_photo，否則add_person
        /// </summary>
        private void SetOperateTranFace(string pRefNo, List<OpFaceModel> pFaceData, ref string pMsg) {
            //從Db取得TranInfo
            string _addPhotoUrl = __FaceProcessWebApiAdress + "/V1/add_photo";
            string _addPersonUrl = __FaceProcessWebApiAdress + "/V1/add_person";
            try {
                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();

                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    OPAPI_GetOperateTranInfo_ByRefNoResult _tranInfoResult = _dc.OPAPI_GetOperateTranInfo_ByRefNo(pRefNo).FirstOrDefault();
                    if (_tranInfoResult == null) {
                        pMsg = "msg_error_OperateTranInfoNotExist";
                        return;
                    }

                    //加圖到Face WebApi
                    var _response = (string)null;

                    //加圖到RollsMary_doc
                    List<WS_OP.OpDocumentModel> _facePhotoList = new List<WS_OP.OpDocumentModel>();

                    foreach (var _faceItem in pFaceData) {
                        //wFaceGroupGuid的值為null, add_person
                        Guid? _photoGuid = null;
                        if (_tranInfoResult.wFaceGroupGuid == null) {
                            _response = FaceProcess.Share.Func.PostRequest(
                                _addPersonUrl,
                                 JsonConvert.SerializeObject(new AddPersonModel() {
                                     group_name = _tranInfoResult.wRefNo,
                                     image_byte_array = _faceItem.ImageArray
                                 })
                                 );

                            if (_response != null) {
                                AddPersonResultModel _apResult = JsonConvert.DeserializeObject<AddPersonResultModel>(_response);
                                if (_apResult != null && _apResult.code != "0") {
                                    pMsg = _apResult.msg;
                                    return;
                                }
                                if (_apResult != null && !string.IsNullOrEmpty(_apResult.person_guid)) {
                                    //設置值 ，第二次時則Add Photo,
                                    _tranInfoResult.wFaceGroupGuid = new Guid(_apResult.person_guid);
                                    //save wFaceGroupGuid to db
                                    _dc.OPDB_SetOperateTranFaceGroupGuid(_tranInfoResult.wOperateTranRID, _tranInfoResult.wFaceGroupGuid);

                                    //從FaceWebApi獲得某個Group的第一張圖片，因為Add Person(Group)時沒有返回圖片Guid，所以要再找一次
                                    _photoGuid = GetFaceGroupFirstPhotoGruid(_apResult.person_guid, ref pMsg);
                                }
                            }


                        } else {
                            //有值, add_photo
                            _response = FaceProcess.Share.Func.PostRequest(
                                _addPhotoUrl,
                                 JsonConvert.SerializeObject(new AddPhotoModel() {
                                     group_guid = _tranInfoResult.wFaceGroupGuid.Value.ToString(),
                                     image_byte_array = _faceItem.ImageArray
                                 })
                                 );

                            if (_response != null) {
                                AddPhotoResultModel _apResult = JsonConvert.DeserializeObject<AddPhotoResultModel>(_response);

                                if (_apResult != null && _apResult.code != "0") {
                                    pMsg = _apResult.msg;
                                    return;
                                }

                                if (_apResult != null && !string.IsNullOrEmpty(_apResult.photo_guid)) {
                                    //_apResult.photo_guid
                                    _photoGuid = new Guid(_apResult.photo_guid);

                                }

                            }
                        }


                        //加圖到doc
                        _facePhotoList = new List<WS_OP.OpDocumentModel>();
                        _facePhotoList.Add(new WS_OP.OpDocumentModel() {
                            RowID = 0,
                            wCageCodeIn = _tranInfoResult.wCageCodeIn,
                            wCompNo = _tranInfoResult.wCompNo,
                            wRefTable = "eOperateTran",
                            wRefRID = _tranInfoResult.wOperateTranRID,
                            wFileDataStreamID = _photoGuid,
                            wStatus = 'A',
                            wType = "PHOTO",
                            wUpdDt = DateTime.Now,
                            wCategory = "OPERATETRAND_FACE",
                            wDesc = _tranInfoResult.wCustCName,
                            wDocExt = ".jpg",
                            wDocName = _tranInfoResult.wRefNo,
                            wUpdBy = null,
                            wSysRemark = _tranInfoResult.wCustCName


                        });
                        //doc
                        //WS_OP.OP_SetDocumentRt _docRt = new WS_OP.OP_SetDocumentRt() {
                        //    bActionType = 'I',
                        //    pDocumentModel = _facePhotoList.ToArray(),
                        //    pByteFile = _faceItem.ImageArray,
                        //    bMainCompNo = pRt.bMainCompNo
                        //};
                        //客人修改為營運Db
                        int? _ErrorCode = null;
                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<WS_OP.OpDocumentModel>(_facePhotoList).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        string _docMsg = string.Empty;
                        var _docRtn = _dc.OPDB_SetDocument(pXML, 'I', 10, _faceItem.ImageArray, 'N', string.Empty, ref _ErrorCode, ref _docMsg);
                        if (!string.IsNullOrEmpty(_docMsg) && _docMsg != "OK") {
                            pMsg = _docMsg;
                            return;
                        }



                    }//end for 加圖到face WebApi

                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }
        #endregion


        #region FaceProcess
        private string __FaceProcessWebApiAdress = AcsUtils.GetWebConfigValue("FaceProcessWebApiAdress");
        public List<OpFaceModel> GetDetectFace(GetDetectFaceRt pRt, ref string pCode, ref string pMsg) {
            if (string.IsNullOrEmpty(__FaceProcessWebApiAdress)) {
                throw new Exception("請先設置FaceProcessWebApiAdress Config");
            }
            List<OpFaceModel> _rtnList = new List<OpFaceModel>();
            string _detactFaceApiAddress = __FaceProcessWebApiAdress + "/V1/detect_face";
            try {
                var _response = FaceProcess.Share.Func.PostRequest(
                                 _detactFaceApiAddress,
                                 JsonConvert.SerializeObject(pRt.pDetectFaceModel)
                             );
                if (_response != null) {
                    DetectFaceResultModel _dfResult = JsonConvert.DeserializeObject<DetectFaceResultModel>(_response);
                    if (_dfResult != null) {
                        pCode = _dfResult.code;
                        if (_dfResult.code != "0") {
                            pMsg = _dfResult.msg;
                        }
                        if (_dfResult.face_list == null || _dfResult.face_list.Count() == 0) {
                            return _rtnList;
                        }

                        _rtnList = _dfResult.face_list.Select(s =>
                                new OpFaceModel() {
                                    FaceId = s.FaceId,
                                    ImageArray = s.ImageArray,
                                    Height = s.Height,
                                    Width = s.Width,
                                    Top = s.Top,
                                    Left = s.Left,
                                    Age = s.Age,
                                    FacialHair = s.FacialHair,
                                    IsSmiling = s.IsSmiling,
                                    PersonName = s.PersonName,
                                    Gender = s.Gender
                                }).ToList();
                    }
                }
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<OpPersonIdentityModel> GetIdentifyFaceList(GetIdentifyFaceListRt pRt, ref string pMsg) {
            List<OpPersonIdentityModel> _personIdentityList = new List<OpPersonIdentityModel>();
            string _identifyApiAddress = __FaceProcessWebApiAdress + "/V1/identify_face";
            try {

                foreach (string pFaceId in pRt.pFaceIdList) {
                    //從WebApi返回相似的圖
                    string _response = (string)null;
                    _response = FaceProcess.Share.Func.PostRequest(
                        _identifyApiAddress,
                          JsonConvert.SerializeObject(new IdentifyFaceModel() {
                              photo_guid = pFaceId
                          })
                          );

                    if (_response != null) {
                        IdentifyFaceResultModel _ifResult = JsonConvert.DeserializeObject<IdentifyFaceResultModel>(_response);
                        if (_ifResult != null && _ifResult.person_list != null && _ifResult.person_list.Count > 0) {
                            //返回的List
                            List<OpPersonIdentityModel> _perLst = (from o in _ifResult.person_list
                                                                   select new OpPersonIdentityModel {
                                                                       FaceId = pFaceId,
                                                                       person_guid = o.person_guid,
                                                                       name = o.name,
                                                                       photo_cnt = o.photo_cnt
                                                                   }).ToList();
                            _personIdentityList.AddRange(_perLst);

                        }
                    }
                }
                return _personIdentityList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        /// <summary>
        /// 獲得某個Group的第一張圖片，因為Add Person(Group)時沒有返回圖片Guid，所以要再找一次
        /// </summary>
        private Guid? GetFaceGroupFirstPhotoGruid(string pPerson_guid, ref string pMsg) {
            string _address = __FaceProcessWebApiAdress + "/V1/list_group_photos";
            Guid? _photoGruid = null;
            try {
                var _response = FaceProcess.Share.Func.PostRequest(
                                 _address,
                                  JsonConvert.SerializeObject(new GetPersonPhotosModel() {
                                      group_guid = pPerson_guid
                                  })
                              );

                if (_response != null) {
                    GetPersonPhotosResultModel _gapResult = JsonConvert.DeserializeObject<GetPersonPhotosResultModel>(_response);

                    if (_gapResult != null && _gapResult.code != "0") {
                        pMsg = _gapResult.msg ?? "";
                        return null;
                    }

                    if (_gapResult != null && _gapResult.photo_guid_list.Count() > 0) {
                        _photoGruid = new Guid(_gapResult.photo_guid_list.FirstOrDefault());
                    }

                }
                return _photoGruid;
            } catch (Exception _ex) {

                pMsg = _ex.Message;
                return null;
            }
        }
        #endregion

        public void OPAPI_SetOperateTableHis(OPAPI_SetOperateTableHisRt pRt, ref string pMsg) {
            var _rtn = new OPAPI_SetOperateTableHisResult();
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = XElement.Parse(pRt.pXMLStr);
                    _rtn = _dc.OPAPI_SetOperateTableHis(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPAPI_GetOperateTableHisListResult> OPAPI_GetOperateTableHisList(OPAPI_GetOperateTableHisListRt pRt, ref string pMsg) {
            try {
                List<OPAPI_GetOperateTableHisListResult> _return = null;
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.OPAPI_GetOperateTableHisList(pRt.pOperateTranRID).ToList();
                }
                pMsg = "OK";
                return _return;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public void OPAPI_SetOpFollowStaffStatus(OPAPI_SetOpFollowStaffStatusRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPAPI_SetOpFollowStaffStatus(pRt.pFollowBy, pRt.pStatus, pRt.pRejectReason, pRt.pRemark, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<OPAPI_GetOpFollowStaffInfoResult> OPAPI_GetOpFollowStaffInfo(OPAPI_GetOpFollowStaffInfoRt pRt, ref string pMsg) {
            try {
                List<OPAPI_GetOpFollowStaffInfoResult> _return = null;
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.OPAPI_GetOpFollowStaffInfo(pRt.pFollowBy).ToList();

                    if (_return != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        _keyList.AddRange(
                             (from o in _return
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString()}).ToList()
                            );
                        _keyList.AddRange(
                            (from o in _return
                             group o by o.wDutyLocation into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key}).ToList()
                           );
                        _keyList.AddRange(
                            (from o in _return
                             group o by o.wToLocation into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key }).ToList()
                           );
                        _keyList.AddRange(
                            (from o in _return
                             group o by o.wDutySiteCode into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key}).ToList()
                           );
                        _keyList.AddRange(
                            (from o in _return
                             group o by o.wToSiteCode into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key}).ToList()
                           );
                        WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _return.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookUp
                            _return.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                            _return.ForEach(o => o.wDutySiteCodeName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                            _return.ForEach(o => o.wToLocationName = _valueList.Where(s => s.wKey == o.wToLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                            _return.ForEach(o => o.wToSiteCodeName = _valueList.Where(s => s.wKey == o.wToSiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        }
                    }
                }
                pMsg = "OK";
                return _return;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOperateTranFollowMovementStatus(OPAPI_SetOperateTranFollowMovementStatusRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPAPI_SetOperateTranFollowMovementStatus(pRt.pOperateTranFollowMovementRid, pRt.pOpFollowStaffRID, pRt.pStatus, pRt.pRejectReason, pRt.pRemark, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOperateTranFollowDtlStatus(OPAPI_SetOperateTranFollowDtlStatusRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPAPI_SetOperateTranFollowDtlStatus(pRt.pOperateTranFollowDtlRid, pRt.pOpFollowStaffRID, pRt.pStatus, pRt.pRejectReason, pRt.pRemark, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOpStaffLocationMovementStatus(OPAPI_SetOpStaffLocationMovementStatusRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPAPI_SetOpStaffLocationMovementStatus(pRt.pOpStaffLocationMovementRid, pRt.pStatus, pRt.pRejectReason, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPAPI_GetOpStaffLocationMovementInfoResult> OPAPI_GetOpStaffLocationMovementInfo(OPAPI_GetOpStaffLocationMovementInfoRt pRt, ref string pMsg) {
            try {
                List<OPAPI_GetOpStaffLocationMovementInfoResult> _return = null;
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.OPAPI_GetOpStaffLocationMovementInfo(pRt.pFollowBy).ToList();
                }
                pMsg = "OK";
                return _return;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<OPAPI_GetOperateTranFollowListResult> OPAPI_GetOperateTranFollowList(OPAPI_GetOperateTranFollowListRt pRt, ref string pMsg) {
            try {
                List<OPAPI_GetOperateTranFollowListResult> _return = null;
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _return = _dc.OPAPI_GetOperateTranFollowList(pRt.pFollowBy, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _return;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OPAPI_SetOperateTranFollowStatus(OPAPI_SetOperateTranFollowStatusRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            try {
                using (WebApiOperateDbDataContext _dc = new WebApiOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OPAPI_SetOperateTranFollowStatus(pRt.pFollowType, pRt.pFollowGroupID, pRt.pOpFollowStaffRID, pRt.pStatus, pRt.pRejectReason, pRt.pRemark, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
