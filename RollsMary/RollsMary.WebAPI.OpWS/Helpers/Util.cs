using Newtonsoft.Json;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Web;

namespace RollsMary.WebAPI.OpWS.Helpers {
    public class Util {
        /// <summary>
        /// Not CopyRowID
        /// </summary>
        /// <param name="CopyFrom"></param>
        /// <param name="CopyTo"></param>
        public static void CopyClassProperties(object CopyFrom, object CopyTo) {
            CopyClassProperties(CopyFrom, CopyTo, false);
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }

            return _rtn;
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

        public static string AddYearMonth(string YearMth, int NoOfMonth) {
            DateTime _currentSettleDt = (new DateTime(Convert.ToInt32(YearMth.Substring(0, 4)), Convert.ToInt32(YearMth.Substring(4, 2)), 1)).AddMonths(NoOfMonth);
            return _currentSettleDt.ToString("yyyyMM");
        }

        public string encodeToJson(object obj) {
            return JsonConvert.SerializeObject(obj);
        }

        public string encodeDBTableToJson(object obj) {
            string _json = JsonConvert.SerializeObject(obj);
            _json = _json.Replace("\"$id\":\"1\",", "");
            _json = _json.Substring(0, _json.IndexOf(",\"EntityKey\":")) + "}";
            return _json;
        }

        public object decodeJson(string json, Type _type) {
            return JsonConvert.DeserializeObject<object>(json);
        }

        public string chinese2unicode(string Str) {
            String Str_unicode = "";
            if (!string.IsNullOrEmpty(Str)) {
                for (int i = 0; i < Str.Length; i++) {
                    //将中文字符转为10进制整数，然后转为16进制unicode字符
                    if ((int)Str[i] > 255)
                        Str_unicode += "&#x" + ((int)Str[i]).ToString("x") + ";";
                    else
                        Str_unicode += Str[i];
                }
            }
            return Str_unicode;
        }

        public static string decode(String strData) {
            try {
                return strData;
                //strData = strData.Replace("SUNCITY", "=");
                //return System.Text.UTF8Encoding.UTF8.GetString(System.Convert.FromBase64String(strData));
                //return strData;
            } catch { return ""; }
        }

        public static decimal RoundRight(decimal NumberToRound, int DecimalPlaces) {
            decimal decTemp = Math.Round(NumberToRound, DecimalPlaces);
            string strNumber = NumberToRound.ToString();
            if (strNumber.Contains(".")) {
                strNumber = strNumber.Split('.')[1];
                if (strNumber.Length > DecimalPlaces) {
                    strNumber = strNumber.Substring(DecimalPlaces, 1);
                    if (strNumber == "5") {
                        decimal decAddOn = (decimal)(5 / (decimal)(Math.Pow(10, DecimalPlaces + 1)));
                        decTemp = Decimal.Round(NumberToRound + decAddOn, DecimalPlaces);
                    }
                }
            }
            return decTemp;
        }

        public static double RoundRight(double NumberToRound, int DecimalPlaces) {
            double decTemp = Math.Round(NumberToRound, DecimalPlaces);
            string strNumber = NumberToRound.ToString();
            if (strNumber.Contains(".")) {
                strNumber = strNumber.Split('.')[1];
                if (strNumber.Length > DecimalPlaces) {
                    strNumber = strNumber.Substring(DecimalPlaces, 1);
                    if (strNumber == "5") {
                        double decAddOn = (double)(5 / (double)(Math.Pow(10, DecimalPlaces + 1)));
                        decTemp = Math.Round(NumberToRound + decAddOn, DecimalPlaces);
                    }
                }
            }
            return decTemp;
        }

        public static NameValueCollection Decrpt_And_Convert(string _rawUrl, bool _needDecrpt = true) {
            string _key, _value;
            string _queryString = "";
            NameValueCollection _nameValCollect = new NameValueCollection();
            _queryString = _rawUrl;
            if (_queryString.IndexOf('?') >= 0) {
                _queryString = _queryString.Substring(_queryString.IndexOf('?') + 1);

                if (!_queryString.Equals("")) {
                    if (_needDecrpt) {
                        //SymCryptography _symCrpt;
                        //_symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        //_symCrpt.Salt = Resources.Lang.wSalt;
                        //_queryString = _symCrpt.Decrypt(_queryString);
                        _queryString = decode(_queryString);
                    }
                    //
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
            }
            return _nameValCollect;
        }

        public static string Decrpt_And_ConvertToString(string _rawUrl, bool _needDecrpt = true) {
            //string _key, _value;
            string _queryString = "";
            //NameValueCollection _nameValCollect = new NameValueCollection();
            _queryString = _rawUrl;
            if (_queryString.IndexOf('?') >= 0) {
                _queryString = _queryString.Substring(_queryString.IndexOf('?') + 1);

                if (!_queryString.Equals("")) {
                    if (_needDecrpt) {
                        //SymCryptography _symCrpt;
                        //_symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        //_symCrpt.Salt = Resources.Lang.wSalt;
                        //_queryString = _symCrpt.Decrypt(_queryString);

                        _queryString = decode(_queryString);
                    }
                    //
                    //string[] _arrKey = _queryString.Split('&');
                    //for (int i = 0; i < _arrKey.Length; i++)
                    //{
                    //    _key = (_arrKey[i].Split('='))[0].ToString();
                    //    _value = (_arrKey[i].Split('='))[1].ToString();
                    //    _nameValCollect.Add(_key, _value);
                    //}
                }
            }
            return _queryString;
        }

        //public static string XmlResponse(apiUOResult _result, bool pHaveLicence = true) {
        //    string _responseStr = string.Empty;
        //    HttpResponse _resp = HttpContext.Current.Response;
        //    _resp.ContentType = "text/xml";
        //    _resp.ContentEncoding = System.Text.Encoding.UTF8;
        //    _responseStr += "<?xml version=\"1.0\" encoding=\"UTF-8\"?>";
        //    _responseStr += "<ResultSet>";
        //    if (pHaveLicence) {
        //        _responseStr += "<ResponseCode>" + _result.wResponseCode + "</ResponseCode>";
        //        if (_result.wResponseCode == "0") {
        //            _responseStr += "<ErrorCode>" + _result.wErrorCode + "</ErrorCode>";
        //            _responseStr += "<Message>" + _result.wMessage + "</Message>";
        //        }
        //        else {
        //            // 存碼查詢
        //            if (_result.wStoreChip != null) _responseStr += "<Chips>" + _result.wStoreChip + "</Chips>";
        //            if (_result.wStoreCashChip != null) _responseStr += "<Cashchips>" + _result.wStoreCashChip + "</Cashchips>";
        //            // 卡交易接口, 禮品卡更新區號和手提號碼接口, 代理修改密碼接口, 代理卡號修改接口
        //            // 遊澳卡系統記錄 (交易編號)
        //            if (!string.IsNullOrEmpty(_result.wTxID)) _responseStr += "<TxNo>" + _result.wTxID + "</TxNo>";
        //            // 佣金總數查詢, X線Z線傭金查詢
        //            if (_result.wCommAmt != null) {
        //                _responseStr += "<Data>";
        //                _responseStr += "<yong>" + _result.wCommAmt + "</yong>";
        //                _responseStr += "</Data>";
        //            }
        //            // 食額查詢
        //            if (_result.DrinkCollect != null) {
        //                _responseStr += "<Data>";
        //                _responseStr += "<agents>";
        //                // loop for agent and Company
        //                foreach (apiUOAgentDrinkLst _agent in _result.DrinkCollect.GroupBy(q => q.wAgentCode).Select(g => g.FirstOrDefault())
        //                            .Select(z => new apiUOAgentDrinkLst() { wAgentCodeIn = z.wAgentCodeIn, wAgentCode = z.wAgentCode })) {
        //                    _responseStr += "<agent>";
        //                    _responseStr += "<agentCode>" + _agent.wAgentCode + "</agentCode>";
        //                    _responseStr += "<eatValues>";
        //                    foreach (apiUOAgentDrinkLst _rec in _result.DrinkCollect.Where(q => q.wAgentCodeIn == _agent.wAgentCodeIn)) {
        //                        _responseStr += "<eatValue>";
        //                        _responseStr += "<casino>" + _rec.wCompNo.ToString() + "</casino>";
        //                        _responseStr += "<year>" + _rec.wYear + "</year>";
        //                        _responseStr += "<month>" + _rec.wMonth + "</month>";
        //                        _responseStr += "<value>" + _rec.wDrinkAmt + "</value>";
        //                        _responseStr += "<used>" + _rec.wExpAmt + "</used>";
        //                        _responseStr += "<comm>" + _rec.wCommAmt + "</comm>";
        //                        _responseStr += "</eatValue>";
        //                    }
        //                    _responseStr += "</eatValues>";
        //                    _responseStr += "</agent>";
        //                }
        //                _responseStr += "</agents>";
        //                _responseStr += "</Data>";
        //            }
        //        }
        //    }
        //    else {
        //        _responseStr += "<ResponseCode>0</ResponseCode>";
        //        _responseStr += "<ErrorCode>1000</ErrorCode>";
        //        _responseStr += "<Message>No License</Message>";
        //    }
        //    _responseStr += "</ResultSet>";
        //    _resp.Write(_responseStr);
        //    _resp.Flush();

        //    return _responseStr;
        //}

        public static bool IsApiLicense_Ok(string pKey, string plicenseKey) {
            bool _ok = false;
            // For CRM
            if (pKey == "ACSRollex" && (plicenseKey == "26db0fb8-2462-4dde-9497-cf758d421d39")) {
                _ok = true;
            }
            // For UO APP
            if (pKey == "ACSUORollEx" && (plicenseKey == "slkdfh-dkas-1892363-ksajhdads-d8hdgfk")) {
                _ok = true;
            }

            return _ok;
        }

        public static void sendEmailByGmail(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient {
                Host = "smtp.gmail.com",
                Port = 587,
                EnableSsl = true,
                DeliveryMethod = SmtpDeliveryMethod.Network,
                UseDefaultCredentials = false,
                Credentials = new NetworkCredential(pUsername, pPassword)
            };

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
            } catch { }
            if (_message.To.Count > 0) {
                smtp.Send(_message);
            }
        }

        public static void sendEmailBySmtp(string pSmtpHost, string pPassword, string pFrom, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pFrom, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient {
                Host = pSmtpHost,
                Port = 25,
                EnableSsl = false,
                DeliveryMethod = SmtpDeliveryMethod.Network,
                UseDefaultCredentials = false
            };

            if (!string.IsNullOrEmpty(pPassword)) {
                smtp.Credentials = new NetworkCredential(pFrom, pPassword);
            }

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
            } catch { }

            if (_message.To.Count > 0) {
                smtp.Send(_message);
            }
        }

        public static void sendEmailByLocalHost(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient();
            smtp.UseDefaultCredentials = true;

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
                if (_message.To.Count > 0) {
                    smtp.Send(_message);
                }
            } catch { }
        }

        public const string STR_DATETIME = "yyyy-MM-dd HH:mm:ss";

        public static string DateTimeToString(DateTime? pDateTime) {
            return (pDateTime == null) ? "" : ((DateTime)pDateTime).ToString(STR_DATETIME);
        }

        public static DateTime? StringToDateTime(string pDateTimeStr, string format = STR_DATETIME) {
            DateTime _d;
            bool _s = DateTime.TryParseExact(pDateTimeStr, format, null, System.Globalization.DateTimeStyles.None, out _d);
            return _s ? _d : (DateTime?)null;
        }
    }

    public class apiUOResult {

        // 卡號關聯, 飛房按需同步接口, 佣金消費, 同步已被消費食額
        private string _responseCode;

        private string _errorCode;
        private string _message;

        // 存碼查詢
        private decimal? _storeChip;

        private decimal? _storeCashChip;

        // 卡交易接口, 禮品卡更新區號和手提號碼接口, 代理修改密碼接口, 代理卡號修改接口
        private string _txID;      // 遊澳卡系統記錄此筆卡消費的ID號(交易編號), 做參考記錄之用

        // 佣金總數查詢, VV線XX線ZZ線傭金查詢
        private decimal? _commAmt;

        // 食額查詢
        //private List<apiUOAgentDrinkLst> _drinkCollect;

        public string wResponseCode {
            get { return _responseCode; }
            set { _responseCode = value; }
        }

        public string wErrorCode {
            get { return _errorCode; }
            set { _errorCode = value; }
        }

        public string wMessage {
            get { return _message; }
            set { _message = value; }
        }

        public decimal? wStoreChip {
            get { return _storeChip; }
            set { _storeChip = value; }
        }

        public decimal? wStoreCashChip {
            get { return _storeCashChip; }
            set { _storeCashChip = value; }
        }

        public string wTxID {
            get { return _txID; }
            set { _txID = value; }
        }

        public decimal? wCommAmt {
            get { return _commAmt; }
            set { _commAmt = value; }
        }

        //public List<apiUOAgentDrinkLst> DrinkCollect {
        //    get { return _drinkCollect; }
        //    set { _drinkCollect = value; }
        //}
    }

    public enum AcsPageAction {
        NoAction,
        New,                // use at Wcf-CheckBeforeProcess check (save)
        Edit,               // use at Wcf-CheckBeforeProcess check (save)
        Delete,             // use at Wcf-CheckBeforeProcess check (delete)
        DeleteReturn,       // use at Wcf-CheckBeforeProcess check (deleteReturn)
        Print,
        Export,
        Save_And_Print,     // use at Wcf-CheckBeforeProcess check (save and print)
        ROLLING_EXIT,
        COMP_SHIFTCUT,
        OperateContinue,
        REVIEW
    }

    public enum AcsAuthFunction {
        AGENTAMEND_AUTH_EXCLUDE_DEPT,   // Exclude Role when authorize Agent Amendment
        VOIDMARKER_ROLE,                // Super Role 在不同更可Void回M, 正常只可Void本更
        IPAD_LOGIN_AUTH_EXCLUDE_DEPT,
        SETTLE_AUTH_DEPT_ROLE,          // 出糧時檢查用戶是否中央帳房
        POPUP_AGENTINFOLITE             // Popup 查數易
    }

    public enum SMSTypeList {
        SMS_IOU,
        SMS_IOURTN,
        SMS_IOU_OPERATE,
        SMS_IOURTN_OPERATE,
        SMS_IOU_FOREIGN,
        SMS_IOURTN_FOREIGN,
        SMS_TABLEROLL,
        SMS_STORE,
        SMS_CHIPI,
        SMS_MANUAL,
        SMS_ROLLDAILY,
        SMS_WELCOME,
        SMS_EXP,
        SMS_MONTHLYINT,
        SMS_IOUWARN
    }

    public enum ePrcs_PrcsType {
        SYNC,
        SYNC_DROP
    }

    public enum RecOperate {
        Del = 1,
        Ins = 2,
        Upd = 3
    }

    public enum AgentLockType {
        FIRST_SET_PWD,
        RESET_PWD,
        INSCHIPB,
        INSCHIPI,
        INSIOU,
        INS_SIOU,
        UPD_AGENT,
        AGENT_SUMMARY,
        AGENTCRMDASHBOARD,
        AGENTSUMMARYMAIN

    }

    internal static class RollexEncrypt {

        internal static byte[] GetHashKey(string hashKey) {
            // Initialise
            UTF8Encoding encoder = new UTF8Encoding();

            // Get the salt
            string salt = "RollexKing";
            byte[] saltBytes = encoder.GetBytes(salt);

            // Setup the hasher
            Rfc2898DeriveBytes rfc = new Rfc2898DeriveBytes(hashKey, saltBytes);

            // Return the key
            return rfc.GetBytes(16);
        }

        internal static string Encrypt(byte[] key, string dataToEncrypt) {
            // Initialise
            AesManaged encryptor = new AesManaged();

            // Set the key
            encryptor.Key = key;
            encryptor.IV = key;

            // create a memory stream
            using (MemoryStream encryptionStream = new MemoryStream()) {
                // Create the crypto stream
                using (CryptoStream encrypt = new CryptoStream(encryptionStream, encryptor.CreateEncryptor(), CryptoStreamMode.Write)) {
                    // Encrypt
                    byte[] utfD1 = UTF8Encoding.UTF8.GetBytes(dataToEncrypt);
                    encrypt.Write(utfD1, 0, utfD1.Length);
                    encrypt.FlushFinalBlock();
                    encrypt.Close();

                    // Return the encrypted data
                    return Convert.ToBase64String(encryptionStream.ToArray());
                }
            }
        }

        internal static string Decrypt(byte[] key, string encryptedString) {
            // Initialise

            AesManaged decryptor = new AesManaged();
            byte[] encryptedData = Convert.FromBase64String(encryptedString);
            // Set the key
            decryptor.Key = key;
            decryptor.IV = key;
            // create a memory stream
            using (MemoryStream decryptionStream = new MemoryStream()) {
                // Create the crypto stream
                using (CryptoStream decrypt = new CryptoStream(decryptionStream, decryptor.CreateDecryptor(), CryptoStreamMode.Write)) {
                    // Encrypt
                    decrypt.Write(encryptedData, 0, encryptedData.Length);
                    decrypt.Flush();
                    decrypt.Close();

                    // Return the unencrypted data
                    byte[] decryptedData = decryptionStream.ToArray();
                    return UTF8Encoding.UTF8.GetString(decryptedData, 0, decryptedData.Length);
                }
            }
        }
    }

    public static class StringConvert {
        private const uint LCMAP_FULLWIDTH = 0x00800000;
        private const uint LOCALE_SYSTEM_DEFAULT = 0x0800;
        private const uint LCMAP_HALFWIDTH = 0x00400000;

        public static string ToFullWidth(string halfWidth) {
            StringBuilder sb = new StringBuilder(256);
            LCMapString(LOCALE_SYSTEM_DEFAULT, LCMAP_FULLWIDTH, halfWidth, -1, sb, sb.Capacity);
            return sb.ToString();
        }

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
        private static extern int LCMapString(uint Locale, uint dwMapFlags, string lpSrcStr, int cchSrc, StringBuilder lpDestStr, int cchDest);
    }
}