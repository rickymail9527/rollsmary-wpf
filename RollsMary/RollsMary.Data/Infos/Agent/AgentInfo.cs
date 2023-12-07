using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.GoogleTranslate;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Transactions;
using System.Web;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.Data.Infos.Agent {

    public class AgentInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string connectionString_CreditSummary = RollsMary.Data.Properties.Settings.Default.RollsMaryCreditSummaryConnectionString;
        private string RedisConnectionString = AcsUtils.GetWebConfigValue("RedisConn");



        public List<GetAgentSummary_PermitResult> GetAgentSummary_Permit(GetAgentSummary_PermitRt pRt, ref string pMsg) {
            List<GetAgentSummary_PermitResult> _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentSummary_Permit(pRt.pAgentCodeIn, pRt.pUsrRid).ToList();
                }

                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_ExistResult> GetAgentSummary_Exist(GetAgentSummaryRt pRt, ref string pMsg) {
            List<GetAgentSummary_ExistResult> _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentSummary_Exist(pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pUserLineGrp).ToList();

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _simplifiedStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.TraditionalToSimplified);

                        if (!string.IsNullOrEmpty(_simplifiedStr) && pRt.pAgentCName != _simplifiedStr) {
                            _rtn = _dc.GetAgentSummary_Exist(pRt.pAgentCode, _simplifiedStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pUserLineGrp).ToList();
                        }
                    }

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _traditionStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.SimplifiedToTraditional);

                        if (!string.IsNullOrEmpty(_traditionStr) && pRt.pAgentCName != _traditionStr) {
                            _rtn = _dc.GetAgentSummary_Exist(pRt.pAgentCode, _traditionStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pUserLineGrp).ToList();
                        }
                    }
                }

                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentSummaryResult GetAgentSummary(GetAgentSummaryRt pRt, ref string pMsg) {
            GetAgentSummaryResult _rtn = null;
            long _usrId = 0;
            long.TryParse(pRt.bUsrId, out _usrId);

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentSummary(pRt.bCageCodeIn, pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation, _usrId).FirstOrDefault();

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _simplifiedStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.TraditionalToSimplified);

                        if (!string.IsNullOrEmpty(_simplifiedStr) && pRt.pAgentCName != _simplifiedStr) {
                            _rtn = _dc.GetAgentSummary(pRt.bCageCodeIn, pRt.pAgentCode, _simplifiedStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation, _usrId).FirstOrDefault();
                        }
                    }

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _traditionStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.SimplifiedToTraditional);

                        if (!string.IsNullOrEmpty(_traditionStr) && pRt.pAgentCName != _traditionStr) {
                            _rtn = _dc.GetAgentSummary(pRt.bCageCodeIn, pRt.pAgentCode, _traditionStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation, _usrId).FirstOrDefault();
                        }
                    }
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentSummary_RollingLvResult GetAgentSummary_RollingLv(GetAgentSummary_RollingLvRt pRt, ref string pMsg) {
            GetAgentSummary_RollingLvResult _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentSummary_RollingLv(pRt.bCageCodeIn, pRt.pAgentCode, pRt.pAgentCName, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation).FirstOrDefault();

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _simplifiedStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.TraditionalToSimplified);

                        if (!string.IsNullOrEmpty(_simplifiedStr) && pRt.pAgentCName != _simplifiedStr) {
                            _rtn = _dc.GetAgentSummary_RollingLv(pRt.bCageCodeIn, pRt.pAgentCode, _simplifiedStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation).FirstOrDefault();
                        }
                    }

                    if (_rtn == null && !string.IsNullOrEmpty(pRt.pAgentCName)) {
                        string _traditionStr = ChineseConverter.Convert(pRt.pAgentCName, ChineseConversionDirection.SimplifiedToTraditional);

                        if (!string.IsNullOrEmpty(_traditionStr) && pRt.pAgentCName != _traditionStr) {
                            _rtn = _dc.GetAgentSummary_RollingLv(pRt.bCageCodeIn, pRt.pAgentCode, _traditionStr, pRt.pAgentEName, pRt.pAgentCodeIn, pRt.pLocation).FirstOrDefault();
                        }
                    }
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowGroupDetailResult> GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentFollowGroupDetailResult> _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentFollowGroupDetail(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentByAgentCodeResult GetAgentByAgentCode(GetAgentByAgentCodeRt pRt, ref string pMsg) {
            GetAgentByAgentCodeResult _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentByAgentCode(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.bMainCompNo,
                            pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).FirstOrDefault();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_AgentAuthResult> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt, ref string pMsg) {
            List<GetAgentSummary_AgentAuthResult> _rtnList = new List<GetAgentSummary_AgentAuthResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummary_AgentAuth(pRt.pAgentCodeIn, pRt.pType).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentRemarkHisForAgentSummayResult> GetAgentRemarkHistoryList(string pAgentCodeIn, long? pUserRid, int? pCompNo, string pForFunc, string pLocation, ref string pMsg) {
            List<GetAgentRemarkHisForAgentSummayResult> _rtnList = new List<GetAgentRemarkHisForAgentSummayResult>();
            string _redisKey = string.Format("GETREMARKLST_{0}_{1}_{2}_{3}_{4}", pAgentCodeIn, pUserRid, pCompNo, pForFunc, pLocation);

            if (!string.IsNullOrEmpty(RedisConnectionString)) {
                //Redis - check cache
                try {
                    using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                        IDatabase _redisDB = _redis.GetDatabase(1);
                        if (_redisDB.KeyExists(_redisKey)) {
                            _rtnList = JsonConvert.DeserializeObject<List<GetAgentRemarkHisForAgentSummayResult>>(_redisDB.StringGet(_redisKey));
                            return _rtnList;
                        }

                        _redis.Dispose();
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("REDIS", _ex);
                }
            }

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentRemarkHisForAgentSummay(pUserRid, pAgentCodeIn, pCompNo, pForFunc, pLocation).ToList();
                    pMsg = "OK";

                    if (!string.IsNullOrEmpty(RedisConnectionString)) {
                        try {
                            using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                                IDatabase _redisDB = _redis.GetDatabase(1);

                                DateTime? _minExpiryTime = _rtnList.Select(q => q.wExpireDatetime).Min();
                                TimeSpan _redisExpiryTime = new TimeSpan(1, 0, 0, 0);

                                if (_minExpiryTime != null) {
                                    _redisExpiryTime = (_minExpiryTime - Utils.Now).Value;
                                }
                                _redisDB.StringSet(_redisKey, JsonConvert.SerializeObject(_rtnList), _redisExpiryTime);

                                _redis.Dispose();
                            }
                        } catch (Exception _ex) {
                            AcsUtils.WriteEvtLog("REDIS", _ex);
                        }
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentRemarkHisForAgentSummay_MDDResult> GetAgentRemarkHisForAgentSummay_MDD(GetAgentRemarkHisForAgentSummay_MDDRt pRt, ref string pMsg) {
            List<GetAgentRemarkHisForAgentSummay_MDDResult> _rtnList = new List<GetAgentRemarkHisForAgentSummay_MDDResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentRemarkHisForAgentSummay_MDD(pRt.pUserRid, pRt.pAgentCodeIn, pRt.pConditionXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<DataContext.SUNERP.AgentContext.GetCustWinLossTranListResult> GetCustWinLossTranList(string pAgentCodeIn, string pLineGrp, DateTime? pStartDate, DateTime? pEndDate, string pPlayType, string pChipType, string pLocation, int pCompNo, string pCurrCode, DateTime? pStartDT, DateTime? pEndDT, string pSort, int pPageSize, int pPageNum, ref string pMsg, char? pWithHiddenPlay = 'N') {
            List<DataContext.SUNERP.AgentContext.GetCustWinLossTranListResult> _rtnList = new List<DataContext.SUNERP.AgentContext.GetCustWinLossTranListResult>();

            try {

                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetCustWinLossTranList(pAgentCodeIn, pLineGrp, pStartDate, pEndDate, pPlayType, pChipType, "", pLocation, pCompNo, pCurrCode, pStartDT, pEndDT, pSort, pPageSize, pPageNum, ref pMsg, pWithHiddenPlay).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetPokerCustWinLossTranListResult> GetPokerCustWinLossTranList(string pAgentCodeIn, string pLineGrp, DateTime? pStartDate, DateTime? pEndDate, string pSort, int pPageSize, int pPageNum, ref string pMsg) {
            List<GetPokerCustWinLossTranListResult> _rtnList = new List<GetPokerCustWinLossTranListResult>();

            try {

                using (AgentDataContext _dc = new AgentDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetPokerCustWinLossTranList(pAgentCodeIn, pLineGrp, pStartDate, pEndDate, pSort, pPageSize, pPageNum, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetCustWinLossTranList_MDDResult> GetCustWinLossTranList_MDD(GetCustWinLossTranList_MDDRt pRt, ref string pMsg) {
            List<GetCustWinLossTranList_MDDResult> _rtnList = new List<GetCustWinLossTranList_MDDResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustWinLossTranList_MDD(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pStartDate, pRt.pEndDate, pRt.pPlayType, pRt.pChipType, pRt.bSort, pRt.pConditionXML, pRt.bPageSize, pRt.bPageNum, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentCardInfoResult> GetAgentCardInfoList(string pAgentCodeIn, string pCardCodeIn, string pYear, string pMonth, string pSort, int pPageSize, int pPageNum, ref string pMsg) {
            List<GetAgentCardInfoResult> _rtnList = new List<GetAgentCardInfoResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCardInfo(pAgentCodeIn, pCardCodeIn, pYear, pMonth, pSort, pPageNum, pPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentCardInfo_MDDResult> GetAgentCardInfo_MDDList(GetAgentCardInfo_MDDRt pRt, ref string pMsg) {
            List<GetAgentCardInfo_MDDResult> _rtnList = new List<GetAgentCardInfo_MDDResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCardInfo_MDD(pRt.pAgentCodeIn, pRt.pXML, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        public List<GetAgentSummary_AmountByCageResult> GetAgentSummary_AmountByCage(GetAgentSummary_AmountByCageRt pRt, ref string pMsg) {
            List<GetAgentSummary_AmountByCageResult> _rtnList = new List<GetAgentSummary_AmountByCageResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummary_AmountByCage(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCurrCode).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentSummary_AllIOUTraceResult> GetAgentSummary_ALLIOUTrace(GetAgentSummary_ALLIOUTraceRt pRt, ref string pMsg) {
            List<GetAgentSummary_AllIOUTraceResult> _rtnList = new List<GetAgentSummary_AllIOUTraceResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummary_AllIOUTrace(pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pShow2ndShareIOU, pRt.pStartDateTime, pRt.pIncludeTraceType, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentSummary_AllIOUTrace_MDDResult> GetAgentSummary_AllIOUTrace_MDD(GetAgentSummary_AllIOUTrace_MDDRt pRt, ref string pMsg) {
            List<GetAgentSummary_AllIOUTrace_MDDResult> _rtnList = new List<GetAgentSummary_AllIOUTrace_MDDResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummary_AllIOUTrace_MDD(pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pShow2ndShareIOU, pRt.pStartDateTime, pRt.pIncludeTraceType, pRt.pConditionXML, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetAgentCreditTran_MDDResult> GetAgentCreditTran_MDDList(GetAgentCreditTran_MDDRt pRt, ref string pMsg) {
            List<GetAgentCreditTran_MDDResult> _rtnList = new List<GetAgentCreditTran_MDDResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCreditTran_MDD(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetSettlePeriodListResult> GetSettlePeriodList(GetSettlePeriodListRt pRt, ref string pMsg) {
            List<GetSettlePeriodListResult> _rtnList = new List<GetSettlePeriodListResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSettlePeriodList(pRt.pCompNo, pRt.pShowType).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriodList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region AgentRemark

        public List<GetAgentRemarkHisResult> GetAgentRemarkHisLst(GetAgentRemarkHisLstRt pRt, ref string pMsg) {
            List<GetAgentRemarkHisResult> _rtnList = new List<GetAgentRemarkHisResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentRemarkHis(pRt.pLineGrp, pRt.pAgentCodeIn, pRt.pLocation, pRt.pForCompNo, pRt.pCrtDept,
                    pRt.pCompNo, pRt.pImportance, pRt.pExpireDatetime, pRt.pFUpdDt, pRt.pTUpdDt, pRt.pCrtByCName, pRt.pUpdByCName, pRt.pForFunc, pRt.pStatus, pRt.pAgentStatus, pRt.pKeyWords, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = ConstantString.STR_OK;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public GetAgentRemarkHis_ByRowIDResult GetAgentRemark_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentRemarkHis_ByRowIDResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentRemarkHis_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetActionUpdateTelRequestAgent(SetActionUpdateTelRequestAgentRt pRt, ref int? pErrCode, ref string pErrMsg) {
            int _rtn = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.ActionUpdateTelRequestAgent(pRt.pGuid, pRt.pAgentCodeIn, pRt.pUpdBy, pRt.bMainCompNo, null, ref pErrCode, ref pErrMsg);
                }

                pErrMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pErrMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetAgentRemark(SetAgentRemarkRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentRemarkHis_ByRowIDResult>(pRt.pAgentRemarkData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentRemarkHis(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";

                    //Redis - check cache
                    if (!string.IsNullOrEmpty(RedisConnectionString)) {
                        try {
                            using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                                var _endpoints = _redis.GetEndPoints();
                                var _redisServer = _redis.GetServer(_endpoints.First());
                                IDatabase _redisDB = _redis.GetDatabase(1);

                                if (pRt.pAgentRemarkData.Select(q => q.wIsIncludeSubLevel).Contains('Y')) {
                                    List<GetSubAgentForRemarkResult> _subAgentList = null;
                                    using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                                        string _agentCodeIn = pRt.pAgentRemarkData.Select(q => q.wAgentCodeIn).FirstOrDefault();
                                        _subAgentList = _dc.GetSubAgentForRemark(_agentCodeIn).ToList();
                                    }
                                    foreach (string _agentCodeIn in _subAgentList.Select(q => q.AgentCodeIn).Distinct()) {
                                        foreach (RedisKey _key in _redisServer.Keys(1, string.Format("GETREMARKLST_{0}_*", _agentCodeIn))) {
                                            _redisDB.KeyDelete(_key);
                                        }
                                    }
                                }
                                else {
                                    foreach (string _agentCodeIn in pRt.pAgentRemarkData.Select(q => q.wAgentCodeIn).Distinct()) {
                                        foreach (RedisKey _key in _redisServer.Keys(1, string.Format("GETREMARKLST_{0}_*", _agentCodeIn))) {
                                            _redisDB.KeyDelete(_key);
                                        }
                                    }
                                }

                                _redis.Dispose();
                            }
                        } catch (Exception _ex) {
                            AcsUtils.WriteEvtLog("REDIS", _ex);
                        }
                    }

                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        #endregion AgentRemark

        #region AgentLst

        public GetAgentLst_ByRowIDResult GetAgentLst_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentLst_ByRowIDResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentLst_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult GetAgent_ByKey(GetAgentByKeyRt pRt, ref string pMsg) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgent_ByKey(String.IsNullOrWhiteSpace(pRt.AgentCodeIn) ? (pRt.RowID ?? -1).ToString() : pRt.AgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_ByFollowResult> GetAgent_ByFollow(GetAgent_ByFollowRt pRt, ref string pMsg) {
            List<GetAgent_ByFollowResult> _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgent_ByFollow(pRt.pAgentCodeIn, pRt.pSubsidiary, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult SetAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg, bool isSyncFromQLine = false) {
            try {
                if (pRt.bActionType == 'I') {
                    return InsertMAgent(pRt, ref pErrCode, ref pMsg);
                } else {
                    return UpdateMAgent(pRt, ref pErrCode, ref pMsg);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private string UOAppAddress() {

            //= AcsUtils.GetWebConfigValue("UOAppProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAppAddress");

            using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("UOAPP_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

        }


        private string SUNAppAddress() {

            //= AcsUtils.GetWebConfigValue("SUNAppProtocol") + "://" + AcsUtils.GetWebConfigValue("SUNAPPAddress");

            using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("SUNAPP_URL").Select(s => s.wValue).FirstOrDefault();
            }

        }

        public GetAgent_ByKeyResult InsertMAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForInsertMAgent(pRt, ref pErrCode, ref pMsg, false);
        }

        public GetAgent_ByKeyResult QLineSyncInsertMAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForInsertMAgent(pRt, ref pErrCode, ref pMsg, true);
        }

        public GetAgent_ByKeyResult ForInsertMAgent(SetAgentRt pRt, ref int? __errorCode, ref string __errMsg, bool isSyncFromQLine = false) {
            using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentLstData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                XElement pXML_UsrSMSTel = null;
                string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(pRt.pUsrSMSTelData).InnerXml;
                pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                XElement pXML_UsrSMSGroupSet = null;
                string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(pRt.pUsrSMSGroupSetData).InnerXml;
                pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                XElement pXML_TranLogDetail = null;
                if (pRt.pTranLogDetail != null) {
                    string _pXML_TranLogDetail = Transform.ToXML<GetTranLogDetailResult>(pRt.pTranLogDetail).InnerXml;
                    pXML_TranLogDetail = XElement.Parse(_pXML_TranLogDetail);
                }
                var agentCodeIn = pRt.pAgentLstData[0].wAgentCodeIn;

                var obj = _dc.SetAgentInsert("", ref __errorCode, ref __errMsg, pRt.bMainCompNo, pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet, pXML_TranLogDetail).FirstOrDefault();
                agentCodeIn = (obj == null) ? string.Empty : obj.wAgentCodeIn;

                var row = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();

                //Add Account Type Log
                pRt.pAgentAccountTypeLogData[0].wAgentCodeIn = agentCodeIn;
                //OP#12731 - 代理,玩家及股東級別                
                //SetAgentAccountTypeTranV2Lst(pRt);

                /* Cancel CRM2011 Old API 20160323
                //Sync to CRM
                if (row.wStatus == 'A') {
                    _dc.WriteApiLog(pRt.bMainCompNo ?? 0, "insertMAgent", String.Empty, String.Empty, "O", "RollsMary", String.Empty, 0, row.RowID, "O", null, "", ref __errorCode, ref __errMsg);
                }
                */

                /* Move to sp [spa].[SynRecToOtherParties] 
                //Sync To UOApp
                if (row.wType == "AGENT" || row.wType == "AUTH") {
                    Dictionary<string, string> _dict = new Dictionary<string, string>() {
                            {"acsid", row.wAgentCodeIn},
                            {"AgentType", row.wType},
                            {"AgentCode", row.wAgentCode},
                            {"CardNo", string.Empty},
                            {"AgentCName", row.wCName},
                            {"AgentEName", row.wEName},
                            {"Sex", row.wSex.ToString()},
                            {"Nationality", row.wNationality},
                            {"AccountTypeName", ""},
                            {"BirthDate", row.wBirthDate == null? "":row.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                            {"Tel", ""},
                            {"IdCardNo", row.wIDNo},
                            {"IdCardType", row.wIDType},
                            {"ActionType", "I"},
                            {"Status", row.wStatus == 'A'?"A":"D"},
                        };

                    PostDataToRESTSimple(pRt.bMainCompNo, _dc, UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", row.RowID, false);
                }


                //一熊戶口同步（R#23405,OP#4682）
                if (row.wType == "AGENT" || row.wType == "AUTH") {
                    // Nick 2017-08-16 : 只睇mAgentExt的wBindingSunAppTel, 但Mary開戶口時唔會有位可以入到, 所以pass null, 現時只有Rolipad先可以入到wBindingSunAppTel 
                    //string _tel_code = string.Empty;
                    //string _tel = string.Empty;
                    ////AGENT 會有電話, 授權人要pass null
                    //if (row.wType == "AGENT") {
                    //    //取得tel
                    //    //格式telCode : 86,853
                    //    //tel: 87654321,87654322
                    //    GetUsrSMSTel_ForMAgent(row.wAgentCodeIn, ref _tel_code, ref _tel);
                    //}

                    Dictionary<string, string> _dict = new Dictionary<string, string>() {
                            {"action", "create"},
                            {"acsid", row.wAgentCodeIn},
                            {"agent_type", row.wType},
                            {"agent_code_in", row.wAgentCodeIn},
                            {"old_agent_code", row.wAgentCode_Old},
                            {"agent_code", row.wAgentCode},
                            {"agent_cn_name", row.wCName},
                            {"agent_en_name", row.wEName},
                            {"sex", row.wSex.ToString()},
                            {"account_type_name", AgentAccountTypeLst.Options.Where(w => w.Key == row.wAccountType).Select(s => s.Title).FirstOrDefault() ?? ""},
                            {"nationality", row.wNationality},
                            {"birth_date", row.wBirthDate == null? "":row.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                            {"id_card_no", row.wIDNo},
                            {"id_card_type", row.wIDType},
                            {"action_type", "I"},
                            //{"tel_code", _tel_code},
                            //{"tel", _tel},
                            {"SMS_Language", Func.CountryCodeToLangCode(row.wWrittenLang)},
                            {"status", row.wStatus.ToString()}
                        };

                    PostDataToRESTSimple(pRt.bMainCompNo, _dc, SUNAppAddress(), _dict, "SUNAppAgent", row.RowID, false);
                }

                // Update Agent's Tel No to Auth's Tel (if Auth is Boss or Owner), GetUOAPP_Agent will get the BossorOwnerTel From mAgent Where wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER')
                if (row.wType == "AUTH" && (row.wAuthIdentity == "BOSS" || row.wAuthIdentity == "OWNER")) {
                    List<GetUOAPP_AgentResult> _uoAgentLst =
                        _dc.GetUOAPP_Agent(null, row.wAgentCode, null).ToList();

                    GetUOAPP_AgentResult _uoAgent = null;
                    if (_uoAgentLst.Any())
                        _uoAgent = _uoAgentLst.FirstOrDefault();

                    if (_uoAgent != null) {
                        //Some line dun join app
                        string _bossOrOwnerTel = _uoAgent.wBossTel;
                        string[] _excludeLine = { "V", "U", "Q" };
                        string[] _excludeViewGrp = { "JO" };
                        if (_excludeLine.Contains(_uoAgent.wLineGrp) || _excludeViewGrp.Contains(_uoAgent.wViewGrp)) _bossOrOwnerTel = string.Empty;
                        Dictionary<string, string> _dict = new Dictionary<string, string>() {
                            {"acsid", _uoAgent.wAgentCodeIn},
                            {"AgentType", _uoAgent.wType},
                            {"AgentCode", _uoAgent.wAgentCode},
                            {"CardNo", _uoAgent.wCardNo},
                            {"AgentCName", _uoAgent.wCName},
                            {"AgentEName", _uoAgent.wEName},
                            {"Sex", _uoAgent.wSex.ToString()},
                            {"Nationality", _uoAgent.wNationality},
                            {"AccountTypeName", _uoAgent.wAccountTypeName},
                            {"BirthDate", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                            {"Tel", _bossOrOwnerTel},
                            {"IdCardNo", _uoAgent.wIDNo},
                            {"IdCardType", _uoAgent.wIDType},
                            {"ActionType", "U"},
                            {"Status", _uoAgent.wStatus == 'A'?"A":"D"},
                            {"IsShareHolder", (_uoAgent.wCapitalAmt??0) > 0? "Y":"N"}
                        };

                        PostDataToRESTSimple(pRt.bMainCompNo, _dc, UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", row.RowID, false);
                    }
                }

                //@2014-6-25 Insert mAgent to Smartsoft Push API
                if (row.wType == "AGENT" || row.wType == "AUTH" || row.wType == "STORE") {
                    if (!isSyncFromQLine) {
                        //_dc.SynRecToOthLineGrp(pRt.bMainCompNo, "mAgent", row.RowID, "I",row.wLineGrp,"DEFAULT", false, ref __errorCode, ref __errMsg);

                        var model = new RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt() {
                            pCompMainNo = pRt.bMainCompNo,
                            pTableName = "mAgent",
                            pRowId = row.RowID,
                            pActionType = "I",
                            pAgentLineGrp = row.wLineGrp,
                            pSyncType = "DEFAULT",
                            pIsPostNow = false
                        };
                        _pXMLStr = Transform.ToXML<RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt>(new List<RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt>() { model }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.SetQueProcs("SYOTHGRP", pXML, ref __errorCode, ref __errMsg);
                    }
                }
                */

                if (AcsUtils.IsOutputMessageOK(__errMsg, __errorCode)) {
                    __errMsg = "OK";
                }
                return row;
            }
        }

        public GetAgent_ByKeyResult UpdateMAgent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForUpdateMAgent(pRt, ref pErrCode, ref pMsg, false);
        }

        public GetAgent_ByKeyResult QLineSyncUpdateMagent(SetAgentRt pRt, ref int? pErrCode, ref string pMsg) {
            return ForUpdateMAgent(pRt, ref pErrCode, ref pMsg, false);
        }

        public GetAgent_ByKeyResult ForUpdateMAgent(SetAgentRt pRt, ref int? __errorCode, ref string __errMsg, bool isSyncFromQLine = false) {
            using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                var currentmAgent = pRt.pAgentLstData[0];
                bool _isQLine = (currentmAgent.wLineGrp == "Q") ? true : false;
                bool _terminable = false;
                if (_isQLine) {
                    Dictionary<string, string> _parameters = new Dictionary<string, string>()
                            {
                               {"apiName","CheckAgentTerminable"},
                               {"suncityAgentCodeIn", currentmAgent.wAgentCodeIn}
                           };
                    string _response = PostDataImmediately("CaliApiURL", _parameters);
                    _terminable = (_response.Contains("true")) ? true : false;
                }

                // Check the record exist if exist can't terminate
                if (currentmAgent.wType != "AUTH" && currentmAgent.wStatus == 'T') {
                    var _anyTran = _dc.GetAgentAnyTran(currentmAgent.wAgentCodeIn, "N").FirstOrDefault();
                    //判斷Operate部分是否使用RollsMary_Operate
                    if (IsOperateNewDbFlow()) {
                        WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt _valueRt = new WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt() { pAgentCodeIn = currentmAgent.wAgentCodeIn };
                        WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                        int _valueResult = _ops.OPDB_GetValue_GetAgentAnyTran(_valueRt, ref __errMsg);
                        if (__errMsg == "OK") {
                            _anyTran.wOtherCnt = _valueResult;
                        }
                    }
                    if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt != 0 ||
                        _anyTran.wDownAgentCnt != 0 || _anyTran.wOtherCnt != 0 || (_terminable == false && _isQLine)) {
                        throw new Exception(Lang.global_msgAgentHasTran);
                    }
                }

                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentLstData).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                XElement pXML_UsrSMSTel = null;
                string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(pRt.pUsrSMSTelData).InnerXml;
                pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                XElement pXML_UsrSMSGroupSet = null;
                string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(pRt.pUsrSMSGroupSetData).InnerXml;
                pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                XElement pXML_TranLogDetail = null;
                if (pRt.pTranLogDetail != null) {
                    string _pXML_TranLogDetail = Transform.ToXML<GetTranLogDetailResult>(pRt.pTranLogDetail).InnerXml;
                    pXML_TranLogDetail = XElement.Parse(_pXML_TranLogDetail);
                }

                var agentCodeIn = pRt.pAgentLstData[0].wAgentCodeIn;
                bool _success = _dc.SetAgentUpdate("", ref __errorCode, ref __errMsg, pRt.bMainCompNo, pRt.bActionType.ToString(), pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet, pXML_TranLogDetail) >= 0;
                if (!_success) {
                    int? _ErrorLogCode = 0;
                    string _ErrorMsg = "";
                    _dc.WriteErrorLog(pRt.bMainCompNo, pRt.bMainCompNo, "MAgentUpdate", __errMsg, ref _ErrorLogCode, ref _ErrorMsg);
                    //throw new DomainException("SP No Return");
                }

                //OP#12731 - 代理,玩家及股東級別                
                //Add Account Type Log
                //if (pRt.pAgentAccountTypeLogData[0].wAccountTypeFm != pRt.pAgentAccountTypeLogData[0].wAccountTypeTo) {
                //    SetAgentAccountTypeTranV2Lst(pRt);
                //}

                /* Cancel CRM2011 Old API 20160323
                _dc.WriteApiLog(pRt.bMainCompNo, "updateMAgent", "", "", "O", "RollsMary", "", 0, currentmAgent.RowID, "O", null, "", ref __errorCode, ref __errMsg);
                */

                /* Move to sp [spa].[SynRecToOtherParties] 
                //Sync To UOApp
                if (currentmAgent.wType == "AGENT" || currentmAgent.wType == "AUTH") {
                    var _uoAgent =
                        _dc.GetUOAPP_Agent(currentmAgent.wAgentCodeIn, null, null).FirstOrDefault();
                    //var _uoAgent = ObjectContext.UOAPP_vwAgent.Where(q => q.wAgentCodeIn == currentmAgent.wAgentCodeIn).FirstOrDefault();

                    if (_uoAgent != null) {
                        Dictionary<string, string> _dict = new Dictionary<string, string>()
                        {
                            {"acsid", _uoAgent.wAgentCodeIn},
                            {"AgentType", _uoAgent.wType},
                            {"AgentCode", _uoAgent.wAgentCode},
                            {"CardNo", _uoAgent.wCardNo},
                            {"AgentCName", _uoAgent.wCName},
                            {"AgentEName", _uoAgent.wEName},
                            {"Sex", _uoAgent.wSex.ToString()},
                            {"Nationality", _uoAgent.wNationality},
                            {"AccountTypeName", _uoAgent.wAccountTypeName},
                            {"BirthDate", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                            {"Tel", _uoAgent.wBossTel},
                            {"IdCardNo", _uoAgent.wIDNo},
                            {"IdCardType", _uoAgent.wIDType},
                            {"ActionType", "U"},
                            {"Status", _uoAgent.wStatus == 'A'?"A":"D"},
                            {"IsShareHolder", (_uoAgent.wCapitalAmt??0) > 0? "Y":"N"}
                        };

                        PostDataToRESTSimple(pRt.bMainCompNo, _dc, UOAppAddress() + "CustomerData/CustomerInformation", _dict, "UOAppAgent", currentmAgent.RowID, false);

                        //一熊戶口同步（R#23405,OP#4682）
                        string _tel_code = string.Empty;
                        string _tel = string.Empty;
                        //AGENT 會有電話, 授權人要pass null
                        if (_uoAgent.wType == "AGENT") {
                            //取得tel
                            //格式telCode : 86,853
                            //tel: 87654321,87654322
                            GetUsrSMSTel_ForMAgent(_uoAgent.wAgentCodeIn, ref _tel_code, ref _tel);
                        }
                        Dictionary<string, string> _dictSUN = new Dictionary<string, string>() {
                            {"action", pRt.bActionType.ToString()=="U"?"update":"delete"},
                            {"acsid", _uoAgent.wAgentCodeIn},
                            {"agent_type", _uoAgent.wType},
                            {"agent_code_in", _uoAgent.wAgentCodeIn},
                            {"old_agent_code", _uoAgent.wAgentCode_Old},
                            {"agent_code", _uoAgent.wAgentCode},
                            {"agent_cn_name", _uoAgent.wCName},
                            {"agent_en_name", _uoAgent.wEName},
                            {"sex", _uoAgent.wSex.ToString()},
                            {"account_type_name", AgentAccountTypeLst.Options.Where(w => w.Key == _uoAgent.wAccountType).Select(s => s.Title).FirstOrDefault() ?? ""},
                            {"nationality", _uoAgent.wNationality},
                            {"birth_date", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                            {"id_card_no", _uoAgent.wIDNo},
                            {"id_card_type", _uoAgent.wIDType},
                            {"action_type", pRt.bActionType.ToString()},
                            {"tel_code", _tel_code},
                            {"tel", _tel},
                            {"SMS_Language", Func.CountryCodeToLangCode(currentmAgent.wWrittenLang)},
                            {"status", _uoAgent.wStatus.ToString()}
                        };

                        PostDataToRESTSimple(pRt.bMainCompNo, _dc, SUNAppAddress(), _dictSUN, "SUNAppAgent", _uoAgent.RowID, false);

                    }
                    //this.ObjectContext.SaveChanges();
                }

                //@2014-6-25 Update mAgent Sync to other Rolling System
                if ((currentmAgent.wType == "AGENT" || currentmAgent.wType == "AUTH" || currentmAgent.wType == "STORE") && (_success)) {
                    if (!isSyncFromQLine) {
                        //_dc.SynRecToOthLineGrp(pRt.bMainCompNo, "mAgent", currentmAgent.RowID, "U", currentmAgent.wLineGrp, "AGENTONLY", false, ref __errorCode, ref __errMsg);
                        var model = new RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt() {
                            pCompMainNo = pRt.bMainCompNo,
                            pTableName = "mAgent",
                            pRowId = currentmAgent.RowID,
                            pActionType = "U",
                            pAgentLineGrp = currentmAgent.wLineGrp,
                            pSyncType = "AGENTONLY",
                            pIsPostNow = false
                        };
                        _pXMLStr = Transform.ToXML<RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt>(new List<RollsMary.Data.RequestModels.Global.SynRecToOthLineGrpRt>() { model }).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.SetQueProcs("SYOTHGRP", pXML, ref __errorCode, ref __errMsg);
                    }
                }
                */

                //Process_TranLog("mAgent", RecOperate.Upd, currentmAgent);

                if (__errorCode == 0) {
                    __errMsg = "OK";
                }
                var row = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();

                return row;
            }
        }

        public string PostDataImmediately(string pEndPointKey, Dictionary<string, string> pParameters) {
            string _endPoint = AcsUtils.GetWebConfigValue(pEndPointKey);
            string _responseStr = string.Empty;
            var populatedEndPoint = CreateFormattedPostRequest(pParameters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;

            try {
                HttpWebRequest _request = CreateWebRequest(_endPoint, bytes.Length);
                _request.Timeout = _timeout;
                if (_endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    _request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = _request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            return _responseStr;
        }

        public string PostDataToRESTSimple(int? pCompMainNo, AgentDataContext _dc, string endPoint, Dictionary<string, string> paramters, string pApiName = "", Int64? pReferRID = null, bool? pIsNow = true
            , DateTime? pActionDt = null, string pApiLogType = "") {
            //SKIP API TO VLine first
            if (pApiName.StartsWith("v")) return "";

            string _responseStr = string.Empty;
            var populatedEndPoint = CreateFormattedPostRequest(paramters);
            byte[] bytes = Encoding.UTF8.GetBytes(populatedEndPoint);
            int _timeout = 5000;
            string _isLive = "";

            int.TryParse(AcsUtils.GetWebConfigValue("smsTimeOut"), out _timeout);
            _isLive = AcsUtils.GetWebConfigValue("IsLive");

            if ((pIsNow ?? false) && _isLive == "Y") {
                try {
                    HttpWebRequest _request = CreateWebRequest(endPoint, bytes.Length);
                    _request.Timeout = _timeout;
                    if (endPoint.StartsWith("https")) {
                        ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                        ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                        _request.ProtocolVersion = HttpVersion.Version10;
                    }
                    using (var requestStream = _request.GetRequestStream()) {
                        requestStream.Write(bytes, 0, bytes.Length);
                    }

                    HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();
                    _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
                } catch (Exception ex) {
                    _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
                }
            }
            int? __errorCode = 0;
            string __errMsg = "";
            _dc.WriteApiLog(pCompMainNo, pApiName, endPoint, populatedEndPoint.ToString(), "O", "RollsMary", String.Empty, 0, pReferRID, ((pIsNow ?? false) || _isLive != "Y") ? "C" : "O", pActionDt, pApiLogType, ref __errorCode, ref __errMsg);
            return _responseStr;
        }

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

        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        #endregion AgentLst

        #region "Customer"

        public List<GetCustomerLstResult> GetCustomerLst(GetCustomerLstRt pRt, ref string pMsg) {
            List<GetCustomerLstResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerLst(pRt.pRowID, pRt.pAgentCodeIn, pRt.pCustCName, pRt.pStatus, pRt.pIDNo, pRt.pGroup, pRt.bSort, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerFilterResult> GetCustomerFilter(GetCustomerLstRt pRt, ref string pMsg) {
            List<GetCustomerFilterResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerFilter(pRt.pAgentCodeIn, pRt.pCustCName, pRt.pStatus, pRt.pIDNo, pRt.pGroup, pRt.bUserLineGrp, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustomer_ByRowIDResult GetCustomer_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustomer_ByRowIDResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustomer_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowIDResult>(pRt.pCustomerData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustomer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);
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

        public List<GetCustomerAgentCodeInResult> GetCustomerAgentCodeIn(GetCustomerAgentCodeInRt pRt, ref string pMsg) {
            List<GetCustomerAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerAgentCodeIn(pRt.pAgentCodeIn, pRt.pCustCName, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerAgentCodeIn_MDDResult> GetCustomerAgentCodeIn_MDD(GetCustomerAgentCodeIn_MDDRt pRt, ref string pMsg) {
            List<GetCustomerAgentCodeIn_MDDResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerAgentCodeIn_MDD(pRt.pAgentCodeIn, pRt.pConditionXML, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public int SetCustomerMerger(SetCustomerMergerRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _rtn = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetCustomerMerger(pRt.pSourceID, pRt.pTargetID, pRt.pMasterID, pRt.pCustCName, pRt.pUpdBy, ref _rtn);
                }
                pMsg = _rtn != 0 ? "OK" : "";
                return _rtn ?? 0;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt, ref string pMsg) {
            int _rtn = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChkDuplicateCustomer(pRt.pAgentCodeIn, pRt.pCustCName, pRt.pStatus, pRt.pTelbCustomerID).FirstOrDefault().RecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetCheckAllCustomer(GetCheckAllCustomerRt pRt, ref string pMsg) {
            int _rtn = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCheckAllCustomer(pRt.pAgentCodeIn, pRt.pCustCName).FirstOrDefault().RecordCount ?? 0;
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomer_UserControlResult> GetCustomer_UserControl(GetCustomerUC_AgentRt pRt, ref string pMsg) {
            List<GetCustomer_UserControlResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetCustomer_UserControl(pRt.pAgentCodeIn, pRt.pGroup, pRt.pRollTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("AgentInfo.GetCustomer_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int GetAgentRoveCntByAgentCodeIn(GetAgentRoveCntByAgentCodeInRt pRt, ref string pMsg) {
            int? _rtn = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetAgentRoveCntByAgentCodeIn(pRt.pAgentCodeIn, ref _rtn);
                }
                pMsg = "OK";
                return _rtn ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion "Customer"

        #region AgentRove

        public List<GetAgentRoveListResult> GetAgentRoveList(GetAgentRoveListRt pRt, ref string pMsg) {
            List<GetAgentRoveListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentRoveList(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pTel, pRt.pCName, pRt.pCompNo, pRt.pCageCodeIn, pRt.pStatus,
                        pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate, pRt.pEndBirthDate, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentRove_ByRowIDResult GetAgentRove_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetAgentRove_ByRowIDResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentRove_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetAgentRove(SetAgentRoveRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentRove_ByRowIDResult>(pRt.pAgentRoveData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentRove(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion AgentRove

        #region RoveTran

        /// <summary>
        /// outdated
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetRoveTranListResult> GetRoveTranList(GetRoveTranListRt pRt, ref string pMsg) {
            List<GetRoveTranListResult> _rtnList = new List<GetRoveTranListResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //_rtnList = _dc.GetRoveTranList(pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo, pRt.pCompNo,
                    //    pRt.pCustName, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        /// outdated
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRoveTran_ByRowIDResult GetRoveTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetRoveTran_ByRowIDResult _rtn = new GetRoveTran_ByRowIDResult();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //_rtn = _dc.GetRoveTran_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetRoveTran(SetRoveTranRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRoveListResult>(pRt.pRoveTranData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetRoveTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pUpdBy, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion RoveTran

        public List<GetNewAgentCodeListResult> GetNewAgentCodeList(GetNewAgentCodeListRt pRt, ref string pMsg) {
            List<GetNewAgentCodeListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetNewAgentCodeList(pRt.pAgentCode, pRt.pFromNum, pRt.pToNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentListResult> GetAgentList(GetAgentListRt pRt, ref string pMsg) {
            List<GetAgentListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //List<GetAgentListRt> _list = new List<GetAgentListRt>();
                    //_list.Add(pRt);
                    //string _pXMLStr = Transform.ToXML<GetAgentListRt>(_list).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetAgentList(pRt.pAgentCodeIn, pRt.pShowLevel, pRt.pStype, pRt.pAgentCode, pRt.pTel, pRt.pCName, pRt.pNickName,
                    pRt.bUserLineGrp, pRt.pType, pRt.pAgentType, pRt.pStatus, pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate,
                    pRt.pEndBirthDate, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIDNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    if (!string.IsNullOrEmpty(pRt.pCName)) {
                        string _simplifiedStr = ChineseConverter.Convert(pRt.pCName, ChineseConversionDirection.TraditionalToSimplified);

                        if (string.IsNullOrEmpty(_simplifiedStr) && _simplifiedStr != pRt.pCName)
                            _rtnList.AddRange(_dc.GetAgentList(pRt.pAgentCodeIn, pRt.pShowLevel, pRt.pStype, pRt.pAgentCode, pRt.pTel, _simplifiedStr, pRt.pNickName,
                                        pRt.bUserLineGrp, pRt.pType, pRt.pAgentType, pRt.pStatus, pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate,
                                        pRt.pEndBirthDate, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIDNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList());

                        string _traditionalStr = ChineseConverter.Convert(pRt.pCName, ChineseConversionDirection.SimplifiedToTraditional);

                        if (string.IsNullOrEmpty(_traditionalStr) && _traditionalStr != pRt.pCName)
                            _rtnList.AddRange(_dc.GetAgentList(pRt.pAgentCodeIn, pRt.pShowLevel, pRt.pStype, pRt.pAgentCode, pRt.pTel, _traditionalStr, pRt.pNickName,
                                        pRt.bUserLineGrp, pRt.pType, pRt.pAgentType, pRt.pStatus, pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate,
                                        pRt.pEndBirthDate, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIDNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList());
                    }

                    if (!string.IsNullOrEmpty(pRt.pNickName)) {
                        string _simplifiedStr = ChineseConverter.Convert(pRt.pNickName, ChineseConversionDirection.TraditionalToSimplified);

                        if (_simplifiedStr != pRt.pNickName)
                            _rtnList.AddRange(_dc.GetAgentList(pRt.pAgentCodeIn, pRt.pShowLevel, pRt.pStype, pRt.pAgentCode, pRt.pTel, pRt.pCName, _simplifiedStr,
                                    pRt.bUserLineGrp, pRt.pType, pRt.pAgentType, pRt.pStatus, pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate,
                                    pRt.pEndBirthDate, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIDNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList());

                        string _traditionalStr = ChineseConverter.Convert(pRt.pNickName, ChineseConversionDirection.SimplifiedToTraditional);

                        if (_traditionalStr != pRt.pNickName)
                            _rtnList.AddRange(_dc.GetAgentList(pRt.pAgentCodeIn, pRt.pShowLevel, pRt.pStype, pRt.pAgentCode, pRt.pTel, pRt.pCName, _traditionalStr,
                                        pRt.bUserLineGrp, pRt.pType, pRt.pAgentType, pRt.pStatus, pRt.pBeginCreateDate, pRt.pEndCreateDate, pRt.pBeginBirthDate,
                                        pRt.pEndBirthDate, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIDNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList());
                    }

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentAnyTranResult GetAgentAnyTran(string pAgentCodeIn, string pIsBalanceMode, bool pIsOperateNewDbFlow, ref string pMsg) {
            GetAgentAnyTranResult _rtn = new GetAgentAnyTranResult();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentAnyTran(pAgentCodeIn, pIsBalanceMode).FirstOrDefault();
                    if (pIsOperateNewDbFlow) {
                        WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt _valueRt = new WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt();
                        WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                        int _valueResult = _ops.OPDB_GetValue_GetAgentAnyTran(_valueRt, ref pMsg);
                        if (pMsg == "OK") {
                            _rtn.wOtherCnt = _valueResult;
                        }
                    }
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentLangResult> GetAgentLang(ref string pMsg) {
            List<GetAgentLangResult> _rtn = new List<GetAgentLangResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentLang().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSameCodeResult> GetAgentSameCode(string agentCode, string agentCodeOld, ref string pMsg) {
            List<GetAgentSameCodeResult> _rtn = new List<GetAgentSameCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentSameCode(agentCode, agentCodeOld).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentExistsResult> GetAgentExists(GetAgentExistsRt pRt, ref string pMsg) {
            List<GetAgentExistsResult> _rtn = new List<GetAgentExistsResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentExists(pRt.pType, pRt.pValue, pRt.pRowId, pRt.bSort, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetEliteCustInfoResult> GetEliteCustInfo(GetEliteCustInfoRt pRt, ref string pMsg) {
            List<GetEliteCustInfoResult> _rtn = new List<GetEliteCustInfoResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetEliteCustInfo(pRt.pEliteCodeIn, pRt.pCardNum, pRt.pCName, pRt.pEName, pRt.pID, pRt.pPhone, ref pMsg).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        #region AgentSummary Credit

        public List<GetAgentSummary_UpLvInfoResult> GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt, ref string pMsg) {
            List<GetAgentSummary_UpLvInfoResult> _rtn = new List<GetAgentSummary_UpLvInfoResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentSummary_UpLvInfo(pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pShow2ndShareIOU).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSummaryCredit_UpLvlResult> GetAgentSummaryCredit_UpLvl(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvlResult> _rtn = new List<GetAgentSummaryCredit_UpLvlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSummaryCredit_UpLvl_DtlResult> GetAgentSummaryCredit_UpLvl_Dtl(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_DtlResult> _rtn = new List<GetAgentSummaryCredit_UpLvl_DtlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl_Dtl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> GetAgentSummaryCredit_UpLvl_AgentLevel(GetAgentSummary_CreditRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> _rtn = new List<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentSummaryCredit_UpLvl_AgentLevel(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetMonthlyInterestResult> GetMonthlyInterest(GetMonthlyInterestRt pRt, ref string pMsg) {
            List<GetMonthlyInterestResult> _rtn = new List<GetMonthlyInterestResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetMonthlyInterest(pRt.pAgentCodeIn, pRt.pStatus).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentCapitalResult> GetAgentCapital(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCapitalResult> _rtn = new List<GetAgentCapitalResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCapital(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentCredit_AgentSummaryResult> GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentSummaryResult> _rtn = new List<GetAgentCredit_AgentSummaryResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCredit_AgentSummary(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetCapitalTranDtlResult> GetCapitalTranDtl(GetCapitalTranDtlRt pRt, ref string pMsg) {
            List<GetCapitalTranDtlResult> _rtn = new List<GetCapitalTranDtlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetCapitalTranDtl(pRt.pAgentCodeIn, pRt.pType, pRt.pStatus).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        #endregion AgentSummary Credit

        #region "AgentSummary_CompAll 集團概況"

        public List<GetAgentSummary_AmountByCurrCodeResult> GetAgentSummary_AmountByCurrCode(GetAgentSummary_AmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_AmountByCurrCodeResult> _rtnList = new List<GetAgentSummary_AmountByCurrCodeResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_CreditSummary)) {
                    _dc.CommandTimeout = 300;

                    _rtnList = _dc.GetAgentSummary_AmountByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pWithHiddenPlay).ToList();
                }
                pMsg = "OK";

                //Redis - save the result set
                //try {
                //    ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString);
                //    IDatabase _redisDB = _redis.GetDatabase();
                //    string _redisKey = string.Format("SUMMARY_{0}_{1}_{2}_{3}_{4}_{5}_{6}_{7}", pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn);
                //    _redisDB.StringSet(_redisKey, JsonConvert.SerializeObject(_rtnList));
                //} catch (Exception _ex) {
                //    AcsUtils.WriteEvtLog("REDIS", _ex);
                //}

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeResult> GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeResult> _rtnList = new List<GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_MDBossResult> GetAgentSummary_MDBoss(GetAgentSummary_MDBossRt pRt, ref string pMsg) {
            List<GetAgentSummary_MDBossResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_MDBoss(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 存卡, 存單用返 spq.GetChipTran
        /// </summary>
        public List<GetChipTranResult> GetChipTran(GetChipTranRt pRt, ref string pMsg) {
            List<GetChipTranResult> _rtnList = new List<GetChipTranResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTran(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.bUserLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pDepositor, pRt.pIsInternal, pRt.pIsIncForeignGrp, pRt.pIsShowBPlay_B, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pIsSysTran).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_ChipTran_DtlResult> GetAgentSummary_ChipTran_Dtl(GetAgentSummary_ChipTran_DtlRt pRt, ref string pMsg) {
            List<GetAgentSummary_ChipTran_DtlResult> _rtnList = new List<GetAgentSummary_ChipTran_DtlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_ChipTran_Dtl(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.bUserLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pIsInternal, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pIsSysTran).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenalty_Grp_AgentResult> GetIOUPenalty_Grp_Agent(GetIOUPenalty_Grp_AgentRt pRt, ref string pMsg) {
            List<GetIOUPenalty_Grp_AgentResult> _rtnList = new List<GetIOUPenalty_Grp_AgentResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUPenalty_Grp_Agent(pRt.pAgentCodeIn, pRt.pIOURid, pRt.pPenaltyRID, pRt.pOutStandOnly, pRt.pMtype, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenalty_Grp_AgentTypeResult> GetIOUPenalty_Grp_AgentType(GetIOUPenalty_Grp_AgentTypeRt pRt, ref string pMsg) {
            List<GetIOUPenalty_Grp_AgentTypeResult> _rtnList = new List<GetIOUPenalty_Grp_AgentTypeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUPenalty_Grp_AgentType(pRt.pAgentCodeIn, pRt.pIOURid, pRt.pPenaltyRID, pRt.pOutStandOnly, pRt.pMtype, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUPenalty_ByMTypeResult> GetIOUPenalty_ByMType(GetIOUPenalty_ByMTypeRt pRt, ref string pMsg) {
            List<GetIOUPenalty_ByMTypeResult> _rtnList = new List<GetIOUPenalty_ByMTypeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetIOUPenalty_ByMType(pRt.pAgentCodeIn, pRt.pIOURid, pRt.pPenaltyRID, pRt.pOutStandOnly, pRt.pMtype, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// 消費 spq.GetExpTranByAgentCage
        /// </summary>
        public List<GetExpTranByAgentCageResult> GetExpTranByAgentCage(GetExpTranByAgentCageRt pRt, ref string pMsg) {
            List<GetExpTranByAgentCageResult> _rtnList = new List<GetExpTranByAgentCageResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetExpTranByAgentCage(pRt.pAgentCodeIn, pRt.pCageCodeIn, pRt.pCardCodeIn, pRt.pExpGroup,
                        pRt.pExpType, pRt.pYearMth, pRt.pLineGrp, pRt.pExcludePrePayCard, pRt.pLocationGrp).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetExpTranSummaryByAgentCageResult> GetExpTranSummaryByAgentCage(GetExpTranSummaryByAgentCageRt pRt, ref string pMsg) {
            List<GetExpTranSummaryByAgentCageResult> _rtnList = new List<GetExpTranSummaryByAgentCageResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetExpTranSummaryByAgentCage(pRt.pAgentCodeIn, pRt.pCageCodeIn, pRt.pCardCodeIn, pRt.pExpGroup,
                        pRt.pExpType, pRt.pYearMth, pRt.pLineGrp, pRt.pExcludePrePayCard, pRt.pLocationGrp).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetExpTran_DtlResult> GetExpTran_Dtl(GetExpTran_DtlRt pRt, ref string pMsg) {
            List<GetExpTran_DtlResult> _rtnList = new List<GetExpTran_DtlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetExpTran_Dtl(pRt.pAgentCodeIn, pRt.pCageCodeIn, pRt.pCardCodeIn, pRt.pExpGroup,
                        pRt.pExpType, pRt.pYearMth, pRt.pLineGrp, pRt.pExcludePrePayCard, pRt.pLocationGrp, pRt.pCompNo, pRt.pCurCode, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// 凍結存卡: GetCapitalTran_Store, wType = 'H'
        /// </summary>

        public List<GetCapitalTran_StoreResult> GetCapitalTran_Store(GetCapitalTran_StoreRt pRt, ref string pMsg) {
            List<GetCapitalTran_StoreResult> _rtnList = new List<GetCapitalTran_StoreResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTran_Store(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pType, pRt.pStatus,
                       pRt.pTranType, pRt.pRefNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode,
                         pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate, pRt.pShowStoreOutstanding, pRt.pDayIssueInterest, pRt.pIOUType, string.Empty, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_CapitalTran_DtlResult> GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt, ref string pMsg) {
            List<GetAgentSummary_CapitalTran_DtlResult> _rtnList = new List<GetAgentSummary_CapitalTran_DtlResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_CapitalTran_Dtl(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pType, pRt.pStatus,
                       pRt.pTranType, pRt.pRefNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode,
                         pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate, pRt.pShowStoreOutstanding, pRt.pDayIssueInterest, pRt.pIOUType, pRt.pIsInternal, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// 借貸:GetAgentSummary_IOUStatusDtl2
        /// </summary>
        public List<GetAgentSummary_IOUStatusDtl2Result> GetAgentSummary_IOUStatusDtl2(GetAgentSummary_IOUStatusDtl2Rt pRt, ref string pMsg) {
            List<GetAgentSummary_IOUStatusDtl2Result> _rtnList = new List<GetAgentSummary_IOUStatusDtl2Result>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_IOUStatusDtl2(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCageCodeIn, pRt.pTranType, pRt.pWithDownLv, pRt.pIsExpire,
                        pRt.pShow2ndShareIOU, pRt.pIsSHRMode, pRt.pIOUType, pRt.pLocation, pRt.pYear, pRt.pMonth).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// 轉碼: GetRollChkSum_ByCurrCode
        /// </summary>
        public List<GetRollChkSum_ByCurrCodeResult> GetRollChkSum_ByCurrCode(GetRollChkSum_ByCurrCodeRt pRt, ref string pMsg) {
            List<GetRollChkSum_ByCurrCodeResult> _rtnList = new List<GetRollChkSum_ByCurrCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetRollChkSum_ByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pLocation, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.pWithHiddenPlay, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollChkSum_ByCurrCode_InstantResult> GetRollChkSum_ByCurrCode_Instant(GetRollChkSum_ByCurrCode_InstantRt pRt, ref string pMsg) {
            List<GetRollChkSum_ByCurrCode_InstantResult> _rtnList = new List<GetRollChkSum_ByCurrCode_InstantResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetRollChkSum_ByCurrCode_Instant(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pLocation, pRt.pCurrCode, pRt.pCompNo, pRt.pCageCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion "AgentSummary_CompAll 集團概況"

        public List<GetBFExpenseResult> GetBFExpense(GetBFExpenseRt pRt, ref string pMsg) {
            List<GetBFExpenseResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBFExpense(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pItemGrp, pRt.pExcludeCurMthEnd_InstSettle, pRt.pIsSHRMode,
                                                pRt.pLocation, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBFExpenseWithCurrCodeResult> GetBFExpenseWithCurrCode(GetBFExpenseWithCurrCodeRt pRt, ref string pMsg) {
            List<GetBFExpenseWithCurrCodeResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBFExpenseWithCurrCode(pRt.pCompNo, pRt.pCageCodeIn, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pItemGrp, pRt.pExcludeCurMthEnd_InstSettle, pRt.pIsSHRMode,
                                                pRt.pLocationGrp, pRt.pCurrCode, pRt.pDrinkGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpenseDtl_BFResult> GetExpenseDtl_BF(GetExpenseDtl_BFRt pRt, ref string pMsg) {
            List<GetExpenseDtl_BFResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseDtl_BF(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pPointType, pRt.pItemGrp, pRt.pExpGroup, pRt.pDrinkGrp, pRt.pCurrCode, pRt.pLocationGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpenseDtl_EXPResult> GetExpenseDtl_EXP(GetExpenseDtl_EXPRt pRt, ref string pMsg) {
            List<GetExpenseDtl_EXPResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseDtl_EXP(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pExpGroup, pRt.pDrinkGrp, pRt.pCurrCode, pRt.pLocationGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpenseDtl_CurrMTHResult> GetExpenseDtl_CurrMTH(GetExpenseDtl_CurrMTHRt pRt, ref string pMsg) {
            List<GetExpenseDtl_CurrMTHResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseDtl_CurrMTH(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pIsTelbRolling, pRt.pDrinkGrp, pRt.pCurrCode, pRt.pLocationGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRoveSameCodeResult> GetAgentRoveSameCode(string agentCodeOld, ref string pMsg) {
            List<GetAgentRoveSameCodeResult> _rtn = new List<GetAgentRoveSameCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentRoveSameCode(agentCodeOld).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        #region AgentSummary RollingAmt

        public List<GetAgentSummary_RollingAmtResult> GetAgentSummary_RollingAmt(GetAgentSummary_RollingAmtRt pRt, ref string pMsg) {
            List<GetAgentSummary_RollingAmtResult> _rtnList = new List<GetAgentSummary_RollingAmtResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummary_RollingAmt(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pLocationGrp, pRt.pPlayMethod, pRt.pShowSubLevel, pRt.pIncludeProgramRolling, pRt.pWithHiddenPlay).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_RollingAmt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_RollingAmtDtlResult> GetAgentSummary_RollingAmtDtl(GetAgentSummary_RollingAmtDtlRt pRt, ref string pMsg) {
            List<GetAgentSummary_RollingAmtDtlResult> _rtnList = new List<GetAgentSummary_RollingAmtDtlResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_RollingAmtDtl(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pLocationGrp, pRt.pCurrCode, pRt.pChipCode, pRt.pShowType).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_RollingAmtDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion AgentSummary RollingAmt

        #region User SMS

        public List<GetUsrSMSGroupSetResult> GetUsrSMSGroupSet(GetUsrSMSRt pRt, ref string pMsg) {
            List<GetUsrSMSGroupSetResult> _rtnList = new List<GetUsrSMSGroupSetResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrSMSGroupSet(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrSMSGroupSet", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUsrSMSTel_ByAgentCodeInResult> GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByAgentCodeInResult> _rtnList = new List<GetUsrSMSTel_ByAgentCodeInResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrSMSTel_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByAgentCodeInResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUsrSMSTel_ByUserResult> GetUsrSMSTel_ByUser(GetUsrSMSRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByUserResult> _rtnList = new List<GetUsrSMSTel_ByUserResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrSMSTel_ByUser(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByUser", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion User SMS

        public List<GetDocumentByRefRidResult> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            List<GetDocumentByRefRidResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid(pRt.pRefRID, pRt.pCategory, "O").ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetDocumentByRefRid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetDocumentResult> SetDocument(SetDocument_AgentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            List<SetDocumentWithThumbnailResult> _rtnLst2 = null;
            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();

            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    if (pRt.pDocumentModel.FirstOrDefault().wSizeType == '\0') { pRt.pDocumentModel.FirstOrDefault().wSizeType = 'O'; }
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    //if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pRt.bActionType == 'I' && pRt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                    if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt) && pRt.bActionType == 'I' && pRt.pDocumentModel.All(m => m.wSizeType == 'O')) {
                        _rtnLst2 = _dc.SetDocumentWithThumbnail(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pByteFile, Utils.ResampleJPG(pRt.pByteFile, 750), Utils.ResampleJPG(pRt.pByteFile, 75), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                        if (_rtnLst2 != null && _rtnLst2.Count > 0)
                            _rtnLst = _rtnLst2.Select(s => s.CastWithPropertyNames<SetDocumentResult>()).ToList();

                    } else {
                        _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDocumentResult> SetDocumentWithThumbnail_Resize(GetDocumentByIdResult DocResult, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            List<SetDocumentWithThumbnail_ResizeResult> _rtnLst2 = null;
            var _orgImg = DocResult.CastWithPropertyNames<GetDocumentResult>();
            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
            photoLst.Add(_orgImg);
            SetDocument_AgentRt pRt = new SetDocument_AgentRt() {
                //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                bActionType = 'U',
                pDocumentModel = photoLst,
                pByteFile = DocResult.wFileData.ToArray(),
                bMainCompNo = 99
            };

            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();

            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    if (pRt.pDocumentModel.FirstOrDefault().wSizeType == '\0') { pRt.pDocumentModel.FirstOrDefault().wSizeType = 'O'; }
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    //if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pRt.bActionType == 'I' && pRt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                    if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper())) {
                        _rtnLst2 = _dc.SetDocumentWithThumbnail_Resize(pXML, pRt.bActionType, pRt.bMainCompNo, Utils.ResampleJPG(pRt.pByteFile, 750), Utils.ResampleJPG(pRt.pByteFile, 30), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                        if (_rtnLst2 != null && _rtnLst2.Count > 0)
                            _rtnLst = _rtnLst2.Select(s => s.CastWithPropertyNames<SetDocumentResult>()).ToList();
                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDocumentResult> SetDocumentWithAgentContract(SetDocumentWithAgentContractRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            try {
                var option = new TransactionOptions {
                    IsolationLevel = System.Transactions.IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(20)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {

                        using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null) {
                                List<SetAgentContractResult> _AgentContractRtn = new List<SetAgentContractResult>();
                                List<GetAgentContractResult> _contractLst = new List<GetAgentContractResult>();
                                GetAgentContractResult _rs = new GetAgentContractResult();

                                if (pRt.bActionType == 'D') {
                                    //List<GetAgentContractLstResult> _agRtnList = _dc.GetAgentContractLst(pRt.pDocumentModel.FirstOrDefault().wRefRID.ToString(), 'A', "zh-TW", 1, 1000).ToList();
                                    //GetAgentContractLstResult _rec = _agRtnList.Where(x => x.wDocumentRid == _rtnLst.FirstOrDefault().RowID).FirstOrDefault();

                                    _rs.RowID = pRt.pAgentContractModel.FirstOrDefault().RowID;
                                    _rs.wDocumentRid = pRt.pAgentContractModel.FirstOrDefault().wDocumentRid;
                                    _rs.wStatus = pRt.pAgentContractModel.FirstOrDefault().wStatus;
                                } else {
                                    _rs.wContractType = pRt.pDocumentModel.FirstOrDefault().wType;
                                    _rs.wAgentCodeIn = pRt.pDocumentModel.FirstOrDefault().wRefRID.ToString();
                                    _rs.wDocumentRid = (long)_rtnLst.FirstOrDefault().RowID;
                                    _rs.wStatus = pRt.pDocumentModel.FirstOrDefault().wStatus;
                                }
                                _rs.RecordState = pRt.bActionType.ToString();
                                _rs.wCrtBy = (long)pRt.pDocumentModel.FirstOrDefault().wUpdBy;
                                _rs.wCrtDt = (DateTime)pRt.pDocumentModel.FirstOrDefault().wUpdDt;
                                _rs.wUpdBy = _rs.wCrtBy;
                                _rs.wUpdDt = _rs.wCrtDt;
                                _contractLst.Add(_rs);

                                pXML = null;
                                _pXMLStr = Transform.ToXML(_contractLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _AgentContractRtn = _dc.SetAgentContract(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                            }
                        }
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }

                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //#region "Sms"
        //public List<string> SetSMSAgentWelcome(SetSMSAgentWelcomeRt pRt, ref string pMsg) {
        //    List<string> _rtnList = new List<string>();

        //    try {
        //        using (SMSEngineCore _se = new SMSEngineCore()) {
        //            using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
        //                //_dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();
        //                GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pRt.pAgent.wAgentCodeIn).FirstOrDefault();
        //                Share.Models.SMS.SMSAgentWelcomeModel _SMSAgent = new Share.Models.SMS.SMSAgentWelcomeModel();
        //                AcsUtils.CopyClassProperties(_agent, _SMSAgent);
        //                string _upBody = "";

        //                bool _isDirectlyInvolved = true;
        //                int _smsLevel = 1;

        //                try {
        //                    string _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

        //                    List<SMSStage1Model> _l1List = _dc.GetSMSLvl1Template(SMSTemplateType.SMS_WELCOME.ToString(), (int)RecipientType.AGENT_XZ, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
        //                    List<SMSStage2Model> _l2List = _dc.GetSMSLvl2Template(SMSTemplateType.SMS_WELCOME.ToString(), (int)RecipientType.AGENT_XZ, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
        //                    List<SMSStage3Model> _l3List = _dc.GetSMSLvl3Template(SMSTemplateType.SMS_WELCOME.ToString(), (int)RecipientType.AGENT_XZ, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();

        //                    _se.SetRules(_l1List, _l2List, _l3List);

        //                    SMSEbola _SMSEbola = new SMSEbola() {
        //                        Lang = _lang,//pRt.bLang,
        //                        TemplateType = TemplateType.SMS_WELCOME,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
        //                        RecipientType = RecipientType.AGENT_XZ//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
        //                    };

        //                    _SMSEbola.Data.Add("AGENT", _SMSAgent);

        //                    //wCageName
        //                    _SMSEbola = _se.SMSEngineProcess(
        //                        _SMSEbola
        //                        , null);

        //                    _rtnList.Add(_SMSEbola.DebugStageList.Last().Content);
        //                    Dictionary<string, string> _dic = new Dictionary<string, string>();

        //                    _isDirectlyInvolved = false;

        //                    //Save Send
        //                    List<eSMSExten> _sms = new List<eSMSExten>();
        //                    List<eSMSMessage> _smsMsg = new List<eSMSMessage>();
        //                    eSMSExten _data = new eSMSExten() {
        //                        RowID = 0,
        //                        wCompNo = _agent.wCompNo,
        //                        wCageCodeIn = _agent.wCageCodeIn,
        //                        wLineGrp = _agent.wLineGrp,
        //                        wDate = DateTime.UtcNow.AddHours(8),
        //                        wCurDateTime = DateTime.UtcNow.AddHours(8),
        //                        wMessage = _rtnList[0],
        //                        wSendGrp = _agent.wTelSMS,
        //                        wRelatedAgentCodeIn = "",
        //                        wSendDateTime = DateTime.UtcNow.AddHours(8),
        //                        wShift = string.Empty,
        //                        wType = TemplateType.SMS_WELCOME.ToString(),
        //                        wStatus = "Q",
        //                        wRoomId = null,
        //                        wIsSentUpLvl = 'N',
        //                        wBatchNo = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"),
        //                        wReferRid = _agent.RowID,
        //                        wActionDt = null,
        //                        wUpdBy = _agent.wUpdBy,
        //                        wUpdDt = DateTime.UtcNow.AddHours(8)
        //                    };
        //                    _sms.Add(_data);

        //                    eSMSMessage _msgData = new eSMSMessage() {
        //                        wLang = _lang,
        //                        wRefRowID = 0,
        //                        wMessage = _rtnList[0]
        //                    };
        //                    _smsMsg.Add(_msgData);

        //                    SetProcessSMSRt _setRt = new SetProcessSMSRt() {
        //                        pDataSMS = _sms,
        //                        pDataSMSMsg = _smsMsg,
        //                        pMainCompNo = pRt.bMainCompNo,
        //                        pActionType = pRt.bActionType,
        //                        pNonceToken = pRt.bNonceToken
        //                    };
        //                    int? pErrCode = null;
        //                    SetProcessSMS(_setRt, ref pErrCode, ref pMsg);
        //                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //                        pMsg = "OK";
        //                    }

        //                }
        //                catch (Exception _ex) {
        //                    AcsUtils.WriteEvtLog("", _ex);
        //                }
        //                finally {
        //                    _smsLevel++;
        //                }

        //            }
        //        }

        //        return _rtnList;
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //}

        //public string SetProcessSMS(SetProcessSMSRt pRt, ref int? pErrCode, ref string pMsg) {
        //    try {
        //        using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement _XMLSMS = null;
        //            XElement _XMLSMSMSg = null;
        //            CheckGetTelFromCRMRt _crmRt = new CheckGetTelFromCRMRt();
        //            foreach (var _item in pRt.pDataSMS) {
        //                _crmRt.pReferRid = _item.wReferRid;
        //                _crmRt.pStatus = _item.wStatus;
        //                _crmRt.pType = _item.wType;
        //                CheckGetTelFromCRMResult _result = CheckGetTelFromCRM(_crmRt);
        //                if (_result != null && (_result.wRtn ?? 0) == 1) {
        //                    WS_CRM.SCCRMAPISoapClient _wsCRM = new WS_CRM.SCCRMAPISoapClient();
        //                    XmlNode _crmReturn = _wsCRM.GetAccount(string.Format("<?xml version=\"1.0\" encoding=\"UTF-8\"?><getAccount><agentCode>{0}</agentCode><recordKey>{1}</recordKey></getAccount>", _result.wAgentCode, _result.wAgentCodeIn));

        //                    _item.wCRMTel = _crmReturn.SelectSingleNode("//accounts/account/scContactPhone").InnerText;
        //                }
        //            }

        //            string _pXMLSMS = Transform.ToXML<eSMSExten>(pRt.pDataSMS).InnerXml;
        //            string _pXMLSMSMsg = Transform.ToXML<eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
        //            _XMLSMS = XElement.Parse(_pXMLSMS);
        //            _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
        //            _dc.SetProcessSMS(_XMLSMS, _XMLSMSMSg, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
        //            if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //                pMsg = "OK";
        //            }
        //        }
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return pMsg;
        //}

        //public CheckGetTelFromCRMResult CheckGetTelFromCRM(CheckGetTelFromCRMRt pRt) {
        //    CheckGetTelFromCRMResult _result = null;
        //    try {
        //        using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _result = _dc.CheckGetTelFromCRM(pRt.pStatus, pRt.pType, pRt.pReferRid).FirstOrDefault();
        //        }
        //    }
        //    catch (Exception _ex) {
        //        AcsUtils.WriteEvtLog("CheckGetTelFromCRM", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _result;
        //}
        //#endregion "Sms"

        public List<GetRollingByYearMthResult> GetRollingByYearMth(GetRollingByYearMthRt pRt, ref string pMsg) {
            List<GetRollingByYearMthResult> _rtn = new List<GetRollingByYearMthResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetRollingByYearMth(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pLocationGrp, pRt.pYearMth, pRt.pChipCode, pRt.pCurrCode, pRt.pShowType, pRt.pShowSubLevel, pRt.pIncludeProgramRolling, pRt.pWithHiddenPlay).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranDtlByAgentCodeInCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentCredit_AgentCodeInResult> GetAgentCredit_AgentCodeIn(RequestModels.GetAgentByCodeInRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentCodeInResult> _rtn = new List<GetAgentCredit_AgentCodeInResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentCredit_AgentCodeIn(pRt.pAgentCodeIn, pRt.bUserLineGrp, "", "Y").ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCredit_AgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentSummary_BAmountByCurrCodeResult> GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_BAmountByCurrCodeResult> _rtnList = new List<GetAgentSummary_BAmountByCurrCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_BAmountByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_HoldChipAmtByCurrCodeResult> GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_HoldChipAmtByCurrCodeResult> _rtnList = new List<GetAgentSummary_HoldChipAmtByCurrCodeResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_HoldChipAmtByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetJunketLstResult> GetJunketLst(ref string pMsg) {
            List<GetJunketLstResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetJunketLst("", "", "", 1, int.MaxValue).Where(x => x.wStatus == 'A').ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentJunketResult> GetAgentJunket(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentJunketResult> _rtn = new List<GetAgentJunketResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentJunket(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentJunket", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentJunketSalesResult> GetAgentJunketSales(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentJunketSalesResult> _rtn = new List<GetAgentJunketSalesResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentJunketSales(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentJunketSales", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentJunket_ByRowIDResult> GetAgentJunket_ByRowID(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetAgentJunket_ByRowIDResult> _rtn = new List<GetAgentJunket_ByRowIDResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentJunket_ByRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentJunket_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentJunketSales_ByRowIDResult> GetAgentJunketSales_ByRowID(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetAgentJunketSales_ByRowIDResult> _rtn = new List<GetAgentJunketSales_ByRowIDResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentJunketSales_ByRowID(pRt.RowID).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentJunketSales_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public long SetAgentJunket(SetAgentJunketRt pRt, ref int? pErrCode, ref string pMsg) {
            long rtnRowId = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentJunket_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    rtnRowId = _dc.SetAgentJunket(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(x => x.RowID ?? 0).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return rtnRowId;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetAgentJunketSales(SetAgentJunketSalesRt pRt, ref int? pErrCode, ref string pMsg) {
            long rtnRowId = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentJunketSales_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    rtnRowId = _dc.SetAgentJunketSales(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(x => x.RowID ?? 0).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return rtnRowId;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region

        public List<GetAgentSummary_CustomerByAgentCodeResult> GetAgentSummary_CustomerByAgentCode(GetAgentSummary_CustomerByAgentCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_CustomerByAgentCodeResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_CustomerByAgentCode(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCageCodeIn, pRt.pIncludeTerminate, pRt.pLocation,
                        pRt.pYearMth, pRt.pType).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public List<GetAgentSummary_PaymentSolutionResult> GetAgentSummary_PaymentSolution(GetAgentSummary_PaymentSolutionRt pRt, ref string pMsg) {
            List<GetAgentSummary_PaymentSolutionResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_PaymentSolution(pRt.pAgentCodeIn, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_PaymentSolutionDtlResult> GetAgentSummary_PaymentSolutionDtl(GetAgentSummary_PaymentSolutionDtlRt pRt, ref string pMsg) {
            List<GetAgentSummary_PaymentSolutionDtlResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_PaymentSolutionDtl(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_TripPointResult> GetAgentSummary_TripPoint(GetAgentSummary_TripPointRt pRt, ref string pMsg) {
            List<GetAgentSummary_TripPointResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_TripPoint(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentCompanyStoreCardResult> GetAgentCompanyStoreCard(GetAgentCompanyStoreCardRt pRt, ref string pMsg) {
            List<GetAgentCompanyStoreCardResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCompanyStoreCard(pRt.pCompNo, pRt.pType, pRt.pCageCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentExpCreditResult> GetAgentExpCredit(GetAgentExpCreditRt pRt, ref string pMsg) {
            List<GetAgentExpCreditResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentExpCredit(pRt.pUpLvlAgentCodeIn, pRt.pAgentCodeIn, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-10-18 OP#34202 Add消費總額度
        public List<GetAgentPointExpCreditResult> GetAgentPointExpCredit(GetAgentPointExpCreditRt pRt, ref string pMsg) {
            List<GetAgentPointExpCreditResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentPointExpCredit(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetDLAgentExpCreditResult> GetDLAgentExpCredit(GetDLAgentExpCreditRt pRt, ref string pMsg) {
            List<GetDLAgentExpCreditResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDLAgentExpCredit(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentExtByAgentCodeInResult> GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentExtByAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentExtByAgentCodeIn(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentExpCredit(SetAgentExpCreditRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentExpCreditResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentExpCredit(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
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

        public string SetAgentExt(SetAgentExtRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentExtByAgentCodeInResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXML_TranLogDetail = null;
                    if (pRt.pTranLogDetail != null) {
                        string _pXML_TranLogDetail = Transform.ToXML<GetTranLogDetailResult>(pRt.pTranLogDetail).InnerXml;
                        pXML_TranLogDetail = XElement.Parse(_pXML_TranLogDetail);
                    }

                    _dc.SetAgentExt(pXML, pRt.bActionType, pRt.bMainCompNo, 'Y', pRt.bNonceToken, pXML_TranLogDetail, ref pErrCode, ref pMsg); ;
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

        public BTMApiResponseObj GetBTM_Api_EmptyCard(GetBTM_Api_EmptyCardRt pRt, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _ApiURL = string.Empty;
            string _ApiSystemID = string.Empty;
            string _ApiLicenseKey = string.Empty;
            string _lineGrp = string.Empty;
            string _res = string.Empty;
            BTMApiResponseObj _rtn = new BTMApiResponseObj();
            BTMApiResponseObj _resobj = new BTMApiResponseObj();
            using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                _lineGrp = pRt.pLineGrp != "" ? "_" + pRt.pLineGrp : _lineGrp;
                _ApiURL = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_URL").Select(s => s.wValue).FirstOrDefault();
                _ApiSystemID = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_SYSTEM_ID").Select(s => s.wValue).FirstOrDefault();
                _ApiLicenseKey = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault();
                _ApiURL += "/rest/empty_card_list.php";
                _dict.Add("system_id", _ApiSystemID);
                _dict.Add("license_key", _ApiLicenseKey);
                _dict.Add("type", pRt.pMemberCardType);
                _dict.Add("agent_level", pRt.pMemberCardLevel);
                _dict.Add("page", "1");
                try {
                    _res = Utils.PostDataToRESTSimple2(_ApiURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!string.IsNullOrEmpty(_res)) {
                        //_res = _res.Replace("<CardNo>", "<Rec><CardNo>");
                        //_res = _res.Replace("</CardNo>", "</CardNo></Rec>");

                        if (_res.Contains("<ResponseCode>1</ResponseCode>")) {
                            var _reader = new StringReader(_res);
                            var _serializer = new XmlSerializer(typeof(BTMApiResponseObj));
                            var _instance = (BTMApiResponseObj)_serializer.Deserialize(_reader);
                            _resobj = _instance;
                        } else {
                            AcsUtils.WriteEvtLog("ActionBTM_API_EmptyCard: ", "RollsMary", "", " Response:" + _res);
                            pMsg = "OK";
                        }

                        /*
                        XmlDocument xdoc = new XmlDocument();
                        xdoc.LoadXml(_res);
                        XmlNodeReader reader = new XmlNodeReader(xdoc.DocumentElement);
                        XmlSerializer ser = new XmlSerializer(typeof(BTMApiResponseObj));
                        object obj = ser.Deserialize(reader);
                        _resobj = (BTMApiResponseObj)obj;
                        */
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("ActionBTM_API_EmptyCard", _ex);
                    AcsUtils.WriteEvtLog("ActionBTM_API_EmptyCard: ", "RollsMary", "", " Response:" + _res);
                    throw new Exception(_ex.Message);
                }
                if (!_res.Contains("ErrorCode") && _res.Contains("<ResponseCode>1</ResponseCode>")) {
                    pMsg = "OK";
                    _rtn = _resobj;
                } else {
                    Exception _ex = null;
                    AcsUtils.WriteEvtLog("ActionBTM_API_EmptyCard: " + _res, _ex);
                }
            }
            return _rtn;
        }

        public string GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt, ref string pMsg) {
            XElement _dataXML = new XElement("X", "X");
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _ApiURL = string.Empty;
            string _ApiSystemID = string.Empty;
            string _ApiLicenseKey = string.Empty;
            string _lineGrp = string.Empty;
            string _res = string.Empty;
            string _rtn = string.Empty;
            string _resobj = string.Empty;
            string _errMsg = string.Empty;

            using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                _lineGrp = pRt.pLineGrp != "" ? "_" + pRt.pLineGrp : _lineGrp;
                _ApiURL = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_URL").Select(s => s.wValue).FirstOrDefault();
                _ApiSystemID = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_SYSTEM_ID").Select(s => s.wValue).FirstOrDefault();
                _ApiLicenseKey = _dc.GetSysTable().Where(w => w.wItemCode == "BTM_API" + _lineGrp + "_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault();
                _ApiURL += "/rest/card_create.php";
                _dict.Add("system_id", _ApiSystemID);
                _dict.Add("license_key", _ApiLicenseKey);

                // Parameters ......
                _dict.Add("card_no", pRt.pCardNo);
                _dict.Add("agent_code", pRt.pAgentCode);
                _dict.Add("agent_level", pRt.pAgentLevel);
                _dict.Add("type", pRt.pType);
                _dict.Add("card_type", pRt.pCardType);
                _dict.Add("last_name", pRt.pLastName);
                _dict.Add("first_name", pRt.pFirstNname);
                _dict.Add("e_last_name", pRt.pEngLastName);
                _dict.Add("e_first_name", pRt.pEngFirstName);
                _dict.Add("birthday", (pRt.pBirthday == null) ? "" : ((DateTime)pRt.pBirthday).ToString(ConstantString.STR_DATE));
                _dict.Add("tel_country_code", pRt.pTelCountryCode);
                _dict.Add("tel_num", pRt.pTelNum);
                _dict.Add("credit", pRt.pCredit.ToString());
                _dict.Add("id_no", pRt.pIDNo);
                _dict.Add("consumption_method", pRt.pConsumptionMethod);
                _dict.Add("send_sms", pRt.pSendSMS);
                _dict.Add("comp_no", pRt.pCompNo);
                _dict.Add("is_active", pRt.pIsActive);

                // _dict.Add("agent_level", pRt.pMemberCardLevel);
                try {
                    _res = Utils.PostDataToRESTSimple2(_ApiURL, Utils.CreateFormattedPostRequest(_dict), 60000);
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("ActionBTM_API_CreateCard", _ex);
                    throw new Exception(_ex.Message);
                }
                if (!_res.Contains("ErrorCode") && _res.Contains("<ResponseCode>1</ResponseCode>")) {
                    pMsg = "";
                    /*
                    int? _errCode;
                    _errCode = null;

                    GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                    _agent.wMemberCardNo = pRt.pCardNo;
                    List<GetAgent_ByKeyResult> _agentLst = new List<GetAgent_ByKeyResult>();
                    _agentLst.Add(_agent);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_agentLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    List<SetAgentResult> _rtnLst = null;
                    pRt.bActionType = Convert.ToChar("U");
                    try {
                        _rtnLst = _dc.SetAgent(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref _errCode, ref pMsg).ToList();
                    } catch (Exception _ex) {
                        AcsUtils.WriteEvtLog("ActionBTM_API_CreateCard/Member Card No", _ex);
                        throw new Exception(_ex.Message);
                    }
                    */
                    //// Remark by Lego 2016-03-15 ===> it will create by BTM
                    ////WebApiInfo _webApi = new WebApiInfo();
                    ////RollsMary.Data.RequestModels.WebApi.ApiUOResult _processRtn = new RollsMary.Data.RequestModels.WebApi.ApiUOResult();
                    ////_processRtn = _webApi.Process_AgentCardOperate(pRt.pAgentCode, pRt.pCardNo, pRt.pCardType, "C", pRt.pIsActive == "0" ? "N" : "Y");

                    ////if (_processRtn.wResponseCode == "1")
                    ////    _rtn = "OK";
                    ////else {
                    ////    AcsUtils.WriteEvtLog("ActionBTM_API_CreateCard: ", "RollsMary", "", pRt.pAgentCode + " Response<>1:" + _processRtn.wMessage + "," + pRt.pCardNo);
                    ////    //_rtn = _processRtn.wMessage;  唔理Create 成功與否 繼續當OK 去
                    ////    _rtn = "OK";
                    ////}
                    _rtn = "OK";
                    pMsg = _rtn;
                } else {
                    AcsUtils.WriteEvtLog("ActionBTM_API_CreateCard: ", "RollsMary", "", pRt.pAgentCode + " Response:" + _res);
                    var _reader = new StringReader(_res);
                    var _serializer = new XmlSerializer(typeof(BTMApiResponseObj));
                    var _instance = (BTMApiResponseObj)_serializer.Deserialize(_reader);
                    _rtn = "From BTM ErrorCode: " + _instance.ErrorCode + " " + _instance.Message;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// 可負數卡Send Email
        /// </summary>
        /// <returns></returns>
        public string SetNegativeStoreSendEmail(SetNegativeStoreSendEmailRt pRt, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    string _emailUserName = string.Empty;
                    string _emailPwd = string.Empty;
                    string _emailTo = string.Empty;
                    string _emailSubject = string.Empty;
                    string _emailBody = string.Empty;

                    string _updByCName = string.Empty;
                    string _authByCName = string.Empty;

                    //from sysTable config
                    _emailUserName = _dc.GetSysTable_ByItemCode("GMAIL_ID").Select(s => s.wValue).FirstOrDefault();
                    _emailPwd = _dc.GetSysTable_ByItemCode("GMAIL_PW").Select(s => s.wValue).FirstOrDefault();
                    _emailTo = _dc.GetSysTable_ByItemCode("EMAIL_NEGATIVESTORE").Select(s => s.wValue).FirstOrDefault();
                    _emailSubject = _dc.GetSysTable_ByItemCode("EMAIL_NEGATIVESTORE_SUBJECT").Select(s => s.wValue).FirstOrDefault();
                    _emailBody = _dc.GetSysTable_ByItemCode("EMAIL_NEGATIVESTORE_BODY").Select(s => s.wValue).FirstOrDefault();

                    //get updBy & authBy

                    _updByCName = _dc.GetUsr_ByRowID(pRt.pUpdBy).Select(s => s.wCName).FirstOrDefault();
                    _authByCName = _dc.GetUsr_ByRowID(pRt.pAuthoize).Select(s => s.wCName).FirstOrDefault();

                    //format body
                    _emailBody = _emailBody.Replace("<wAgentCode>", pRt.pAgentCode_Display);
                    _emailBody = _emailBody.Replace("<wAgentCName>", pRt.pCName);
                    _emailBody = _emailBody.Replace("<wStoreNegativeAmt_Orign>", pRt.wStoreNegativeAmt_Orign.ToString(ConstantString.STR_AMT_FORMAT));
                    _emailBody = _emailBody.Replace("<wStoreNegativeAmt>", pRt.wStoreNegativeAmt.ToString(ConstantString.STR_AMT_FORMAT));
                    _emailBody = _emailBody.Replace("<wUpdByCName>", _updByCName);
                    _emailBody = _emailBody.Replace("<wAuthByCName>", _authByCName);
                    //Utils.sendEmailByGmail(_emailUserName, _emailPwd, _emailTo, _emailSubject, _emailBody);

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    //_rtnList = _dc.SetAgentFollowInfo(pXML, pXMLDtl, pRt.bActionType, pRt.bMainCompNo, null, pRt.pUpdBy, ref pErrCode, ref pMsg).FirstOrDefault();
                    //if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    //    pMsg = "OK";
                    //}
                    _dc.SetSendEmail(_emailTo, _emailSubject, _emailBody);
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetAgentSummary_RollingAmtByCompResult> GetAgentSummary_RollingAmtByComp(GetAgentSummary_RollingAmtByCompRt pRt, ref string pMsg) {
            List<GetAgentSummary_RollingAmtByCompResult> _rtnList = new List<GetAgentSummary_RollingAmtByCompResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_RollingAmtByComp(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLocationGrp, pRt.pCurrCode, pRt.pWithHiddenPlay).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_RollingAmtByComp_InstantResult> GetAgentSummary_RollingAmtByComp_Instant(GetAgentSummary_RollingAmtByComp_InstantRt pRt, ref string pMsg) {
            List<GetAgentSummary_RollingAmtByComp_InstantResult> _rtnList = new List<GetAgentSummary_RollingAmtByComp_InstantResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_RollingAmtByComp_Instant(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLocationGrp, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetChipTranByCompResult> GetChipTranByComp(GetChipTranByCompRt pRt, ref string pMsg) {
            List<GetChipTranByCompResult> _rtnList = new List<GetChipTranByCompResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetChipTranByComp(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pLocationGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_MthInterestByCompResult> GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt, ref string pMsg) {
            List<GetAgentSummary_MthInterestByCompResult> _rtnList = new List<GetAgentSummary_MthInterestByCompResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_MthInterestByComp(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCapitalTranDtl_ByCompResult> GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt, ref string pMsg) {
            List<GetCapitalTranDtl_ByCompResult> _rtnList = new List<GetCapitalTranDtl_ByCompResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTranDtl_ByComp(pRt.pAgentCodeIn, pRt.pType, pRt.pStatus, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pToCurrCode, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCommDrinkDtl_AgentResult> GetAgentCommDrinkDtl_Agent(GetAgentCommDrinkDtl_AgentRt pRt, ref string pMsg) {
            List<GetAgentCommDrinkDtl_AgentResult> _rtnList = new List<GetAgentCommDrinkDtl_AgentResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCommDrinkDtl_Agent(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCurrCode, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlLabelDisplay_ByAgentCodeInResult> GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlLabelDisplay_ByAgentCodeInResult> _rtnList = new List<GetCreditControlLabelDisplay_ByAgentCodeInResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetCreditControlLabelDisplay_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentTypeRatioResult> GetAgentTypeRatio(GetAgentTypeRatioRt pRt, ref string pMsg) {
            List<GetAgentTypeRatioResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentTypeRatio(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTypeRatioV2Result> GetAgentTypeRatioV2(GetAgentTypeRatioV2Rt pRt, ref string pMsg) {
            List<GetAgentTypeRatioV2Result> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentTypeRatioV2(pRt.pAgentCodeIn, pRt.pEndMonth, pRt.pEndYear, pRt.pNumOfMonth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_CreditRollRatioResult> GetAgentSummary_CreditRollRatio(GetAgentSummary_CreditRollRatioRt pRt, ref string pMsg) {
            List<GetAgentSummary_CreditRollRatioResult> _rtnList = new List<GetAgentSummary_CreditRollRatioResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_CreditRollRatio(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public bool IsOperateNewDbFlow() {
            using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                if (_dc.GetSysTable_ByItemCode(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        public List<GetRoveListResult> GetRoveList(GetRoveListRt pRt, ref string pMsg) {
            List<GetRoveListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveList(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pIsBlacklist, pRt.pFDate, pRt.pTDate, pRt.pCustCName, pRt.pCountry, pRt.pSourceOfFund, pRt.pRowID, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveDtlListResult> GetRoveDtlList(GetRoveDtlListRt pRt, ref string pMsg) {
            List<GetRoveDtlListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveDtlList(pRt.pTranNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveIdentity_ByTranNoResult> GetRoveIdentity_ByTranNo(GetRoveIdentity_ByTranNoRt pRt, ref string pMsg) {
            List<GetRoveIdentity_ByTranNoResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveIdentity_ByTranNo(pRt.pTranNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveIdentity_ByRefRIDResult> GetRoveIdentity_ByRefRID(GetRoveIdentity_ByRefRIDRt pRt, ref string pMsg) {
            List<GetRoveIdentity_ByRefRIDResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveIdentity_ByRefRID(pRt.pRefRID, pRt.pIDNo, pRt.pDate, pRt.pType).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetRove(SetRoveRt pRt, ref string pMsg) {
            int? pErrCode = 0;
            char rtnTable = 'Y';
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRoveListResult>(pRt.RoveLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXMLDtl = null;
                    string _pXMLStrDtl = Transform.ToXML<GetRoveDtlListResult>(pRt.RoveDtl).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLStrDtl);

                    XElement pXMLID = null;
                    string _pXMLStrID = Transform.ToXML<GetRoveIdentity_ByTranNoResult>(pRt.RoveIdentity).InnerXml;
                    pXMLID = XElement.Parse(_pXMLStrID);

                    _dc.SetRove(pXML, pXMLDtl, pXMLID, pRt.bActionType, pRt.bMainCompNo, Convert.ToInt64(pRt.bUsrId), rtnTable, ref pErrCode, ref pMsg);

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetLargeSizeImagesResult> GetLargeSizeImages() {
            List<GetLargeSizeImagesResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetLargeSizeImages().ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetLargeSizeImages", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetQuestByAgentCodeInResult> GetQuestByAgentCodeIn(GetQuestByAgentCodeInRt pRt, ref string pMsg) {
            List<GetQuestByAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetQuestByAgentCodeIn(pRt.pAgentCodeIn, pRt.pVersion).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowResult> GetAgentFollow(GetAgentFollowRt pRt, ref string pMsg) {
            List<GetAgentFollowResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollow(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pLineGrp, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowDtlResult> GetAgentFollowDtl(GetAgentFollowDtlRt pRt, ref string pMsg) {
            List<GetAgentFollowDtlResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowDtl(pRt.pAgentFollowRid, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowDtl_ByAgentCodeInResult> GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentFollowDtl_ByAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowDtl_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStaffFollowLstResult> GetStaffFollowLst(GetStaffFollowLstRt pRt, ref string pMsg) {
            List<GetStaffFollowLstResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStaffFollowLst(pRt.pUsrRid, pRt.pDeptRid, pRt.pTeamRid, pRt.pLineGrp, pRt.pStatus, pRt.pUsrName, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStaffFollowDtlResult> GetStaffFollowDtl(GetStaffFollowDtlRt pRt, ref string pMsg) {
            List<GetStaffFollowDtlResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStaffFollowDtl(pRt.pUsrRid, pRt.pDeptRid, pRt.pTeamRid, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamList_AgentResult> GetTeamList_Agent(GetTeamList_AgentRt pRt, ref string pMsg) {
            List<GetTeamList_AgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamList_Agent(pRt.pTeamName, pRt.pDeptRID, pRt.pDeptCode, pRt.pLineGrp, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberListByAgentResult> GetTeamMemberListByAgent(GetTeamMemberListByAgentRt pRt, ref string pMsg) {
            List<GetTeamMemberListByAgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberListByAgent(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pTeamRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberList_AgentResult> GetTeamMemberList_Agent(GetTeamMemberList_AgentRt pRt, ref string pMsg) {
            List<GetTeamMemberList_AgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberList_Agent(pRt.pTeamRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public SetAgentFollowInfoResult SetAgentFollowInfo(SetAgentFollowInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            SetAgentFollowInfoResult _rtnList;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentFollowResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXMLDtl = null;
                    string _pXMLDtlStr = Transform.ToXML<GetAgentFollowDtlResult>(pRt.pDataDtl).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLDtlStr);

                    _rtnList = _dc.SetAgentFollowInfo(pXML, pXMLDtl, pRt.bActionType, pRt.bMainCompNo, null, pRt.pUpdBy, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentFollowInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetStaffAgentFollowResult> SetStaffAgentFollow(SetStaffFollowInfoRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStaffAgentFollowResult> _rtnList = new List<SetStaffAgentFollowResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetStaffFollowDtlResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetStaffAgentFollow(pXML, pRt.bMainCompNo, null, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentFollowInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #region CustBlackList

        public List<GetCustBlackListListResult> GetCustBlackListList(GetCustBlackListListRt pRt, ref string pMsg) {
            List<GetCustBlackListListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustBlackListList(pRt.pCName, pRt.pEName, pRt.pBeginBirthDate, pRt.pEndBirthDate, pRt.pIDType, pRt.pIDNo, pRt.pwIsDICJBlackList, pRt.pwIsCompBlackList, pRt.pwIsGroupBlackList, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCustBlackList_ByRowIDResult GetCustBlackList_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCustBlackList_ByRowIDResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCustBlackList_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetCustBlackList(SetCustBlackListRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustBlackList_ByRowIDResult>(pRt.pCustBlackListData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustBlackList(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion CustBlackList

        public long MergeRoveTran(MergeRoveTranRt pRt, ref int? pErrCode, ref string pMsg) {
            MergeRoveTranResult _rtn = null;
            long? _rtnRowId = -1;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.MergeRoveTran(pRt.pMasterRowID, pRt.pToMergeRowIDs, pRt.pUpdBy, pRt.bMainCompNo, ref pErrCode, ref pMsg).FirstOrDefault();
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                    _rtnRowId = _rtn.RowID;
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveCountryMappingResult> GetRoveCountryMapping(ref string pMsg) {
            List<GetRoveCountryMappingResult> _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetRoveCountryMapping().ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoveCountryMapping", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentResult> GetCreditControlAgent(GetCreditControlAgentRt pRt, ref string pMsg) {
            List<GetCreditControlAgentResult> _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlAgent(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentContactResult> GetAgentContact(GetAgentContactRt pRt, ref string pMsg) {
            List<GetAgentContactResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentContact(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pTeamRid, pRt.pUsrRid, pRt.pContactMethod, pRt.pFmDate, pRt.pToDate, pRt.pLineGrp, pRt.pPageNum, pRt.pPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentContact(SetAgentContactRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentContactResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentContact(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pRtnRecRID);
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


        public List<GetAgentRemarkHis_ByUsrRIDResult> GetAgentRemarkHis_ByUsrRID(GetAgentRemarkHis_ByUsrRIDRt pRt, ref string pMsg) {
            List<GetAgentRemarkHis_ByUsrRIDResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentRemarkHis_ByUsrRID(pRt.pUpdByRid, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRemarkHis_ByUsrRID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerChipTranInfoResult> GetCustomerChipTranInfo(GetCustomerChipTranInfoRt pRt, ref string pMsg) {
            List<GetCustomerChipTranInfoResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerChipTranInfo(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerChipTranInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerBalChipTranDtlResult> GetCustomerBalChipTranDtl(GetCustomerBalChipTranDtlRt pRt, ref string pMsg) {
            List<GetCustomerBalChipTranDtlResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerBalChipTranDtl(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerChipTranInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerWalletInfoResult> GetCustomerWalletInfo(GetCustomerWalletInfoRt pRt, ref string pMsg) {
            List<GetCustomerWalletInfoResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerWalletInfo(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCurrCode, pRt.pType).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerChipTranInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ForMAgentResult> GetUsrSMSTel_ForMAgent(string pAgentCodeIn, ref string pMsg) {
            List<GetUsrSMSTel_ForMAgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {

                    _rtnList = _dc.GetUsrSMSTel_ForMAgent(pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 取得Tel，以逗號隔開, pDialCodeList e.g. 86,886 ;  pTelList  e.g. 87654321,87654322
        /// </summary>
        public void GetUsrSMSTel_ForMAgent(string pAgentCodeIn, ref string pDialCodeList, ref string pTelList) {
            string _result = string.Empty;
            string _msg = string.Empty;
            List<GetUsrSMSTel_ForMAgentResult> _getUsrSMSTel_ForMAgentList = GetUsrSMSTel_ForMAgent(pAgentCodeIn, ref _msg);
            if (_msg == "OK" && _getUsrSMSTel_ForMAgentList != null && _getUsrSMSTel_ForMAgentList.Count > 0) {
                pDialCodeList = string.Join(",", _getUsrSMSTel_ForMAgentList.Select(s => s.wDialCode).ToList());
                pTelList = string.Join(",", _getUsrSMSTel_ForMAgentList.Select(s => s.wTel).ToList());

            }
        }

        public List<GetAgentContactMethodLstByAgentResult> GetAgentContactMethodLstByAgent(GetAgentContactMethodLstByAgentRt pRt, ref string pMsg) {
            List<GetAgentContactMethodLstByAgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentContactMethodLstByAgent(pRt.pAgentCodeIn, pRt.pLangCd, pRt.pPageSize, pRt.pPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentContactMethodLstByAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentContactMethodResult> GetAgentContactMethod(GetAgentContactMethodRt pRt, ref string pMsg) {
            List<GetAgentContactMethodResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentContactMethod(pRt.pRowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentContactMethod", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentContactMethodResult> SetAgentContactMethod(SetAgentContactMethodRt pRt, ref long? pRtnRecRID, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetAgentContactMethodResult> _rtnList = new List<SetAgentContactMethodResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentContactMethodResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetAgentContactMethod(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                    pRtnRecRID = _rtnList.FirstOrDefault().RowID;
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGroupMarkerSetResult> GetGroupMarkerSet(GetGroupMarkerSetRt pRt, ref string pMsg) {
            try {
                List<GetGroupMarkerSetResult> _rtnList = new List<GetGroupMarkerSetResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGroupMarkerSet(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pCurrCode, pRt.pCageCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetGroupMarkerSetResult> SetGroupMarkerSet(SetGroupMarkerSetRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetGroupMarkerSetResult> _rtnList = new List<SetGroupMarkerSetResult>();
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGroupMarkerSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetGroupMarkerSet(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentSummary_ExpTranResult> GetAgentSummary_ExpTran(GetAgentSummary_ExpTranRt pRt, ref string pMsg) {
            try {
                List<GetAgentSummary_ExpTranResult> _rtnList = new List<GetAgentSummary_ExpTranResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_ExpTran(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pLineGrp, pRt.pExpCategory, pRt.pExpTypeCode, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_ExpTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCommentResult> GetAgentComment(GetAgentCommentRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<GetAgentCommentResult> _rtnList = new List<GetAgentCommentResult>();
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentComment(pRt.pAgentCodeIn, pRt.pType, pRt.pLangCode, pRt.pDateFrom, pRt.pDateTo, pRt.pLocation, pRt.pCompNo, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentComment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPerformanceResult> SUNCRM_GetAgentPerformance(GetAgentCRMDashboardByKeyRt pRt, ref string pMsg) {
            try {
                List<SUNCRM_GetAgentPerformanceResult> _rtnList = new List<SUNCRM_GetAgentPerformanceResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SUNCRM_GetAgentPerformance(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPerformance_RollingResult> SUNCRM_GetAgentPerformance_Rolling(GetAgentCRMDashboardByKeyRt pRt, ref string pMsg) {
            try {
                List<SUNCRM_GetAgentPerformance_RollingResult> _rtnList = new List<SUNCRM_GetAgentPerformance_RollingResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SUNCRM_GetAgentPerformance_Rolling(pRt.pAgentCodeIn, pRt.pAgentTypeAP).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance_Rolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentLastActivityResult> SUNCRM_GetAgentLastActivity(GetAgentCRMDashboardByKeyRt pRt, ref string pMsg) {
            try {
                List<SUNCRM_GetAgentLastActivityResult> _rtnList = new List<SUNCRM_GetAgentLastActivityResult>();

                using (AgentDataContext _dc = new AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SUNCRM_GetAgentLastActivity(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentLastActivity", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMAgentCheckInResult> GetCRMAgentCheckIn(GetCRMAgentCheckInRt pRt, ref string pMsg) {
            try {
                List<GetCRMAgentCheckInResult> _rtnList = new List<GetCRMAgentCheckInResult>();
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgentCheckIn(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgentCheckIn", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetAgentIdentityLstResult> GetAgentIdentityLst(GetAgentIdentityLstRt pRt, ref string pMsg) {
            try {
                List<GetAgentIdentityLstResult> _rtnList = new List<GetAgentIdentityLstResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentIdentityLst(pRt.pAgentCodeIn, pRt.pDeptRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetAgentIdentity(SetAgentIdentityRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentIdentityLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentIdentity(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentWinLossByYearsResult> GetAgentWinLossByYears(GetAgentWinLossByYearsRt pRt, ref string pMsg) {
            try {
                List<GetAgentWinLossByYearsResult> _rtnList = new List<GetAgentWinLossByYearsResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentWinLossByYears(pRt.pAgentCodeIn, pRt.pLocation, pRt.pShowRollingType).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentWinLossByYears", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetAgentPerferenceResult> GetAgentPerference(GetAgentPerferenceRt pRt, ref string pMsg) {
            try {
                List<GetAgentPerferenceResult> _rtnList = new List<GetAgentPerferenceResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentPerference(pRt.pAgentCodeIn, pRt.pPerferenceType).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPerference", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentMeetUpResult> GetAgentMeetUp(GetAgentMeetUpRt pRt, ref string pMsg) {
            try {
                List<GetAgentMeetUpResult> _rtnList = new List<GetAgentMeetUpResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentMeetUp(pRt.pAgentCodeIn, pRt.pType, pRt.pYearMth, pRt.pLocation, pRt.pCompNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentMeetUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentContractLstResult> GetAgentContractLst(GetAgentContractLstRt pRt, ref string pMsg) {
            List<GetAgentContractLstResult> _rtnList = new List<GetAgentContractLstResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentContractLst(pRt.pAgentCodeIn, pRt.pStatus, pRt.pLangCd, "O", pRt.pPageNum, pRt.pPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerMemberClubResult> GetCustomerMemberClub(GetCustomerMemberClubRt pRt, ref string pMsg) {
            List<GetCustomerMemberClubResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerMemberClub(pRt.wCustomerRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetCustomerMemberClub(SetCustomerMemberClubRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetCustomerMemberClub(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, 'N');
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





        public List<GetAgentAccountTypeTranListResult> GetAgentAccountTypeTranList(GetAgentAccountTypeTranListRt pRt, ref string pMsg) {
            List<GetAgentAccountTypeTranListResult> _rtnList = new List<GetAgentAccountTypeTranListResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAccountTypeTranList(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize, pRt.bSort).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpenseTotalAmountResult> GetExpenseTotalAmount(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetExpenseTotalAmountResult> _rtnList = new List<GetExpenseTotalAmountResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseTotalAmount(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentSummary_CheckInDetailResult GetAgentSummary_CheckInDetail(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            GetAgentSummary_CheckInDetailResult _rtnList = new GetAgentSummary_CheckInDetailResult();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummary_CheckInDetail(pRt.pAgentCodeIn).ToList().FirstOrDefault();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //已停用 Carey Checked 2018-01-16
        public List<GetMDAgentList_MDDResult> GetMDAgentList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentList_MDDResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //已停用 Carey Checked 2018-01-16
        public List<GetMDAgentNewAssignList_MDDResult> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentNewAssignList_MDDResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentNewAssignList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //已停用 Carey Checked 2018-01-16
        public List<GetMDAgentTransferList_MDDResult> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentTransferList_MDDResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentTransferList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentPreferenceByAgentResult> GetAgentPreferenceByAgent(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentPreferenceByAgentResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetAgentPreferenceByAgent(pRt.pAgentCodeIn).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentContactLstResult> GetAgentContactLst(GetAgentContactLstRt pRt, ref string pMsg) {
            List<GetAgentContactLstResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetAgentContactLst(pRt.pAgentCodeIn, pRt.pConditionXML, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public List<GetAgentContactByAgentResult> GetAgentContactByAgent(GetAgentContactByAgentRt pRt, ref string pMsg) {
            List<GetAgentContactByAgentResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetAgentContactByAgent(pRt.pAgentCodeIn, pRt.pConditionXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public GetAgentContactSituationByAgentResult GetAgentContactSituationByAgent(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            GetAgentContactSituationByAgentResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentContactSituationByAgent(pRt.pAgentCodeIn).ToList().FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public GetAgentCommentSituationByAgentResult GetAgentCommentSituationByAgent(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            GetAgentCommentSituationByAgentResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentCommentSituationByAgent(pRt.pAgentCodeIn).ToList().FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetComplaintLstResult> GetComplaintLst(GetComplaintLstRt pRt, ref string pMsg) {
            List<GetComplaintLstResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetComplaintLst(pRt.pAgentCodeIn, pRt.pConditionXML, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public List<GetComplaintByAgentResult> GetComplaintByAgent(GetComplaintByAgentRt pRt, ref string pMsg) {
            List<GetComplaintByAgentResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetComplaintByAgent(pRt.pAgentCodeIn, pRt.pConditionXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public List<GetAdviceLstResult> GetAdviceLst(GetAdviceLstRt pRt, ref string pMsg) {
            List<GetAdviceLstResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetAdviceLst(pRt.pType, pRt.pAgentCodeIn, pRt.pConditionXML, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public List<GetAdviceByAgentResult> GetAdviceByAgent(GetAdviceByAgentRt pRt, ref string pMsg) {
            List<GetAdviceByAgentResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnLst = _dc.GetAdviceByAgent(pRt.pAgentCodeIn, pRt.pConditionXML).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnLst;
        }

        public List<GetDocumentByRefRid_MDDResult> GetDocumentByRefRid_MDD(GetDocumentByRefRid_MDDRt pRt) {
            List<GetDocumentByRefRid_MDDResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid_MDD(pRt.pRefRID, pRt.pCategory, "O", pRt.bPageNum, pRt.bPageSize, pRt.pConditionXML).ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetDocumentByRefRid_MDD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMDWinLossMthDtl_MDDResult> GetMDWinLossMthDtl_MDD(GetMDWinLossMthDtl_MDDRt pRt) {
            List<GetMDWinLossMthDtl_MDDResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetMDWinLossMthDtl_MDD(pRt.pAgentCodeIn, pRt.pShowSubLevel, pRt.pConditionXML).ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDWinLossMthDtl_MDD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetAgentCreditLabelResult> GetAgentCreditLabel(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt) {
            List<GetAgentCreditLabelResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCreditLabel(pRt.pAgentCodeIn).ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCreditLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentContactByAgentCodeInResult> GetAgentContactByAgentCodeIn(RequestModels.GetByAgentCodeIn pRt) {
            List<GetAgentContactByAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentContactByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentContactByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCRMAgentSMSPreferenceResult> GetCRMAgentSMSPreference(GetCRMAgentSMSPreferenceRt pRt, ref string pMsg) {
            try {
                List<GetCRMAgentSMSPreferenceResult> _rtnList = new List<GetCRMAgentSMSPreferenceResult>();

                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCRMAgentSMSPreference(pRt.pAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMAgentSMSPreference", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public SetCRMAgentSMSPreferenceResult SetCRMAgentSMSPreference(SetCRMAgentSMSPreferenceRt pRt, ref int? pErrCode, ref string pMsg) {
            SetCRMAgentSMSPreferenceResult _rtnList;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetCRMAgentSMSPreference(pXML, pRt.bMainCompNo, "", 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCRMAgentSMSPreference", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetSMSAgentFollowResult> GetSMSAgentFollow(GetSMSAgentFollowRt pRt) {
            List<GetSMSAgentFollowResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetSMSAgentFollow(pRt.pSmsType, pRt.pReferRid, pRt.pAgentCodeIn, pRt.pDepartment, pRt.pIsMainInCharge).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetCustWinLossTranLogResult> GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt) {
            List<GetCustWinLossTranLogResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetCustWinLossTranLog(pRt.pCustWinLossTranRID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCustWinLossTranLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetCustWinLossTranEditLogResult> GetCustWinLossTranEditLog(GetCustWinLossTranEditLogRt pRt) {
            List<GetCustWinLossTranEditLogResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetCustWinLossTranEditLog(pRt.pCustWinLossTranRID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCustWinLossTranEditLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public GetDocumentByIdResult GetDocumentById(long pRowID) {
            GetDocumentByIdResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetDocumentById(pRowID).FirstOrDefault();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetDocumentById", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetImagesWithoutThumbResult> GetImagesWithoutThumb() {
            List<GetImagesWithoutThumbResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetImagesWithoutThumb().ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetImagesWithoutThumb", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> GetAgentSummary_ExpTran_ByExpCategory(GetAgentSummary_ExpTran_ByExpCategoryRt pRt) {
            List<GetAgentSummary_ExpTran_ByExpCategoryResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetAgentSummary_ExpTran_ByExpCategory(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pExpCategory, pRt.pTopNum).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentSummary_ExpTran_ByExpCategory", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetAgentAccountTypeTranV2LstResult> GetAgentAccountTypeTranV2Lst(GetAgentAccountTypeTranV2LstRt pRt) {
            List<GetAgentAccountTypeTranV2LstResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetAgentAccountTypeTranV2Lst(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentAccountTypeTranV2Lst", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }



        public void SetAgentAccountTypeTranV2Lst(SetAgentRt pRt) {
            int? _errCode = 0;
            string _msg = string.Empty;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pAgentAccountTypeLogData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentAccountTypeTranV2(pXML, 'I', pRt.bMainCompNo, "", ref _errCode, ref _msg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(_msg, _errCode)) {
                        _msg = "OK";
                    }
                }
            } catch (Exception _ex) {
                _msg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCRMAgentSMSPreference", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetIOUTran_ByGuidResult> GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt, ref string pMsg) {
            List<GetIOUTran_ByGuidResult> _rtn = new List<GetIOUTran_ByGuidResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetIOUTran_ByGuid(pRt.pGuid).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentSummaryCredit_UpLvl_V3Result> GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_V3Result> _rtnList = new List<GetAgentSummaryCredit_UpLvl_V3Result>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_V3(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCreditType, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetIOUContractNoResult> GetIOUContractNo(GetIOUContractNoRt pRt, ref string pMsg) {
            List<GetIOUContractNoResult> _rtn = new List<GetIOUContractNoResult>();
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtn = _dc.GetIOUContractNo(pRt.pAgentCodeIn, pRt.pIOUType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSMSIntroduceFollowStaffTemplateTypeResult> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt, ref string pMsg) {
            List<GetSMSIntroduceFollowStaffTemplateTypeResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSIntroduceFollowStaffTemplateType(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSIntroduceFollowStaffTemplateType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Result> GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt pRt, ref string pMsg) {
            List<GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Result> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowDtl_SMS_WELCOME_LVL4TO9", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<ProcessAgentTypeImportResult> ProcessAgentTypeImport(ProcessAgentTypeImportRt pRt) {

            List<ProcessAgentTypeImportResult> _result = null;
            int? _errCode = 0;
            string _msg = string.Empty;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _result = _dc.ProcessAgentTypeImport(pXML, pRt.bMainCompNo, pRt.pTryRun, ref _errCode, ref _msg).ToList();
                    //if (AcsUtils.IsOutputMessageOK(_msg, _errCode)) {
                    //    //_msg = "OK";

                    //}
                }
            } catch (Exception _ex) {
                _msg = _ex.Message;
                AcsUtils.WriteEvtLog("ProcessAgentTypeImport", _ex);
                throw new Exception(_ex.Message);
            }

            return _result;
        }

        public List<GetAgentTypeImportListResult> GetAgentTypeImportList(GetAgentTypeImportListRt pRt) {
            List<GetAgentTypeImportListResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetAgentTypeImportList(pRt.pPageNum, pRt.pPageSize).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentAccountTypeTranV2Lst", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetAgentTypeImportDtlResult> GetAgentTypeImportDtl(GetAgentTypeImportDtlRt pRt) {
            List<GetAgentTypeImportDtlResult> _result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetAgentTypeImportDtl(pRt.pBatchNo, pRt.pAgentCodeIn, pRt.pAgentType_New, pRt.bPageNum, pRt.bPageSize).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentTypeImportDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetCRMBookingSummaryForAgentResult> GetCRMBookingSummaryForAgent(GetCRMBookingSummaryForAgentRt pRt, ref string pMsg) {
            List<GetCRMBookingSummaryForAgentResult> _result = null;
            try {
                using (var _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetCRMBookingSummaryForAgent(XElement.Parse(pRt.pFilterXML), pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("RollsMary.AgentInfo.GetDeptRequestRoomLst", e);
            }

            return _result;
        }

        public List<GetAgentFollowHistoryResult> GetAgentFollowHistory(GetAgentFollowHistoryRt pRt, ref string pMsg) {
            List<GetAgentFollowHistoryResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowHistory(pRt.pAgentCodeIn, pRt.pPageNum, pRt.pPageSize).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthAccessLstResult> GetAgentAuthAccessLst(GetAgentAuthAccessLstRt pRt, ref string pMsg) {
            List<GetAgentAuthAccessLstResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthAccessLst(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthAccessLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentAuthAccess(SetAgentAuthAccessRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentAuthAccessLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetAgentAuthAccess(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);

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

        public void GenAgentSpecialCreateSMS(GenAgentSpecialCreateSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GenAgentSpecialCreateSMS(pRt.pAgentCodeIn, ref pErrCode, ref pMsg);

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GenAgentSpecialCreateSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFollowUserByUsrIdResult> GetFollowUserByUsrId(GetFollowUserByUsrIdRt pRt) {
            List<GetFollowUserByUsrIdResult> _result = null;
            try {
                using (var _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetFollowUserByUsrId(pRt.pUsrId).ToList();
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetFollowUserByUsrId", e);
            }

            return _result;
        }

        public GetIOURejectLogResult GetIOURejectLog(GetIOURejectLogRt pRt, ref string pMsg) {
            GetIOURejectLogResult _rtn = null;

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetIOURejectLog(pRt.pRowID).FirstOrDefault();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOURejectLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetIOURejectLogResult> SetIOURejectLog(SetIOURejectLogRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetIOURejectLogResult> _resultList = null;
            long? _rtnRowId = 0;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIOURejectLogResult>(pRt.pIOURejectLogListData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _resultList = _dc.SetIOURejectLog(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _rtnRowId).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _resultList;
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIOURejectLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsr_ByRowIDForAgentResult GetUsr_ByRowIdForAgent(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetUsr_ByRowIDForAgentResult _rtn = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsr_ByRowIDForAgent(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public void SetProcessAgentStatusChangeSMS(SetProcessAgentStatusChangeSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetProcessAgentStatusChangeSMS(pRt.bMainCompNo, pRt.pAgentCodeIn, pRt.pUpdBy, pRt.pAuthBy, ref pErrCode, ref pMsg);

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

        public void CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.CheckAgentIsCreateQualified(pRt.pAgentCodeIn, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckAgentIsCreateQualified", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt, ref string pErrMsg) {
            string pTargetStr = string.Empty;
            try {
                string _url = "";
                string _apiKey = "";
                List<string> _sourceStrList = new List<string>();

                GetSysTable_ByItemCodeResult _sysResult = new GetSysTable_ByItemCodeResult();
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    GetSysTable_ByItemCodeResult _urlResult = _dc.GetSysTable_ByItemCode("GOOGLE_TRANSLATE_API_URL").FirstOrDefault();
                    if (_sysResult != null) {
                        _url = _urlResult.wValue ?? "";//https://translation.googleapis.com/language/translate/v2
                    }

                    GetSysTable_ByItemCodeResult _keyResult = _dc.GetSysTable_ByItemCode("GOOGLE_TRANSLATE_API_KEY").FirstOrDefault();
                    if (_sysResult != null) {
                        _apiKey = _keyResult.wValue ?? "";//AIzaSyCN4zJ7S49pvFc_eJuoXcGgDj9E9jIKm40
                    }
                }

                if (_url == "") {
                    pErrMsg = "Can Not Find The SetApiGoogleTranslate Url";
                    return pTargetStr;
                }

                if (_apiKey == "") {
                    pErrMsg = "Can Not Find The SetApiGoogleTranslate Key";
                    return pTargetStr;
                }

                _sourceStrList.Add(pRt.pSourceStr);

                GoogleTranslateMsg _response = GoogleTranslate.Translate(_url, _apiKey, _sourceStrList, pRt.pTargeLang);
                if (_response != null) {
                    if (_response.error == null) {
                        if (_response.data != null && _response.data.translations != null && _response.data.translations.Count > 0) {
                            pTargetStr = _response.data.translations.Select(s => s.translatedText).FirstOrDefault();
                        } else {
                            pErrMsg = "SetApiGoogleTranslate Error";
                        }
                    } else {
                        pErrMsg = _response.error.message;
                    }
                } else {
                    pErrMsg = "SetApiGoogleTranslate Error";
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("SetApiGoogleTranslate", _ex);
                throw new Exception(_ex.Message);
            }
            return pTargetStr;
        }

        public List<GetRemittanceTranListResult> GetRemittanceTranList(GetRemittanceTranListRt pRt, ref string pMsg) {
            List<GetRemittanceTranListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRemittanceTranList(pRt.pLocation, pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate, pRt.pTranType, pRt.pRefNo, pRt.pExchangeStatus,
                        pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRemittanceTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRemittanceLabelResult> GetRemittanceLabel(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetRemittanceLabelResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRemittanceLabel(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRemittanceLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region SUNERP

        public List<DataContext.SUNERP.AgentContext.GetAgentSummaryProfileNotifyByAgentCodeInResult> GetAgentSummaryProfileNotifyByAgentCodeIn(GetAgentSummaryProfileNotifyByAgentCodeInRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetAgentSummaryProfileNotifyByAgentCodeInResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetAgentSummaryProfileNotifyByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummaryProfileNotifyByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
        public string GetAgentAppsAuthAccess(GetAgentAppsAuthAccessRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode("SUNCITYGRP_SUNAPP_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "GetPermissions";

                    ActionGetAgentAppsAuthAccessRt _pRt = new ActionGetAgentAppsAuthAccessRt() { pAgentCodeIn = pRt.pAgentCodeIn };
                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(_pRt), "AgentSunAppsAuthAccess", 5000, true, "PostDataToRESTSimple");

                    if (!_res.StartsWith("[Err]")) {

                        _rtn = _res;

                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }
                    _dc.WriteApiLog(99, "apiSunApps", _syncURL, JsonConvert.SerializeObject(pRt.pAgentCodeIn), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);

                    return _rtn;
                }
            } catch (System.Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        public string SetAgentAppsAuthAccess(SetAgentAppsAuthAccessRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {

                    _syncURL = _dc.GetSysTable_ByItemCode("SUNCITYGRP_SUNAPP_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "SetPermissions";

                    ActionSetAgentAppsAuthAccessRt _pRt = new ActionSetAgentAppsAuthAccessRt() { pAgentCodeIn = pRt.pAgentCodeIn, pPermissionNames = pRt.pPermissionNames };

                    //_res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(_pRt), "AgentSunAppsAuthAccess", 5000, true, "PostDataToRESTSimple");

                    //if (!_res.StartsWith("[Err]")) {

                    //    _rtn = _res;
                    //} else {
                    //    pErrCode = 999;
                    //    pMsg = _res;
                    //}
                    _dc.WriteApiLog(99, "SUNAppAuthPermission", _syncURL, JsonConvert.SerializeObject(_pRt), "O", "RollsMary", _res, 0, 0, "O", null, "", ref __ApierrorCode, ref __ApierrMsg);
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessAgentAccountType(SetProcessAgentAccountTypeRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.SetProcessAgentAccountType(pRt.pAgentCodeIn, pRt.pAccountType, pRt.pRemark, pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);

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

        #region "SUNERP"
        public List<DataContext.SUNERP.AgentContext.SetProcessManualAgentAccountTypeV4Result> SetProcessManualAgentAccountTypeV4(SetProcessManualAgentAccountTypeV4Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.SetProcessManualAgentAccountTypeV4Result> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pBaseJson = JsonConvert.SerializeObject(pRt.pBaseJsonData);
                    string _pJson = JsonConvert.SerializeObject(pRt.pJsonData);
                    _rtnList = _dc.SetProcessManualAgentAccountTypeV4(_pBaseJson, _pJson, ref pErrCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.AgentContext.GetAgentAccTypeInfoByAgentCodeInV4Result> GetAgentAccTypeInfoByAgentCodeInV4(GetAgentAccTypeInfoByAgentCodeInV4Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetAgentAccTypeInfoByAgentCodeInV4Result> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAccTypeInfoByAgentCodeInV4(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public void SendTelbAgentWebPasswordSMS(SendTelbAgentWebPasswordSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SCM_TelbAgentWebPasswordSMS(pRt.pAgentCodeIn, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SendTelbAgentWebPasswordSMS", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SendTelbAgentResetWebPasswordSMS(SendTelbAgentResetWebPasswordSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SCM_TelbAgentResetWebPasswordSMS(pRt.pAgentCodeIn, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SendTelbAgentResetWebPasswordSMS", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<DataContext.SUNERP.AgentContext.GetBlackListListResult> GetBlackListList(GetBlackListListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetBlackListListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBlackListList(pRt.pBlackListName, pRt.pBlackListTransliterate, pRt.pNationality, pRt.pBeginBirthDate, pRt.pEndBirthDate, pRt.pIDTypeName, pRt.pIDNo, pRt.pBlackListType, pRt.pProhibitBeginDate, pRt.pProhibitEndDate, pRt.pRecStatus, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DataContext.SUNERP.AgentContext.GetBlackList_ByRowIDResult GetBlackList_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            DataContext.SUNERP.AgentContext.GetBlackList_ByRowIDResult _rtn = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetBlackList_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetBlackList(SetBlackListRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            string _pBaseJson = string.Empty;
            string _pJson = string.Empty;
            DataContext.SUNERP.AgentContext.SetProcessBlackListResult _rtn = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = "",
                        NonceToken = ""
                    };
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _pJson = JsonConvert.SerializeObject(pRt.pBlackListData);
                    _rtn = _dc.SetProcessBlackList(_pBaseJson, _pJson, pRt.bMainCompNo, 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                    _rtnRowId = _rtn.RowID;
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2020-04-24 OP#35169,新增黑名單匯入功能
        public List<DataContext.SUNERP.AgentContext.GetBlackListImportDtlResult> GetBlackListImportDtl(GetBlackListImportDtlRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetBlackListImportDtlResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBlackListImportDtl(pRt.pBatchNo, pRt.pBlackListName, pRt.pIDNo, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<DataContext.SUNERP.AgentContext.GetBlackListImportListResult> GetBlackListImportLst(GetBlackListImportLstRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetBlackListImportListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBlackListImportList(pRt.pBatchNo, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.AgentContext.SetProcessBlackListImportResult> SetBlackListImport(SetBlackListImportRt pRt, ref int? pErrCode, ref string pMsg) {
            string _pBaseJson = string.Empty;
            string _pJson = string.Empty;
            List<DataContext.SUNERP.AgentContext.SetProcessBlackListImportResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    SetBlackListImportBaseJson _baseJsonModel = new SetBlackListImportBaseJson() {
                        TestMode = pRt.pIsPreview ? "1" : "0",
                        TotalClearData = pRt.pTotalClearData,
                        ClearDataMaxDateTime = pRt.pClearDataMaxDateTime,
                        UpdBy = pRt.pUpdBy
                    };
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _pJson = JsonConvert.SerializeObject(pRt.pBlackListImportData);
                    _rtnList = _dc.SetProcessBlackListImport(_pBaseJson, _pJson, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<DataContext.SUNERP.AgentContext.GetBlackListByIDNoInEmployeeBlackListResult> GetBlackListByIDNoInEmployeeBlackList(GetBlackListByIDNoInEmployeeBlackListRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetBlackListByIDNoInEmployeeBlackListResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBlackListByIDNoInEmployeeBlackList(pRt.pIDNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public List<GetAgentUpLvlAccountTypeByAgentCodeInResult> GetAgentUpLvlAccountTypeByAgentCodeIn(RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentUpLvlAccountTypeByAgentCodeInResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentUpLvlAccountTypeByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentUpLvlAccountTypeByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAccountTypeLabelResult> GetAgentAccountTypeLabel(GetAgentAccountTypeLabelRt pRt, ref string pMsg) {
            List<GetAgentAccountTypeLabelResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAccountTypeLabel(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAccountTypeLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTypeLabelEliteResult> GetAgentTypeLabelElite(GetAgentTypeLabelEliteRt pRt, ref string pMsg) {
            List<GetAgentTypeLabelEliteResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentTypeLabelElite(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentTypeLabelElite", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void ImmediatelyAgentAccountTypeUpDownV4(ImmediatelyAgentAccountTypeUpDownV4Rt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    string _pJson = string.Empty;
                    _pJson = JsonConvert.SerializeObject(pRt.pJsonData);
                    _dc.ImmediatelyAgentAccountTypeUpDownV4(pRt.pAgentList, _pJson, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ImmediatelyAgentAccountTypeUpDownV4", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<CheckAgentIsCategoryInActiveWhiteListResult> CheckAgentIsCategoryInActiveWhiteList(CheckAgentIsCategoryInActiveWhiteListRt pRt, ref string pMsg) {
            List<CheckAgentIsCategoryInActiveWhiteListResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _rtnList = _dc.CheckAgentIsCategoryInActiveWhiteList(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckAgentIsCategoryInActiveWhiteList", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<DataContext.SUNERP.AgentContext.GetBlackListInfoByMatchKeyV2Result> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetBlackListInfoByMatchKeyV2Result> _rtn = null;

            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetBlackListInfoByMatchKeyV2(JsonConvert.SerializeObject(pRt.pCheckLst), pRt.pCompNo, 'Y', ref strOut).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBlackListInfoByMatchKeyV2", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.AgentContext.GetAgentAccTypeLogResult> GetAgentAccTypeLog(GetAgentAccTypeLogRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetAgentAccTypeLogResult> _rtn = null;

            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetAgentAccTypeLog(pRt.pAgentCodeIn, pRt.pTop, pRt.pHasUpdate, pRt.pUpdDataAction, pRt.pFromDT, pRt.pToDT, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAccTypeLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.AgentContext.GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string CheckAgentAccAppFormVisibility(CheckAgentAccAppFormVisibilityRt pRt) {
            string _accAppFormVisibility = "N";
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _accAppFormVisibility = _dc.CheckAgentAccAppFormVisibility(pRt.pAgentCodeIn).FirstOrDefault().wAccAppFormVisibility;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckAgentAccAppFormVisibility", _ex);
                throw new Exception(_ex.Message);
            }
            return _accAppFormVisibility;
        }

        public Dictionary<string, List<GetLookUpItemListByTypesResult>> GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt, ref string pMsg) {
            Dictionary<string, List<GetLookUpItemListByTypesResult>> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(SUNERPConnectionString)) {
                    _rtnList = _dc.GetLookUpItemListByTypes(pRt.pRecTypes).GroupBy(r => r.RecType).ToDictionary(r => r.Key, r => r.ToList());
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.AgentContext.SetProcessImportManualAgentAccountTypeV4Result> SetProcessImportManualAgentAccountTypeV4(SetProcessImportManualAgentAccountTypeV4Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.SetProcessImportManualAgentAccountTypeV4Result> _rtn = null;

            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = pRt.pIsPreview ? "1" : "0",
                        NonceToken = "",
                        UpdDataSource = "PopUpAgentAccTypeImportPreviewViewModel",
                        UpdDataAction = "MANUAL_CHG_ACCT_TYPE",
                        UpdBy = pRt.pUpdBy,
                        SysRemark = ""
                    };
                    _rtn = _dc.SetProcessImportManualAgentAccountTypeV4(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(pRt.pImportData), ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessImportManualAgentAccountTypeV4", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSunPosExpTranListResult> GetSunPosExpTranList(GetSunPosExpTranListRt pRt, ref string pMsg) {
            List<GetSunPosExpTranListResult> _rtnList = new List<GetSunPosExpTranListResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSunPosExpTranList(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSunPosExpTranList", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetSunPosExpTranSummaryByAgentCageResult> GetSunPosExpTranSummaryByAgentCage(GetSunPosExpTranSummaryByAgentCageRt pRt, ref string pMsg) {
            List<GetSunPosExpTranSummaryByAgentCageResult> _rtnList = new List<GetSunPosExpTranSummaryByAgentCageResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSunPosExpTranSummaryByAgentCage(pRt.pAgentCodeIn, pRt.pAgentCodeIn_Auth, pRt.pExpType, pRt.pYearMth, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSunPosExpTranSummaryByAgentCage", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetSunPosExpTranDtlResult> GetSunPosExpTranDtl(GetSunPosExpTranDtlRt pRt, ref string pMsg) {
            List<GetSunPosExpTranDtlResult> _rtnList = new List<GetSunPosExpTranDtlResult>();

            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSunPosExpTranDtl(pRt.pAgentCodeIn, pRt.pAgentCodeIn_Auth, pRt.pExpType, pRt.pYearMth, pRt.pLineGrp, pRt.pCompNo, pRt.pCurrCode, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSunPosExpTranDtl", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<DataContext.SUNERP.AgentContext.SetUnlockFinanceAppAgentTelResult> SetUnlockFinanceAppAgentTel(SetUnlockFinanceAppAgentTelRt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.SetUnlockFinanceAppAgentTelResult> _rtn = null;

            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetUnlockFinanceAppAgentTel(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, pRt.pLockType, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUnlockFinanceAppAgentTel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.AgentContext.GetFinanceAppsAgentTelLockResult> GetFinanceAppsAgentTelLock(GetFinanceAppsAgentTelLockRt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.AgentContext.GetFinanceAppsAgentTelLockResult> _rtn = null;

            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFinanceAppsAgentTelLock(pRt.pAgentCodeIn, pRt.pType, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFinanceAppsAgentTelLock", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public string SetTranLogDetail(SetTranLogDetailRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTranLogDetailResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetTranLogDetail(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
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

        public List<GetTranLogDetailResult> GetTranLogDetail(GetTranLogDetailRt pRt, ref string pMsg) {
            List<GetTranLogDetailResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTranLogDetail(pRt.pTranLogRowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.AgentContext.CheckAccountInfoApplicationByAgentCodeInResult> CheckAccountInfoApplicationByAgentCodeIn(CheckAccountInfoApplicationByAgentCodeInRt pRt, ref string pMsg) {
            try {
                List<DataContext.SUNERP.AgentContext.CheckAccountInfoApplicationByAgentCodeInResult> _rtnList = new List<DataContext.SUNERP.AgentContext.CheckAccountInfoApplicationByAgentCodeInResult>();

                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CheckAccountInfoApplicationByAgentCodeIn(pRt.pAgentCodeIn, pRt.pAlteredAgentCodeIn).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CheckAccountInfoApplicationByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessAccountInfoApplication(SetProcessAccountInfoApplicationRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.SetProcessAccountInfoApplication(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.pAgentCodeIn, pRt.pAlteredAgentCodeIn,
                                                         pRt.pAgentDataJson ?? "", pRt.pAgentExtDataJson ?? "", pRt.pAgentAuthAccessJson ?? "",
                                                         pRt.pAllAlteredStr, pRt.pAllAlteredManageStr, pRt.pAppliedReason,
                                                         pRt.pDataChangedFieldJson, "", pRt.pUpdBy, pRt.pAuthBy, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessAccountInfoApplication", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentTel(FinAppSetAgentTelRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _dc.FinApp_SetAgentTel(pRt.BaseJson, pRt.AgenttelList, pRt.UpdBy, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentTel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetRocketChatLogout(FinAppSetRocketChatLogoutRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.AgentContext.AgentDataContext _dc = new DataContext.SUNERP.AgentContext.AgentDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;

                    //logout rocketchat
                    string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                    foreach (var item in pRt.data) {
                        if (item.SunBinding == 'N') {
                            AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                                CountryDialingCd = item.DialCode,
                                PhoneNo = item.Tel
                            };
                            AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            //should not affect errCode return even if have error when calling logout rocketchat
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRocketChatLogout", _ex);
                throw new Exception(_ex.Message);
            }
        }

    }


}
