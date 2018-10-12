using AcsFabric.Data.Helper;
using FaceProcess.Share.Models;
using Newtonsoft.Json;
using PushSharp;
using PushSharp.Android;
using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.OperateDb;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Operate;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Web;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.OperateDb {
    public class OperateDbInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        public object OP_RouteHist { get; private set; }
        public List<GetEnquiryTranLogResult> GetEnquiryTranLog(GetEnquiryTranLogRt pRt, ref string pMsg) {
            List<GetEnquiryTranLogResult> _rtnList = new List<GetEnquiryTranLogResult>();
            try {

                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    List<GetEnquiryTranLogLstByIsSetLineGrpResult> _grList = new List<GetEnquiryTranLogLstByIsSetLineGrpResult>();
                    XElement pXML = null;
                    int? errCode = 0;

                    _grList = _dc.GetEnquiryTranLogLstByIsSetLineGrp().ToList();

                    if (_grList != null && _grList.Count > 0) {
                        WS_OP.OP_GetAgent_ByKeyLstRt _valueRt = new WS_OP.OP_GetAgent_ByKeyLstRt();
                        List<WS_OP.GetEnquiryTranLogLstByIsSetLineGrpResult> ageList = new List<WS_OP.GetEnquiryTranLogLstByIsSetLineGrpResult>();

                        _rtnList.ForEach(r => ageList.Add(new WS_OP.GetEnquiryTranLogLstByIsSetLineGrpResult() {
                            wAgentCodeIn = r.wAgentCodeIn
                        }));

                        _valueRt._Lst = ageList.ToArray();
                        List<WS_OP.OP_GetAgent_ByKeyLstResult> _valueList = _os.OP_GetAgent_ByKeyLst(_valueRt, ref pMsg).ToList();

                        string _strXML = Transform.ToXML<WS_OP.OP_GetAgent_ByKeyLstResult>(_valueList).InnerXml;
                        pXML = XElement.Parse(_strXML);

                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEnquiryTranLog(pXML, pRt.pCompNo, pRt.pLineGrp, pRt.pDataCode, pRt.pOperation,
                            pRt.pLogDesc, pRt.pAgentCodeIn, pRt.pUpdBy, pRt.pFromDate, pRt.pToDate, pRt.bSort,
                            pRt.bPageNum, pRt.bPageSize, ref errCode, ref pMsg).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList = (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList();

                        //mUsr(mUsr_wUpdBy)
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wAuthBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //mTranLogTable
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wDataCode into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mTranLogTable", wKey = g.Key.ToString() }).ToList()
                            );

                        //mCompany
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wCompNo into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        List<WS_OP.OP_GetValue_GetEnquiryTranLogResult> _valueList = _os.OP_GetValue_GetEnquiryTranLog(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            WS_OP.OP_GetValue_GetEnquiryTranLogResult opR = new WS_OP.OP_GetValue_GetEnquiryTranLogResult();
                            //mAgent
                            _rtnList.ToList().ForEach(o => {
                                opR = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").FirstOrDefault();
                                o.wAgentCode = opR.wValue1;
                                o.wAgentCode_Display = opR.wValue2;
                            });

                            //mUsr(mUsr_wUpdBy)
                            _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValue1).FirstOrDefault());

                            //mUsr(mUsr_wAuthBy)
                            _rtnList.ToList().ForEach(o => o.wAuthByCName = o.wAuthBy.ToString().Trim() == "0" ? "系統操作" : _valueList.Where(s => s.wKey == o.wAuthBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValue1).FirstOrDefault());

                            //mCompany
                            _rtnList.ToList().ForEach(o => o.wCompCName = _valueList.Where(s => s.wKey == o.wCompNo.ToString() && s.wTableName == "mCompany").Select(c => c.wValue1).FirstOrDefault());

                            //mTranLogTable
                            _rtnList.ToList().ForEach(o => o.wDataCName = _valueList.Where(s => s.wKey == o.wDataCode.ToString() && s.wTableName == "mTranLogTable").Select(c => c.wValue1).FirstOrDefault());

                        }
                    } else {
                        pMsg = "OK";
                    }
                }

                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompDtlResult> GetOperateCompDtl(GetOperateCompDtlRt pRt, ref string pMsg) {
            List<GetOperateCompDtlResult> _rtnList = new List<GetOperateCompDtlResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompDtl(pRt.pRowID, pRt.pCompRID, pRt.pAgentCodeIn, pRt.pStatus, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList = (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList();

                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateCompDtlResult> _valueList = _os.OP_GetValue_OperateCompDtl(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValue).FirstOrDefault());

                        }

                    } else {
                        pMsg = "OK";
                    }
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompDtlResult> GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCompDtlResult>();
            try {
                pMsg = "OK";
                if (pRt.pCompRID <= 0 || pRt.pRowID <= 0) return _rtnList;
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompDtl(pRt.pRowID, pRt.pCompRID, pRt.pAgentCodeIn, pRt.pStatus, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompLstResult> GetOperateCompLst(GetOperateCompLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCompLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompLst(pRt.pRowID, pRt.pCompName, pRt.pStatus, pRt.pIsSys, pRt.pIsOutSide, pRt.pIsOperateComp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    var _keyLst = (from o in _rtnList
                                   group o by o.wUpdBy into g
                                   select new WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult { RowID = g.Key ?? 0 }).ToArray();
                    var _getOpUsr_ByKeyListRt = new WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt() { pOpUsrKeyList = _keyLst };
                    var _getOpUsr_ByKeyListResult = _os.OP_GetValue_GetOpUsr_ByKeyList(_getOpUsr_ByKeyListRt, ref pMsg);
                    var _userResultList = _getOpUsr_ByKeyListResult.ToList();
                    _rtnList.ForEach(s => s.wUpdByCName = _userResultList.Where(m => m.RowID == s.wUpdBy).Select(u => u.wCName).FirstOrDefault());
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", "", _ex, connectionString);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompCreditResult> GetOperateCompCredit(GetOperateCompCreditRt pRt, ref string pMsg) {
            var _rtnLst = new List<GetOperateCompCreditResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetOperateCompCredit(pRt.pRowID, pRt.pOperateCompRID, pRt.pCompName, pRt.pNoStatus, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    var _keyLst = (from o in _rtnLst
                                   group o by o.wUpdBy into g
                                   select new WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult { RowID = g.Key }).ToArray();
                    var _getOpUsr_ByKeyListRt = new WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt() { pOpUsrKeyList = _keyLst };
                    var _getOpUsr_ByKeyListResult = _os.OP_GetValue_GetOpUsr_ByKeyList(_getOpUsr_ByKeyListRt, ref pMsg);
                    _rtnLst.ForEach(s => s.wUpdByCName = _getOpUsr_ByKeyListResult.Where(m => m.RowID == s.wUpdBy).Select(u => u.wCName).FirstOrDefault());

                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtnLst = null;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetOperateCompCredit(SetOperateCompCreditRt pRt, ref string pMsg) {
            var _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;

                    if (pRt.pActionType == 'I') {
                        List<Data.WS_OP.OpTableCodeKeyModel> _CurrCodelist = new List<Data.WS_OP.OpTableCodeKeyModel>();//只有新增的時候才需要獲取匯率                  
                        pRt.wLst.ForEach(r => _CurrCodelist.Add(new Data.WS_OP.OpTableCodeKeyModel() { wKey = r.wCurrCode }));
                        var _usrRp = OP_GetValue_CurrRate(new Data.WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _CurrCodelist.ToArray() }, ref pMsg);
                        if (_usrRp != null && _usrRp.Count > 0) {
                            pRt.wLst.ForEach(r => r.wFxRate = _usrRp.Where(x => x.wCurrCode == r.wCurrCode).Select(x => x.wFxRate).FirstOrDefault());
                        }
                    }
                    string _pXMLStr = Transform.ToXML<GetOperateCompCreditResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetOperateCompCredit(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref errCode, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetOperateComp(SetOperateCompRt pRt, ref string pMsg) {
            long _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML<GetOperateCompLstResult>(pRt.pCompLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetOperateComp(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetOperateCompDtl(SetOperateCompDtlRt pRt, ref string pMsg) {
            var _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML<GetOperateCompDtlResult>(pRt.pCompDtl).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetOperateCompDtl(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref errCode, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranCompLstResult> GetOperateTranCompLst(GetOperateTranCompLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranCompLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranCompLst(pRt.pOperateTranRID, pRt.pOperateTranDtlRID, pRt.pSectionNo, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranDtlResult> GetOperateTranDtl(GetOperateTranDtlRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranDtlResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranDtl(pRt.pRowID, pRt.pOperateTranRID, pRt.pAgentCodeIn, pRt.pIntroducer, pRt.pRefNo, pRt.pEndDate, pRt.pStatusOperate, pRt.pStatusPlace, pRt.pFromDateTime, pRt.pToDateTime, pRt.pHRowID, pRt.pSectionNo, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );
                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wIntroducer into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                   );
                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wStartBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wEndBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mUsr 跟單人 OP#20766
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wFollowBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mFollow 跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wFollower)
                           group o by o.wFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );

                        //mFollow 待跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wPendingFollower)
                           group o by o.wPendingFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );

                        //mFol

                        ////mCustomer
                        //_keyList.AddRange(
                        //    (from o in _rtnList
                        //     group o by o.wCustomerRID into g
                        //     select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                        //   );
                        //mLookup
                        _keyList.AddRange(
                           (from o in _rtnList
                            group o by o.wGameSite into g
                            select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                          );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCustCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCapitalCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCompany
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wGameSite into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                       );

                        //eSpecialIOUTran
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wRefNo into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "eSpecialIOUTran", wKey = g.Key.ToString() }).ToList()
                       );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCode_Display = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());

                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdEName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wStartByCName = _valueList.Where(s => s.wKey == o.wStartBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wEndByCName = _valueList.Where(s => s.wKey == o.wEndBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wFollower)).ToList().ForEach(o => o.wFollowerCName = _valueList.Where(s => s.wKey == o.wFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault() + o.wFollowStaff);
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wPendingFollower)).ToList().ForEach(o => o.wPendingFollowerCName = _valueList.Where(s => s.wKey == o.wPendingFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCapitalCurrencyCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            ////mCustomer  轉Db到RollsMary_Operate
                            //_rtnList.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookup 2017-2-6重新放到RollsMary裡面
                            _rtnList.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCompany
                            _rtnList.ToList().ForEach(o => {
                                string temp = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mCompany").Select(c => c.wValueFirst).FirstOrDefault();
                                o.wHaveStaff = string.IsNullOrEmpty(temp) ? (short)0 : short.Parse(temp);
                            });

                            //eSpecialIOUTran
                            _rtnList.ToList().ForEach(o => {
                                o.wSpecialIOUTranRefNoList = new List<long>();
                                o.wSpecialIOUTranRefNoList.AddRange(
                                    from g in _valueList
                                    where g.wKey == o.wRefNo && g.wTableName == "eSpecialIOUTran"
                                    select long.Parse(g.wValueFirst)
                                    );
                            });
                        }
                    }
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranLstResult> GetOperateTranLst(GetOperateTranLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranLst(pRt.pAgentCodeIn, pRt.pIntroducer, pRt.pNickName, pRt.pRefNo, pRt.pEndDate, pRt.pStatusOperate, pRt.pStatusPlace, pRt.pFromDateTime, pRt.pToDateTime, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );
                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wIntroducer into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                   );
                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wStartBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wEndBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mFollow 跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wFollower)
                           group o by o.wFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );

                        //mFollow 待跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wPendingFollower)
                           group o by o.wPendingFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCustomer 轉table到RollsMary_Operate
                        //_keyList.AddRange(
                        //    (from o in _rtnList
                        //     group o by o.wCustomerRID into g
                        //     select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                        //   );
                        //mLookup
                        _keyList.AddRange(
                           (from o in _rtnList
                            group o by o.wGameSite into g
                            select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                          );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCustCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCapitalCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCompany
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wGameSite into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                       );

                        //eSpecialIOUTran
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wRefNo into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "eSpecialIOUTran", wKey = g.Key.ToString() }).ToList()
                       );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCName = (o.wAgentCodeIn == "") ? o.wExternalAgentCodeName : _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = (o.wAgentCodeIn == "") ? o.wExternalAgentCodeName : _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCode_Display = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());

                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdEName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wStartByCName = _valueList.Where(s => s.wKey == o.wStartBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wEndByCName = _valueList.Where(s => s.wKey == o.wEndBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wFollower)).ToList().ForEach(o => o.wFollowerCName = _valueList.Where(s => s.wKey == o.wFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault() + o.wFollowStaff);
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wPendingFollower)).ToList().ForEach(o => o.wPendingFollowerCName = _valueList.Where(s => s.wKey == o.wPendingFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCapitalCurrencyCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            ////mCustomer
                            //_rtnList.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookup 2017-2-6重新放到RollsMary裡面
                            _rtnList.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCompany
                            _rtnList.ToList().ForEach(o => {
                                string temp = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mCompany").Select(c => c.wValueFirst).FirstOrDefault();
                                o.wHaveStaff = string.IsNullOrEmpty(temp) ? (short)0 : short.Parse(temp);
                            });

                            //eSpecialIOUTran
                            _rtnList.ToList().ForEach(o => {
                                o.wSpecialIOUTranRefNoList = new List<long>();
                                o.wSpecialIOUTranRefNoList.AddRange(
                                    from g in _valueList
                                    where g.wKey == o.wRefNo && g.wTableName == "eSpecialIOUTran"
                                    select long.Parse(g.wValueFirst)
                                    );
                            });
                        }
                    }
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Detect Face 客人的營運記錄
        /// </summary>
        public List<GetOperateTranDtl_ByCustomerRIDResult> GetOperateTranDtl_ByCustomerRID(GetOperateTranDtl_ByCustomerRIDRt pRt, ref string pMsg) {
            List<GetOperateTranDtl_ByCustomerRIDResult> _rtnList = new List<GetOperateTranDtl_ByCustomerRIDResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _rtnList = _dc.GetOperateTranDtl_ByCustomerRID(pRt.pCustomerRID, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                }
                if (_rtnList != null) {
                    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                    //mAgent
                    _keyList.AddRange(
                               (from o in _rtnList
                                group o by o.wAgentCodeIn into g
                                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                );
                    //mAgent
                    _keyList.AddRange(
                               (from o in _rtnList
                                group o by o.wIntroducer into g
                                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                               );
                    //mUsr
                    _keyList.AddRange(
                         (from o in _rtnList
                          group o by o.wUpdBy into g
                          select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                        );
                    //mUsr
                    _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wStartBy into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                       );
                    //mUsr
                    _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wEndBy into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                       );
                    //mUsr
                    _keyList.AddRange(
                      (from o in _rtnList
                       group o by o.wFollower into g
                       select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                     );

                    //mUsr
                    _keyList.AddRange(
                      (from o in _rtnList
                       group o by o.wPendingFollower into g
                       select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                     );
                    //mCustomer 轉mCustomer table到RollsMary_Operate
                    //_keyList.AddRange(
                    //    (from o in _rtnList
                    //     group o by o.wCustomerRID into g
                    //     select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                    //   );
                    //mLookup
                    _keyList.AddRange(
                       (from o in _rtnList
                        group o by o.wGameSite into g
                        select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                      );
                    //mCurrency
                    _keyList.AddRange(
                      (from o in _rtnList
                       group o by o.wCustCurrCode into g
                       select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                     );
                    //mCurrency
                    _keyList.AddRange(
                      (from o in _rtnList
                       group o by o.wCapitalCurrCode into g
                       select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                     );
                    //mCompany
                    _keyList.AddRange(
                    (from o in _rtnList
                     group o by o.wGameSite into g
                     select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                   );

                    //eSpecialIOUTran
                    _keyList.AddRange(
                    (from o in _rtnList
                     group o by o.wRefNo into g
                     select new WS_OP.OpTableCodeKeyModel() { wTableName = "eSpecialIOUTran", wKey = g.Key.ToString() }).ToList()
                   );

                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                    if (pMsg == "OK") {
                        //mAgent
                        _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        //mAgent
                        _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                        //mAgent
                        _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _rtnList.ToList().ForEach(o => o.wIntroducerAgentCode_Display = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        //mAgent

                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wUpdEName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wStartByCName = _valueList.Where(s => s.wKey == o.wStartBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wEndByCName = _valueList.Where(s => s.wKey == o.wEndBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wFollowerCName = _valueList.Where(s => s.wKey == o.wFollower.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mUsr
                        _rtnList.ToList().ForEach(o => o.wPendingFollowerCName = _valueList.Where(s => s.wKey == o.wPendingFollower.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCurrency
                        _rtnList.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCurrency
                        _rtnList.ToList().ForEach(o => o.wLastSeqCapitalCurrencyCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCustomer 轉mCustomer table到RollsMary_Operate
                        //  _rtnList.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                        //mLookup 2017-2-6重新放到RollsMary裡面
                        _rtnList.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCompany
                        _rtnList.ToList().ForEach(o => {
                            string temp = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mCompany").Select(c => c.wValueFirst).FirstOrDefault();
                            o.wHaveStaff = string.IsNullOrEmpty(temp) ? (short)0 : short.Parse(temp);
                        });

                        //eSpecialIOUTran
                        _rtnList.ToList().ForEach(o => {
                            o.wSpecialIOUTranRefNoList = new List<long>();
                            o.wSpecialIOUTranRefNoList.AddRange(
                                from g in _valueList
                                where g.wKey == o.wRefNo && g.wTableName == "eSpecialIOUTran"
                                select long.Parse(g.wValueFirst)
                                );
                        });
                    }

                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetOperateTranCount(GetOperateTranCountRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetOperateTranCount(pRt.pHRowID, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranCustHisLstResult> GetOperateTranCustHisLst(GetOperateTranCustHisLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranCustHisLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranCustHisLst(pRt.pOperateTranRID, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranIOULstResult> GetOperateTranIOULst(GetOperateTranIOULstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranIOULstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranIOULst(pRt.pOperateTranDtlRID, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranDtlPhotoLstResult> GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranDtlPhotoLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranDtlPhotoLst(pRt.pOperateTranDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranSettleDtlByOperateTranRIDResult> GetOperateTranSettleDtlByOperateTranRID(GetOperateTranSettleDtlByOperateTranRIDRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranSettleDtlByOperateTranRIDResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranSettleDtlByOperateTranRID(pRt.pOperateTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLookUpByTypeLstResult> GetLookUpByTypeLst(GetLookUpByTypeLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetLookUpByTypeLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLookUpByTypeLst(pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt, ref System.Nullable<bool> pReturn, ref string pMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.CheckOperateStatusBeforeSettle(pRt.pOperateTranRID, ref pReturn);
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<eOperateSettleProcessResult> EOperateSettleProcess(EOperateSettleProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            List<eOperateSettleProcessResult> _rtnLst = null;
            WS_OP.OP_SetExt_EOperateSettleProcessRt _setExtRt = null;
            WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                    //mCompany
                    _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = pRt.pCompNo.ToString() });

                    //eCompShift
                    _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "eCompShift", wKey = pRt.pCompNo.ToString() });

                    //eCompShift
                    _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mSettlePeriod", wKey = string.Empty });

                    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    List<WS_OP.OP_GetValue_EOperateSettleProcessResult> _valueList = OP_GetValue_EOperateSettleProcess(_valueRt, ref pMsg).ToList();
                    if (pMsg == "OK") {
                        pRt.pDefaultMainCompNo = Convert.ToInt32(_valueList.Where(s => s.wTableName == "mCompany" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueFirst).FirstOrDefault());
                        pRt.pCurSettleDate = Convert.ToDateTime(_valueList.Where(s => s.wTableName == "eCompShift" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueFirst).FirstOrDefault());
                        string _settleShiftStr = _valueList.Where(s => s.wTableName == "eCompShift" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueSecond).FirstOrDefault();
                        if (!string.IsNullOrEmpty(_settleShiftStr)) {
                            pRt.pSettleShift = _settleShiftStr.FirstOrDefault();
                        }
                        pRt.pCompNoMain = Convert.ToInt32(_valueList.Where(s => s.wTableName == "mCompany" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueSecond).FirstOrDefault());
                        pRt.pPeriodCodeIn = _valueList.Where(s => s.wTableName == "mSettlePeriod").Select(c => c.wValueFirst).FirstOrDefault();
                        pRt.pShiftDate = Convert.ToDateTime(_valueList.Where(s => s.wTableName == "mSettlePeriod").Select(c => c.wValueSecond).FirstOrDefault());
                        string _shiftStr = _valueList.Where(s => s.wTableName == "mSettlePeriod").Select(c => c.wValueThird).FirstOrDefault();
                        if (!string.IsNullOrEmpty(_shiftStr)) {
                            pRt.pShift = _shiftStr.FirstOrDefault();
                        }

                        decimal? _custRealWinLossHKD = null;
                        DateTime? _rtnSettleDate = null;
                        string _operateRefNo = string.Empty;
                        int? _markerDays = null;

                        _rtnLst = _dc.eOperateSettleProcess(pRt.pCompNo, pRt.pOperateTranRID, pRt.pSettleDate, pRt.pIsSettle, pRt.pIsReGen, pRt.pIsDelete, pRt.pUpdBy, pRt.pDefaultMainCompNo, pRt.pCurSettleDate, pRt.pSettleShift,
                        pRt.pCompNoMain, pRt.pPeriodCodeIn, pRt.pShiftDate, pRt.pShift, pRt.pIsBPlayCutOff, ref _custRealWinLossHKD, ref _rtnSettleDate, ref _operateRefNo, ref _markerDays, ref pErrCode, ref pMsg).ToList();
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            pMsg = "OK";

                        }

                        if (pMsg == "OK" && !string.IsNullOrEmpty(_operateRefNo)) {
                            _setExtRt = new WS_OP.OP_SetExt_EOperateSettleProcessRt();
                            _setExtRt.pCustRealWinLossHKD = _custRealWinLossHKD;
                            _setExtRt.pSettleDate = _rtnSettleDate;
                            _setExtRt.pOpearateRefNo = _operateRefNo;
                            _setExtRt.pMarkerDays = _markerDays;
                            OP_SetExt_EOperateSettleProcess(_setExtRt, pRt, ref pErrCode, ref pMsg);//_os.OP_SetExt_EOperateSettleProcess(_setExtRt, ref pErrCode, ref pMsg);
                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                OP_SetExt_EOPTranDtlSection(_operateRefNo, pRt.bMainCompNo, ref pMsg);//同步營運的信息到RollsMary
                            }

                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                pMsg = "OK";
                            }

                        }
                    }

                }

                #region FOR SYNC DATA to 3rd party 派貨公司，這個部分在新版暫時不需要
                // FOR SYNC DATA to 3rd party 派貨公司，這個部分在新版暫時不需要
                //vwOperateTranDtl _data = ObjectContext.vwOperateTranDtl.Where(q => q.wOperateTranRID == pOperateRId && q.wLastSeqNo == q.wSeqNo).OrderByDescending(q => q.wSeqNo).FirstOrDefault();
                //string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";

                //try {
                //    List<vwOperateComp> _dataComp = (from optc in ObjectContext.vwOperateTranComp
                //                                     join opc in ObjectContext.vwOperateComp on optc.wOperateCompRID equals opc.RowID
                //                                     where optc.wOperateTranRID == pOperateRId && opc.wIsOutside == "Y"
                //                                     select opc).ToList();

                //    if (_dataComp.Count > 0) {
                //        //Write OperateTran action Log
                //        _jsonDataObj = JsonConvert.SerializeObject(new {
                //            wRefNo = _data.wRefNo,
                //            wSeqNo = _data.wSeqNo,
                //            wSettleDate = (pSettleDate ?? DateTime.UtcNow.AddHours(8).Date)
                //        });
                //        _operateTranAction = OperateTranAction.Call_Central_Settlement.ToString();
                //        _refNo = _data.wRefNo;
                //        _refNoOutside = _data.wRefNoOutside ?? "";

                //        WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //        //Write OperateTran action Log

                //        WS_OP.OperateOutsideWSSoapClient _wsop = new WS_OP.OperateOutsideWSSoapClient();
                //        PushAppsNotification(PushNotificationTypeList.PUSH_OPERATE_SETTLEPROCESS.ToString(), _data);
                //        _wsop.Settlement(_data.wRefNo, _data.wSeqNo, (pSettleDate ?? DateTime.UtcNow.AddHours(8).Date));
                //    }
                //} catch (Exception ex) {
                //    string _errorMsg = ex.Message;
                //    if (ex.InnerException != null) {
                //        _errorMsg += Environment.NewLine + "-----" + Environment.NewLine + ex.InnerException.Message;
                //    }
                //    _errorMsg += Environment.NewLine + "-----" + Environment.NewLine + ex.StackTrace;

                //    if (_data != null) {
                //        var _stringWriter = new System.IO.StringWriter();
                //        System.Xml.Serialization.XmlSerializer x = new System.Xml.Serialization.XmlSerializer(_data.GetType());
                //        x.Serialize(_stringWriter, _data);
                //        _errorMsg += Environment.NewLine + "-----" + Environment.NewLine + _stringWriter.ToString();
                //    }

                //    WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _errorMsg);
                //    Add_ErrorLog(GetCompNo(), GetCompNo(), "WCF_Process_OperateSettle", _errorMsg);
                //} 
                #endregion
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranByRefNoResult> GetOperateTranByRefNo(GetOperateTranByRefNoRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranByRefNoResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranByRefNo(pRt.pRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSOperateCustStatusResult> GetSMSOperateCustStatus(GetSMSOperateCustStatusRt pRt, ref string pMsg) {
            var _rtnList = new List<GetSMSOperateCustStatusResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSOperateCustStatus(pRt.pTemplateType, pRt.RowID, pRt.pSectionNo, pRt.pIsUpdateRatio).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mLookup
                        _keyList.AddRange(
                           (from o in _rtnList
                            group o by o.wGameSite into g
                            select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                          );

                        ////mUsr
                        //_keyList.AddRange(
                        //  (from o in _rtnList
                        //   group o by o.wFollowStaff into g
                        //   select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                        // );
                        //mFollow  OP#2323 營運跟單員工改為可以同時多人跟單
                        _keyList.AddRange(
                        (from o in _rtnList
                         where !string.IsNullOrEmpty(o.wFollowStaff)
                         group o by o.wFollowStaff into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                       );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mLookup 2017-2-6重新放到RollsMary裡面
                            _rtnList.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());

                            //_rtnList.ToList().ForEach(o => o.wFollowStaff = _valueList.Where(s => s.wKey == o.wFollowStaff && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());

                            //mFollow OP#2323 營運跟單員工改為可以同時多人跟單
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wFollowStaff)).ToList().ForEach(o => o.wFollowStaff = _valueList.Where(s => s.wKey == o.wFollowStaff.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault());

                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public int ActionOperate(ActionOperateRt pRt, ref GetOperateTranDtlResult pTranDtl, ref long? pDtlRID, ref string pMsg) {
            int? _rtn = -1;
            string _msg = "";
            try {
                if (pRt != null) {
                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    long? _custRID = 0;
                    //營運管理客人名稱不須必填 2017-04-07
                    if (!string.IsNullOrEmpty(pRt.pOperateTranDtl.wCustCName) && !string.IsNullOrEmpty(pRt.pOperateTranDtl.wAgentCodeIn)) {
                        //R#36776 營運客人名稱允許留空 2017-08-28
                        //if (string.IsNullOrEmpty(pRt.pOperateTranDtl.wCustCName)) {
                        //    pRt.pOperateTranDtl.wCustCName = pRt.pOperateTranDtl.wAgentCName;//R#34841,營運管理，如果沒填客人的話就create一個客人，名稱用wAgentCName
                        //}
                        //WS_OP.OP_CheckForUpdateCustomerRt _custRt = new WS_OP.OP_CheckForUpdateCustomerRt();
                        SetCustomerRt _custRt = new SetCustomerRt();
                        _custRt.pCageCodeIn = pRt.pOperateTranDtl.wCageCodeIn;
                        _custRt.pCompNo = pRt.pOperateTranDtl.wCompNo;
                        _custRt.bMainCompNo = pRt.bMainCompNo;
                        _custRt.pAgentCodeIn = pRt.pOperateTranDtl.wAgentCodeIn;
                        _custRt.pType = "CUST";
                        _custRt.pCName = pRt.pOperateTranDtl.wCustCName;
                        _custRt.pGroup = "OP";
                        _custRt.pUpdBy = pRt.pOperateTranDtl.wUpdBy;
                        _custRt.pUpdDt = pRt.pOperateTranDtl.wUpdDt;
                        _custRt.bMainCompNo = pRt.bMainCompNo;
                        _custRt.bNonceToken = pRt.bNonceToken;
                        _custRt.pNickName = pRt.pOperateTranDtl.wCustNickName;
                        _custRID = SetCustomerWithCheck(_custRt, ref _msg);
                        //  _custRID = _os.OP_CheckForUpdateCustomer(_custRt, ref _rtn, ref _msg);
                    } else {
                        _msg = "OK";
                    }

                    if (_msg != "OK") {
                        throw new Exception(_msg);
                    } else {
                        if (_custRID > 0)
                            pRt.pOperateTranDtl.wCustomerRID = _custRID;

                        pRt.pOperateTranCompLst = pRt.pOperateTranCompLst.Where(w => w.wRatio > 0).ToList();

                        if (pRt.pLineGrp == null) {
                            pRt.pLineGrp = "";
                        }
                        GetOperateTranDtlResult pOperateTranDtl = pRt.pOperateTranDtl;
                        if (pOperateTranDtl == null) {
                            pOperateTranDtl = new GetOperateTranDtlResult();
                        }
                        RecOperate _updType = RecOperate.Ins;
                        GetOperateTranDtlResult _PrevDataClone = new GetOperateTranDtlResult();
                        GetOperateTranDtlResult _PrevData;
                        List<GetOperateTranCompLstResult> _prevCompDataList = new List<GetOperateTranCompLstResult>();
                        //previous record
                        if (pOperateTranDtl.RowID <= 0) {
                            _updType = RecOperate.Ins;
                            _PrevData = new GetOperateTranDtlResult();
                        } else {
                            _updType = RecOperate.Upd;
                            _PrevData = (GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pOperateTranDtl.RowID }, ref _msg)).FirstOrDefault();

                            if (_PrevData != null) {
                                Utils.CopyClassProperties(_PrevData, ref _PrevDataClone);
                            }
                        }

                        if (pOperateTranDtl.wStatusSMS == "0" && pOperateTranDtl.wStatusOperate == "6") {//未發開場，而要求離場
                            new Exception("msgErrOperateQuitBeforeStart");
                        }
                        //UtilInfo _utiInfo = new UtilInfo();
                        string _compGrp = string.Empty;//這個地方要調用RollsMary的代碼
                        using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement _xmlTranDtlLst = null;
                            XElement _xmlCompLst = null;
                            XElement _xmlTranIOULst = null;
                            XElement _xmlTranCustHisLst = null;
                            XElement _xmlTranKeyValue = null;

                            //This function currently not using TranIOU
                            pRt.pOperateTranIOULst = new List<GetOperateTranIOULstResult>();
                            if (pRt.pOperateTranDtl != null) {
                                List<GetOperateTranDtlResult> _tranDtlLst = new List<GetOperateTranDtlResult>();
                                _tranDtlLst.Add(pRt.pOperateTranDtl);
                                pRt.pOperateTranDtl.wUpdDt = DateTime.UtcNow.AddHours(8);
                                if (string.IsNullOrEmpty(pRt.pOperateTranDtl.wCompGroup))
                                    pRt.pOperateTranDtl.wCompGroup = _compGrp;

                                string _tranDtlLstStr = Transform.ToXML<GetOperateTranDtlResult>(_tranDtlLst).InnerXml;
                                _xmlTranDtlLst = XElement.Parse(_tranDtlLstStr);
                            }
                            if (pRt.pOperateTranCompLst != null) {
                                foreach (var item in pRt.pOperateTranCompLst) {
                                    item.wUpdBy = pRt.pOperateTranDtl.wUpdBy;
                                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                                }
                                string _compLstStr = Transform.ToXML<GetOperateTranCompLstResult>(pRt.pOperateTranCompLst).InnerXml;
                                _xmlCompLst = XElement.Parse(_compLstStr);
                            }
                            if (pRt.pOperateTranIOULst != null) {
                                foreach (var item in pRt.pOperateTranIOULst) {
                                    item.wUpdBy = pRt.pOperateTranDtl.wUpdBy;
                                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                                }
                                string _tranIOULstStr = Transform.ToXML<GetOperateTranIOULstResult>(pRt.pOperateTranIOULst).InnerXml;
                                _xmlTranIOULst = XElement.Parse(_tranIOULstStr);
                            }

                            if (pRt.pOperateTranCustHisLst != null) {
                                foreach (var item in pRt.pOperateTranCustHisLst) {
                                    item.wUpdBy = pRt.pOperateTranDtl.wUpdBy;
                                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                                }
                                string _tranCustHisLstStr = Transform.ToXML<GetOperateTranCustHisLstResult>(pRt.pOperateTranCustHisLst).InnerXml;
                                _xmlTranCustHisLst = XElement.Parse(_tranCustHisLstStr);
                            }

                            pDtlRID = pRt.pOperateTranDtl.RowID;

                            List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                            //eIOUTran
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "eIOUTran", wKey = pRt.pOperateTranDtl.wCompNo.ToString() });

                            //eRollTranDtl
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "eRollTranDtl", wKey = pRt.pOperateTranDtl.wRollTranNo });

                            //mLookUp
                            //_keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = "OPERATESITE" });

                            //mCompany
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = string.Empty });

                            //compNoMain
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "compNoMain", wKey = string.Empty });

                            //mSysTable
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mSysTable", wKey = string.Empty });

                            //eCompShift
                            _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "eCompShift", wKey = pRt.pCompNo.ToString() });
                            WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                            _valueRt.pOpTableKeyList = _keyList.ToArray();
                            //WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                            List<WS_OP.OP_GetValue_OperateTranInOrUpResult> _valueList = _os.OP_GetValue_OperateTranInOrUp(_valueRt, ref _msg).ToList();

                            if (_msg != "OK") {
                                throw new Exception(_msg);
                            } else {
                                WS_OP.OP_SetExt_EOperateTranInsertUpdateRt _setExtRt = new WS_OP.OP_SetExt_EOperateTranInsertUpdateRt();
                                _setExtRt.pOperateSite = string.IsNullOrEmpty(pRt.pOperateTranDtl.wNewGameSite) ? pRt.pOperateTranDtl.wGameSiteName : pRt.pOperateTranDtl.wNewGameSite;
                                _setExtRt.pOperateSiteTax = pRt.pOperateTranDtl.wGameSiteTax;
                                _setExtRt.pUserLineGrp = pRt.pLineGrp;
                                _setExtRt.pGameSite = pRt.pOperateTranDtl.wGameSite;
                                int? _gameSiteCode = null;
                                string _locationCode = string.Empty;
                                long? _newLocationGrpRid = 0;

                                _os.OP_SetExt_EOperateTranInsertUpdate(_setExtRt, ref _gameSiteCode, ref _locationCode, ref _newLocationGrpRid, ref _rtn, ref _msg);//需要操作mLookUp部分
                                if (_msg != "OK") {
                                    throw new Exception(_msg);
                                } else {
                                    if (_valueList != null) {
                                        //添加mLookUp部分
                                        _valueList.Add(new WS_OP.OP_GetValue_OperateTranInOrUpResult() {
                                            wTableName = "mLookUp",
                                            wValueFirst = _gameSiteCode == null ? null : _gameSiteCode.ToString()
                                        });

                                        _valueList.Add(new WS_OP.OP_GetValue_OperateTranInOrUpResult() {
                                            wTableName = "mLookUp_LocationCode",
                                            wValueFirst = _locationCode == null ? null : _locationCode.ToString()
                                        });

                                        _valueList.Add(new WS_OP.OP_GetValue_OperateTranInOrUpResult() {
                                            wTableName = "mLookUp_NewlocationGrpRid",
                                            wValueFirst = _newLocationGrpRid == null ? null : _newLocationGrpRid.ToString()
                                        });

                                        ////添加mLookUp部分
                                        //_valueList.Add(new WS_OP.OP_GetValue_OperateTranInOrUpResult() {
                                        //    wTableName = "mLookUp",
                                        //    wValueFirst = _gameSiteCode == null ? null : _gameSiteCode.ToString()
                                        //});


                                        string _keyValueStr = Transform.ToXML<WS_OP.OP_GetValue_OperateTranInOrUpResult>(_valueList).InnerXml;
                                        _xmlTranKeyValue = XElement.Parse(_keyValueStr);
                                        pRt.pDefaultMainCompNo = Convert.ToInt32(_valueList.Where(s => s.wTableName == "mCompany" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueFirst).FirstOrDefault());
                                        pRt.pCurSettleDate = Convert.ToDateTime(_valueList.Where(s => s.wTableName == "eCompShift" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueFirst).FirstOrDefault());
                                        string _settleShiftStr = _valueList.Where(s => s.wTableName == "eCompShift" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueSecond).FirstOrDefault();
                                        if (!string.IsNullOrEmpty(_settleShiftStr)) {
                                            pRt.pSettleShift = _settleShiftStr.FirstOrDefault();
                                        }
                                        string _refNo = string.Empty;
                                        _dc.eOperateTranInsertUpdate("", pRt.pCompMainNo, pRt.pLineGrp, pRt.pIsOutside, _xmlTranDtlLst, _xmlCompLst, _xmlTranIOULst, _xmlTranCustHisLst, _xmlTranKeyValue, pRt.pCompNo, pRt.pDefaultMainCompNo, pRt.pCurSettleDate, pRt.pSettleShift, ref _refNo, ref _rtn, ref pDtlRID, ref _msg);
                                        if (AcsUtils.IsOutputMessageOK(_msg, _rtn) && !string.IsNullOrEmpty(_refNo)) {
                                            OP_SetExt_EOPTranDtlSection(_refNo, pRt.bMainCompNo, ref _msg);//同步營運的信息到RollsMary
                                        }
                                    }
                                }

                                _msg = ((_rtn ?? -1) == 0) ? "OK" : _msg;
                            }

                            var _dataSaved = GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pDtlRID }, ref _msg).FirstOrDefault();
                            if (pDtlRID != null && pDtlRID > 0) {
                                GetOperateTranDtlResult _current = new GetOperateTranDtlResult();
                                if (_dataSaved != null) {
                                    Utils.CopyClassProperties(_dataSaved, ref _current);
                                } else {
                                    SyncLogWsUtil.WsOpResult(pRt, "GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pDtlRID }, ref _msg);", string.Format("_data is null,pDtlRID={0}", pDtlRID));
                                }
                                pTranDtl = _current;
                            }


                            //Log
                            //try {
                            //    string _logMsgStr = string.Format("{0}=;pIsOutside;", _msg);
                            //    SyncLogWsUtil.WsOpResult(pRt, "ActionOperate_Log", string.Format("Msg={0},pDtlRID={1},pIsOutside={2}", _msg, pDtlRID, pRt.pIsOutside));
                            //} catch { }

                            //if (_msg != "OK") {
                            //    throw new Exception(_msg);
                            //} else if (_msg == "OK") {
                            //    var _dataSaved = GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pDtlRID }, ref _msg).FirstOrDefault();
                            //    if (_msg != "OK") {
                            //        throw new Exception(_msg);
                            //    } else {
                            //        try {
                            //            if (_dataSaved == null) {
                            //                throw new Exception("Cannot get GetOperateTranDtl:" + pDtlRID.ToString());
                            //            }

                            //            if (pRt.pIsOutside == "N") {
                            //                if (pDtlRID != null && pDtlRID > 0) {
                            //                    GetOperateTranDtlResult _current = new GetOperateTranDtlResult();
                            //                    if (_dataSaved != null) {
                            //                        Utils.CopyClassProperties(_dataSaved, ref _current);
                            //                    } else {
                            //                        SyncLogWsUtil.WsOpResult(pRt, "GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pDtlRID }, ref _msg);", string.Format("_data is null,pDtlRID={0}", pDtlRID));
                            //                    }
                            //                    pTranDtl = _current;
                            //                }
                            //            }
                            //            //WS_OP_CENTRAL暂时不需要了
                            //            #region WS_OP_CENTRAL Comment
                            //            //if (pRt.pIsOutside == "N") {
                            //            //    WS_OP_CENTRAL.Op_WsOpMsg _wsMsg = new WS_OP_CENTRAL.Op_WsOpMsg();
                            //            //    if (pDtlRID != null && pDtlRID > 0) {
                            //            //        GetOperateTranDtlResult _current = new GetOperateTranDtlResult();
                            //            //        if (_dataSaved != null) {
                            //            //            Utils.CopyClassProperties(_dataSaved, ref _current);
                            //            //        } else {
                            //            //            SyncLogWsUtil.WsOpResult(pRt, "GetOperateTranDtl(new GetOperateTranDtlRt() { pRowID = pDtlRID }, ref _msg);", string.Format("_data is null,pDtlRID={0}", pDtlRID));
                            //            //        }

                            //            //        pTranDtl = _current;
                            //            //        // FOR SYNC DATA to central, 掛貨 APP
                            //            //        // Sum 用WebAPI的話就改call的方法
                            //            //        if (_PrevDataClone.wIsAllowSubmitRatio == 'Y' || _dataSaved.wIsAllowSubmitRatio == 'Y') {
                            //            //            //sync central 要sync埋本地佔成公司的部份 ....
                            //            //            WS_OP_CENTRAL.OperateOutsideWSSoapClient _wsopCentral = new WS_OP_CENTRAL.OperateOutsideWSSoapClient();
                            //            //            List<WsOperateTranCompModel> _compLst = new List<WsOperateTranCompModel>();
                            //            //            foreach (GetOperateTranCompLstResult _comp in pRt.pOperateTranCompLst) {
                            //            //                _compLst.Add(new WsOperateTranCompModel() {
                            //            //                    wFromApp = _comp.wFromApp,
                            //            //                    wOperateCompRID = _comp.wOperateCompRID,
                            //            //                    wOperateTranRID = _comp.wOperateTranRID,
                            //            //                    wRatio = _comp.wRatio
                            //            //                });
                            //            //            }
                            //            //            string _jsonCompLst = JsonConvert.SerializeObject(_compLst);

                            //            //            List<WsOperateTranCustHisModel> _custHisLst = new List<WsOperateTranCustHisModel>();
                            //            //            foreach (GetOperateTranCustHisLstResult _cust in pRt.pOperateTranCustHisLst) {
                            //            //                _custHisLst.Add(new WsOperateTranCustHisModel() {
                            //            //                    RowID = _cust.RowID,
                            //            //                    wOperateTranRID = _cust.wOperateTranRID,
                            //            //                    wOperateTranDate = _cust.wOperateTranDate,
                            //            //                    wCapitalHKD = _cust.wCapitalHKD ?? 0,
                            //            //                    wRollingHKD = _cust.wRollingHKD,
                            //            //                    wWinLossHKD = _cust.wWinLossHKD,
                            //            //                    wUpdBy = _cust.wUpdBy,
                            //            //                    wUpdDt = _cust.wUpdDt,
                            //            //                    wAddCapital = _cust.wAddCapital,
                            //            //                });
                            //            //            }

                            //            //            string _jsonCustHisLst = JsonConvert.SerializeObject(_custHisLst);
                            //            //            //Log
                            //            //            ApiWsOpNewOrEditGameModel _centralWsOp = new ApiWsOpNewOrEditGameModel() {
                            //            //                pRefNoOutside = _dataSaved.wRefNo,
                            //            //                pSeqNo = _dataSaved.wSeqNo,
                            //            //                pAgentCode = _dataSaved.wAgentCode,
                            //            //                pAgentName = _dataSaved.wAgentCName,
                            //            //                pGameSiteName = _dataSaved.wGameSiteName,
                            //            //                pGameSiteTax = _dataSaved.wGameSiteTax,
                            //            //                pTableName = _dataSaved.wTableName,
                            //            //                pPlayType = _dataSaved.wPlayType,
                            //            //                pCommType = _dataSaved.wCommType,
                            //            //                pCommRate = _dataSaved.wCommRate,
                            //            //                pCompCommRate = _dataSaved.wCompCommRate ?? 0,
                            //            //                pIsAllowSubmitRatio = _dataSaved.wIsAllowSubmitRatio.ToString(),
                            //            //                pCapitalAmt = _dataSaved.wCapital,
                            //            //                pCapitalCurrCode = _dataSaved.wCapitalCurrCode,
                            //            //                pCapitalFxRate = _dataSaved.wCapitalFxRate,
                            //            //                pCapitalFxRateDiv = _dataSaved.wCapitalFxRateDiv ?? 1,
                            //            //                pCapitalToCompFxRate = _dataSaved.wCapitalToCompFxRate ?? 1,
                            //            //                pCapitalToCompFxRateDiv = _dataSaved.wCapitalToCompFxRateDiv ?? 1,
                            //            //                pCustAmt = _dataSaved.wCustAmount ?? 0,
                            //            //                pCustCurrCode = _dataSaved.wCustCurrCode,
                            //            //                pCustFxRate = _dataSaved.wCustFxRate,
                            //            //                pCustToCompFxRate = _dataSaved.wCustFxRateDiv ?? 1,
                            //            //                pCustToCompFxRateDiv = _dataSaved.wCustToCompFxRateDiv ?? 11,
                            //            //                pMultiplyOutside = _dataSaved.wMutiplyPercentage,
                            //            //                pMultiply = _dataSaved.wMutiplyPercentage,
                            //            //                pRemark = _dataSaved.wRemark,
                            //            //                pOpCompGroup = _compGrp,
                            //            //                pFromCompGroup = _compGrp,
                            //            //                pCompLst = null,
                            //            //                pJsonCompLst = _jsonCompLst,
                            //            //                pJsonCustHisLst = _jsonCustHisLst,
                            //            //                pGunterID = _dataSaved.wGunterID,
                            //            //                pGunterLogin = _dataSaved.wGunterLogin,
                            //            //                pGunterPassword = _dataSaved.wGunterPassword
                            //            //            };
                            //            //            SyncLogWsUtil.WriteWsOp(_centralWsOp, new SyncLogModel() { wApiName = "TAINWAN_To_CENTRAl", wContentFrom = "OperateTranInfo_Sync_CENTRAL" });

                            //            //            try {
                            //            //                WS_OP_CENTRAL.Op_WsOpMsg _rtnMsg = _wsopCentral.NewOrEditGame(_dataSaved.wRefNo, _dataSaved.wSeqNo, _dataSaved.wAgentCode, _dataSaved.wAgentCName, _dataSaved.wGameSiteName, _dataSaved.wGameSiteTax,
                            //            //                   _dataSaved.wTableName, _dataSaved.wPlayType, _dataSaved.wCommType, _dataSaved.wCommRate, _dataSaved.wCompCommRate ?? 0, _dataSaved.wIsAllowSubmitRatio.ToString(), _dataSaved.wCapital,
                            //            //                   _dataSaved.wCapitalCurrCode, _dataSaved.wCapitalFxRate, _dataSaved.wCapitalFxRateDiv ?? 1, _dataSaved.wCapitalToCompFxRate ?? 1, _dataSaved.wCapitalToCompFxRateDiv ?? 1,
                            //            //                   _dataSaved.wCustAmount ?? 0, _dataSaved.wCustCurrCode, _dataSaved.wCustFxRate, _dataSaved.wCustFxRateDiv ?? 1, _dataSaved.wCustToCompFxRate ?? 1,
                            //            //                   _dataSaved.wCustToCompFxRateDiv ?? 1, _dataSaved.wMutiplyPercentage, _dataSaved.wMutiplyPercentage, _dataSaved.wRemark, _compGrp, _compGrp, _jsonCompLst, _jsonCustHisLst, _dataSaved.wGunterID, _dataSaved.wGunterLogin, _dataSaved.wGunterPassword);

                            //            //                Console.WriteLine(_rtnMsg.wMsg);

                            //            //                if (!_rtnMsg.wSuccess) {
                            //            //                    ReportFailEmail("NewOrEditGame", _rtnMsg.wMsg, "SYNC DATA to 3rd party 派貨公司");
                            //            //                }

                            //            //                SyncLogWsUtil.WsOpResult(_centralWsOp, "TAINWAN_To_CENTRAl_Result", _rtnMsg, "ActionOperate");
                            //            //            } catch (Exception ex) {
                            //            //                ReportExceptionEmail("NewOrEditGame", ex, "SYNC DATA to 3rd party 派貨公司");
                            //            //            }

                            //            //            WS_OP_CENTRAL.Op_WsOpMsg _wsOpMsgCentral = null;
                            //            //            if (_PrevDataClone.wStatusOperate != _dataSaved.wStatusOperate ||
                            //            //                (_dataSaved.wStatusOperate == "5" && ((pRt.pOperateTranDtl.wCapitalTemp ?? 0) > 0))) {
                            //            //                // 開局後的備註就唔同步, 各有各備註
                            //            //                //Start Game
                            //            //                if (_dataSaved.wStatusOperate == "2") {
                            //            //                    _wsOpMsgCentral = _wsopCentral.StartGame(_dataSaved.wRefNo, _dataSaved.wSeqNo);
                            //            //                } else if (_dataSaved.wStatusOperate == "4" || _dataSaved.wStatusOperate == "9") {
                            //            //                    //Cancel
                            //            //                    _wsOpMsgCentral = _wsopCentral.CancelGame(_dataSaved.wRefNo, _dataSaved.wSeqNo);
                            //            //                } else if (_dataSaved.wStatusOperate == "5") {
                            //            //                    //Add Capital
                            //            //                    _wsOpMsgCentral = _wsopCentral.AddCapital(_dataSaved.wRefNo, _dataSaved.wSeqNo, pOperateTranDtl.wCapitalTemp ?? 0);
                            //            //                } else if (_dataSaved.wStatusOperate == "6" || _dataSaved.wStatusOperate == "10") {
                            //            //                    //Close
                            //            //                    _wsOpMsgCentral = _wsopCentral.CloseGame(_dataSaved.wRefNo, _dataSaved.wSeqNo, _dataSaved.wRolling, _dataSaved.wWinLoss);
                            //            //                }
                            //            //            }
                            //            //            if (_wsOpMsgCentral != null) {
                            //            //                SyncLogWsUtil.WsOpResult(pRt, "WS_OP_CENTRAL_Result", _wsOpMsgCentral, "ActionOperate");
                            //            //            }
                            //            //        }

                            //            //        // FOR SYNC DATA to 3rd party 派貨公司
                            //            //        long[] _operateSourceCompLst = _dc.GetOutsideCompLst().Select(s => s.RowID).ToArray();
                            //            //        List<GetOperateTranCompLstResult> _operateCompLst = pRt.pOperateTranCompLst.Where(q => _operateSourceCompLst.Contains(q.wOperateCompRID)).ToList();
                            //            //        List<GetOperateTranCompLstResult> _operateNonAppCompLst = _operateCompLst.Where(q => q.wFromApp == false).ToList();
                            //            //        List<GetOperateTranCompLstResult> _prevOperateNonAppCompLst = _prevCompDataList.Where(q => _operateSourceCompLst.Contains(q.wOperateCompRID) && q.wFromApp == false).ToList();
                            //            //        decimal _nonFromAppRatio = _operateNonAppCompLst.Sum(q => q.wRatio);
                            //            //        //decimal _fromAppRatio = _outsideOperateCompLst.Sum(q => q.wRatio);
                            //            //        if (_operateCompLst.Count > 0) {
                            //            //            WS_OP_CENTRAL.OperateOutsideWSSoapClient _wsop = new WS_OP_CENTRAL.OperateOutsideWSSoapClient();
                            //            //            if (_operateNonAppCompLst.Count > 0 || _prevOperateNonAppCompLst.Count > 0) {
                            //            //                if (pRt.pOperateTranDtl.RowID == 0 || _PrevData.wStatusOperate == "1" || pRt.pOperateTranDtl.wStatusOperate == "1") {
                            //            //                    //New OperateTran
                            //            //                    //sync central 要sync埋本地佔成公司的部份 ....
                            //            //                    List<WS_OP_CENTRAL.WsOperateTranCompModel> _compLst = new List<WS_OP_CENTRAL.WsOperateTranCompModel>();
                            //            //                    foreach (GetOperateTranCompLstResult _comp in pRt.pOperateTranCompLst) {
                            //            //                        _compLst.Add(new WS_OP_CENTRAL.WsOperateTranCompModel() {
                            //            //                            wFromApp = _comp.wFromApp,
                            //            //                            wOperateCompRID = _comp.wOperateCompRID,
                            //            //                            wOperateTranRID = _comp.wOperateTranRID,
                            //            //                            wRatio = _comp.wRatio,
                            //            //                            wCompGroup = _comp.wCompGroup
                            //            //                        });
                            //            //                    }

                            //            //                    string _jsonCompLst = JsonConvert.SerializeObject(_compLst);

                            //            //                    List<WsOperateTranCustHisModel> _custHisLst = new List<WsOperateTranCustHisModel>();
                            //            //                    foreach (GetOperateTranCustHisLstResult _cust in pRt.pOperateTranCustHisLst) {
                            //            //                        _custHisLst.Add(new WsOperateTranCustHisModel() {
                            //            //                            RowID = _cust.RowID,
                            //            //                            wOperateTranRID = _cust.wOperateTranRID,
                            //            //                            wOperateTranDate = _cust.wOperateTranDate,
                            //            //                            wCapitalHKD = _cust.wCapitalHKD ?? 0,
                            //            //                            wRollingHKD = _cust.wRollingHKD,
                            //            //                            wWinLossHKD = _cust.wWinLossHKD,
                            //            //                            wUpdBy = _cust.wUpdBy,
                            //            //                            wUpdDt = _cust.wUpdDt,
                            //            //                            wAddCapital = _cust.wAddCapital,
                            //            //                        });
                            //            //                    }

                            //            //                    string _jsonCustHisLst = JsonConvert.SerializeObject(_custHisLst);

                            //            //                    ApiWsOpNewOrEditGameModel _wsOp = new ApiWsOpNewOrEditGameModel() {
                            //            //                        pRefNoOutside = _dataSaved.wRefNo,
                            //            //                        pSeqNo = _dataSaved.wSeqNo,
                            //            //                        pAgentCode = _dataSaved.wAgentCode,
                            //            //                        pAgentName = _dataSaved.wAgentCName,
                            //            //                        pGameSiteName = _dataSaved.wGameSiteName,
                            //            //                        pGameSiteTax = _dataSaved.wGameSiteTax,
                            //            //                        pTableName = _dataSaved.wTableName,
                            //            //                        pPlayType = _dataSaved.wPlayType,
                            //            //                        pCommType = _dataSaved.wCommType,
                            //            //                        pCommRate = _dataSaved.wCommRate,
                            //            //                        pCompCommRate = _dataSaved.wCompCommRate ?? 0,
                            //            //                        pIsAllowSubmitRatio = _dataSaved.wIsAllowSubmitRatio.ToString(),
                            //            //                        pCapitalAmt = _dataSaved.wCapital,
                            //            //                        pCapitalCurrCode = _dataSaved.wCapitalCurrCode,
                            //            //                        pCapitalFxRate = _dataSaved.wCapitalFxRate,
                            //            //                        pCapitalFxRateDiv = _dataSaved.wCapitalFxRateDiv ?? 1,
                            //            //                        pCapitalToCompFxRate = _dataSaved.wCapitalToCompFxRate ?? 1,
                            //            //                        pCapitalToCompFxRateDiv = _dataSaved.wCapitalToCompFxRateDiv ?? 1,
                            //            //                        pCustAmt = _dataSaved.wCustAmount ?? 0,
                            //            //                        pCustCurrCode = _dataSaved.wCustCurrCode,
                            //            //                        pCustFxRate = _dataSaved.wCustFxRate,
                            //            //                        pCustToCompFxRate = _dataSaved.wCustFxRateDiv ?? 1,
                            //            //                        pCustToCompFxRateDiv = _dataSaved.wCustToCompFxRateDiv ?? 11,
                            //            //                        pMultiplyOutside = _dataSaved.wMutiplyPercentage,
                            //            //                        pMultiply = _dataSaved.wMutiplyPercentage,
                            //            //                        pRemark = _dataSaved.wRemark,
                            //            //                        pOpCompGroup = _compGrp,
                            //            //                        pFromCompGroup = _compGrp,
                            //            //                        pCompLst = null,
                            //            //                        pJsonCompLst = _jsonCompLst
                            //            //                    };
                            //            //                    SyncLogWsUtil.WriteWsOp(_wsOp, new SyncLogModel() { wApiName = "Sync_To_WS", wContentFrom = "OperateTranInfo_Sync_WS" });
                            //            //                    try {
                            //            //                        WS_OP_CENTRAL.Op_WsOpMsg _rtnMsg = _wsop.NewOrEditGame(_dataSaved.wRefNo, _dataSaved.wSeqNo, _dataSaved.wAgentCode, _dataSaved.wAgentCName, _dataSaved.wGameSiteName, _dataSaved.wGameSiteTax,
                            //            //                       _dataSaved.wTableName, _dataSaved.wPlayType, _dataSaved.wCommType, _dataSaved.wCommRate, _dataSaved.wCompCommRate ?? 0, _dataSaved.wIsAllowSubmitRatio.ToString(), _dataSaved.wCapital,
                            //            //                       _dataSaved.wCapitalCurrCode, _dataSaved.wCapitalFxRate, _dataSaved.wCapitalFxRateDiv ?? 1, _dataSaved.wCapitalToCompFxRate ?? 1, _dataSaved.wCapitalToCompFxRateDiv ?? 1,
                            //            //                       _dataSaved.wCustAmount ?? 0, _dataSaved.wCustCurrCode, _dataSaved.wCustFxRate, _dataSaved.wCustFxRateDiv ?? 1, _dataSaved.wCustToCompFxRate ?? 1,
                            //            //                       _dataSaved.wCustToCompFxRateDiv ?? 1, _dataSaved.wMutiplyPercentage, _dataSaved.wMutiplyPercentage, _dataSaved.wRemark, _compGrp, _compGrp, _jsonCompLst,
                            //            //                       _jsonCustHisLst, _dataSaved.wGunterID, _dataSaved.wGunterLogin, _dataSaved.wGunterPassword);
                            //            //                        Console.WriteLine(_rtnMsg.wMsg);
                            //            //                        if (_rtnMsg.wSuccess) {
                            //            //                            _dc.OperateTranRefNoOutsideUpdate(_dataSaved.wOperateTranRID, _rtnMsg.wRefNo, ref _rtn, ref _msg);
                            //            //                            if (!AcsUtils.IsOutputMessageOK(_msg, _rtn)) {
                            //            //                                throw new Exception(_msg);
                            //            //                            }
                            //            //                        } else {
                            //            //                            ReportFailEmail("NewOrEditGame", _rtnMsg.wMsg, "SYNC DATA to 3rd party 派貨公司");
                            //            //                        }

                            //            //                        //Log
                            //            //                        SyncLogWsUtil.WsOpResult(_wsOp, "OperateTranInfo_Sync_WS_Result", _rtnMsg, "ActionOperate");
                            //            //                    } catch (Exception ex) {
                            //            //                        ReportExceptionEmail("NewOrEditGame", ex, "SYNC DATA to 3rd party 派貨公司");
                            //            //                    }
                            //            //                }
                            //            //            }

                            //            //            if (_PrevDataClone.wStatusOperate != _dataSaved.wStatusOperate ||
                            //            //                (_dataSaved.wStatusOperate == "5" && ((pRt.pOperateTranDtl.wCapitalTemp ?? 0) > 0))) {
                            //            //                // 開局後的備註就唔同步, 各有各備註
                            //            //                string _actionName = "";
                            //            //                try {
                            //            //                    _wsMsg = null;

                            //            //                    if (_dataSaved.wStatusOperate == "2") {
                            //            //                        _wsMsg = _wsop.StartGame(_dataSaved.wRefNo, _dataSaved.wSeqNo);
                            //            //                    }
                            //            //                    //Cancel
                            //            //                    if (_dataSaved.wStatusOperate == "4" || _dataSaved.wStatusOperate == "9") {
                            //            //                        _wsMsg = _wsop.CancelGame(_dataSaved.wRefNo, _dataSaved.wSeqNo);
                            //            //                        _actionName = "CancelGame";
                            //            //                    }
                            //            //                    //Add Capital
                            //            //                    if (_dataSaved.wStatusOperate == "5") {
                            //            //                        _wsMsg = _wsop.AddCapital(_dataSaved.wRefNo, _dataSaved.wSeqNo, pRt.pOperateTranDtl.wCapitalTemp ?? 0);
                            //            //                        _actionName = "AddCapital";
                            //            //                    }
                            //            //                    //Close
                            //            //                    if (_dataSaved.wStatusOperate == "6" || _dataSaved.wStatusOperate == "10") {
                            //            //                        _wsMsg = _wsop.CloseGame(_dataSaved.wRefNo, _dataSaved.wSeqNo, _dataSaved.wRolling, _dataSaved.wWinLoss);
                            //            //                        _actionName = "CloseGame";
                            //            //                    }

                            //            //                    if (!_wsMsg.wSuccess) {
                            //            //                        ReportFailEmail(_actionName, _wsMsg.wMsg, "SYNC DATA to 3rd party 派貨公司");
                            //            //                    }

                            //            //                    if (_wsMsg != null) {
                            //            //                        SyncLogWsUtil.WsOpResult(pRt, "WS_OP", _wsMsg, "ActionOperate");
                            //            //                    }
                            //            //                } catch (Exception ex) {
                            //            //                    ReportExceptionEmail(_actionName, ex, "SYNC DATA to 3rd party 派貨公司");
                            //            //                }
                            //            //            }


                            //            //        }

                            //            //    }
                            //            //} 
                            //            #endregion

                            //        } catch (Exception ex) {
                            //            ReportExceptionEmail("Get data for sync not sucess", ex, "");
                            //            AcsUtils.WriteEvtLog("", "OperateTranInfo_ActionOperate", ex);

                            //            try {
                            //                SyncLogModel _log = new SyncLogModel() {
                            //                    wApiName = "Sync_Suncity/Center",
                            //                    wContentFrom = "OperateTranInfo_ActionOperate",
                            //                    wContent = JsonConvert.SerializeObject(pRt),
                            //                    wResult = AcsUtils.GetExceptionMsg(ex)
                            //                };
                            //                SyncLogUtil.WriteSyncLog(_log);
                            //            } catch { }

                            //            throw new Exception("Get data for sync not sucess" + ex);
                            //        }
                            //        //try {
                            //        //    //新增首場手機App派貨, 發Push Notification
                            //        //    if (_dataSaved == null) {
                            //        //        SyncLogWsUtil.WsOpResult(pRt, " GetOperateTranDtl((long)pDtlRID, ref _msg)", string.Format("_dataSaved is null,pDtlRID={0}", pDtlRID), "ActionOperate");
                            //        //    } else {
                            //        //        if (_dataSaved.wSeqNo == (_dataSaved.wLastSeqNo ?? 1) && pOperateTranDtl.wOperateTranRID == 0 && _dataSaved.wIsAllowSubmitRatio == 'Y') {
                            //        //            string[] _regLst = _dc.GetAppsRegistrationInfoByAppsID("RollexOperate").Select(s => s.wRegistrationID).ToArray();
                            //        //            string _gunterInfo = "";

                            //        //            if (_regLst.Any() && _dataSaved != null) {
                            //        //                _gunterInfo = ",\"wGunterLogin\":\"" + _dataSaved.wGunterLogin + "\""
                            //        //                              + ",\"wGunterPassword\":\"" + _dataSaved.wGunterPassword + "\"";
                            //        //            }

                            //        //            foreach (string _regID in _regLst) {
                            //        //                string _message = Lang.global_btnNew + _dataSaved.wGameSiteName + ", " + (_dataSaved.wMutiplyPercentage - (_dataSaved.wOccupiedPercentage ?? 0)).ToString() + "%";
                            //        //                string _json = "{\"wMessage\":\"" + _message + "\""
                            //        //                                + ",\"wType\":\"NEW_TRAN_FOR_BID\""
                            //        //                                + ",\"wSmsDtlRID\":\"" + "" + "\""
                            //        //                                + _gunterInfo
                            //        //                                + ",\"wTypeGroup\":\"" + "NEW_OPERATE" + "\""
                            //        //                                + ",\"wOperateTranRID\":\"" + _dataSaved.wOperateTranRID.ToString() + "\""
                            //        //                                + ",\"wNavTab\":\"" + "tabTranForBid" + "\""
                            //        //                                + ",\"wOPRefNo\":\"" + _dataSaved.wRefNo + "\""
                            //        //                                + ",\"wFValue\":\"" + (int)(_dataSaved.wOccupiedPercentage ?? 0) + "\""
                            //        //                                + "}";

                            //        //                if (pRt.pIsAync) {
                            //        //                    StartPushNotificationTask(_regID, _json);
                            //        //                } else {
                            //        //                    TaskFactory _taskFactory = new TaskFactory();
                            //        //                    _taskFactory.StartNew(() => PushNotification(_regID, _json));
                            //        //                }
                            //        //                //WS_OP_CENTRAL暂时不需要
                            //        //                //WS_OP_CENTRAL.OperateOutsideWSSoapClient _wsop = new WS_OP_CENTRAL.OperateOutsideWSSoapClient();
                            //        //                //_wsop.PushNewTranForBid(_dataSaved.wGunterLogin, _dataSaved.wGunterPassword, _dataSaved.wGameSiteName, _dataSaved.wMutiplyPercentage, (_dataSaved.wOccupiedPercentage ?? 0));

                            //        //            }

                            //        //            ProcessTranLog("eOperateTranDtl", _updType, _dataSaved);
                            //        //        }
                            //        //    }
                            //        //} catch (Exception _ex) {
                            //        //    pMsg = _ex.Message;
                            //        //    AcsUtils.WriteEvtLog("Push Notification", _ex);
                            //        //    throw new Exception(_ex.Message);
                            //        //}
                            //    }
                            //}
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            pMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            return 0;
        }

        private void ProcessTranLog(string pTableName, RecOperate pOperation, object pCurRec) {
            if (pCurRec is GetOperateTranDtlResult) {
                GetOperateTranDtlResult _curRec = pCurRec as GetOperateTranDtlResult;
                GetOperateTranDtlResult _recOperateTranDtl = new GetOperateTranDtlResult();
                Utils.CopyClassProperties(_curRec, ref _recOperateTranDtl);
                try {
                    using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                        int? _errCode = 0;
                        string _msg = string.Empty;
                        XElement pXMLNew = null;

                        List<GetOperateTranDtlResult> _newList = new List<GetOperateTranDtlResult>();
                        _newList.Add(_curRec);

                        string _pXMLNewStr = Transform.ToXML<GetOperateTranDtlResult>(_newList).InnerXml;
                        pXMLNew = XElement.Parse(_pXMLNewStr);

                        string _actionType = pOperation == RecOperate.Ins ? "I" : (pOperation == RecOperate.Upd ? "U" : (pOperation == RecOperate.Del ? "D" : string.Empty));
                        _dc.ProcessTranLog(pTableName, _curRec.RowID, _actionType, pXMLNew, pXMLNew, ref _errCode, ref _msg);
                    }
                } catch (System.Exception _ex) {
                    AcsUtils.WriteEvtLog("", _ex);
                    throw new Exception(_ex.Message);
                }
            }
        }

        private void ReportExceptionEmail(string pFunctionName, Exception pEx, string pSutuation = "") {
            try {
                string _msg = string.Empty;
                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                List<WS_OP.OP_GetSysTableByTypeResult> _valueLst = _os.OP_GetSysTableByType(new WS_OP.OP_GetSysTableByTypeRt() {
                    pType = "EMAIL"
                }, ref _msg).ToList();
                if (_msg != "OK") {
                    throw new Exception(_msg);
                } else {
                    Utils.sendEmailByGmail(_valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR_ID").wValue,
                                            _valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR_PW").wValue,
                                            _valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR").wValue,
                                            pFunctionName + "Error" + (string.IsNullOrEmpty(pSutuation) ? "" : " --" + pSutuation),
                                            pEx.Message + Environment.NewLine);
                }

            } catch (Exception ex) {

            }
        }

        private void ReportFailEmail(string pFunctionName, string pFailMsg, string pSituation = "") {
            try {
                string _msg = string.Empty;
                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                List<WS_OP.OP_GetSysTableByTypeResult> _valueLst = _os.OP_GetSysTableByType(new WS_OP.OP_GetSysTableByTypeRt() {
                    pType = "EMAIL"
                }, ref _msg).ToList();
                if (_msg != "OK") {
                    throw new Exception(_msg);
                } else {
                    Utils.sendEmailByGmail(_valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR_ID").wValue,
                                            _valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR_PW").wValue,
                                            _valueLst.SingleOrDefault(q => q.wItemCode == "NOTIFY_SYS_ERR").wValue,
                                            pFunctionName + "Error" + (string.IsNullOrEmpty(pSituation) ? "" : " --" + pSituation),
                                            pFailMsg + Environment.NewLine);
                }
            } catch (Exception ex) {

            }
        }

        public List<GetSMSOperateShareTelLstResult> GetSMSOperateShareTelLst(GetSMSOperateShareTelLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetSMSOperateShareTelLstResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _SMSOp = _dc.GetSMSOperateCustStatus(pRt.pTemplateType, pRt.RowID, pRt.pSectionNo, pRt.pIsUpdateRatio).FirstOrDefault();
                    if (_SMSOp != null) {
                        List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wAgentCodeIn });
                        //mAgent
                        _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wIntroducerCodeIn });
                        //mCustomer R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
                        // _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = _SMSOp.wCustomerRID.ToString() });

                        using (DataContext.SMSContext.SMSDataContext _SMSDC = new DataContext.SMSContext.SMSDataContext(RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString)) {
                            XElement _pXml;
                            string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_keyList).InnerXml;
                            _pXml = XElement.Parse(_pXmlStr);
                            var _valueList = _SMSDC.GetOpValue_SMSOperateCustStatus_ByKeyList(_pXml).ToList();
                            if (_valueList != null && _valueList.Count > 0) {
                                string pOperateAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                                string pOperateAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                                string pIntroAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                                string pIntroAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                                // R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
                                //  string pCustomerCName = _SMSOp.wCustomerCName;
                                //string pCustomerCName =  _valueList.Where(s => s.wKey == _SMSOp.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValue).FirstOrDefault();

                                _rtnList = _dc.GetSMSOperateShareTelLst(pRt.RowID, pRt.pSectionNo, null).ToList();
                                if (_rtnList != null && _rtnList.Count > 0) {
                                    List<OpTableCodeKeyModel> _SMSKeyList = new List<OpTableCodeKeyModel>();
                                    //mAgent
                                    _SMSKeyList.AddRange(
                                               (from o in _rtnList
                                                group o by o.wAgentCodeIn into g
                                                select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                                );
                                    XElement _pSMSXml;
                                    string _pSMSXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_SMSKeyList).InnerXml;
                                    _pSMSXml = XElement.Parse(_pXmlStr);
                                    var _SMSValueList = _SMSDC.GetOpValue_SMSOperateShareTel_ByKeyList(_pSMSXml).ToList();
                                    if (_SMSValueList != null && _SMSValueList.Count > 0) {
                                        foreach (var o in _rtnList) {
                                            if (o.rowID == 999999) continue;//rowID为99999不用替换
                                            string wWrittenLang = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                                            string wCName = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                                            string wTelSMS = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue3).FirstOrDefault();
                                            if (o.wType == "I") {
                                                o.wShareCName = wCName;
                                                if (!string.IsNullOrEmpty(wTelSMS)) {
                                                    o.wTelSMS = wTelSMS.Substring(0, 1) != "+" ? "+" + wTelSMS : wTelSMS;
                                                }
                                                o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                            } else {
                                                if (string.IsNullOrEmpty(o.wAgentCodeIn)) {
                                                    o.wSMSLanguage = "HKG";
                                                } else {
                                                    o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                                }
                                            }

                                            o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCode_Display>", pOperateAgentCode_Display);
                                            o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCName>", pOperateAgentCName);
                                            o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCode_Display>", pIntroAgentCode_Display);
                                            o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCName>", pIntroAgentCName);
                                            //  o.wCustomerCName = o.wCustomerCName.Replace("<wsCustomerCName>", pCustomerCName);
                                        }
                                    }
                                }

                            }
                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSMSDtlResult> GetSMSDtl(GetSMSDtlRt pRt, ref string pMsg) {
            List<GetSMSDtlResult> _rtnList = new List<GetSMSDtlResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSDtl(pRt.pRefRowID).ToList();
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetSMSResult> GetSMS(GetSMSRt pRt, ref string pMsg) {
            List<GetSMSResult> _rtnList = new List<GetSMSResult>();

            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    long? _sRowID = -1; ;
                    string _seqNo = "";
                    string _isSpecial = "";
                    if (!string.IsNullOrEmpty(pRt.pTel) || pRt.pSeqNo != 0) {
                        _seqNo = (string.IsNullOrEmpty(pRt.pRoomId) ? "" : pRt.pRoomId + "-") + pRt.pYear.ToString() + "-" + pRt.pMonth.ToString("00") + "-" + pRt.pSeqNo.ToString();
                    }
                    if (pRt.pSMSType == "operate") {
                        pRt.pSMSType = "SMS_OPERATE_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "foreign") {
                        pRt.pSMSType = "SMS_FOREIGN_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "bplay") {
                        pRt.pSMSType = "SMS_BPLAY_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "telb") {
                        pRt.pSMSType = "%SMS_TELB_%";
                        _isSpecial = "Y";
                    } else {
                        pRt.pSMSType = "";
                        _isSpecial = "N";
                    }
                    _rtnList = _dc.GetSMS(_sRowID, _seqNo, pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pType, pRt.pTel,
                                        pRt.pLineGrp, "", "", pRt.pFromDate, pRt.pToDate, _isSpecial, pRt.pSMSType, pRt.pMessage, pRt.pStatus, pRt.pRefNo, pRt.bPageNum, pRt.bPageSize).ToList();

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();

                    if (_rtnList != null && _rtnList.Count > 0) {
                        List<WS_OP.OpTableCodeKeyModel> _prtList = (
                                            (from o in _rtnList
                                             group o by o.wSendGrp into g
                                             select new WS_OP.OpTableCodeKeyModel { wTableName = "mAgent", wKey = g.Key.ToString() }).ToList()
                                            );

                        _prtList.AddRange(
                                        (from o in _rtnList
                                         group o by o.wUpdBy into g
                                         select new WS_OP.OpTableCodeKeyModel { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                                        );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _prt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _prtList.ToArray() };
                        List<WS_OP.OP_GetValue_GetSMSResult> _getSMSList = _os.OP_GetValue_GetSMS(_prt, ref pMsg).ToList();

                        if (_getSMSList != null && _getSMSList.Count > 0) {
                            _rtnList.ForEach(r => r.wAgentLineGrp = _getSMSList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wSendGrp.Replace(";", "")).Select(s => s.wValue).FirstOrDefault());
                            _rtnList.ForEach(r => r.wAgentViewGrp = _getSMSList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wSendGrp.Replace(";", "")).Select(s => s.wValue1).FirstOrDefault());
                            _rtnList.ForEach(r => r.wSMSLang = _getSMSList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wSendGrp.Replace(";", "")).Select(s => s.wValue2).FirstOrDefault());
                            _rtnList.ForEach(r => r.wUpdByCName = _getSMSList.Where(s => s.wTableName == "mUsr" && s.wKey == r.wUpdBy.ToString()).Select(s => s.wValue).FirstOrDefault());
                        }
                    }
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSMSMessageLangResult> GetSMSMessageLang(GetSMSMessageLangRt pRt, ref string pMsg) {
            List<GetSMSMessageLangResult> _rtnList = new List<GetSMSMessageLangResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSMessageLang(pRt.pRefRowID).ToList();

                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSMSDtlByIdResult> SetSMSDtl(SetSMSDtlRt pRt, ref string pMsg, ref int? pErrCode) {
            long? _pRowId = 0;
            List<GetSMSDtlByIdResult> _rtnList = new List<GetSMSDtlByIdResult>();
            GetSMSDtlResult _rt = pRt.pData;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _sMSStr = "";
                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    List<WS_OP.OP_GetValue_SetSMSDtlResult> _opValueResultList = _os.OP_GetValue_SetSMSDtl(ref pMsg).ToList();
                    _sMSStr = Transform.ToXML<WS_OP.OP_GetValue_SetSMSDtlResult>(_opValueResultList).InnerXml;
                    if (pMsg == "OK") {
                        _pRowId = _dc.SetSMSDtl(XElement.Parse(_sMSStr), _rt.wRefRowID, _rt.wAgentCodeIn, _rt.wTel, _rt.wSendDateTime, _rt.wStatus.ToString(), _rt.wTranID, _rt.wReportDateTime,
                                 _rt.wDoneDateTime, _rt.wLang, _rt.wSeqNo, _rt.wAppsID, _rt.wAppsStatus, _rt.wAppReadStatus, _rt.wSendSMS, "",
                                 _rt.wSMSProvider, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList().FirstOrDefault().RowId;
                        _rtnList = _dc.GetSMSDtlById(_pRowId).ToList();
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSMSDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetRollTranDtlByOperateTranDtlRIDResult> OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetRollTranDtlByOperateTranDtlRIDResult>();
            try {
                using (WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient()) {
                    WS_OP.GetRollTranDtlByOperateTranDtlRIDRt _prt = new WS_OP.GetRollTranDtlByOperateTranDtlRIDRt() { pOperateTranRefNo = pRt.pOperateTranRefNo };
                    _rtnList = _dc.OP_GetRollTranDtlByOperateTranDtlRID(_prt, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<WS_OP.OP_GetValue_CurrRateResult> OP_GetValue_CurrRate(WS_OP.OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetValue_CurrRateResult>();
            try {
                using (WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient()) {
                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _pRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = pRt.pOpTableKeyList.ToArray() };
                    _rtnList = _dc.OP_GetValue_CurrRate(_pRt, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<WS_OP.OP_GetOperateGameSiteLstResult> OP_GetOperateGameSiteLst(ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetOperateGameSiteLstResult>();
            try {
                using (WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient()) {
                    _rtnList = _os.OP_GetOperateGameSiteLst(ref pMsg).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                            List<GetOperateLocationMappingResult> _opMappingLst = _dc.GetOperateLocationMapping(null).ToList();
                            if (_opMappingLst != null && _opMappingLst.Count > 0) {
                                _rtnList.ForEach(r => r.wLocationGrpRid = _opMappingLst.Where(s => s.wPlaceCode == r.wCode).Select(s => s.wLocationGrpRid).FirstOrDefault());
                            }

                        }
                    }


                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetOperateGameSiteLstResult> OP_GetOperateAvailableGameSiteLst(GetOperateAvailableGameSiteLstRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetOperateGameSiteLstResult>();
            try {
                using (WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient()) {
                    using (OperateDbDataContext _opdc = new OperateDbDataContext(connectionString)) {
                        _opdc.CommandTimeout = AcsUtils.GetTimeoutTime();
                        //get other place code to filter out
                        var _codeLst = _opdc.GetOperateLocationMapping(null).Where(x => x.wPlaceCode != pRt.pCurrentPlaceCode).Select(x => x.wPlaceCode).ToList();

                        _rtnList = _dc.OP_GetOperateGameSiteLst(ref pMsg).Where(x => !_codeLst.Contains(x.wCode)).ToList();
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool CheckOperateSettleCutOff(CheckOperateSettleCutOffRt pRt, ref string pMsg) {
            bool? _rtn = false;
            try {
                using (WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient()) {
                    WS_OP.OP_CheckOperateSettleCutOffRt _prt = new WS_OP.OP_CheckOperateSettleCutOffRt() { pGameSite = pRt.pGameSite };
                    _rtn = _dc.OP_CheckOperateSettleCutOff(_prt, ref pMsg);
                }
                pMsg = "OK";
                return _rtn ?? false;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetOperateTranDtlPhotoResult> SetOperateTranDtlPhoto(SetOperateTranDtlPhotoRt pRt, ref string pMsg) {
            var _rtnList = new List<SetOperateTranDtlPhotoResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _strXML = Transform.ToXML<GetOperateTranDtlPhotoLstResult>(pRt.pPhotoDtlList).InnerXml;
                    _rtnList = _dc.SetOperateTranDtlPhoto(XElement.Parse(_strXML), pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetValue_EOperateSettleProcessResult> OP_GetValue_EOperateSettleProcess(WS_OP.OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetValue_EOperateSettleProcessResult>();
            WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient();
            try {
                WS_OP.OP_GetValue_ByTableCodeKeyListRt _pRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = pRt.pOpTableKeyList.ToArray() };
                _rtnList = _dc.OP_GetValue_EOperateSettleProcess(_pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public int OP_SetExt_EOperateSettleProcess(WS_OP.OP_SetExt_EOperateSettleProcessRt pRt, EOperateSettleProcessRt _eOperateSettleProcessRt, ref int? pErrCode, ref string pMsg) {
            int _count = 0;
            WS_OP.OperateSoapClient _opDbS = new WS_OP.OperateSoapClient();
            try {
                _count = _opDbS.OP_SetExt_EOperateSettleProcess(pRt, ref pErrCode, ref pMsg);
                pMsg = "OK";
                return _count;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("OperateRollsMaryNetwork", _ex);
                CallApi_SetExt_EOperateSettleProcess(pRt, pRt.bMainCompNo, _opDbS.Endpoint.ListenUri.ToString(), _eOperateSettleProcessRt.pOperateTranRID);
                pMsg = "OK";
                return _count;
            }
        }

        public List<GetOperateTranStaffResult> GetOperateTranStaff(GetOperateTranStaffRt pRt, ref bool pIsInGrp, ref string pMsg) {
            var _rtnList = new List<GetOperateTranStaffResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranStaff(pRt.pOperateTranDtlRID).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        var _keyLst = (from o in _rtnList
                                       group o by o.wFollowBy into g
                                       select new WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult { RowID = g.Key }).ToArray();
                        var _getOpUsr_ByKeyListRt = new WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt() { pOpUsrKeyList = _keyLst };

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult> _OpUsrLst = _os.OP_GetValue_GetOpUsr_ByKeyList(_getOpUsr_ByKeyListRt, ref pMsg).ToList();
                        if (_OpUsrLst != null && _OpUsrLst.Count > 0) {
                            _rtnList.ForEach(r => r.wFollowByCName = _OpUsrLst.Where(s => s.RowID == r.wFollowBy).Select(s => s.wCName).FirstOrDefault());
                        }

                        #region 1.檢查檢查待跟單員工是否在本場地組別內,若不在,則刪除待跟單員工的記錄;2.如果轉為非太陽城館,則要刪除場面的待跟單員工
                        List<GetOperateTranStaffResult> _needDropLst = new List<GetOperateTranStaffResult>();
                        //1.檢查待跟單員工是否在本場地組別內,若不在,則刪除待跟單員工的記錄
                        if (_rtnList.Where(s => s.wStatus == 'P' && s.wType == "OPERATE").Count() > 0) {

                            List<WS_OP.OpCodeKeyModel> _modelLst = (
                                        from o in _rtnList
                                        where o.wStatus == 'P' && o.wType == "OPERATE"
                                        select new WS_OP.OpCodeKeyModel() { wKey = o.wFollowBy.ToString() }).ToList();

                            WS_OP.OP_GetValue_GetOperateTranStaffRt _getStaffRt = new WS_OP.OP_GetValue_GetOperateTranStaffRt() {
                                pKeyLst = _modelLst.ToArray(),
                                pOperateLocationGrp = pRt.pOpLocationGrpRID ?? 0
                            };
                            List<WS_OP.OP_GetValue_GetOperateTranStaffResult> _getOperateTranStaffLst = _os.OP_GetValue_GetOperateTranStaff(_getStaffRt, ref pMsg).ToList();


                            foreach (var item in _rtnList.Where(s => s.wStatus == 'P' && s.wType == "OPERATE")) {
                                if (_getOperateTranStaffLst.Where(r => r.wUserRID == item.wFollowBy).Count() <= 0) {
                                    _needDropLst.Add(item);
                                }
                            }
                        }

                        //OP#2323 2. 如果轉為非太陽城館,則要刪除場面的待跟單員工.
                        if (!pRt.pIsHavePlaceStaff && _rtnList.Where(s => s.wStatus == 'P' && s.wType == "PLACE").Count() > 0) {

                            foreach (var item in _rtnList.Where(s => s.wStatus == 'P' && s.wType == "PLACE")) {
                                _needDropLst.Add(item);
                            }
                        }

                        if (_needDropLst != null && _needDropLst.Count() > 0 && !pRt.pIsCheck) {
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<GetOperateTranStaffResult>(_needDropLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            long? _rtn = 0;
                            int? _ErrCode = 0;
                            _dc.SetOperateTranStaff(pXML, 'D', pRt.bMainCompNo, pRt.bNonceToken, ref _rtn, ref _ErrCode, ref pMsg);
                            if (string.IsNullOrEmpty(pMsg)) {
                                _needDropLst.ForEach(r => _rtnList.Remove(r));
                            }

                        }
                        #endregion

                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetOperateTranStaffResult> SetOperateTranStaff(SetOperateTranStaffRt pRt, ref string pMsg) {
            var _rtnList = new List<SetOperateTranStaffResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    long? pRtnRowID = 0;
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<GetOperateTranStaffResult>(pRt.pGetOperateTranStaffLst).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.SetOperateTranStaff(_pXml, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pRtnRowID, ref pErrCode, ref pMsg).ToList();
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
        public List<GetOperateTranStaffStatus_ByKeyListResult> GetOperateTranStaffStatus_ByKeyList(List<WS_OP.OpTableCodeKeyModel> pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranStaffStatus_ByKeyListResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<WS_OP.OpTableCodeKeyModel>(pRt).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.GetOperateTranStaffStatus_ByKeyList(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetAllShiftUserResult> OP_GetAllShiftUser(WS_OP.OP_GetAllShiftUserRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetAllShiftUserResult>();
            WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient();
            try {
                _rtnList = _dc.OP_GetAllShiftUser(pRt, ref pMsg).ToList();
                if (_rtnList != null && _rtnList.Count > 0) {
                    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                    _keyList = (from o in _rtnList
                                group o by o.wUserRID into g
                                select new WS_OP.OpTableCodeKeyModel {
                                    wKey = g.Key.ToString()
                                }
                              ).ToList();

                    List<GetOperateTranStaffStatus_ByKeyListResult> _getStatusLst = GetOperateTranStaffStatus_ByKeyList(_keyList, ref pMsg);
                    if (_getStatusLst != null && _getStatusLst.Count > 0) {
                        _rtnList.ForEach(r => r.wStatus = _getStatusLst.Where(g => g.wFollowBy == r.wUserRID).Select(s => s.wStatus).FirstOrDefault());
                    }
                    _rtnList = (from o in _rtnList
                                group new { o.wCName, o.wDate, o.wDutyCompNo, o.wName, o.wShift, o.wStatus, o.wUserRID, o.wUsrId } by new { o.wCName, o.wDate, o.wDutyCompNo, o.wName, o.wShift, o.wStatus, o.wUserRID, o.wUsrId } into g
                                select new WS_OP.OP_GetAllShiftUserResult {
                                    wCName = g.Key.wCName,
                                    wDate = g.Key.wDate,
                                    wDutyCompNo = g.Key.wDutyCompNo,
                                    wName = g.Key.wName,
                                    wShift = g.Key.wShift,
                                    wStatus = g.Key.wStatus,
                                    wUserRID = g.Key.wUserRID,
                                    wUsrId = g.Key.wUsrId
                                }
                                ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public List<GetOperateTranStaff_ForGetFollowByResult> GetOperateTranStaff_ForGetFollowBy(WS_OP.OP_GetShiftUser_OperateFollowRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranStaff_ForGetFollowByResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOperateTranStaff_ForGetFollowBy(pRt.pDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<WS_OP.OP_GetShiftUser_OperateFollowResult> OP_GetShiftUser_OperateFollow(WS_OP.OP_GetShiftUser_OperateFollowRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetShiftUser_OperateFollowResult>();

            List<GetOperateTranStaff_ForGetFollowByResult> _getFollowByLst = GetOperateTranStaff_ForGetFollowBy(pRt, ref pMsg);
            if (_getFollowByLst != null && _getFollowByLst.Count > 0) {
                string _pXmlStr = Transform.ToXML<GetOperateTranStaff_ForGetFollowByResult>(_getFollowByLst).InnerXml;
                XElement _pXml = XElement.Parse(_pXmlStr);
                pRt.pXML = Transform.ToXmlElement(_pXml);
            }

            WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient();
            try {
                _rtnList = _dc.OP_GetShiftUser_OperateFollow(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public GetOperateTranDtlResult SetOperateTranSection(SetOperateTranSectionRt pRt, ref int? pRtnCode, ref string pMsg) {
            GetOperateTranDtlResult _rtn = null;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {

                    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                    _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "eCompShift", wKey = pRt.pCompNo.ToString() });
                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    List<WS_OP.OP_GetValue_OperateTranInOrUpResult> _valueList = _os.OP_GetValue_OperateTranInOrUp(_valueRt, ref pMsg).ToList();

                    if (_valueList != null && _valueList.Count > 0) {
                        string _settleShiftStr = _valueList.Where(s => s.wTableName == "eCompShift" && s.wKey == pRt.pCompNo.ToString()).Select(c => c.wValueSecond).FirstOrDefault();
                        if (!string.IsNullOrEmpty(_settleShiftStr)) {
                            pRt.pSettleShift = _settleShiftStr.FirstOrDefault();
                        }

                    }

                    if (!pRt.pIsHavePlaceStaff) {
                        //1.場外不需要審核直接[spa].[SetOperateTranSection]
                        #region 1.場外不需要審核直接[spa].[SetOperateTranSection]
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        XElement _pXml;
                        string _pXmlStr = Transform.ToXML<GetOperateTranCompLstResult>(pRt.pOperateTranCompLst).InnerXml;
                        _pXml = XElement.Parse(_pXmlStr);
                        int? _rtnLastSectionNo = 0;
                        string _refNo = string.Empty;
                        _dc.SetOperateTranSection(pRt.pCompNo, pRt.pOperateTranDtlRID, _pXml, pRt.pCurrentSectionNo, pRt.pCurrentSectionRolling, pRt.pCurrentSectionWinLoss, pRt.pCurrentSectionRemark, pRt.pNextCapitalTemp, pRt.pNextCapitalTempRemark, pRt.pNextOnTableCapitalAmt, pRt.pNextRemark, pRt.pIntroduceRemark, pRt.pGunterPassword, pRt.pOpenAmountStr, pRt.pDefaultMainCompNo, pRt.pSettleShift, pRt.pUpdBy, ref _rtnLastSectionNo, ref _refNo, ref pRtnCode, ref pMsg);
                        if (_rtnLastSectionNo > 0) {
                            _rtn = new GetOperateTranDtlResult() { RowID = pRt.pOperateTranDtlRID, wLastSectionNo = _rtnLastSectionNo ?? 0 };
                        }

                        if (AcsUtils.IsOutputMessageOK(pMsg, pRtnCode) && !string.IsNullOrEmpty(_refNo)) {
                            OP_SetExt_EOPTranDtlSection(_refNo, pRt.bMainCompNo, ref pMsg);//同步營運的信息到RollsMary
                        }
                        #endregion
                    } else {
                        //2.場內保存至臨時表eOperateTranSectionTemp,不執行[spa].[SetOperateTranSection]
                        GetOperateTranSectionTempResult _model = new GetOperateTranSectionTempResult() {
                            wCompNo = pRt.pCompNo,
                            wOperateTranDtlRID = pRt.pOperateTranDtlRID,
                            wCurrentSectionNo = pRt.pCurrentSectionNo,
                            wCurrentSectionRolling = pRt.pCurrentSectionRolling,
                            wCurrentSectionWinLoss = pRt.pCurrentSectionWinLoss,
                            wNextCapitalTemp = pRt.pNextCapitalTemp,
                            wNextCapitalTempRemark = pRt.pNextCapitalTempRemark,
                            wCurrentSectionRemark = pRt.pCurrentSectionRemark,
                            wNextRemark = pRt.pNextRemark,
                            wIntroduceRemark = pRt.pIntroduceRemark,
                            wOpenAmountStr = pRt.pOpenAmountStr,
                            wNextOnTableCapitalAmt = pRt.pNextOnTableCapitalAmt,
                            wDefaultMainCompNo = pRt.pDefaultMainCompNo,
                            wSettleShift = pRt.pSettleShift,
                            wGunterPassword = pRt.pGunterPassword,
                            wOperateTranCompChgLst = pRt.pOperateTranCompChgLst,
                            wStatusPlace = "1",
                            wUpdBy = pRt.pUpdBy
                        };
                        SetOperateTranSectionTempRt _pRt = new SetOperateTranSectionTempRt() { pLst = new List<GetOperateTranSectionTempResult>() { _model }, bActionType = 'I', pCompLst = pRt.pOperateTranCompLst, bMainCompNo = pRt.bMainCompNo };
                        SetOperateTranSectionTemp(_pRt, ref pMsg);

                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pRtnCode)) {
                        pMsg = "OK";
                    }
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public int SetOperateTranSectionTemp(SetOperateTranSectionTempRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pOptCompXML = null;
                    string _pXMLStr = Transform.ToXML<GetOperateTranSectionTempResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML<GetOperateTranCompLstResult>(pRt.pCompLst).InnerXml;
                    pOptCompXML = XElement.Parse(_pXMLStr);
                    string _refNo = string.Empty;
                    _dc.SetOperateTranSectionTemp(pXML, pOptCompXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _refNo, ref _rtn, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, _rtn) && !string.IsNullOrEmpty(_refNo)) {
                        OP_SetExt_EOPTranDtlSection(_refNo, pRt.bMainCompNo, ref pMsg);//同步營運的信息到RollsMary
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, _rtn)) {
                    pMsg = "OK";
                }
                return _rtn ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranSeqSectionSiteResult> GetOperateTranSeqSectionSite(GetOperateTranSeqSectionSiteRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranSeqSectionSiteResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranSeqSectionSite(pRt.pOperateTranRID).ToList();

                    //mCurrency
                    List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                    _keyList.AddRange(
                      (from o in _rtnList
                       group o by o.wCustCurrCode into g
                       select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                     );

                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                    _valueRt.pOpTableKeyList = _keyList.ToArray();

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                    if (pMsg == "OK") {
                        //mCurrency
                        _rtnList.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());

                    }
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region "營運每日訊息表"
        public List<GetOperateSMSResult> GetOperateSMS(GetOperateSMSRt pRt, ref string pMsg) {
            List<GetOperateSMSResult> _rtnList = null;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateSMS(pRt.pAgentCodeIn, pRt.pSMSType, pRt.pDate, pRt.bPageNum, pRt.bPageSize).ToList();
                    //通過Web Service Join RollsMary
                    if (_rtnList != null && _rtnList.Count > 0) {

                        List<WS_OP.OpTableCodeKeyModel> _keyList =
                                    (from o in _rtnList
                                     group o by o.wAgentCodeIn into g
                                     select new WS_OP.OpTableCodeKeyModel { wTableName = "mAgent", wKey = g.Key.ToString() }).ToList();

                        _keyList.AddRange(
                                    (from o in _rtnList
                                     group o by o.wUpdBy into g
                                     select new WS_OP.OpTableCodeKeyModel { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                                    );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _rt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() {
                            pOpTableKeyList = _keyList.ToArray()
                        };
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_GetOperateSMSResult> _opValueResultList = _os.OP_GetValue_GetOperateSMS(_rt, ref pMsg).ToList();
                        if (_opValueResultList != null && _opValueResultList.Count > 0) {
                            //將從Web Service 查到的Result Join到 ROp_GetValue_GenOperateDailySMSollsMary_Operate的 _rtnList裏面
                            //ag.wAgentCode, ag.wCName AS wAgentCName, ag.wTelSMS,   ag.wAgentCode_Display
                            _rtnList.ForEach(o => o.wAgentCode = _opValueResultList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueCode).FirstOrDefault());
                            _rtnList.ForEach(o => o.wAgentCName = _opValueResultList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault());
                            _rtnList.ForEach(o => o.wTelSMS = _opValueResultList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueTel).FirstOrDefault());
                            _rtnList.ForEach(o => o.wAgentCode_Display = _opValueResultList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueDis).FirstOrDefault());
                            //u.wCName AS wUserName, inner join mUsr u ON u.RowID = s.wUpdBy
                            _rtnList.ForEach(o => o.wUserName = _opValueResultList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValue).FirstOrDefault());
                        }
                    } else {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public string SetOperateTranSMS(SetOperateTranSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<GetOperateSMSResult>(pRt.pData).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _dc.SetProcessOperateTranSMS(_pXml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetOperateTranSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public string GenOperateDailySMS(GenOperateDailySMSRt pRt, ref string pMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _sMSStr = "";
                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    var _ckModelList = new List<WS_OP.OpTableCodeKeyModel>();

                    List<GetUpdByforGenOperateDailySMSResult> _updByList = _dc.GetUpdByforGenOperateDailySMS(pRt.pAgentCodeIn, pRt.pDate).ToList();
                    if (_updByList != null && _updByList.Count > 0) {
                        _ckModelList = (from o in _updByList
                                        group o by o.wUpdateBy into k
                                        select new WS_OP.OpTableCodeKeyModel { wTableName = "mUsr", wKey = k.Key.ToString() }).ToList();

                        _ckModelList.AddRange(
                            (from o in _updByList
                             group o by o.wAgentCodeIn into k
                             select new WS_OP.OpTableCodeKeyModel { wTableName = "mAgent", wKey = k.Key.ToString() }).ToList());
                    }
                    _ckModelList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mCage", wKey = pRt.pLocationGrp });
                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _GenOperateDailySMSRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _ckModelList.ToArray() };
                    List<WS_OP.OP_GetValue_GenOperateDailySMSResult> _genOperateDailySMSList = _os.OP_GetValue_GenOperateDailySMS(_GenOperateDailySMSRt, ref pMsg).ToList();
                    _sMSStr = Transform.ToXML<WS_OP.OP_GetValue_GenOperateDailySMSResult>(_genOperateDailySMSList).InnerXml;
                    var list = _dc.GenOperateDailySMS(XElement.Parse(_sMSStr), pRt.pAgentCodeIn, pRt.pSMSType, pRt.pDate, pRt.pGenSMS, pRt.pLocationGrp, pRt.pUpdBy).ToList();
                    List<string> _rtnList = new List<string>();
                    var smsList = new List<GetOperateSMSResult>();
                    int _smsLevel = 1;
                    int? pErrCode = 0;
                    XElement _pXml;
                    using (SMSEngineCore _se = new SMSEngineCore()) {
                        foreach (GenOperateDailySMSResult operateTran in list) {

                            try {
                                string _lang = LanguageUtils.CountryCodeToLangCode("HKG");

                                WS_OP.OP_GetSMSLvlTemplateRt _rt = new WS_OP.OP_GetSMSLvlTemplateRt() {
                                    pSMSTemplateType = SMSTemplateType.SMS_OPERATE_RM_DAILY.ToString(),
                                    pRecipientType = (int)RecipientType.AGENT,
                                    pLang = _lang,
                                    bPageSize = 9999,
                                    bPageNum = 1
                                };
                                List<SMSStage1Model> _l1List = _os.OP_GetSMSLvl1Template(_rt, ref pMsg).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                                List<SMSStage2Model> _l2List = _os.OP_GetSMSLvl2Template(_rt, ref pMsg).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                                List<SMSStage3Model> _l3List = _os.OP_GetSMSLvl3Template(_rt, ref pMsg).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();

                                _se.SetRules(_l1List, _l2List, _l3List);

                                SMSEbola _SMSEbola = new SMSEbola() {
                                    Lang = _lang,//pRt.bLang,
                                    TemplateType = TemplateType.SMS_OPERATE_RM_DAILY,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                _SMSEbola.Data.Add("param", pRt);
                                _SMSEbola.Data.Add("operateTran", operateTran);

                                //wCageName
                                _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);

                                //_rtnList.Add(_SMSEbola.DebugStageList.Last().Content);一個wAgentCodeIn有多條記錄，所以要都Set,不能只能第一條
                                var objList = _dc.GetOperateSMS(operateTran.wAgentCodeIn, operateTran.wSMSType, pRt.pDate, 1, 20).ToList();
                                if (objList != null && objList.Count > 0) {
                                    foreach (var obj in objList) {
                                        if (smsList.Where(s => s.RowID == obj.RowID).Count() == 0) {
                                            obj.wMessage = _SMSEbola.DebugStageList.Last().Content;
                                            obj.wUpdBy = pRt.pUpdBy ?? 0;
                                            obj.wUpdDt = DateTime.UtcNow.AddHours(8);
                                            smsList.Add(obj);
                                        }
                                    }
                                }
                                pMsg = "";
                            } catch (Exception _ex) {
                                AcsUtils.WriteEvtLog("", _ex);
                            } finally {
                                _smsLevel++;
                            }
                        }
                    }

                    string _pXmlStr = Transform.ToXML<GetOperateSMSResult>(smsList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _dc.SetProcessOperateTranSMS(_pXml, 'U', pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }

                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GenOperateDailySMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        #endregion "營運每日訊息表"

        #region 營運確認
        public List<GetOperateTranDtl_PLACEResult> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt, ref string pMsg) {
            List<GetOperateTranDtl_PLACEResult> _rtnList = null;

            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //1.[spq].[GetOperateTranDtl_PLACE]                 
                    _rtnList = _dc.GetOperateTranDtl_PLACE(pRt.pCompNo).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        //2.[apiGet].[Op_GetValue_GetOperateTranDtl_PLACE ]
                        List<WS_OP.OpTableCodeKeyModel> _getValueModelList = (
                               from o in _rtnList
                               group o by o.wAgentCodeIn into g
                               select new WS_OP.OpTableCodeKeyModel { wKey = g.Key, wTableName = "mAgent" }).ToList();

                        _getValueModelList.AddRange(
                                from o in _rtnList
                                group o by o.wUpdBy into g
                                select new WS_OP.OpTableCodeKeyModel { wKey = g.Key.ToString(), wTableName = "mUsr" });

                        _getValueModelList.AddRange(
                                from o in _rtnList
                                group o by o.wGameSite
                                into g
                                select new WS_OP.OpTableCodeKeyModel { wKey = g.Key.ToString(), wTableName = "mCompany" });
                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _getValueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _getValueModelList.ToArray() };
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.Op_GetValue_GetOperateTranDtl_PLACEResult> _getValueList = _os.Op_GetValue_GetOperateTranDtl_PLACE(_getValueRt, ref pMsg).ToList();
                        if (_getValueList != null && _getValueList.Count > 0) {
                            _rtnList.ForEach(r => r.wAgentCode = _getValueList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue).FirstOrDefault());
                            _rtnList.ForEach(r => r.wAgentCode_Display = r.wAgentCode_Display == "" ? _getValueList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue1).FirstOrDefault() : r.wAgentCode_Display);
                            _rtnList.ForEach(r => r.wUpdCName = _getValueList.Where(s => s.wTableName == "mUsr" && s.wKey == r.wUpdBy.ToString()).Select(s => s.wValue).FirstOrDefault());
                            _rtnList.ForEach(r => r.wHaveStaff = _getValueList.Where(s => s.wTableName == "mCompany" && s.wKey == r.wGameSite.ToString()).Select(s => s.wValue).FirstOrDefault());
                        }

                        //left join 的where 條件
                        _rtnList = _rtnList.Where(r => !string.IsNullOrEmpty(r.wHaveStaff)).ToList();
                    }

                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOperateTranDtl_PLACE", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessOperatingApprovalResult> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessOperatingApprovalResult> _rtnList = null;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    Dictionary<string, object> _dicLang = new Dictionary<string, object>();
                    _dicLang.Add("wRefNo", Share.Resources.Lang.global_txtRefNo);
                    _dicLang.Add("txtAddCapital", Share.Resources.Lang.txtAddCapital);
                    _dicLang.Add("txtCancel", Share.Resources.Lang.txtCancel);
                    XElement _langXML = null;
                    string _langXMLStr = Transform.ToXML(_dicLang).InnerXml;
                    string _refNo = string.Empty;
                    _langXML = XElement.Parse(_langXMLStr);
                    _rtnList = _dc.SetProcessOperatingApproval(pRt.bMainCompNo, pRt.pOperateTranDtlRID, pRt.pStatusOperate, pRt.pSetStatusPlace, pRt.pRolling, pRt.pWinLoss, _langXML, pRt.pUpdBy, ref _refNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && !string.IsNullOrEmpty(_refNo)) {
                        OP_SetExt_EOPTranDtlSection(_refNo, pRt.bMainCompNo, ref pMsg);//同步營運的信息到RollsMary
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessOperatingApproval", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region "Push Function"
        private async void StartPushNotificationTask(string pRegistrationID, string pJson, bool pSendNow = true) {
            await PushNotificationTask(pRegistrationID, pJson, pSendNow);
        }

        private Task PushNotificationTask(string pRegistrationID, string pJson, bool pSendNow = true) {
            return Task.Run(() => PushNotification(pRegistrationID, pJson, pSendNow));
        }

        private void PushNotification(string pRegistrationID, string pJson, bool pSendNow = true) {
            try {
                var push = new PushBroker();

                //Wire up the events for all the services that the broker registers
                push.OnNotificationSent += push_OnNotificationSent;
                push.OnChannelException += push_OnChannelException;
                push.OnServiceException += push_OnServiceException;
                push.OnNotificationFailed += push_OnNotificationFailed;
                push.OnDeviceSubscriptionExpired += push_OnDeviceSubscriptionExpired;
                push.OnDeviceSubscriptionChanged += push_OnDeviceSubscriptionChanged;
                push.OnChannelCreated += push_OnChannelCreated;
                push.OnChannelDestroyed += push_OnChannelDestroyed;

                //---------------------------
                // ANDROID GCM NOTIFICATIONS
                //---------------------------
                //Configure and start Android GCM
                //IMPORTANT: The API KEY comes from your Google APIs Console App, under the API Access section,
                //  by choosing 'Create new Server key...'
                //  You must ensure the 'Google Cloud Messaging for Android' service is enabled in your APIs Console
                if (pSendNow) {
                    string _senderID = "944213124327";
                    string _senderAuthToken = "AIzaSyACdMJOxVUItiWt8uTLTXAaBzk9y8ltzuw";
                    string _applicationIDPackageName = "com.acs.RollexOperate";

                    push.RegisterGcmService(new GcmPushChannelSettings(_senderID, _senderAuthToken, _applicationIDPackageName));
                    //Fluent construction of an Android GCM Notification
                    //IMPORTANT: For Android you MUST use your own RegistrationId here that gets generated within your Android app itself!

                    push.QueueNotification(new GcmNotification().ForDeviceRegistrationId(pRegistrationID)//pRegistrationID)
                                      .WithJson(pJson));

                    //Stop and wait for the queues to drains
                    push.StopAllServices();
                } else {
                    //  WriteApiLog(0, "OP_PUSH_NOTIFICATION", pRegistrationID, pJson, "O", "Rollex", "", 0);
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void push_OnChannelDestroyed(object sender) {
            bool BreakHere = true;
        }

        private void push_OnChannelCreated(object sender, PushSharp.Core.IPushChannel pushChannel) {
            bool BreakHere = true;
        }

        private void push_OnDeviceSubscriptionChanged(object sender, string oldSubscriptionId, string newSubscriptionId, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        private void push_OnDeviceSubscriptionExpired(object sender, string expiredSubscriptionId, DateTime expirationDateUtc, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        private void push_OnNotificationFailed(object sender, PushSharp.Core.INotification notification, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnServiceException(object sender, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnChannelException(object sender, PushSharp.Core.IPushChannel pushChannel, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnNotificationSent(object sender, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        #endregion "Push Function"


        #region 調用WS_OpApp Service
        public List<WS_OpApp.OP_RouteHist> GetRouteList(GetRouteListRt pRt, ref string pMsg) {
            try {
                List<WS_OpApp.OP_RouteHist> _rtnList = new List<WS_OpApp.OP_RouteHist>();
                WS_OpApp.OperateWSSoapClient _ows = new WS_OpApp.OperateWSSoapClient();
                WS_OpApp.OP_RouteList _rl = _ows.RequestRouteList(pRt.pUserID, pRt.pPassword);

                if (_rl != null)
                    _rtnList = _rl.wRecords.ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt, ref string pMsg) {
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            WS_OP.SetChangeAppsPasswordRt _pRt = new WS_OP.SetChangeAppsPasswordRt() { pAgentCodeIn = pRt.pAgentCodeIn, pNewPassword = pRt.pNewPassword, pbigNewPassword = pRt.pbigNewPassword };
            return _os.OP_SetChangeAppsPassword(_pRt, ref pMsg);
        }

        #endregion
        #region CallApi
        private string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));

                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }

        private void CallApi_SetExt_EOperateSettleProcess(WS_OP.OP_SetExt_EOperateSettleProcessRt _setExtRt, int? bMainCompNo, string wQueryStr, long? pOperateTranRID) {

            int? __errorCode = 0;
            string __errMsg = "";
            Dictionary<string, string> _parameters = new Dictionary<string, string>()
            {
                {"spName","OP_SetExt_EOperateSettleProcess"},
                {"pCustRealWinLossHKD",_setExtRt.pCustRealWinLossHKD + ""},
                {"pSettleDate",_setExtRt.pSettleDate + ""},
                {"pOpearateRefNo",_setExtRt.pOpearateRefNo + ""},
                {"pMarkerDays",_setExtRt.pMarkerDays + ""}
            };
            var populatedEndPoint = CreateFormattedPostRequest(_parameters);
            using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                //_dc.WriteApiLog(bMainCompNo, "OP_to_RollsMary_OP_SetExt_EOperateSettleProcess", wQueryStr, populatedEndPoint, "O", "RollsMary", String.Empty, 0, pOperateTranRID, "O", null, string.Empty, ref __errorCode, ref __errMsg);
                _dc.WriteSysRetryProcess(bMainCompNo, "OP_to_RollsMary_OP_SetExt_EOperateSettleProcess", null, string.Empty, string.Empty, wQueryStr, populatedEndPoint, string.Empty, 0, 'O', ref __errorCode, ref __errMsg);
            }
        }

        //private void CallApi_SetExt_EOPTranDtlSection(WS_OP.OP_SetExt_EOPTranDtlSectionRt _setExtRt, int? bMainCompNo, string wQueryStr, long? pOperateTranRID) {

        //    int? __errorCode = 0;
        //    string __errMsg = "";
        //    Dictionary<string, string> _parameters = new Dictionary<string, string>()
        //    {
        //        {"spName","OP_SetExt_EOperateSettleProcess"},
        //        {"pCustRealWinLossHKD",_setExtRt.pCustRealWinLossHKD + ""},
        //        {"pSettleDate",_setExtRt.pSettleDate + ""},
        //        {"pOpearateRefNo",_setExtRt.pOpearateRefNo + ""},
        //        {"pMarkerDays",_setExtRt.pMarkerDays + ""}
        //    };
        //    var populatedEndPoint = CreateFormattedPostRequest(_parameters);
        //    using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
        //        //_dc.WriteApiLog(bMainCompNo, "OP_to_RollsMary_OP_SetExt_EOperateSettleProcess", wQueryStr, populatedEndPoint, "O", "RollsMary", String.Empty, 0, pOperateTranRID, "O", null, string.Empty, ref __errorCode, ref __errMsg);
        //        _dc.WriteSysRetryProcess(bMainCompNo, "OP_to_RollsMary_OP_SetExt_EOperateSettleProcess", null, string.Empty, string.Empty, wQueryStr, populatedEndPoint, string.Empty, 0, 'O', ref __errorCode, ref __errMsg);
        //    }
        //}
        #endregion

        //FaceProcess
        #region "FaceProcess"
        private string __FaceProcessWebApiAdress = AcsUtils.GetWebConfigValue("FaceProcessWebApiAdress");

        /// <summary>
        /// 檢測Face，取得頭像相片，或將合影的相片分別取得各人的頭像
        /// </summary>
        public List<OpFaceModel> GetDetectFace(GetDetectFaceRt pRt, ref string pCode, ref string pMsg) {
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

        /// <summary>
        /// 傳入FaceId，取得Customer信息
        /// </summary>
        /// <returns></returns>
        public List<OpIdentifyFaceCustModel> GetIdentifyFace(GetIdentifyFaceRt pRt, ref string pMsg) {
            // /V1/identify_face
            List<OpIdentifyFaceCustModel> _rtnList = new List<OpIdentifyFaceCustModel>();
            string _identifyApiAddress = __FaceProcessWebApiAdress + "/V1/identify_face";
            try {
                //從WebApi返回相似的圖
                string _response = (string)null;
                _response = FaceProcess.Share.Func.PostRequest(
                    _identifyApiAddress,
                      JsonConvert.SerializeObject(new IdentifyFaceModel() {
                          photo_guid = pRt.pFaceId
                      })
                      );

                if (_response != null) {
                    IdentifyFaceResultModel _ifResult = JsonConvert.DeserializeObject<IdentifyFaceResultModel>(_response);
                    if (_ifResult != null) {
                        if (_ifResult.code != "0") {
                            pMsg = _ifResult.msg;
                            return null;
                        }
                        //返回的List
                        List<PersonIdentity> _personIdentityList = _ifResult.person_list;
                        if (_personIdentityList != null && _personIdentityList.Count() > 0) {
                            //傳參數，從db找出Cust信息
                            List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                            _keyList.AddRange(
                                    (from p in _personIdentityList
                                     group p by p.name into g
                                     select new OpTableCodeKeyModel() { wTableName = "eOperateTran_wRefNo", wKey = g.Key }).ToList()
                                );
                            _keyList.AddRange(
                                    (from p in _personIdentityList
                                     group p by p.person_guid into g
                                     select new OpTableCodeKeyModel() { wTableName = "eOperateTran_wFaceGroupGuid", wKey = g.Key }).ToList()
                                );

                            XElement _pXml;
                            string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_keyList).InnerXml;
                            _pXml = XElement.Parse(_pXmlStr);
                            //db 返回的Customer
                            using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                                List<GetOperateTranInfo_IdentifyFaceResult> _infoList = _dc.GetOperateTranInfo_IdentifyFace(_pXml).ToList();
                                if (_infoList != null && _infoList.Count() > 0) {
                                    List<WS_OP.OpTableCodeKeyModel> _agentKeyList = new List<WS_OP.OpTableCodeKeyModel>();
                                    //mAgent
                                    _agentKeyList.AddRange(
                                               (from o in _infoList
                                                group o by o.wAgentCodeIn into g
                                                select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                                );

                                    _rtnList.AddRange(_infoList.Select(s => new OpIdentifyFaceCustModel() { wFaceGroupGuid = s.wFaceGroupGuid, wCustomerRID = s.wCustomerRID ?? 0, wCustCName = s.wCustCName, wOperateTranRID = s.RowID, wRefNo = s.wRefNo, wAgentCodeIn = s.wAgentCodeIn, wCustNickName = s.wCustNickName, wIsBlackList = s.wIsBlackList, wBlackListRemark = s.wBlackListRemark }));


                                    WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                                    _valueRt.pOpTableKeyList = _agentKeyList.ToArray();

                                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                                    List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();
                                    if (pMsg == "OK") {
                                        //mAgent
                                        _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                                        //mAgent
                                        _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                                        //mAgent
                                        _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());
                                    }


                                }
                            }
                        }
                    }
                }

                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        /// <summary>
        /// 保存face圖,如果是eOperateTran->wFaceGroupGuid有值 ，則調用add_photo，否則add_person
        /// </summary>
        public void SetOperateTranFace(SetOperateTranFaceRt pRt, ref string pMsg) {
            //從Db取得TranInfo
            string _addPhotoUrl = __FaceProcessWebApiAdress + "/V1/add_photo";
            string _addPersonUrl = __FaceProcessWebApiAdress + "/V1/add_person";
            try {
                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();

                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    GetOperateTranInfo_ByDtlRowIDResult _tranInfoResult = _dc.GetOperateTranInfo_ByDtlRowID(pRt.pOperateTranDtlRID).FirstOrDefault();
                    if (_tranInfoResult == null) {
                        pMsg = "msg_error_OperateTranInfoNotExist";
                        return;
                    }

                    //加圖到Face WebApi
                    var _response = (string)null;

                    //加圖到RollsMary_doc
                    List<WS_OP.OpDocumentModel> _facePhotoList = new List<WS_OP.OpDocumentModel>();

                    foreach (var _faceItem in pRt.pFaceData) {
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
                                    _dc.SetOperateTranFaceGroupGuid(_tranInfoResult.wOperateTranRID, _tranInfoResult.wFaceGroupGuid);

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
                        var _docRtn = _dc.SetDocument(pXML, 'I', pRt.bMainCompNo, _faceItem.ImageArray, 'N', string.Empty, ref _ErrorCode, ref _docMsg);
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

        public int DeleteFacePhoto(DeleteFacePhotoRt pRt, ref string pMsg) {
            int _rtn = 0;
            string _address = __FaceProcessWebApiAdress + "/V1/delete_photo";
            try {
                var _response = FaceProcess.Share.Func.PostRequest(
                                 _address,
                                  JsonConvert.SerializeObject(new DeletePhotoModel() {
                                      group_guid = pRt.pFaceGroupGuid.ToString(),
                                      photo_guid = pRt.pFileDataStreamID.ToString()
                                  })
                              );

                if (_response != null) {
                    BaseResultModel _result = JsonConvert.DeserializeObject<BaseResultModel>(_response);

                    if (_result != null && _result.code != "0" && _result.code != "PersistedFaceNotFound") {
                        pMsg = _result.msg ?? "";
                        _rtn = -1;
                    }
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
            }
            return _rtn;
        }

        #endregion "FaceProcess"

        public List<OpIdentifyFaceCustModel> GetOperateTranCustInfo(GetDetectFaceRt _getDetectFaceRt, ref string pMsg) {
            string OpCodeKeyModel = string.Empty;
            List<OpIdentifyFaceCustModel> _custLst = new List<OpIdentifyFaceCustModel>();
            try {
                List<OpFaceModel> _opFaceLst = GetDetectFace(_getDetectFaceRt, ref OpCodeKeyModel, ref pMsg);
                if (_opFaceLst != null && _opFaceLst.Count > 0) {

                    GetIdentifyFaceRt _getIdentifyFaceRt = new GetIdentifyFaceRt() {
                        pFaceId = _opFaceLst.FirstOrDefault().FaceId,
                        pImageArray = _opFaceLst.FirstOrDefault().ImageArray,
                        pImage_width = _opFaceLst.FirstOrDefault().Width,
                        pImage_height = _opFaceLst.FirstOrDefault().Height

                    };

                    _custLst = GetIdentifyFace(_getIdentifyFaceRt, ref pMsg);
                    if (!string.IsNullOrEmpty(_getDetectFaceRt.pRefNo) && _custLst != null && _custLst.Count > 0) {
                        _custLst = (from o in _custLst
                                    where o.wRefNo == _getDetectFaceRt.pRefNo
                                    select o).ToList();
                        // _custLst.Select(s => s.wRefNo == _getDetectFaceRt.pRefNo);
                    }
                }
                return _custLst;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);

            }
        }


        public List<GetOperateTranDtl_ByCustomerListResult> GetOperateTranDtl_ByCustomerList(GetOperateTranDtl_ByCustomerListRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranDtl_ByCustomerListResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    long? pRtnRowID = 0;
                    int? pErrCode = 0;
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<Share.Models.OpKeyModel>(pRt.pCustomerList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.GetOperateTranDtl_ByCustomerList(_pXml, pRt.pNickName, pRt.pRefNo, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );
                        //mAgent
                        _keyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wIntroducer into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                   );
                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wStartBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mUsr
                        _keyList.AddRange(
                            (from o in _rtnList
                             group o by o.wEndBy into g
                             select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                           );
                        //mFollow 跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wFollower)
                           group o by o.wFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );

                        //mFollow 待跟單員工
                        _keyList.AddRange(
                          (from o in _rtnList
                           where !string.IsNullOrEmpty(o.wPendingFollower)
                           group o by o.wPendingFollower into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mFollow", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCustomer --R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
                        //_keyList.AddRange(
                        //    (from o in _rtnList
                        //     group o by o.wCustomerRID into g
                        //     select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                        //   );
                        //mLookup
                        _keyList.AddRange(
                           (from o in _rtnList
                            group o by o.wGameSite into g
                            select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookup", wKey = g.Key.ToString() }).ToList()
                          );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCustCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _rtnList
                           group o by o.wCapitalCurrCode into g
                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key.ToString() }).ToList()
                         );
                        //mCompany
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wGameSite into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "mCompany", wKey = g.Key.ToString() }).ToList()
                       );

                        //eSpecialIOUTran
                        _keyList.AddRange(
                        (from o in _rtnList
                         group o by o.wRefNo into g
                         select new WS_OP.OpTableCodeKeyModel() { wTableName = "eSpecialIOUTran", wKey = g.Key.ToString() }).ToList()
                       );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCName = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wIntroducerAgentCode_Display = _valueList.Where(s => s.wKey == o.wIntroducer && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());

                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdEName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wStartByCName = _valueList.Where(s => s.wKey == o.wStartBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wEndByCName = _valueList.Where(s => s.wKey == o.wEndBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wFollower)).ToList().ForEach(o => o.wFollowerCName = _valueList.Where(s => s.wKey == o.wFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault() + o.wFollowStaff);
                            //mFollow
                            _rtnList.Where(r => !string.IsNullOrEmpty(r.wPendingFollower)).ToList().ForEach(o => o.wPendingFollowerCName = _valueList.Where(s => s.wKey == o.wPendingFollower.ToString() && s.wTableName == "mFollow").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCustCurrencyCName = _valueList.Where(s => s.wKey == o.wCustCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _rtnList.ToList().ForEach(o => o.wLastSeqCapitalCurrencyCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode.ToString() && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCustomer --R#32100 轉mCustomer table到RollsMary_Operate @2017-5-24
                            //_rtnList.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookup 2017-2-6重新放到RollsMary裡面
                            _rtnList.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mLookup").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCompany
                            _rtnList.ToList().ForEach(o => {
                                string temp = _valueList.Where(s => s.wKey == o.wGameSite.ToString() && s.wTableName == "mCompany").Select(c => c.wValueFirst).FirstOrDefault();
                                o.wHaveStaff = string.IsNullOrEmpty(temp) ? (short)0 : short.Parse(temp);
                            });

                            //eSpecialIOUTran
                            _rtnList.ToList().ForEach(o => {
                                o.wSpecialIOUTranRefNoList = new List<long>();
                                o.wSpecialIOUTranRefNoList.AddRange(
                                    from g in _valueList
                                    where g.wKey == o.wRefNo && g.wTableName == "eSpecialIOUTran"
                                    select long.Parse(g.wValueFirst)
                                    );
                            });
                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetValue_GetOperateLocationGrpDtlResult> GetOperateLoacationGrpDtl(GetOperateLocationMappingRt pRt, ref string pMsg) {
            List<WS_OP.OP_GetValue_GetOperateLocationGrpDtlResult> _getOperateLoacationGrpDtlLst = new List<WS_OP.OP_GetValue_GetOperateLocationGrpDtlResult>();
            var _getOperateLocationMapping = new List<GetOperateLocationMappingResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _getOperateLocationMapping = _dc.GetOperateLocationMapping(pRt.pLoacationGrpRid).ToList();

                    if (_getOperateLocationMapping != null && _getOperateLocationMapping.Count > 0) {
                        List<WS_OP.OperateLocationMappingModel> _operateLocationMappingLst = new List<WS_OP.OperateLocationMappingModel>();
                        _getOperateLocationMapping.ForEach(r => _operateLocationMappingLst.Add(new WS_OP.OperateLocationMappingModel() { RowID = r.RowID, wLocationGrpRid = r.wLocationGrpRid, wPlaceCode = r.wPlaceCode, bSort = pRt.bSort, bPageNum = pRt.bPageNum, bPageSize = pRt.bPageSize }));

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        _getOperateLoacationGrpDtlLst = _os.OP_GetValue_GetOperateLocationGrpDtl(_operateLocationMappingLst.ToArray(), ref pMsg).ToList();
                    }

                }
                pMsg = "OK";
                return _getOperateLoacationGrpDtlLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<WS_OP.OP_GetValue_GetOperateLocationGrpLstResult> OP_GetValue_GetOperateLoacationGrpLst(WS_OP.OP_GetValue_GetOperateLocationGrpLstRt pRt, ref string pMsg) {
            var _rtnList = new List<WS_OP.OP_GetValue_GetOperateLocationGrpLstResult>();

            WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient();
            try {
                _rtnList = _dc.OP_GetValue_GetOperateLocationGrpLst(pRt, ref pMsg).ToList();
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public int OP_SetOperateLocationGrp(WS_OP.OP_SetOperateLocationGrpRt pRt, ref string pGameSiteCode, ref string pMsg) {
            int _rtn = -1;
            WS_OP.OperateSoapClient _dc = new WS_OP.OperateSoapClient();
            try {
                _rtn = _dc.OP_SetOperateLocationGrp(pRt, ref pGameSiteCode, ref pMsg);
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public int SetOperateLocationMapping(SetOperateLocationMappingRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOperateLocationMappingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetOperateLocationMapping(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtn, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtn ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetOperateGameSite(WS_OP.OP_SetOperateLocationGrpRt pRt, SetOperateLocationMappingRt pMappingRt, ref string pMsg) {
            string _gameSiteCode = string.Empty;
            int _rtn = -1;
            try {
                if (pRt.bActionType == 'I') {
                    OP_SetOperateLocationGrp(pRt, ref _gameSiteCode, ref pMsg);
                } else if (pRt.bActionType == 'U') {
                    pMsg = "OK";
                }

                if (pMsg == "OK" && pMappingRt != null && pMappingRt.pLst != null && pMappingRt.pLst.Count > 0) {
                    if (_gameSiteCode != "") {
                        pMappingRt.pLst.ForEach(r => r.wPlaceCode = _gameSiteCode);
                    }
                    SetOperateLocationMapping(pMappingRt, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }
        }

        public bool CheckOperateGameSite(CheckOperateGameSiteRt pRt, ref string pMsg) {
            bool? _rtnCode = false;

            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.CheckOperateGameSite(pRt.pGameSite, ref _rtnCode);

                    if (!_rtnCode ?? false) {
                        using (WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient()) {
                            WS_OP.OP_CheckCompanyCompNoRt _chkCompNoRt = new WS_OP.OP_CheckCompanyCompNoRt() {
                                pCode = pRt.pGameSite
                            };
                            _rtnCode = _os.OP_CheckCompanyCompNo(_chkCompNoRt, ref pMsg);
                        }
                    }
                    if (string.IsNullOrEmpty(pMsg)) {
                        pMsg = "OK";
                    }
                    return _rtnCode ?? false;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckOperateGameSite", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShiftUser_SameOperateResult> GetShiftUser_SameOperate(GetShiftUser_SameOperateRt pRt, ref string pMsg) {
            List<GetShiftUser_SameOperateResult> _rtnList = new List<GetShiftUser_SameOperateResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {

                    _rtnList = _dc.GetShiftUser_SameOperate(pRt.pOperateRefNo).ToList();

                    WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                    var _keyLst = (from o in _rtnList
                                   group o by o.wFollowBy into g
                                   select new WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult { RowID = g.Key }).ToArray();
                    WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt _getOpUsr_ByKeyListRt = new WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt() { pOpUsrKeyList = _keyLst };
                    List<WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult> _userResultList = _os.OP_GetValue_GetOpUsr_ByKeyList(_getOpUsr_ByKeyListRt, ref pMsg).ToList(); ;

                    _rtnList.ForEach(s => s.wCName = _userResultList.Where(m => m.RowID == s.wFollowBy).Select(u => u.wCName).FirstOrDefault());

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw _ex;
            }

        }

        public List<GetOperateTranSectionTempResult> GetOperateTranSectionTemp(GetOperateTranSectionTempRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranSectionTempResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranSectionTemp(pRt.pOperateTranDtlRID).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        List<string> _compStrLst = System.Text.RegularExpressions.Regex.Split(_rtnList.Select(s => s.wOperateTranCompChgLst).FirstOrDefault().ToString(), ",").ToList();
                        _rtnList.ForEach(r => r.wCompChgLst = _compStrLst.Select(long.Parse).ToList());
                    }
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

        public List<GetOperateTranSectionTempForCheckResult> GetOperateTranSectionTempForCheck(GetOperateTranSectionTempForCheckRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranSectionTempForCheckResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranSectionTempForCheck(pRt.pOperateTranDtlRID, pRt.pLastSectionNo, pRt.pStatusPlace).ToList();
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

        public long SetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustomerFilterResult>(pRt.pFilterLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustomer(pXML, pRt.pAgentCodeIn, pRt.pCName, pRt.pGroup, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowId, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustomerWithCheck(SetCustomerRt pRt, ref string pMsg) {
            int? _rtn = 0;
            long? _rtnRowID = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {

                    //1.check if exist
                    XElement pXML = null;
                    pRt.pLst = new List<GetCustomerResult>();
                    string _pXMLStr = Transform.ToXML<GetCustomerResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    long _custRid = pRt.pLst.Select(s => s.RowID).FirstOrDefault();

                    List<GetCustomerByRowIDResult> _customerLst = _dc.GetCustomerByRowID(_custRid).ToList();

                    //2.insert if not exist
                    if (_customerLst == null || _customerLst.Count() <= 0) {

                        List<GetCustomerResult> _customer = new List<GetCustomerResult>() { new GetCustomerResult() {
                            RowID = 0,
                            wCageCodeIn = pRt.pCageCodeIn,
                            wAgentCodeIn = pRt.pAgentCodeIn,
                            wCompNo= pRt.pCompNo,
                            wType=pRt.pType,
                            wCustCName=pRt.pCName,
                            wIDNo = "",
                            wStatus = 'A',
                            wGroup = pRt.pGroup,
                            wUpdBy = pRt.pUpdBy,
                            wUpdDt = pRt.pUpdDt,
                            wCustEName = "",
                            wSex = ' ',
                            wFeatureRemark="",
                            wLikeRemark="",
                            wNickName=pRt.pNickName,
                            wAddress="",
                            wOccupation="",
                            wPost="",
                            wBirthNationality="",
                            wIDType="",
                            wIDNationality="",
                            wEliteCodeIn="",
                            wIsBlackList='N'

                        } };

                        _pXMLStr = Transform.ToXML<GetCustomerResult>(_customer).InnerXml;
                        WS_OP.OP_CheckBeforeSetCustomerRt _checkCustpRt = new WS_OP.OP_CheckBeforeSetCustomerRt() {
                            pXMLStr = _pXMLStr,
                            bActionType = 'I',
                            bMainCompNo = pRt.bMainCompNo,
                            bNonceToken = pRt.bNonceToken
                        };

                        //1.update wIDNo
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_CheckBeforeSetCustomerResult> _checkCustLst = _os.OP_CheckBeforeSetCustomer(_checkCustpRt, ref pMsg).ToList();

                        if (pMsg == "OK" && _checkCustLst != null && _checkCustLst.Count > 0) {
                            _customer.ForEach(r => r.wIDNo = _checkCustLst.Select(s => s.wIDNo).FirstOrDefault());

                            //2.insert Customer
                            _pXMLStr = Transform.ToXML<GetCustomerResult>(_customer).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);

                            _dc.SetCustomer(pXML, null, null, null, 'I', pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref _rtn, ref pMsg);


                            //if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                            //    _customer.ForEach(r => r.RowID = _rtnRowID);
                            //    _pXMLStr = Transform.ToXML<GetCustomerResult>(_customer).InnerXml;
                            //    //3.after updated Customer
                            //    WS_OP.OP_SetCustomerRt _OP_SetCustomerRt = new WS_OP.OP_SetCustomerRt() {
                            //        pXMLStr = _pXMLStr,
                            //        pRtnTable = 'Y',
                            //        bActionType = 'I',
                            //        bMainCompNo = pRt.bMainCompNo,
                            //        bNonceToken = pRt.bNonceToken

                            //    };
                            //    _os.OP_SetCustomer(_OP_SetCustomerRt, ref pMsg);
                            //}


                        }


                    } else {
                        _customerLst.FirstOrDefault().wNickName = pRt.pNickName;
                        _pXMLStr = Transform.ToXML<GetCustomerByRowIDResult>(_customerLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.SetCustomer(pXML, null, null, null, 'U', pRt.bMainCompNo, pRt.bNonceToken, ref _rtnRowID, ref _rtn, ref pMsg);


                    }

                }
                if (string.IsNullOrEmpty(pMsg)) {
                    pMsg = "OK";
                }
                return _rtnRowID ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCustomerResult> GetCustomer(GetCustomerRt pRt, ref string pMsg) {
            var _rtnList = new List<GetCustomerResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomer(pRt.pAgentCodeIn, pRt.pGroup).ToList();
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

        public List<GetCustomerFilterResult> GetCustomerFilter(GetCustomerFilterRt pRt, ref string pMsg) {
            var _rtnList = new List<GetCustomerFilterResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerFilter(pRt.pCustRowID, pRt.pAgentCodeIn, pRt.pCustCName, pRt.pNickName, pRt.pStatus, pRt.pIDNo, pRt.pGroup, pRt.bPageNum, pRt.bPageSize).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {

                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mAgent
                        _keyList.AddRange((from o in _rtnList
                                           group o by o.wAgentCodeIn into g
                                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );
                        //mUsr
                        _keyList.AddRange((from o in _rtnList
                                           group o by o.wUpdBy into g
                                           select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                                    );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _rt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt() {
                            pOpTableKeyList = _keyList.ToArray()
                        };
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_SetCustomerResult> _modeLst = _os.OP_GetValue_SetCustomer(_rt, ref pMsg).ToList();
                        if (_modeLst != null && _modeLst.Count > 0) {
                            _rtnList.ForEach(g => g.wAgentCName = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueFirst).FirstOrDefault());
                            _rtnList.ForEach(g => g.wAgentCode_Display = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueSecond).FirstOrDefault());
                            _rtnList.ForEach(g => g.wAgentCode = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueThird).FirstOrDefault());
                            _rtnList.ForEach(g => g.wAgentEName = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueForth).FirstOrDefault());
                            _rtnList.ForEach(g => g.wAgentCode_Old = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueSix).FirstOrDefault());
                            _rtnList.ForEach(g => g.wAgentCode_Src = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.wAgentCodeIn).Select(s => s.wValueSeven).FirstOrDefault());

                            _rtnList.ForEach(g => g.wCName = _modeLst.Where(r => r.wTableName == "mUsr" && r.wKey == g.wUpdBy.ToString()).Select(s => s.wValueFirst).FirstOrDefault());
                        }


                    }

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

        public List<GetDocumentByRowIDResult> GetDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowIDResult> _rtnList = null;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRowID(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );


                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdByCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        }

                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.bPageSize, pRt.bPageNum).ToList();
                    if (_rtnList != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();

                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtnList
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );


                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();

                        if (pMsg == "OK") {
                            //mUsr
                            _rtnList.ToList().ForEach(o => o.wUpdByCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        }

                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {

            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void OP_SetExt_EOPTranDtlSection(string pRefNo, int? pMainCompNo, ref string pMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    List<OPDB_GetOPTranDtlSection_ByRefNoResult> _rtnList = _dc.OPDB_GetOPTranDtlSection_ByRefNo(pRefNo).ToList();
                    if (_rtnList != null && _rtnList.Count > 0) {
                        WS_OP.OperateSoapClient _opDbS = new WS_OP.OperateSoapClient();
                        WS_OP.OP_SetExt_EOPTranDtlSectionRt _rt = new WS_OP.OP_SetExt_EOPTranDtlSectionRt();
                        _rt.pLst = _rtnList.Select(s => s.CastWithPropertyNames<WS_OP.OP_SetExt_EOPTranDtlSectionResult>()).ToArray();

                        try {
                            _opDbS.OP_SetExt_EOPTranDtlSection(_rt, ref pMsg);
                            if (string.IsNullOrEmpty(pMsg)) {
                                pMsg = "OK";
                            }
                        } catch (System.Exception _ex) {
                            AcsUtils.WriteEvtLog("OperateRollsMaryNetwork", _ex);
                            CallApi_SetExt_EOPTranDtlSection(pRefNo, pMainCompNo, _opDbS.Endpoint.ListenUri.ToString());
                            pMsg = "OK";
                        }
                    } else {
                        pMsg = "OK";
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_SetExt_EOPTranDtlSection", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private void CallApi_SetExt_EOPTranDtlSection(string pRefNo, int? pMainCompNo, string wQueryStr) {
            int? __errorCode = 0;
            string __errMsg = "";
            Dictionary<string, string> _parameters = new Dictionary<string, string>()
            {
                {"spName","OP_SetExt_EOPTranDtlSection"},
                {"pRefNo",pRefNo},
                {"pMainCompNo",pMainCompNo==null?"0":pMainCompNo.ToString()}
            };
            var populatedEndPoint = CreateFormattedPostRequest(_parameters);
            using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                _dc.WriteSysRetryProcess(pMainCompNo, "OP_to_RollsMary_OP_SetExt_EOPTranDtlSection", null, string.Empty, string.Empty, wQueryStr, populatedEndPoint, string.Empty, 0, 'O', ref __errorCode, ref __errMsg);
            }
        }

        public List<GetOperateTranDtlCapitalResult> GetOperateTranDtlCapital(GetOperateTranDtlCapitalRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranDtlCapitalResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranDtlCapital(pRt.pOperateTranDtlRID, pRt.pRefNo).ToList();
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

        public List<GetOperateTranComp_ResendResult> GetOperateTranComp_Resend(GetOperateTranComp_ResendRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranComp_ResendResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranComp_Resend(pRt.pRefNo, pRt.pSeqNo, pRt.pSectionNo).ToList();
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

        public List<GetOperateCustPhotoByDocumentResult> GetOperateCustPhotoByDocument(GetOperateCustPhotoByDocumentRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCustPhotoByDocumentResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCustPhotoByDocument(pRt.pOpTranRID, pRt.pCustomerRID, pRt.bPageSize, pRt.bPageNum).ToList();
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

                        } else {
                            OpPersonIdentityModel _m = new OpPersonIdentityModel() {
                                FaceId = pFaceId,
                                name = string.Empty
                            };
                            _personIdentityList.Add(_m);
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


        public void SetOperateTranCustFace(SetOperateTranCustFaceRt pRt, ref int? pErrCode, ref string pMsg) {

            try {

                foreach (DetectFaceModel _detectFaceModel in pRt.pDetectFaceModelLst) {
                    string _errCode = string.Empty;
                    List<OpFaceModel> _faceLst = new List<OpFaceModel>();
                    GetDetectFaceRt _rt = new GetDetectFaceRt() {
                        pRefNo = pRt.pRefNo,
                        pDetectFaceModel = _detectFaceModel

                    };
                    List<OpFaceModel> _detectList = GetDetectFace(_rt, ref _errCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        if (_detectList != null && _detectList.Count > 0) {
                            List<string> _faceIdList = _detectList.Select(s => s.FaceId).ToList();
                            GetIdentifyFaceListRt _perRt = new GetIdentifyFaceListRt() { pFaceIdList = _faceIdList };
                            List<OpPersonIdentityModel> _perLst = GetIdentifyFaceList(_perRt, ref pMsg);

                            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _perLst.Count > 0) {
                                if (_perLst.Where(r => r.name == pRt.pRefNo).Count() == 0) {
                                    foreach (string _faceId in _perLst.GroupBy(g => g.FaceId).Select(s => s.Key).ToList()) {
                                        _faceLst.Add(_detectList.Where(r => r.FaceId == _faceId).FirstOrDefault());
                                    }
                                }
                                if (_faceLst.Count > 0) {
                                    SetOperateTranFaceRt _faceRt = new SetOperateTranFaceRt() { pOperateTranDtlRID = pRt.pOperateTranDtlRID ?? 0, pFaceData = _faceLst };
                                    SetOperateTranFace(_faceRt, ref pMsg);
                                }

                            }
                        }
                    }

                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerMappingByCustRIDResult> GetCustomerMappingByCustRID(GetCustomerMappingByCustRIDRt pRt, ref string pMsg) {
            List<GetCustomerMappingByCustRIDResult> _rtnList = new List<GetCustomerMappingByCustRIDResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerMappingByCustRID(pRt.pCustRID).ToList();
                    if (_rtnList != null && _rtnList.Count() > 0) {
                        List<WS_OP.OpTableCodeKeyModel> _agentKeyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mAgent
                        _agentKeyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );


                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _agentKeyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();
                        if (pMsg == "OK") {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());
                        }
                    }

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

        public List<GetCustomerMappingLstResult> GetCustomerMappingLst(GetCustomerMappingLstRt pRt, ref string pMsg) {
            List<GetCustomerMappingLstResult> _rtnList = new List<GetCustomerMappingLstResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerMappingLst(pRt.pCustRID).ToList();
                    if (_rtnList != null && _rtnList.Count() > 0) {
                        List<WS_OP.OpTableCodeKeyModel> _agentKeyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mAgent
                        _agentKeyList.AddRange(
                                   (from o in _rtnList
                                    group o by o.wAgentCodeIn into g
                                    select new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );


                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _agentKeyList.ToArray();

                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();
                        if (pMsg == "OK") {
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());

                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            _rtnList.ToList().ForEach(o => o.wMappingAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());
                        }
                    }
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


        public void SetCustomerMapping(SetCustomerMappingRt pRt, ref int? pErrCode, ref string pMsg) {

            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustomerMappingByCustRIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustomerMapping(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTableHisListResult> GetOperateTableHisList(GetOperateTableHisListRt pRt, ref string pMsg) {
            List<GetOperateTableHisListResult> _rtnList = new List<GetOperateTableHisListResult>();
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTableHisList(pRt.pOperateTranRID).ToList();

                    if (_rtnList.Count > 0) {
                        var _keyLst = (from o in _rtnList
                                       group o by o.wUpdBy into g
                                       select new WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult { RowID = g.Key }).ToArray();

                        var _getOpUsr_ByKeyListRt = new WS_OP.OP_GetValue_GetOpUsr_ByKeyListRt() { pOpUsrKeyList = _keyLst };
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_GetOpUsr_ByKeyListResult> _OpUsrLst = _os.OP_GetValue_GetOpUsr_ByKeyList(_getOpUsr_ByKeyListRt, ref pMsg).ToList();
                        if (_OpUsrLst != null && _OpUsrLst.Count > 0) {
                            _rtnList.ForEach(r => r.wUpdByCName = _OpUsrLst.Where(s => s.RowID == r.wUpdBy).Select(s => s.wCName).FirstOrDefault());
                        }
                    }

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

        public GetOperateTableHis_ByRowIDResult GetOperateTableHis_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetOperateTableHis_ByRowIDResult _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOperateTableHis_ByRowID(pRt.RowID).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetOperateTableHis(SetOperateTableHisRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOperateTableHis_ByRowIDResult>(pRt.pOperateTableHisLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetOperateTableHis(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);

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

        public List<GetFollowStaffLstResult> GetFollowStaffLst(GetFollowStaffLstRt pRt, ref string pMsg) {
            List<GetFollowStaffLstResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFollowStaffLst(pRt.pFilterStr, pRt.bSort, pRt.bPageSize, pRt.bPageNum).ToList();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //mCompany
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutySiteCode into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookUp
                            _rtn.ForEach(o => o.wDutySiteName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());

                        }
                        WS_OP.OperateSoapClient _dcWS_OP = new WS_OP.OperateSoapClient();
                        var _rtnLocationGrpLst = _dcWS_OP.OP_GetValue_GetOperateLocationGrpLst(new WS_OP.OP_GetValue_GetOperateLocationGrpLstRt() { pActive = 'Y', pType = "OPERATELOCATION", bPageNum = 1, bPageSize = 9999 }, ref pMsg).ToList();
                        if (pMsg == "OK") {
                            _rtn.ForEach(o => o.wDutyLocationName = _rtnLocationGrpLst.Where(s => s.wCode == o.wDutyLocation).Select(c => c.wTitle).FirstOrDefault());
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranFollowLstResult> GetOperateTranFollowLst(GetOperateTranFollowLstRt pRt, ref string pMsg) {
            List<GetOperateTranFollowLstResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOperateTranFollowLst(pRt.pFilterStr, pRt.bSort, pRt.bPageSize, pRt.bPageNum).ToList();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wCurHandOver into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //mCompany
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutySiteCode into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_ByTableCodeKeyListRt _valueRt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<WS_OP.OP_GetValue_OperateTranDtlResult> _valueList = _os.OP_GetValue_OperateTranDtl(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ToList().ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            _rtn.ToList().ForEach(o => o.wCurHandOverCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCompany
                            _rtn.ToList().ForEach(o => o.wDutySiteName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());

                        }
                        WS_OP.OperateSoapClient _dcWS_OP = new WS_OP.OperateSoapClient();
                        var _rtnLocationGrpLst = _dcWS_OP.OP_GetValue_GetOperateLocationGrpLst(new WS_OP.OP_GetValue_GetOperateLocationGrpLstRt() { pActive = 'Y', pType = "OPERATELOCATION", bPageNum = 1, bPageSize = 9999 }, ref pMsg).ToList();
                        if (pMsg == "OK") {
                            _rtn.ForEach(o => o.wDutyLocationName = _rtnLocationGrpLst.Where(s => s.wCode == o.wDutyLocation).Select(c => c.wTitle).FirstOrDefault());
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateLocationMappingResult> GetOperateLocationMapping(GetOperateLocationMappingRt pRt, ref string pMsg) {
            var _getOperateLocationMapping = new List<GetOperateLocationMappingResult>();
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _getOperateLocationMapping = _dc.GetOperateLocationMapping(pRt.pLoacationGrpRid).ToList();
                }
                pMsg = "OK";
                return _getOperateLocationMapping;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessOperateTranFollow(SetProcessOperateTranFollowRt pRt, ref string pMsg) {
            long _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML(pRt.pOperateTranFollowLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetProcessOperateTranFollow(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetOpFollowShift(SetOpFollowShiftRt pRt, ref string pMsg) {
            long rtn;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML(pRt.pOpFollowShiftLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    rtn = _dc.SetOpFollowShift(pXML, pRt.bMainCompNo, null, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOpFollowShiftLstResult> GetOpFollowShiftLst(GetOpFollowShiftLstRt pRt, ref string pMsg) {
            List<GetOpFollowShiftLstResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOpFollowShiftLst(pRt.pDutyLocation, pRt.pDutySiteCode, pRt.pDate, pRt.pShift, pRt.bPageNum, pRt.bPageSize, null).ToList();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //Location
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutyLocation into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key.ToString() }).ToList()
                            );

                        //Site
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutySiteCode into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wUpdByCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookUp
                            _rtn.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                            _rtn.ForEach(o => o.wDutySiteName = _valueList.Where(s => s.wKey == o.wDutySiteCode && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetOpFollowShift_ByRowIDResult GetOpFollowShift_ByRowID(GetOpFollowShift_ByRowIDRt pRt, ref string pMsg) {
            GetOpFollowShift_ByRowIDResult _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOpFollowShift_ByRowID(pRt.pRowID).FirstOrDefault();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = _rtn.wUpdBy.ToString() });
                        _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = _rtn.wDutyLocation.ToString() });
                        _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = _rtn.wDutySiteCode.ToString() });
                        WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            _rtn.wUpdByCName = _valueList.Where(s => s.wKey == _rtn.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wDutyLocationName = _valueList.Where(s => s.wKey == _rtn.wDutyLocation.ToString() && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault();
                            _rtn.wDutySiteName = _valueList.Where(s => s.wKey == _rtn.wDutySiteCode.ToString() && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault();
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAllLookUpByTypeLstResult> GetAllLookUpByTypeLst(GetAllLookUpByTypeLstRt pRt, ref string pMsg) {
            List<GetAllLookUpByTypeLstResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAllLookUpByTypeLst(pRt.pType).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOpFollowStaffLstForChooseResult> GetOpFollowStaffLstForChoose(GetOpFollowStaffLstForChooseRt pRt, ref string pMsg) {
            List<GetOpFollowStaffLstForChooseResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOpFollowStaffLstForChoose(pRt.pDutySiteCode, pRt.pDate).ToList();
                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            _rtn.ForEach(o => o.wTitle = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueSecond).FirstOrDefault());
                        }
                        if (!string.IsNullOrWhiteSpace(pRt.pSearchText)) {
                            _rtn = _rtn.Where(w => w.wFollowByCName.ToLower().IndexOf(pRt.pSearchText.ToLower()) >= 0).ToList();
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetOpStaffLocationMovement(SetOpStaffLocationMovementRt pRt, ref string pMsg) {
            long _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML(pRt.pOpStaffLocationMovementLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetOpStaffLocationMovement(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<WS_OP.OP_GetUsrListForOperateResult> GetUsrListForOperate(GetUsrListForOperateRt pRt, ref string pMsg) {
            var _rt = new List<WS_OP.OP_GetUsrListForOperateResult>();
            try {
                WS_OP.OP_GetUsrListForOperateRt _valueRt = new WS_OP.OP_GetUsrListForOperateRt();
                _valueRt.pSerachText = pRt.pSerachText;
                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                var _usrList = _os.OP_GetUsrListForOperate(_valueRt, ref pMsg).ToList();
                if (pMsg == "OK") {
                    using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML(_usrList).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        var _rtTime = _dc.GetOpFollowLastOnDutyTimeList(pXML).ToList();
                        if (_rtTime != null) {
                            _usrList.ForEach(f => {
                                f.wLastDutyDate = _rtTime.Where(w => w.RowID == f.RowID).Select(c => c.wLastDutyDate).FirstOrDefault();
                                f.wLastDutyShift = _rtTime.Where(w => w.RowID == f.RowID).Select(c => c.wLastDutyShift).FirstOrDefault();
                            });
                        }
                        _rt = _usrList.ToList();
                    }
                    pMsg = "OK";
                }
                return _rt;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessOpFollowStaff(SetProcessOpFollowStaffRt pRt, ref string pMsg) {
            long _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML(pRt.pOpFollowStaffLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetProcessOpFollowStaff(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranFollowAllMovementsByRefNoResult> GetOperateTranFollowAllMovementsByRefNo(GetOperateTranFollowAllMovementsByRefNoRt pRt, ref string pLastUpdateStr, ref string pMsg) {
            List<GetOperateTranFollowAllMovementsByRefNoResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOperateTranFollowAllMovementsByRefNo(pRt.pRefNo, ref pLastUpdateStr).ToList();
                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt _valueRt = new WS_OP.OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());

                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTableHisListByRefNoResult> GetOperateTableHisListByRefNo(GetOperateTableHisListByRefNoRt pRt, ref string pMsg) {
            List<GetOperateTableHisListByRefNoResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetOperateTableHisListByRefNo(pRt.pRefNo).ToList();
                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt _valueRt = new WS_OP.OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wUpdCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());

                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranFollowByRefNoResult> GetOperateTranFollowByRefNo(GetOperateTranFollowByRefNoRt pRt, ref string pMsg) {
            List<GetOperateTranFollowByRefNoResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pRefNoLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.GetOperateTranFollowByRefNo(pXML).ToList();
                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wFollowBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );

                        //Location
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutyLocation into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateLocation", wKey = g.Key.ToString() }).ToList()
                            );

                        //Site
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wDutySiteCode into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mLookUp_OperateSite", wKey = g.Key.ToString() }).ToList()
                            );

                        WS_OP.OP_GetValue_GetOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetOpFollowShiftLst(_valueRt, ref pMsg).ToList(); if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wFollowByCName = _valueList.Where(s => s.wKey == o.wFollowBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                            //mLookup
                            _rtn.ForEach(o => o.wDutyLocationName = _valueList.Where(s => s.wKey == o.wDutyLocation.ToString() && s.wTableName == "mLookUp_OperateLocation").Select(c => c.wValueFirst).FirstOrDefault());
                            _rtn.ForEach(o => o.wDutySiteName = _valueList.Where(s => s.wKey == o.wDutySiteCode.ToString() && s.wTableName == "mLookUp_OperateSite").Select(c => c.wValueFirst).FirstOrDefault());
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessOperateTranFollowMovement(SetProcessOperateTranFollowMovementRt pRt, ref string pMsg) {
            long _rtn = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    int? errCode = 0;
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pOpTranFollowMovementLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    XElement pXMLDtl = null;
                    _pXMLStr = Transform.ToXML(pRt.pOpTranFollowMovementDtlLst).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetProcessOperateTranFollowMovement(pXML, pXMLDtl, pRt.bMainCompNo, 0, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMOpFollowShiftLstResult> GetMOpFollowShiftLst(GetMOpFollowShiftLstRt pRt, ref string pMsg) {
            List<GetMOpFollowShiftLstResult> _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetMOpFollowShiftLst(pRt.pIsUnlimited, pRt.pStatus, pRt.bPageNum, pRt.bPageSize, null).ToList();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        //mUsr(mUsr_wAuthBy)
                        _keyList.AddRange(
                             (from o in _rtn
                              group o by o.wUpdBy into g
                              select new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                            );


                        WS_OP.OP_GetValue_GetMOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetMOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetMOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            //mUsr
                            _rtn.ForEach(o => o.wUpdByCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetMOpFollowShift_ByRowIDResult GetMOpFollowShift_ByRowID(GetMOpFollowShift_ByRowIDRt pRt, ref string pMsg) {
            GetMOpFollowShift_ByRowIDResult _rtn = null;
            int? pErrCode = 0;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetMOpFollowShift_ByRowID(pRt.pRowID).FirstOrDefault();

                    if (_rtn != null) {
                        List<WS_OP.OpTableCodeKeyModel> _keyList = new List<WS_OP.OpTableCodeKeyModel>();
                        _keyList.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mUsr", wKey = _rtn.wUpdBy.ToString() });
                        WS_OP.OP_GetValue_GetMOpFollowShiftLstRt _valueRt = new WS_OP.OP_GetValue_GetMOpFollowShiftLstRt();
                        _valueRt.pOpTableKeyList = _keyList.ToArray();
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        var _valueList = _os.OP_GetValue_GetMOpFollowShiftLst(_valueRt, ref pMsg).ToList();
                        if (_valueList != null) {
                            _rtn.wUpdByCName = _valueList.Where(s => s.wKey == _rtn.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault();
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public long SetProcessMOpFollowShift(SetProcessMOpFollowShiftRt pRt, ref string pMsg) {
            long rtn;
            try {
                using (OperateDbDataContext _dc = new OperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML(pRt.pMOpFollowShiftLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    rtn = _dc.SetProcessMOpFollowShift(pXML, pRt.bMainCompNo, null, pRt.bNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg).Select(s => s.RowID).FirstOrDefault() ?? 0;
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
