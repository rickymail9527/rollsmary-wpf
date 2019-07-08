//using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SC.DataContext.Rollsmary_SyncDataContext;
using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Runtime.Serialization.Json;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using System.Xml.Serialization;
using Newtonsoft.Json;
using RollsMary.Share;

namespace RollsMary.WebAPI.SC.Service {
    public static class AcsUtils {

        private static string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        public static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
        public const int DefaultTimeOut = 300;
        public const string XmlTableListName = "List";
        public const string XmlTableName = "Item";

        /// <summary>
        /// Min 20s, Max 15min
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public static int GetTimeoutTime(BaseRt pRt) {
            try {
                int _deplayTime = (pRt != null) ? pRt.bDelayTime : -1;
                return GetTimeoutTime(_deplayTime);
            } catch (Exception) {
            }
            return DefaultTimeOut;
        }

        public static int GetTimeoutTime() {
            return GetTimeoutTime(-1);
        }

        public static int GetTimeoutTime(int bDelayTime) {
            int _defaultTimeout = DefaultTimeOut;
            try {
                int _timeOut = (bDelayTime / 1000) * (2 / 3);
                if (_timeOut < 20 || _defaultTimeout > 9000) {
                    _timeOut = _defaultTimeout;
                }

                return _timeOut;
            } catch (Exception _ex) {
                WriteEvtLog("", _ex);
            }
            return _defaultTimeout;
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }

            return _rtn;
        }

        public static XElement ToXElement<T>(this object obj) {
            using (var memoryStream = new MemoryStream()) {
                using (TextWriter streamWriter = new StreamWriter(memoryStream)) {
                    var xmlSerializer = new XmlSerializer(typeof(T));
                    xmlSerializer.Serialize(streamWriter, obj);
                    return XElement.Parse(Encoding.ASCII.GetString(memoryStream.ToArray()));
                }
            }
        }

        public static T FromXElement<T>(this XElement xElement) {
            using (var memoryStream = new MemoryStream(Encoding.ASCII.GetBytes(xElement.ToString()))) {
                var xmlSerializer = new XmlSerializer(typeof(T));
                return (T)xmlSerializer.Deserialize(memoryStream);
            }
        }

        public static void WriteEvtLog(string pSrc, Exception ex) {
            WriteEvtLog(string.Empty, pSrc, ex);
        }

        /// <summary>
        /// 用於Active Report 裏面Log and throw exception(@Data.Infos.Report.At.....Report.cs) 
        /// </summary>
        /// <param name="pSrc"></param>
        /// <param name="ex"></param>
        public static void ActiveReportLogAndThrowException(string pSrc, Exception ex) {
            WriteEvtLog(pSrc, ex);
            throw ex;
        }
        /// <summary>
        /// 用於Excel Report 裏面Log and throw exception(@Data.Infos.Report.Ex ....Report.cs) 
        /// </summary>
        /// <param name="pSrc"></param>
        /// <param name="ex"></param>
        public static void ExcelRptLogAndThrowException(string pSrc, Exception ex) {
            WriteEvtLog(pSrc, ex);
            throw ex;
        }


        public static void WriteEvtLog(string pType, string pSrc, Exception ex) {
            try {
                WriteEvtLog(pType, pSrc, ex, "");
                // _Log.Fatal(ex);
            } catch (Exception _ex) {// can not wirte data to database
                try {

                    _Log.Fatal(_ex);
                } catch { }
            }
        }

        public static void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pSrc = GetPrexString(pSrc, 30);
                pType = pType ?? string.Empty;
                pParam = pParam ?? string.Empty;
                string _exInfo = GetExceptionMsg(ex);
                string _info = pType + "\r\n" + _exInfo + "\r\n" + pParam;
                using (ApiSCDataContext _db = new ApiSCDataContext(connectionString)) {
                    _db.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pSrc ?? string.Empty, _info, ref _return, ref _msg);
                }
            } catch (Exception) {// can not wirte data to database
            }

            try {
                _Log.Fatal(ex);
            } catch (Exception) {
            }
        }

        public static string GetPrexString(string pStr, int pSize) {
            try {
                if (string.IsNullOrEmpty(pStr) || pStr.Trim().Length <= pSize) {
                    return pStr;
                }
                return pStr.Trim().Substring(0, pSize);
            } catch (Exception _ex) {
                _Log.Fatal(_ex);
            }
            return string.Empty;
        }

        public static void WriteEvtLog(string pType, string pSrc, string pLogInfo, string pParam, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                using (ApiSCDataContext _db = new ApiSCDataContext(connectionString)) {
                    _db.WriteErrorLog(bMainCompNo, pCompNo, pSrc, pType + "\r\n" + pLogInfo + "\r\n" + pParam, ref _return, ref _msg);
                }
            } catch (Exception _ex) {// can not wirte data to database
                _Log.Fatal(_ex);
            }
        }

        public static void WriteAuditLog(string bIp, string pAction, string pMsg, string pBy, int? pRowCnt) {
            // Write log to database
            try {
                //using (spDvnDataContext _dvnSpDbCtx = new spDvnDataContext())
                //{
                //    _dvnSpDbCtx.spzLogAudit(bIp, pAction, pMsg, pBy, pRowCnt, null, null, null, null);
                //}
                _Log.Trace(string.Format("bIp:{0} ... pAction:{1} ... pMsg:{2} ... pBy:{3} ... pRowCnt:{4}", bIp, pAction, pMsg, pBy, pRowCnt));
            } catch (Exception _ex) {// can not wirte data to database
                _Log.Fatal(_ex);
            }
        }

        /// <summary>
        /// 使用Token 的时候同时会更新其中的时间
        /// </summary>
        /// <param name="pUid"></param>
        /// <param name="bIp"></param>
        /// <param name="bToken"></param>
        /// <returns></returns>
        //public static void UpdateLoginToken(string pUserId, string bIp, string bToken) {
        //    try {
        //        string _msg = String.Empty;
        //        int _return = -1;
        //        if (string.IsNullOrWhiteSpace(pUserId) || string.IsNullOrWhiteSpace(bToken)) {
        //            _msg = ResultMsg.err_PARAMETER_ERROR.ToString();
        //        }
        //        using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //            // _return = _spDbCtx.spzUpdateLoginToken(pUserId, bIp, bToken, ref _msg);
        //            //臨時去掉
        //            _msg = ResultMsg.OK.ToString();
        //        }
        //        if (_msg != ResultMsg.OK.ToString()) {
        //            if (_msg == ResultMsg.err_TOKEN_INVALID.ToString()) {
        //                throw new RequestException(_msg);
        //            }
        //            throw new Exception(_msg);
        //        }
        //    }
        //    catch (RequestException _re) {
        //        throw _re;
        //    }
        //    catch (System.Exception ex) {
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "UpdateLoginToken", ex);
        //        throw ex;
        //    }
        //}

        /// <summary>
        /// 獲取 pLength 長度的隨機數
        /// </summary>
        /// <param name="pLength"></param>
        /// <returns></returns>
        public static int GetRndDigital(int pLength) {
            // Create a byte array to hold the random value.
            byte[] randomNumber = new byte[pLength / 2];

            // Create a new instance of the RNGCryptoServiceProvider.
            RNGCryptoServiceProvider Gen = new RNGCryptoServiceProvider();

            // Fill the array with a random value.
            Gen.GetNonZeroBytes(randomNumber);

            StringBuilder sb = new StringBuilder(pLength);
            int i;
            for (i = 0; i < randomNumber.Length; i++) {
                // 以16进制格式输出
                //sb.Append(String.Format("{0:X2}", randomNumber[i]));

                sb.Append(String.Format("{0}", Convert.ToInt32(randomNumber[i]).ToString()));
            }

            // Convert the byte to an integer value to make the modulus operation easier.
            int rand = Convert.ToInt32(sb.ToString());

            return rand;
        }

        public static double ConvertToUniversalMillis(DateTime datetime) {
            DateTime epoch = new DateTime(1970, 1, 1, 0, 0, 0, 0); //unix day zero
            DateTime utc = datetime.ToUniversalTime();
            TimeSpan diff = utc - epoch;
            return diff.TotalMilliseconds;
        }

        public static DateTime ConvertFromUniversalMillis(double millis) {
            DateTime epoch = new DateTime(1970, 1, 1, 0, 0, 0, 0); //unix day zero
            return epoch.AddMilliseconds(millis);
        }

        public static DateTime? ConvertFromString(string datetime) {
            DateTime? _datetime = null;
            try {
                if (!string.IsNullOrEmpty(datetime))
                    _datetime = Convert.ToDateTime(datetime);
            } catch (Exception) { _datetime = null; }
            return _datetime;
        }

        public static string AddPreZero(string pString, int num) {
            for (int i = 0; i < num - pString.Length;) {
                pString = "0" + pString;
            }
            return pString;
        }

        public static string getSignature(string request, string secretkey) {
            HashAlgorithm _hasher = new HMACSHA1(Encoding.UTF8.GetBytes(secretkey));
            byte[] _request = Encoding.UTF8.GetBytes(request);
            byte[] _digest = _hasher.ComputeHash(_request, 0, _request.Length);

            string _ret = Convert.ToBase64String(_digest);
            return _ret;
        }

        public static string getMD5Hash(string input) {
            MD5CryptoServiceProvider _md5 = new MD5CryptoServiceProvider();
            byte[] _bs = System.Text.Encoding.UTF8.GetBytes(input);
            _bs = _md5.ComputeHash(_bs);
            System.Text.StringBuilder s = new System.Text.StringBuilder();
            foreach (byte b in _bs) {
                s.Append(b.ToString("x2").ToLower());
            }
            string _ret = s.ToString();
            return _ret;
        }

        /// <summary>
        /// 獲取遠程 http 內容
        /// </summary>
        /// <param name="pUrl"></param>
        /// <param name="pFunction"></param>
        /// <param name="pMethod">POST || GET</param>
        /// <param name="pContentType">application/json || application/x-www-form-urlencoded</param>
        /// <param name="pEncoding"></param>
        /// <returns></returns>
        public static string GetHttp(string pUrl, string pFunction, string pMethod, string pContentType, string pJsonData, string pEncoding) {
            string StrHttp = "";
            try {
                if (pMethod.ToUpper().Equals("POST")) {
                    string _pCreateUrl = String.Empty;
                    string _pPostStr = String.Empty;
                    if (!pContentType.ToLower().Equals("application/json")) {
                        string[] TmpUrl = pUrl.Split('?');
                        _pPostStr = TmpUrl[TmpUrl.Length - 1];
                        _pCreateUrl = TmpUrl[0];
                    } else {
                        // Convert the date to JSON format.
                        // long ticks = (creationDate.ToUniversalTime().Ticks - (new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc)).Ticks) / 10000;

                        _pPostStr = pJsonData;
                        _pCreateUrl = pUrl + "/" + pFunction;
                    }
                    //Utils.WriteEvtLog(SysMsgType.ERROR.ToString(), _pPostStr, new Exception(_pCreateUrl), "");//观察数据用，要去掉
                    byte[] requestBytes = System.Text.Encoding.UTF8.GetBytes(_pPostStr);
                    HttpWebRequest httpReq = WebRequest.Create(_pCreateUrl) as HttpWebRequest;
                    httpReq.Timeout = 10000;
                    httpReq.Method = pMethod;
                    httpReq.Accept = pContentType;
                    httpReq.ContentType = pContentType;
                    httpReq.ContentLength = requestBytes.Length;

                    using (Stream requestStream = httpReq.GetRequestStream()) {
                        requestStream.Write(requestBytes, 0, requestBytes.Length);
                    }

                    HttpWebResponse res = (HttpWebResponse)httpReq.GetResponse();

                    using (Stream rspStm = res.GetResponseStream()) {
                        using (StreamReader sr = new StreamReader(rspStm, System.Text.Encoding.GetEncoding(pEncoding))) {
                            StrHttp = sr.ReadToEnd();
                        }
                    }
                } else {
                    HttpWebRequest httpReq = (HttpWebRequest)WebRequest.Create(pUrl);
                    httpReq.ContentType = pContentType;
                    httpReq.Timeout = 10000;
                    httpReq.Method = pMethod;
                    HttpWebResponse httpResq = (HttpWebResponse)httpReq.GetResponse();
                    StreamReader reader = new StreamReader(httpResq.GetResponseStream(), System.Text.Encoding.GetEncoding(pEncoding));
                    string respHTML = reader.ReadToEnd();
                    StrHttp = respHTML;
                    httpResq.Close();
                    httpResq = null;
                }
            } catch (Exception ex) {
                StrHttp = "";
                throw new Exception("过程GetHttp出错. URL: " + pUrl + " 错误描述:" + ex.Message);
            }
            return StrHttp;
        }

        /// <summary>
        /// 產生隨機密碼
        /// </summary>
        /// <param name="passwordLen">密碼長度</param>
        /// <param name="passwordType">使用數字/字符. DIGITAL,CHAR</param>
        /// <returns></returns>
        public static string GetRandomPassword(int passwordLen, PasswordType passwordType) {
            string randomChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
            string randomDigital = "0123456789";
            string randomTmp = String.Empty;
            string password = string.Empty;
            int randomNum;
            Random random = new Random();
            if (passwordType.Equals(PasswordType.DIGITAL))
                randomTmp = randomDigital;
            else if (passwordType.Equals(PasswordType.CHAR))
                randomTmp = randomChars;

            for (int i = 0; i < passwordLen; i++) {
                randomNum = random.Next(randomTmp.Length); //Next(int maxValue)  返回 大于等于零且小于 maxValue 的 32 位带符号整数
                password += randomTmp[randomNum];
            }
            return password;
        }

        /// <summary>
        /// 使用的時候判斷是否需要輸入密碼
        /// </summary>
        /// <param name="origanalAmt"></param>
        /// <param name="prodPwdAmt"></param>
        /// <returns></returns>
        public static bool checkNeedPwd(decimal origanalAmt, decimal prodPwdAmt) {
            if (prodPwdAmt <= 0)
                return true;
            return origanalAmt > prodPwdAmt;
        }

        /// <summary>
        /// 標準化Xml的命名，如果Array，則等于"/List/Item"，如果是一般的table，則等於"/Item"
        /// </summary>
        /// <param name="result"></param>
        /// <param name="tableName"></param>
        /// <returns></returns>
        public static string StandardXmlTableName(string result, string tableName) {
            string _pre = "<" + tableName;
            string _last = "</" + tableName + ">";
            string _lstPre = "<ArrayOf" + tableName;
            string _lstLast = "</ArrayOf" + tableName + ">"; ;
            if (result.ToLower().Contains(_lstPre.ToLower())) {
                result = VBReplace(result, _lstPre, "<" + XmlTableListName, 1, -1, StringCompareMethod.Text);
                result = VBReplace(result, _lstLast, "</" + XmlTableListName + ">", 1, -1, StringCompareMethod.Text);
            }

            result = VBReplace(result, _pre, "<" + XmlTableName, 1, -1, StringCompareMethod.Text);
            result = VBReplace(result, _last, "</" + XmlTableName + ">", 1, -1, StringCompareMethod.Text);
            return result;
        }

        #region "VBReplace"

        public enum StringCompareMethod {

            // Fields
            Binary = 0,

            Text = 1
        }

        internal static readonly CompareInfo m_InvariantCompareInfo = CultureInfo.InvariantCulture.CompareInfo;

        /// <summary>
        /// 使用 VB 的replace 方法進行字符串的不區分大小寫的替換功能
        /// </summary>
        /// <param name="Expression">原字符串表達式</param>
        /// <param name="Find">需要被替換的字符串</param>
        /// <param name="Replacement"></param>
        /// <param name="Start">開始查找的位置，默認為 1</param>
        /// <param name="Count">查找的字符串長度，默認為 -1</param>
        /// <param name="Compare">StringCompareMethod.Text </param>
        /// <returns></returns>
        public static string VBReplace(string Expression, string Find, string Replacement, int Start /* = 1 */, int Count /* = -1 */, StringCompareMethod Compare /* = 0 */) {
            string text1;
            try {
                if (Count < -1) {
                    throw new ArgumentException("Count 0", "Replace");
                }
                if (Start <= 0) {
                    throw new ArgumentException("Start 0", "Replace");
                }
                if ((Expression == null) || (Start > Expression.Length)) {
                    return null;
                }
                if (Start != 1) {
                    Expression = Expression.Substring(Start - 1);
                }
                if (((Find == null) || (Find.Length == 0)) || (Count == 0)) {
                    return Expression;
                }
                if (Count == -1) {
                    Count = Expression.Length;
                }
                text1 = Join(Split(Expression, Find, Count + 1, Compare), Replacement);
            } catch (Exception exception1) {
                throw exception1;
            }
            return text1;
        }

        public static string Join(string[] SourceArray, string Delimiter /* = " " */) {
            string text1;
            try {
                if (IsArrayEmpty(SourceArray)) {
                    return null;
                }
                if (SourceArray.Rank != 1) {
                    throw new ArgumentException("Rank not 1");
                }
                text1 = string.Join(Delimiter, SourceArray);
            } catch (Exception exception1) {
                throw exception1;
            }
            return text1;
        }

        private static bool IsArrayEmpty(Array ary) {
            if (ary == null) {
                return true;
            }
            return (ary.Length == 0);
        }

        public static string[] Split(string Expression, string Delimiter /* = " " */, int Limit /* = -1 */, StringCompareMethod Compare /* = 0 */) {
            string[] textArray1;
            try {
                int num2;
                if ((Expression == null) || (Expression.Length == 0)) {
                    return new string[1] { "" };
                }
                if (Limit == -1) {
                    Limit = Expression.Length + 1;
                }
                if (Delimiter == null) {
                    num2 = 0;
                } else {
                    num2 = Delimiter.Length;
                }
                if (num2 == 0) {
                    return new string[1] { Expression };
                }
                textArray1 = SplitHelper(Expression, Delimiter, Limit, (int)Compare);
            } catch (Exception exception1) {
                throw exception1;
            }
            return textArray1;
        }

        private static string[] SplitHelper(string sSrc, string sFind, int cMaxSubStrings, int Compare) {
            CompareInfo info1;
            int num2 = 0;
            CompareOptions options1;
            int num3;
            int num5 = 0;
            int num6 = 0;
            if (sFind == null) {
                num3 = 0;
            } else {
                num3 = sFind.Length;
            }
            if (sSrc == null) {
                num6 = 0;
            } else {
                num6 = sSrc.Length;
            }
            if (num3 == 0) {
                return new string[1] { sSrc };
            }
            if (num6 == 0) {
                return new string[1] { sSrc };
            }
            int num1 = 20;
            if (num1 > cMaxSubStrings) {
                num1 = cMaxSubStrings;
            }
            string[] textArray1 = new string[num1 + 1];
            if (Compare == 0) {
                options1 = CompareOptions.Ordinal;
                info1 = m_InvariantCompareInfo;
            } else {
                info1 = Thread.CurrentThread.CurrentCulture.CompareInfo;
                options1 = CompareOptions.IgnoreWidth | (CompareOptions.IgnoreKanaType | CompareOptions.IgnoreCase);
            }
            while (num5 < num6) {
                string text1;
                int num4 = info1.IndexOf(sSrc, sFind, num5, (int)(num6 - num5), options1);
                if ((num4 == -1) || ((num2 + 1) == cMaxSubStrings)) {
                    text1 = sSrc.Substring(num5);
                    if (text1 == null) {
                        text1 = "";
                    }
                    textArray1[num2] = text1;
                    break;
                }
                text1 = sSrc.Substring(num5, num4 - num5);
                if (text1 == null) {
                    text1 = "";
                }
                textArray1[num2] = text1;
                num5 = num4 + num3;
                num2++;
                if (num2 > num1) {
                    num1 += 20;
                    if (num1 > cMaxSubStrings) {
                        num1 = cMaxSubStrings + 1;
                    }
                    textArray1 = (string[])CopyArray((Array)textArray1, new string[num1 + 1]);
                }
                textArray1[num2] = "";
                if (num2 == cMaxSubStrings) {
                    text1 = sSrc.Substring(num5);
                    if (text1 == null) {
                        text1 = "";
                    }
                    textArray1[num2] = text1;
                    break;
                }
            }
            if ((num2 + 1) == textArray1.Length) {
                return textArray1;
            }
            return (string[])CopyArray((Array)textArray1, new string[num2 + 1]);
        }

        public static Array CopyArray(Array arySrc, Array aryDest) {
            if (arySrc != null) {
                int num2 = arySrc.Length;
                if (num2 == 0) {
                    return aryDest;
                }
                if (aryDest.Rank != arySrc.Rank) {
                    throw new InvalidCastException("");
                }
                int num9 = aryDest.Rank - 2;
                for (int num1 = 0; num1 <= num9; num1++) {
                    if (aryDest.GetUpperBound(num1) != arySrc.GetUpperBound(num1)) {
                        throw new ArrayTypeMismatchException("");
                    }
                }
                if (num2 > aryDest.Length) {
                    num2 = aryDest.Length;
                }
                if (arySrc.Rank > 1) {
                    int num4 = arySrc.Rank;
                    int num7 = arySrc.GetLength(num4 - 1);
                    int num6 = aryDest.GetLength(num4 - 1);
                    if (num6 != 0) {
                        int num5 = Math.Min(num7, num6);
                        int num8 = (arySrc.Length / num7) - 1;
                        for (int num3 = 0; num3 <= num8; num3++) {
                            Array.Copy(arySrc, (int)(num3 * num7), aryDest, (int)(num3 * num6), num5);
                        }
                    }
                    return aryDest;
                }
                Array.Copy(arySrc, aryDest, num2);
            }
            return aryDest;
        }

        #endregion "VBReplace"

        public static XElement GetXML<T>(T pValue) where T : class {
            try {
                List<T> _list = new List<T>();
                _list.Add(pValue);
                XmlDocument _xdoc = ToXML<T>(_list);
                return XElement.Parse(_xdoc.InnerXml);
            } catch (Exception ex) {
                throw ex;
            }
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
                                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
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

        /// <summary>
        /// Not CopyRowID
        /// </summary>
        /// <param name="CopyFrom"></param>
        /// <param name="CopyTo"></param>
        public static void CopyClassProperties(object CopyFrom, object CopyTo) {
            CopyClassProperties(CopyFrom, CopyTo, false);
        }

        public static void CopyClassProperties(object CopyFrom, object CopyTo, bool isCopyRowID) {
            PropertyInfo[] _properties = CopyTo.GetType().GetProperties();
            foreach (PropertyInfo _prop in _properties) {
                if ((_prop.Name != "RowID" || isCopyRowID) && _prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && CopyFrom.GetType().GetProperty(_prop.Name) != null) {
                    if (_prop.GetType() == CopyFrom.GetType().GetProperty(_prop.Name).GetType()) {
                        try {
                            Type _t = Nullable.GetUnderlyingType(_prop.PropertyType) ?? _prop.PropertyType;
                            object _value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                            object _safeValue = (_value == null) ? null : Convert.ChangeType(_value, _t);
                            _prop.SetValue(CopyTo, _safeValue, null);
                        } catch {
                        };
                    }
                }
            }
        }

        public static Int64 GetRowID(string pTableName, int? pCompNo) {
            //string _fromUO = "N";
            //string _fromCRM = "N";
            //int _fromIPadCompNo = -1;
            //int _fromRollexCompNo = -1;
            Int64 _rowID = 0;
            long? _nextRowId = 0;
            //int _return = -1;
            //if (HttpContextCurrentAppGet("gbFromUO") != null)
            //    _fromUO = HttpContextCurrentAppGet("gbFromUO").ToString();
            //if (HttpContextCurrentAppGet("gbFromCRM") != null)
            //    _fromCRM = HttpContextCurrentAppGet("gbFromCRM").ToString();
            //if (HttpContextCurrentAppGet("gbFromIPadCompNo") != null)
            //    _fromIPadCompNo = Convert.ToInt32(HttpContextCurrentAppGet("gbFromIPadCompNo"));
            //if (HttpContextCurrentAppGet("gbFromRollexCompNo") != null)
            //    _fromRollexCompNo = Convert.ToInt32(HttpContextCurrentAppGet("gbFromRollexCompNo"));

            //ObjectParameter _nextRowId = new ObjectParameter("rtn", typeof(Int64));
            //using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
            //    _spDbCtx.spaGetRowID(pCompNo, pTableName, 0, ref _nextRowId);
            //}
            //if (_fromUO == "Y") {
            //    ObjectContext.spaGetRowID(99, pTableName, 0, _nextRowId);
            //}
            //else if (_fromCRM == "Y") {
            //    ObjectContext.spaGetRowID(98, pTableName, 0, _nextRowId);
            //}
            //else if (_fromIPadCompNo > 0) {
            //    ObjectContext.spaGetRowID(_fromIPadCompNo, pTableName, 0, _nextRowId);
            //}
            //else if (_fromRollexCompNo > 0) {
            //    ObjectContext.spaGetRowID(_fromRollexCompNo, pTableName, 0, _nextRowId);
            //}
            //else {
            //    ObjectContext.spaGetRowID(GetCompMainNo(), pTableName, 0, _nextRowId);
            //}
            _rowID = Convert.ToInt64(_nextRowId.Value);
            return _rowID;
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = (ex.Message ?? string.Empty) + Environment.NewLine + "-------" + Environment.NewLine + (ex.StackTrace ?? string.Empty);
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message ?? string.Empty;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message ?? string.Empty;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message ?? string.Empty;
                        }
                    }
                }
            } catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }

        public static string SHA1(string code) {
            string _salt = Lang.wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            return _hash.Encrypt(code);
        }

        public static string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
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

        /// <summary>
        /// 返回值pErrCode 正確，並且pMsg IS NULL Or = "OK",return true  else return false
        /// </summary>
        public static bool IsOutputMessageOK(string pMsg, int? pErrCode = 0) {
            if (pErrCode == null || pErrCode == 0) {
                if (string.IsNullOrEmpty(pMsg)) {
                    return true;
                } else if (pMsg.ToUpper() == "OK") {
                    return true;
                }
            }

            return false;
        }





        #region Converter For SetTransferCentre

        public static XmlDocument TransferCentre_ToXML(TransferModel pTransferModel) {
            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<TransferModel>(new List<TransferModel>() { pTransferModel }, "TransferModel", _xdoc, _rootNode);

                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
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
                        if (_fld.GetValue(_rec, null) is List<TransferModelDtl>) {
                            Set_SubAttribute((List<TransferModelDtl>)_fld.GetValue(_rec, null), "TransferModelDtl", _xdoc, _rootNode);
                        }

                        // Model in TransferModel
                        else if (_fld.GetValue(_rec, null) is ChipTranDtl) {
                            Set_SubAttribute((ChipTranDtl)_fld.GetValue(_rec, null), "ChipTranDtl", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is IOUTranDtl) {
                            Set_SubAttribute((IOUTranDtl)_fld.GetValue(_rec, null), "IOUTranDtl", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is CapitalTranDtl) {
                            Set_SubAttribute((CapitalTranDtl)_fld.GetValue(_rec, null), "CapitalTranDtl", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<IOUTranSourceDtl>) {
                            Set_SubAttribute((List<IOUTranSourceDtl>)_fld.GetValue(_rec, null), "IOUTranSourceDtl", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<ChipTranMappingDtl>) {
                            Set_SubAttribute((List<ChipTranMappingDtl>)_fld.GetValue(_rec, null), "ChipTranMapping", _xdoc, _rootNode);
                        } else
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                    }
                }
                _rootNode.AppendChild(_recNode);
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
                    _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                }
            }
            _rootNode.AppendChild(_recNode);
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

        #endregion Converter For SetTransferCentre

        #region Func for TransferCentre

        public static string GetTranferName(string pTransferType, string pType) {

            switch (pTransferType) {
                case "CHIP":
                    if (pType == "B") {
                        return Lang.txtChipTranB;
                    } else {
                        return Lang.txtChipTranI;
                    }
                case "IOU":
                    if (pType == "IOU") {
                        return Lang.typeChipRtnType_IOU;
                    } else {
                        return Lang.typeChipRtnType_CH;
                    }
                case "SPIOU":
                    if (pType == "Y") {
                        return Lang.typeChipRtnType_Y;
                    } else {
                        return Lang.typeChipRtnType_F;
                    }
                case "CASH":
                    return Lang.txtCash;

                case "CAPITAL":
                    switch (pType) {
                        case "M":
                            return Lang.typeCAPITALDTL_Core;

                        case "H":
                            return Lang.typeCAPITALTRAN_H_DTL_Core;

                        case "F":
                            return Lang.typeCAPITALTRAN_F_DTL_Core;

                        case "S":
                            return Lang.typeCAPITALTRAN_S_DTL_Core;

                        case "C":
                            return Lang.typeCAPITALTRAN_C_DTL_Core;

                        case "Y":
                            return Lang.typeCAPITALTRAN_Y_DTL_Core;

                        case "O":
                            return Lang.typeCAPITALTRAN_O_DTL_Core;

                        case "G":
                            return Lang.typeCAPITALTRAN_G_DTL_Core;

                        default:
                            return "";
                    }
                case "IOUSTORE":
                    return Lang.global_txtIOUStore;
                default:
                    return "";
            }
        }


        #endregion

        #region SyncAppAgent

        public static XmlDocument JsonToXML(string json) {
            XmlDocument doc = new XmlDocument();

            using (var reader = JsonReaderWriterFactory.CreateJsonReader(Encoding.UTF8.GetBytes(json), XmlDictionaryReaderQuotas.Max)) {
                XElement xml = XElement.Load(reader);
                doc.LoadXml(xml.ToString());
            }

            return doc;
        }

        public static void ProcessSUNApp(object data) {
            var _apiLog = data as GetApiLogQueue_ReferRIDResult;
            string __res = string.Empty;
            string _postData = string.Empty;

            try {
               
                // if the data is json format, then DeserializeObject to dictionary and chanage to postformat
                if ((_apiLog.wPostData.Trim().StartsWith("{") && _apiLog.wPostData.Trim().EndsWith("}")) || (_apiLog.wPostData.Trim().StartsWith("[") && _apiLog.wPostData.Trim().EndsWith("]"))) {
                    Dictionary<string, string> _tmpDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(_apiLog.wPostData);
                    _postData = CreateFormattedPostRequest(_tmpDict);
                    //_apiLog.wPostData = CreateFormattedPostRequest(_tmpDict);
                } else {
                    _postData = _apiLog.wPostData;
                }

                __res = Utils.PostDataToRESTSimple(_apiLog.wQueryStr, _postData + (string.IsNullOrEmpty(_postData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")), "SUNApp");
                _apiLog.wResponse = __res;

                XmlDocument _xml = new XmlDocument();
                try {
                    //_xml.LoadXml(__res);
                    _xml = JsonToXML(__res);

                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_xml != new XmlDocument()) {
                    if (_apiLog.wApiName.StartsWith("v") || _apiLog.wApiName.StartsWith("SUN")) {
                        //這裡用status_code的原因看文檔： http://apidoc.qiji.tech
                        if (_xml.GetElementsByTagName("status_code").Count == 1) {
                            if (_xml.GetElementsByTagName("status_code").Item(0).InnerText.Equals("200")) {
                                _apiLog.wStatus = "C";
                            }
                        }

                        if (_apiLog.wStatus != "C") {
                            _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
                    } else {
                        if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                            if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                                _apiLog.wStatus = "C";
                            }
                            // The member already exists.
                            else if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1704")) {
                                _apiLog.wStatus = "C";
                            }
                        }


                        if (_apiLog.wStatus != "C") {
                            _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
                    }
                }

                _apiLog.wResponse = "sent time: " + DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss:ffffff") + " " + __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            new WebApiInfo().UpdateApiLog(_apiLog);

        }

        #endregion


    }
}