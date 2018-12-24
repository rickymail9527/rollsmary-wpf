using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Web;
using System.Xml;

namespace RollsMary.SysRetryProcess.Helper {
    public class ApiUtil {
        public static bool IsDebug = false;

        public static Dictionary<string, object> Decrpt_And_Convert(string _rawUrl, bool _needDecrpt = true) {
            string _key, _value;
            string _queryString = "";
            Dictionary<string, object> _nameValCollect = new Dictionary<string, object>();
            _queryString = _rawUrl;

            if (!_queryString.Equals("")) {
                string[] _arrKey = _queryString.Split('&');
                for (int i = 0; i < _arrKey.Length; i++) {
                    if (_arrKey[i].Contains('=')) {
                        _key = (_arrKey[i].Split('='))[0].ToString();
                        _value = HttpUtility.UrlDecode(_arrKey[i].Substring(_key.Length + 1));
                    } else {
                        _key = _arrKey[i];
                        _value = string.Empty;
                    }
                    _nameValCollect.Add(_key, _value);
                }
            }

            return _nameValCollect;
        }

        public static decimal? StringToDecimal(object pDecimalStr) {
            decimal result = 0;
            bool _s = decimal.TryParse(pDecimalStr.ToString(), out result);
            return _s ? result : (decimal?)null;
        }

        public static DateTime? StringToDateTime(string pDateTimeStr) {
            DateTime _d;
            bool _s = DateTime.TryParse(pDateTimeStr, out _d);
            return _s ? _d : (DateTime?)null;
        }

        public static int? StringToInt(object pIntStr) {
            int result;
            bool _s = Int32.TryParse(pIntStr.ToString(), out result);
            return _s ? result : (int?)null;
        }

        public static XmlDocument ToXML<T>(List<T> pList, string pRootName = "DataSet", string pElementName = "Record") where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            // string _xrecTemplate = "{0}=\"{1}\"";

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement(pRootName);
            _xdoc.AppendChild(_rootNode);
            try {
                foreach (var _rec in pList) {
                    XmlNode _recNode = _xdoc.CreateElement(pElementName);
                    foreach (var _fld in _tp) {
                        if (_fld.GetValue(_rec, null) != null) {
                            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);
                            if (_fld.GetValue(_rec, null) is DateTime)
                                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString("yyyy-MM-dd HH:mm:ss.ffffff");
                            else if (_fld.GetValue(_rec, null) is Byte[])
                                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
                            else
                                _attribute.Value = _fld.GetValue(_rec, null).ToString();
                            _recNode.Attributes.Append(_attribute);
                        }
                    }
                    _rootNode.AppendChild(_recNode);
                }
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }
    }
}
