using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

using System.Collections.Specialized;
using System.IO;
using System.Xml;
using System.Xml.Linq;
using System.Globalization;
using RollsMary.Share;
using Newtonsoft.Json;
using RollsMary.Share.Resources;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Web.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using AcsFabric.Data.Helper;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels;
using System.Security.Cryptography;
using System.Text;
using RollsMary.Share.Helper;

namespace RollsMary.Web.Api_For_UO {
    public partial class VerifyActionCode : System.Web.UI.Page {
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();
        int? __errCode = 0;
        string __errMsg = string.Empty;
        NameValueCollection __valCollect;
        private string AES_Key = "ACSJQRk9QTEpNVU1DWUZCRVFGV1VVT0ZOV1RRU1Nauo=";
        private string AES_IV = "UOlFLVEZZUFNaWlhPQ01ZT0lLWU5HTFJQVFNCRUJacs=";
        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    XElement __responseXml = new XElement("Empty");
                    string _postData = string.Empty;
                    string _actCode = string.Empty;

                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    if (__valCollect["actCode"] is string) _actCode = __valCollect["actCode"].ToString();
                    WriteApiLogRt _log = new WriteApiLogRt() {
                        pCompNo = 99,
                        pSrc = "UOApps",
                        pTranType = "I",
                        pApiName = "VerifyActionCode",
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        pPostData = _postData,
                        pFailCnt = 0,
                    };

                    if (!string.IsNullOrEmpty(_actCode)) {
                        string _plainActionCode = AES_decrypt(_actCode);
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        string _encrptActionCode = _symCrpt.Encrypt(_plainActionCode);
                        GetUsrByActionCodeResult _usr = new GetUsrByActionCodeResult();
                        List<GetUsrByActionCodeResult> _q = _WebApiInfo.GetUsrByActionCode(new GetUsrByActionCodeRt() { pActionCode = _encrptActionCode }, ref __errMsg);
                        if (_q.Where(q => q.wDept == "ROOM" || q.wDept == "MEMBER" || q.wDept == "FRONT" || q.wDept == "CAGE").Any()) {
                            _usr = _q.FirstOrDefault();
                        }

                        __responseXml = new XElement("result",
                                        new XElement("Code", "0"),
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Data",
                                            new XElement("exists", _usr.RowID > 0 ? "1" : "0"),
                                            new XElement("id", _usr.RowID),
                                            new XElement("groupCd", _usr.wRoleCd),
                                            new XElement("name", _usr.wCName)
                                            )
                                        );

                        _log.pResponse = __responseXml.ToString();
                        //Log
                        _logUtil.LogApi("VerifyActionCode", __startCallDate, __valCollect, __responseXml);
                        Response.Write(__responseXml.ToString());
                    }

                    _WebApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("VerifyActionCode", __startCallDate, __valCollect, string.Empty, ex);
                }
            }



        }

        //Refer To: http://blog.djekldevelopments.co.uk/?p=334
        private String AES_encrypt(String Input) {
            var aes = new RijndaelManaged();
            aes.KeySize = 256;
            aes.BlockSize = 256;
            aes.Padding = PaddingMode.PKCS7;
            aes.Key = Convert.FromBase64String(AES_Key);
            aes.IV = Convert.FromBase64String(AES_IV);

            var encrypt = aes.CreateEncryptor(aes.Key, aes.IV);
            byte[] xBuff = null;
            using (var ms = new MemoryStream()) {
                using (var cs = new CryptoStream(ms, encrypt, CryptoStreamMode.Write)) {
                    byte[] xXml = Encoding.UTF8.GetBytes(Input);
                    cs.Write(xXml, 0, xXml.Length);
                }

                xBuff = ms.ToArray();
            }

            String Output = Convert.ToBase64String(xBuff);
            return Output;
        }

        private String AES_decrypt(String Input) {
            RijndaelManaged aes = new RijndaelManaged();
            aes.KeySize = 256;
            aes.BlockSize = 256;
            aes.Mode = CipherMode.CBC;
            aes.Padding = PaddingMode.PKCS7;
            aes.Key = Convert.FromBase64String(AES_Key);
            aes.IV = Convert.FromBase64String(AES_IV);

            var decrypt = aes.CreateDecryptor();
            byte[] xBuff = null;

            try {
                using (var ms = new MemoryStream()) {
                    using (var cs = new CryptoStream(ms, decrypt, CryptoStreamMode.Write)) {
                        byte[] xXml = Convert.FromBase64String(Input);
                        cs.Write(xXml, 0, xXml.Length);
                    }

                    xBuff = ms.ToArray();
                }

                String Output = Encoding.UTF8.GetString(xBuff);
                return Output;
            } catch {
                return string.Empty;
            }
        }
    }
}