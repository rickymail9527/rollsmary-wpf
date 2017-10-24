using AcsFabric.Data.Helper;
using CRM.Data.DataContext.AgentDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Agent;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml;
using System.Xml.Linq;

namespace CRM.Data.Infos.Agent {
    public class AgentInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;

        #region AccountRelationshipsAnalysis
        public List<GetDownlineSettingsResult> GetDownlineSettings(GetDownlineSettingsRt pRt, ref string pMsg) {
            List<GetDownlineSettingsResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDownlineSettings(pRt.pwAgentCodeIn, pRt.pwForDownline, pRt.pwUplineSettingType, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDownlineSettings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountAnalysisResult> GetAccountAnalysis(GetAccountAnalysisRt pRt, ref string pMsg) {
            List<GetAccountAnalysisResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountAnalysis(pRt.pwAgentCodeIn, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAccountAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountAnalysisAgentInfoResult> GetAccountAnalysisAgentInfo(GetAccountAnalysisAgentInfoRt pRt, ref string pMsg) {
            List<GetAccountAnalysisAgentInfoResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountAnalysisAgentInfo(pRt.pwAgentCodeIn, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAccountAnalysisAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountAnalysisAgentRollingResult> GetAccountAnalysisAgentRolling(GetAccountAnalysisAgentRollingRt pRt, ref string pMsg) {
            List<GetAccountAnalysisAgentRollingResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountAnalysisAgentRolling(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAccountAnalysisAgentRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAccountRelationshipAnalysisResult> GetAccountRelationshipAnalysis(GetAccountRelationshipAnalysisRt pRt, ref string pMsg) {
            List<GetAccountRelationshipAnalysisResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountRelationshipAnalysis(pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.pAccount, pRt.pAccountId, pRt.pAccountCreatedDate, pRt.pAgentCode_Old, pRt.pLevel, pRt.pAccountType, pRt.pAccountCategory, pRt.pCreatedAccountLocation, pRt.pUplineAgent).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAccountRelationshipAnalysis", _ex);
                throw;
            }
        }

        public List<ActionAccountRelationshipsAnalysisResult> ActionAccountRelationshipsAnalysis(ActionAccountRelationshipsAnalysisRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<ActionAccountRelationshipsAnalysisResult> result = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = ToXML(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    result = _dc.ActionAccountRelationshipsAnalysis(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionAccountRelationshipsAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private static XmlDocument ToXML(ActionAccountRelationshipsAnalysisSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionAccountRelationshipsAnalysisSubRt>(pTransferModel, "ActionAccountRelationshipsAnalysisResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        private static void Set_SubAttribute<T>(T _rec, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            XmlNode _recNode = _xdoc.CreateElement(pElementName);

            foreach (var _fld in _tp) {
                if (_fld.GetValue(_rec, null) != null) {
                    // Model in TransferModel
                    if (_fld.GetValue(_rec, null) is SetAccountRelationshipDownlineSettingsResult) {
                        Set_SubAttribute((SetAccountRelationshipDownlineSettingsResult)_fld.GetValue(_rec, null), "SetAccountRelationshipDownlineSettingsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAccountRelationshipUplinerSettingsResult) {
                        Set_SubAttribute((SetAccountRelationshipUplinerSettingsResult)_fld.GetValue(_rec, null), "SetAccountRelationshipUplinerSettingsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAccountAnalysisResult) {
                        Set_SubAttribute((SetAccountAnalysisResult)_fld.GetValue(_rec, null), "SetAccountAnalysisResult", _xdoc, _rootNode);
                    } else {
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                    }
                }
            }
            _rootNode.AppendChild(_recNode);
        }

        private static void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            foreach (var _rec in pList) {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {
                        if (_fld.GetValue(_rec, null) is SetAccountRelationshipDownlineSettingsResult) {
                            Set_SubAttribute((SetAccountRelationshipDownlineSettingsResult)_fld.GetValue(_rec, null), "SetAccountRelationshipDownlineSettingsResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAccountRelationshipUplinerSettingsResult) {
                            Set_SubAttribute((SetAccountRelationshipUplinerSettingsResult)_fld.GetValue(_rec, null), "SetAccountRelationshipUplinerSettingsResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAccountAnalysisResult) {
                            Set_SubAttribute((SetAccountAnalysisResult)_fld.GetValue(_rec, null), "SetAccountAnalysisResult", _xdoc, _rootNode);
                        } else {
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                        }
                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private static XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);

            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is Byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }

        public List<GetAgentAuthList_ByAgentCodeInForPassenger_AgentResult> GetAgentAuthList_ByAgentCodeInForPassenger_Agent(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInForPassenger_AgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAgentAuthList_ByAgentCodeInForPassenger_Agent(pRt.pAgentCodeIn, pRt.pwType, pRt.pwStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCodeInForPassenger_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetUsers_ByDept_AgentResult> GetUsers_ByDept_Agent(GetUsers_ByDeptRt pRt, ref string pMsg) {
            List<GetUsers_ByDept_AgentResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsers_ByDept_Agent(pRt.pDept, pRt.pStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsers_ByDept_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Alteration Of Share

        public List<GetAlterationOfShareResult> GetAlterationOfShare(GetAlterationOfShareRt pRt, ref string pMsg) {
            List<GetAlterationOfShareResult> _rtnList = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAlterationOfShare(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAlterationOfShareResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAlterationOfShareResult> SetAlterationOfShare(SetAlterationOfShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAlterationOfShareResult> _rtnLst = null;
            try {
                using (AgentDataContext _dc = new AgentDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAlterationOfShareResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAlterationOfShare(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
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

        #endregion
    }
}
