using RollsMary.Data.DataContext;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.VIP {
    public class VIPInfo {
        private readonly string rmConnectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private readonly string crmConnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;

        #region Invoker
        private TResult Invoke<TResult>(string pConnectionString, Func<VIPDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new VIPDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"VIPInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> RM_Invoke<TResult>(Func<VIPDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.Invoke(rmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Invoke<TResult>(Func<VIPDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region VIP客戶
        public List<ActionVIPPersonResult> ActionVIPPerson(ActionVIPPersonRt pRt, ref long? pVIPPersonRid, ref int? pErrCode, ref string pMsg) {
            long? _vipPersonRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement pXMLVIPPerson = this.CastToXML(pRt.pVIPPersonLst, "DataSet", "Record");
            XElement pXMLVIPPersonAgent = this.CastToXML(pRt.pVIPPersonAgentLst, "DataSet", "Record");

            var _lst = this.CRM_Invoke(_dc => _dc.ActionVIPPerson(
                pXMLVIPPerson,
                pXMLVIPPersonAgent,
                pRt.bActionType,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _vipPersonRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pVIPPersonRid = _vipPersonRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetVIPPersonLstResult> GetVIPPersonLst(GetVIPPersonLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetVIPPersonLst(
                XElement.Parse(pRt.pFilterXML),
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetVIPPersonAgentByVIPPersonRidResult> GetVIPPersonAgentByVIPPersonRid(GetVIPPersonAgentByVIPPersonRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetVIPPersonAgentByVIPPersonRid(
                pRt.pVIPPersonRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthLstForVIPResult> GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetAgentAuthLstForVIP(
                pRt.pAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region VIP客戶生日
        public List<ActionBirthdayResult> ActionBirthday(ActionBirthdayRt pRt, ref long? pBirthdayRid, ref int? pErrCode, ref string pMsg) {
            long? _birthdayRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement pXMLBirthday = this.CastToXML(pRt.pBirthdayLst, "DataSet", "Record");
            XElement pXMLBirthdayGift = this.CastToXML(pRt.pBirthdayGiftLst, "DataSet", "Record");
            XElement pXMLBirthdayGiftImg = this.CastToXML(pRt.pBirthdayGiftImgLst, "DataSet", "Record");

            var _lst = this.CRM_Invoke(_dc => _dc.ActionBirthday(
                pXMLBirthday,
                pXMLBirthdayGift,
                pXMLBirthdayGiftImg,
                pRt.pBirthdayGiftImgLst?.FirstOrDefault()?.wFileData,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _birthdayRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBirthdayRid = _birthdayRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBirthdayLstResult> GetBirthdayLst(GetBirthdayLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayLst(
                XElement.Parse(pRt.pFilterXML),
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBirthdayGiftLstResult> GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayGiftLst(
                pRt.pBirthdayRid,
                pRt.pVIPPersonRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentFollowForVIPResult> GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt, ref string pMsg) {
            var _xmlAgentCodeIn = XElement.Parse($"<DataSet>{(pRt.pAgentCodeIn?.Length > 0 ? string.Join("", pRt.pAgentCodeIn.Select(item => $"<Record pAgentCodeIn=\"{item}\"/>")) : null)}</DataSet>");

            var _lst = this.CRM_Invoke(_dc => _dc.GetAgentFollowForVIP(
                _xmlAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 文檔
        public List<GetDocumentForVIPResult> GetDocumentForVIP(GetDocumentForVIPRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetDocumentForVIP(
                pRt.pRefRid,
                pRt.pRefTable
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Private XML Method
        private XElement CastToXML<T>(T pResult, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResult != null) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResult, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private XElement CastToXML<T>(List<T> pResultLst, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResultLst?.Count > 0) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResultLst, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private void Set_SubAttribute<T>(T pResult, string pElementName, XmlDocument _doc, XmlNode _rootNode) where T : class {
            var _tp = typeof(T).GetProperties().Where(prop => prop.CanWrite);

            XmlNode _recNode = _doc.CreateElement(pElementName);
            foreach (var _fld in _tp) {
                if (_fld.GetValue(pResult, null) != null) {
                    _recNode.Attributes.Append(Get_Attribute(_doc, pResult, _fld));
                }
            }
            _rootNode.AppendChild(_recNode);
        }

        private void Set_SubAttribute<T>(List<T> pResultLst, string pElementName, XmlDocument _doc, XmlNode _rootNode) where T : class {
            var _tp = typeof(T).GetProperties().Where(prop => prop.CanWrite);

            foreach (var pResult in pResultLst) {
                XmlNode _recNode = _doc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(pResult, null) != null) {
                        _recNode.Attributes.Append(Get_Attribute(_doc, pResult, _fld));
                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private XmlAttribute Get_Attribute<T>(XmlDocument _doc, T pResult, PropertyInfo prop) {
            XmlAttribute _attribute = _doc.CreateAttribute(prop.Name);
            var _value = prop.GetValue(pResult, null);

            if (_value is DateTime)
                _attribute.Value = ((DateTime)_value).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_value is byte[])
                _attribute.Value = (_value as byte[] == null) ? null : Convert.ToBase64String(_value as Byte[]);
            else if (_value is char)
                _attribute.Value = Regex.IsMatch(_value.ToString(), "[0-9A-Za-z]") ? _value.ToString() : null;
            else if (_value is Binary)
                _attribute.Value = string.Empty;
            else
                _attribute.Value = _value.ToString();

            return _attribute;
        }
        #endregion
    }
}
