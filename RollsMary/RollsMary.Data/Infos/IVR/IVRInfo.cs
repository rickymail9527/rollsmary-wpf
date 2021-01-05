using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.IVRContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.IVR;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.IVR {

    public class IVRInfo {
        private string _ivrConnectionString = RollsMary.Data.Properties.Settings.Default.cisco_ivrConnectionString;
        private string _connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string _sunERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        Ipad3BoUtils _ipadUtils = new Ipad3BoUtils();

        private const string __publickey_SCService = "BgIAAACkAABSU0ExAAgAAAEAAQDVmGfxNNdy13KdvQP2Mf9z7gwGSGWRZcA3AP3JOHvYNAQvbTEf4LTyyE74Hvzu4GEuR/wPXUatkdDphHRlKMzppqU117u6mveYz3DaLPEuL9WnGdbEjCrt4ola+BROgvOAtvkQV7Sa5My12th75YDq1lHgH6DShjlm/M7eITMO1iLCgL25oUT+OkLqyWjsYtFdZx8yOo/VW3PL/tVn3b51DfccR4TGd3pUukVr/JjAUfXpShJXnZllcvrnUHcNUxZX39gTGnQEuh577xMl9urIsYP274S/yu/LXRxji4dNFl5Ex47K00/Nu9dgDd1xpcGWa6NW6HdmQSLkTEsKIijG";
        private const string __privatekey_SCService = "BwIAAACkAABSU0EyAAgAAAEAAQDVmGfxNNdy13KdvQP2Mf9z7gwGSGWRZcA3AP3JOHvYNAQvbTEf4LTyyE74Hvzu4GEuR/wPXUatkdDphHRlKMzppqU117u6mveYz3DaLPEuL9WnGdbEjCrt4ola+BROgvOAtvkQV7Sa5My12th75YDq1lHgH6DShjlm/M7eITMO1iLCgL25oUT+OkLqyWjsYtFdZx8yOo/VW3PL/tVn3b51DfccR4TGd3pUukVr/JjAUfXpShJXnZllcvrnUHcNUxZX39gTGnQEuh577xMl9urIsYP274S/yu/LXRxji4dNFl5Ex47K00/Nu9dgDd1xpcGWa6NW6HdmQSLkTEsKIijGa2v5p5zNvPEAn8W4kotXOoSF/MG6/keWhdeeL02Ax0lEwYEo8pXsLxXM7eDl+5fowvPq/mytgFm8LCrBKd5ZsHGIXzBnynqQVZ1qNaLCsIch+TQbm4jSssovWPk1THI9Wf2xIcVZcQjc+gRD5cXS06l+e68kh2nSL6LkLUlXEf2/XKKGMmqTg8orwPWcsgJEY3oSMmkG3tjdVoMsLP9jrakOZL8Y9MLxD07cw6TiH3PXWINLMCzVSAq9+m6e3VyoX6ikdeSGKj80DY5UcVQUADpXnU1SujaqWQDlsHVKMWfQogGoYpSbyOjPr/SJD6p9OIOtdj+7JVZXsDtJvOlzyLUJ6tJmxMInX/cQnmEe6MTmF3q1UAb8frcyidiXfs0Jxif0jqFtfErjRW0+10piRCa25vQ8xeFdkk59Nf03RhwstcwF3GF8dlsSzsnnfFKAFsOj0Hfej0tAFKH/6z8Zyay0fxm1IsJ6R3McIFp+ecI0z1wDBuEefuLbBLJKu+6X5TTgJijbg63hKdZAnk0wBAvbbjFVDX3PbEW8wZUGFpcRQonmSk0llACPSb+B9fBRDjQCx2owlUOuvL2CZBFMpnbC1CEO88m+8xULdWdlGTSmuMftBxcNeKr58Wy+lXjRY3VhTnPmVAfC9oDgojEkWBKIpbN29dSeOjRBFaHuP8HAx3AF4DHhQRHde/tvfkAeLIj4kbvjDg/D6eM80yQjMt1WfzLmdVeq3dy4PjBe8Jpza0j9ah5SerzhHdJkRC/A/MuRRSrkjBphXYEL+Yde9n50DCYdiGq/zNL2OOw0uLHrNIws2doYWAO96YO2SmIBFWIm/O/a6508hWwNdss7ve3ppAcJr0sv2akWGTFJr24Mwp6qYQDhmS+8fgVE/fVgfxPqa8zjhm2voKO9O19tZSuN31TkWQRqJhVCCQUjpLD1KRdDa4lmEOW6xFWWiskzTb5Z4oIUtfNsz6C4Bp7TSYcXerC5JIL+viQY2gUDeH8ZEI8fjbtUDh3R+IYPlgiZLFBau+CvcyCcdVIcRa4srXOGImdV/a1SH3H+/PzdO4O0hvEVJHGq2CaBKdzQHMbbyUv3t5SMBOkxR3Zuwtnk4xmGQNcyqtw+eNPS3w5svs63kH9C/j33JjjQW6VCpyZdah5l++Djn14Cpt5pnwQXK7x+ujrGgMxSJJ2DwEwPeKk=";

        private const string __pbx_Licence_Key = "90693E75-1D37-4411-832A-9BE00D20D178";

        private const string __privatekey_SCService_XML = "-----BEGIN RSA PRIVATE KEY-----"
                                                   + "MIIEwAIBADANBgkqhkiG9w0BAQEFAASCBKowggSmAgEAAoIBAQDGKCIKS0zkIkFm"
                                                   + "d+hWo2uWwaVx3Q1g17vNT9PKjsdEXhZNh4tjHF3L78q/hO/2g7HI6vYlE+97HroE"
                                                   + "dBoT2N9XFlMNd1Dn+nJlmZ1XEkrp9VHAmPxrRbpUenfGhEcc9w11vt1n1f7Lc1vV"
                                                   + "jzoyH2dd0WLsaMnqQjr+RKG5vYDCItYOMyHezvxmOYbSoB/gUdbqgOV72Nq1zOSa"
                                                   + "tFcQ+baA84JOFPhaieLtKozE1hmn1S8u8SzacM+Y95q6u9c1pabpzChldITp0JGt"
                                                   + "Rl0P/EcuYeDu/B74TsjytOAfMW0vBDTYezjJ/QA3wGWRZUgGDO5z/zH2A72dctdy"
                                                   + "1zTxZ5jVAgMBAAECggEBAKl4D0zAg50kUsyAxjq6frwrFwSfad6mAl6f4+D7ZR5q"
                                                   + "XSanQqVb0Dgm9z3+Qn+Qt86+bA7f0tN4PtyqMtdAhhnj5NnCbnZHMekEjJS390vJ"
                                                   + "28Yc0NwpgSbYqnEkFfGGtIM73fz8/nEfUq39VWcihnOtLK5FHFJ1nCBzr+C7WlAs"
                                                   + "mQiWD4b40R0OVLuNH48QGX94AwXaGCS+/oIkubB6F4dJ054GuKDPbPO1FILiWb5N"
                                                   + "M8mKllXEuuUQZolrQxcp9bCkIwUJQhUmagRZ5FTfjStlbV87vaOgr22G48xr6hN/"
                                                   + "YPX9RAV+vC+Z4QBhqp7CDG6vSTEZFqnZL0uvCQek6e0CgYEA/RFXSS3koi/SaYck"
                                                   + "r3t+qdPSxeVDBPrcCHFZxSGx/Vk9ckw1+VgvyrLSiJsbNPkhh7DCojVqnVWQespn"
                                                   + "MF+IcbBZ3inBKiy8WYCtbP7q88Lol/vl4O3MFS/slfIogcFESceATS+e14WWR/66"
                                                   + "wfyFhDpXi5K4xZ8A8bzNnKf5a2sCgYEAyHPpvEk7sFdWJbs/dq2DOH2qD4n0r8/o"
                                                   + "yJuUYqgBotBnMUp1sOUAWao2ulJNnVc6ABRUcVSODTQ/KobkdaSoX6hc3Z5u+r0K"
                                                   + "SNUsMEuDWNdzH+Kkw9xOD/HC9Bi/ZA6prWP/LCyDVt3Y3gZpMhJ6Y0QCspz1wCvK"
                                                   + "g5NqMoaiXL8CgYEAl+67SrIE2+J+HuEGA1zPNMJ5flogHHNHesIitRl/tKzJGT/r"
                                                   + "/6EUQEuP3nfQo8MWgFJ858nOElt2fGHcBcy1LBxGN/01fU6SXeHFPPTmtiZEYkrX"
                                                   + "Pm1F40p8baGO9CfGCc1+l9iJMrd+/AZQtXoX5sToHmGeEPdfJ8LEZtLqCbUCgYEA"
                                                   + "wT/uoRVBNDqe1PV2s6WIElgkMaLggPbCB1Tmc05hdWPReJW+bPH5qngNFwftx7im"
                                                   + "NBllZ3ULFfO+yfMOIdTCdqZMEWSCvbyuQ5UwascCNA5R8PWBv0mPAJQlTUrmiUIR"
                                                   + "lxYGlcG8RWzPfQ1VMW7bCwQwTZ5A1inhrYPbKCbgNOUCgYEAvTvLdg1shTyd69rv"
                                                   + "/CZiFQFiSraD6b0DWBja2SyMNOuxuDTsOPbSzL9qiB0mDHR+9l6H+QuBXWEajOQq"
                                                   + "RZHL/MAvRGTSHeG8elIeav1Ia3Oa8F4wPrjc3apXdeYyf1bdMiMk0zzj6cMPDuO7"
                                                   + "kfiILB5Afm/7e90RQeEx4AVwx8A="
                                                   + "-----END RSA PRIVATE KEY-----";

        public IVRInfo() {
            InitSysInfo.Instance.Init();
        }

        public string SetAPIClickToDial(SetAPIClickToDialRt pRt, ref string pGuid, ref string pErrMsg) {
            string _response = "";
            string _url = "";
            string _apiKey = "";
            string _TelExt_Out = pRt.pTelExt_Out;

            string _guid = Guid.NewGuid().ToString();

            try {
                XElement pXML = null;

                List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                _lst.Add(new GetTelRequestResult() {
                    RowID = 0,
                    wKey = _guid,
                    wAgentCodeIn = pRt.pAgentCodeIn,
                    wTelExt_In = pRt.pTelExt_In ?? "",
                    wTelExt_Out = pRt.pTelExt_Out ?? "",
                    wTelNo = pRt.pTel,
                    wType = "CLICK_TO_DIAL",
                    wStatus = "",
                    wHasIVR = 'N',
                    wDuration = 0,
                    wUpdBy = pRt.pUpdBy
                });

                string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                int? _code = -1;
                string _msg = "";
                long? _rsltRID = -1;

                GetSysTable_IVRResult _sys_ClickToDial = new GetSysTable_IVRResult();
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);

                    /*                    
                    _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (string.IsNullOrEmpty(_url))
                        _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                    */

                    if (string.IsNullOrEmpty(pRt.pAppCode)) {
                        _sys_ClickToDial = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();
                    } else {
                        //OP#21393,APPS撥號用新的url
                        _sys_ClickToDial = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                    }

                    if (_sys_ClickToDial != null) {
                        _url = _sys_ClickToDial.wValue ?? "";
                        _TelExt_Out = (_sys_ClickToDial.wLocationGrp.Contains("[PREFIX]") == true
                                ? pRt.pTelExt_Out.PadLeft(8, '0')
                                : pRt.pTelExt_Out);

                    }

                    _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                }

                pGuid = _guid;

                if (_msg != "") {
                    throw new Exception(_msg);
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                if (string.IsNullOrEmpty(pRt.pAppCode)) {
                    //OP#21393,APPS撥號需要傳appcode
                    _url += "/clicktodial/register" + "?extension=" + _TelExt_Out + "&countrycode=" + pRt.pCountryCode + "&phonenum=" + pRt.pTel + "&api_key=" + _apiKey + "&guid=" + _guid.ToString();
                } else {
                    _url += "/sunpbx/ctd/register" + "?extension=" + _TelExt_Out + "&countrycode=" + pRt.pCountryCode + "&phonenum=" + pRt.pTel + "&api_key=" + _apiKey + "&guid=" + _guid.ToString() + "&appcode=" + pRt.pAppCode;
                }

                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    XElement _XML = null;
                    string _XMLStr = "";

                    //Set ePushData
                    string _statudCode = "1180";
                    List<GetPushDataResult> _lst = new List<GetPushDataResult>();
                    GetPushDataResult _data = new GetPushDataResult();
                    _data.RowID = 0;
                    _data.wType = "CISCO";
                    _data.wTarget = "T" + pRt.pTelExt_In;
                    _data.wKey = _guid;
                    _data.wDetails = _url;
                    _data.wStatusCode = _statudCode;
                    //call CISCO_GetLookUpLang because spq.GetLookUpLang is buggy
                    _data.wValue = "STATUS" + "|" + _guid + "|T" + pRt.pTelExt_In + "|" + _statudCode + "|" + "|" + _dc.CISCO_GetLookUpLang("CISCO_STATUS", _statudCode, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "";

                    _lst.Add(_data);

                    _XMLStr = Transform.ToXML(_lst).InnerXml;
                    _XML = XElement.Parse(_XMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    _dc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                }

                if (_url == "")
                    return _response;

                _response = Utils.PostDataToRESTSimpleUrl(_url, 5000, true, "SetAPIClickToDial");

                if (_response != null && _response.Contains("[Err]")) {
                    pErrMsg = _response;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            return _response;
        }

        public string SetAPIRedial(SetAPIRedialRt pRt, ref string pGuid, ref string pErrMsg) {
            string _response = "";
            string _url = "";
            string _apiKey = "";
            string _TelExt_Out = pRt.pTelExt_Out;

            string _guid = Guid.NewGuid().ToString();

            try {
                XElement pXML = null;

                List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                _lst.Add(new GetTelRequestResult() {
                    RowID = 0,
                    wKey = _guid,
                    wAgentCodeIn = pRt.pAgentCodeIn,
                    wTelExt_In = pRt.pTelExt_In ?? "",
                    wTelExt_Out = pRt.pTelExt_Out ?? "",
                    wTelNo = pRt.pTel,
                    wType = "REDAIL",
                    wStatus = "",
                    wHasIVR = 'N',
                    wDuration = 0,
                    wUpdBy = pRt.pUpdBy
                });

                string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                pXML = XElement.Parse(_pXMLStr);

                int? _code = -1;
                string _msg = "";
                long? _rsltRID = -1;

                GetSysTable_IVRResult _sys_ClickToDial = new GetSysTable_IVRResult();
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                    /*
                    _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (string.IsNullOrEmpty(_url))
                        _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                    */
                    if (string.IsNullOrEmpty(pRt.pAppCode)) {
                        _sys_ClickToDial = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();
                    } else {
                        //OP#21393,APPS撥號用新的url
                        _sys_ClickToDial = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                    }

                    if (_sys_ClickToDial != null) {
                        _url = _sys_ClickToDial.wValue ?? "";
                        _TelExt_Out = (_sys_ClickToDial.wLocationGrp.Contains("[PREFIX]") == true
                                ? pRt.pTelExt_Out.PadLeft(8, '0')
                                : pRt.pTelExt_Out);
                    }

                    _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                }

                pGuid = _guid;

                if (_msg != "") {
                    throw new Exception(_msg);
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                if (string.IsNullOrEmpty(pRt.pAppCode)) {
                    _url += "/clicktodial/redial"
                    + "?old_guid=" + pRt.pOldGuid
                    + "&extension=" + _TelExt_Out
                    + "&countrycode=" + pRt.pCountryCode
                    + "&phonenum=" + pRt.pTel
                    + "&guid=" + _guid.ToString()
                    + "&api_key=" + _apiKey;
                } else {
                    //OP#21393,APPS撥號,重撥和撥號的url是一樣的
                    _url += "/sunpbx/ctd/register"
                    + "?old_guid=" + pRt.pOldGuid
                    + "&extension=" + _TelExt_Out
                    + "&countrycode=" + pRt.pCountryCode
                    + "&phonenum=" + pRt.pTel
                    + "&guid=" + _guid.ToString()
                    + "&api_key=" + _apiKey
                    + "&appcode=" + pRt.pAppCode;
                }

                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    XElement _XML = null;
                    string _XMLStr = "";

                    //Set ePushData
                    string _oldStatudCode = "1000";
                    List<GetPushDataResult> _lst = new List<GetPushDataResult>();
                    GetPushDataResult _oldData = new GetPushDataResult();
                    _oldData.RowID = 0;
                    _oldData.wType = "CISCO";
                    //Temp target, for trace flow
                    _oldData.wTarget = "T" + pRt.pTelExt_In;
                    _oldData.wKey = pRt.pOldGuid;
                    _oldData.wDetails = _url;
                    _oldData.wStatusCode = _oldStatudCode;
                    //call CISCO_GetLookUpLang because spq.GetLookUpLang is buggy
                    _oldData.wValue = "STATUS" + "|" + pRt.pOldGuid + "|T" + pRt.pTelExt_In + "|" + _oldStatudCode + "|" + "|" + _dc.CISCO_GetLookUpLang("CISCO_STATUS", _oldStatudCode, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "";

                    _lst.Add(_oldData);

                    string _statudCode = "1180";
                    GetPushDataResult _data = new GetPushDataResult();
                    _data.RowID = 0;
                    _data.wType = "CISCO";
                    //Temp target, for trace flow
                    _data.wTarget = "T" + pRt.pTelExt_In;
                    _data.wKey = _guid;
                    _data.wDetails = _url;
                    _data.wStatusCode = _statudCode;
                    //call CISCO_GetLookUpLang because spq.GetLookUpLang is buggy
                    _data.wValue = "STATUS" + "|" + _guid + "|T" + pRt.pTelExt_In + "|" + _statudCode + "|" + "|" + _dc.CISCO_GetLookUpLang("CISCO_STATUS", _statudCode, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "";

                    _lst.Add(_data);

                    _XMLStr = Transform.ToXML(_lst).InnerXml;
                    _XML = XElement.Parse(_XMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    _dc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                }

                if (_url == "")
                    return _response;

                _response = Utils.PostDataToRESTSimpleUrl(_url, 5000, true, "SetAPIRedial");

                if (_response != null && _response.Contains("[Err]")) {
                    pErrMsg = _response;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            return _response;
        }

        public string SetAPIOtp(SetAPIOtpRt pRt, ref string pGuid, ref string pErrMsg) {
            string _response = "";

            string _url = "";
            string _apiKey = "";

            bool _newGuid = false;
            string _guid = "";
            string _otp = "";

            if (!string.IsNullOrEmpty(pRt.pGuid))
                _guid = pRt.pGuid;
            else {
                _guid = Guid.NewGuid().ToString();
                _newGuid = true;
            }

            try {
                int? _errCode = 0;
                string _errMsg = string.Empty;
                long? _rsltRID = -1;

                using (IVR_SunERPDataContext _dc = new IVR_SunERPDataContext(_sunERPConnectionString)) {
                    _dc.CommandTimeout = 15;

                    DateTime _now = DateTime.UtcNow;


                    _dc.CommandTimeout = 45;

                    RequestModels.IVR.BaseJsonModel _baseJsonModel = new RequestModels.IVR.BaseJsonModel() {
                        TestMode = 0,
                        NonceToken = "",
                        LastUpdDT = DateTime.UtcNow
                    };

                    SetRequestIdModel _setRequestIdModel = new SetRequestIdModel() {
                        LicenseKey = __pbx_Licence_Key, // license key for called started from PBX Api
                        RecType = "PBX_API",
                        ProcessType = "APPS_FORGOT_PASSWORD",
                        AppsId = "",
                        DialCode = pRt.pDialCode,
                        Tel = pRt.pTel,
                        AgentCodeIn = pRt.pAgentCodeIn,
                        AgentCodeIn_Auth = "",
                        ReferGuid = _guid,
                        PasswordType = "",
                        QueryStr = JsonConvert.SerializeObject(pRt),
                    };

                    List<Finance_SetRequestIdResult> _lst = _dc.Finance_SetRequestId(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, 'Y', ref _errCode, ref _errMsg).ToList();

                    if (_lst != null && _lst.Any() && _errCode == 0) {
                        long _requestId = _lst.Select(s => s.RequestId ?? 0).FirstOrDefault();

                        if (_requestId > 0) {
                            _otp = _dc.CISCO_GetOTP(_requestId).Select(s => s.OneTimePassword)?.FirstOrDefault() ?? "";
                        }
                    }
                }

                pGuid = _guid.ToString();

                if (_errMsg != "") {
                    throw new Exception(_errMsg);
                }

                GetSysTable_IVRResult _pbxURL = new GetSysTable_IVRResult();
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _pbxURL = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();

                    if (_pbxURL != null) {
                        _url = _pbxURL.wValue ?? "";
                    }

                    _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                _url += "/corepbx/pin/otp" + "?guid=" + pRt.pGuid + "&lang=" + pRt.pLang + "&api_key=" + _apiKey + "&appcode=SF" + "&otp=" + _otp;

                if (_url == "")
                    return _response;

                _response = Utils.PostDataToRESTSimpleUrl(_url, 5000, true, "SetAPIOtp");

                if (_response != null && _response.Contains("[Err]")) {
                    pErrMsg = _response;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            return _response;
        }

        public string SetAPIPinVerify(SetAPIPinVerifyRt pRt, ref string pGuid, ref string pErrMsg) {
            string _response = "";

            string _url = "";
            string _apiKey = "";

            bool _newGuid = false;
            string _guid = "";

            if (!string.IsNullOrEmpty(pRt.pGuid))
                _guid = pRt.pGuid;
            else {
                _guid = Guid.NewGuid().ToString();
                _newGuid = true;
            }

            try {
                if (_newGuid) {
                    XElement pXML = null;

                    List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                    _lst.Add(new GetTelRequestResult() {
                        RowID = 0,
                        wKey = _guid.ToString(),
                        wAgentCodeIn = pRt.pAgentCodeIn,
                        wTelExt_In = pRt.pTelExt_In ?? "",
                        wTelExt_Out = pRt.pTelExt_Out ?? "",
                        wTelNo = "+" + pRt.pCountryCode + "-" + pRt.pTel,
                        wType = "PIN_VERIFY",
                        wStatus = "",
                        wHasIVR = 'N',
                        wDuration = 0,
                        wUpdBy = 0
                    });

                    string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                        _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                    }

                    pGuid = _guid.ToString();

                    if (_msg != "") {
                        throw new Exception(_msg);
                    }
                } else {
                    using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                        GetTelRequestResult _tr = _dc.GetTelRequest(_guid).FirstOrDefault();
                        _tr.wAgentCodeIn = pRt.pAgentCodeIn;
                        _tr.wHasIVR = 'Y';

                        XElement pXML = null;

                        List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                        _lst.Add(_tr);

                        string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        int? _code = -1;
                        string _msg = "";
                        long? _rsltRID = -1;

                        if (_tr != null) {
                            _dc.SetTelRequest(pXML, 'U', 0, "", ref _code, ref _msg, ref _rsltRID);
                        }
                    }
                }

                GetSysTable_IVRResult _sys_ClickToDial = new GetSysTable_IVRResult();
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    /*
                    _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (string.IsNullOrEmpty(_url))
                        _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                    */
                    if (string.IsNullOrEmpty(pRt.pAppCode)) {
                        _sys_ClickToDial = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();
                    } else {
                        //OP#21393,APPS撥號用新的url
                        _sys_ClickToDial = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                    }
                    if (_sys_ClickToDial != null) {
                        _url = _sys_ClickToDial.wValue ?? "";
                    }

                    _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                //OP#21393,APPS撥號需要傳appcode
                if (string.IsNullOrEmpty(pRt.pAppCode)) {
                    _url += "/pin/login" + "?guid=" + pRt.pGuid + "&language=" + pRt.pLang + "&api_key=" + _apiKey;
                } else {
                    _url += "/sunpbx/pin/login" + "?guid=" + pRt.pGuid + "&language=" + pRt.pLang + "&api_key=" + _apiKey + "&appcode=" + pRt.pAppCode;
                }

                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    XElement _XML = null;
                    string _XMLStr = "";

                    //Set ePushData
                    string _statudCode = "0002";
                    List<GetPushDataResult> _lst = new List<GetPushDataResult>();
                    GetPushDataResult _data = new GetPushDataResult();
                    _data.RowID = 0;
                    _data.wType = "CISCO";
                    _data.wTarget = pRt.pTelExt_In;
                    _data.wKey = _guid;
                    _data.wDetails = _url;
                    _data.wStatusCode = _statudCode;
                    //call CISCO_GetLookUpLang because spq.GetLookUpLang is buggy
                    _data.wValue = "STATUS" + "|" + _guid + "|" + pRt.pTelExt_In + "|" + _statudCode + "|" + "|" + _dc.CISCO_GetLookUpLang("CISCO_STATUS", _statudCode, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "";

                    _lst.Add(_data);

                    _XMLStr = Transform.ToXML(_lst).InnerXml;
                    _XML = XElement.Parse(_XMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    _dc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                }

                if (_url == "")
                    return _response;

                _response = Utils.PostDataToRESTSimpleUrl(_url, 5000, true, "SetAPIPinVerify");

                if (_response != null && _response.Contains("[Err]")) {
                    pErrMsg = _response;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            try {
                int? _errCode = 0;
                string _errMsg = string.Empty;
                string _otp = "";

                using (IVR_SunERPDataContext _dc = new IVR_SunERPDataContext(_sunERPConnectionString)) {
                    _dc.CommandTimeout = 15;

                    DateTime _now = DateTime.UtcNow;


                    _dc.CommandTimeout = 45;

                    RequestModels.IVR.BaseJsonModel _baseJsonModel = new RequestModels.IVR.BaseJsonModel() {
                        TestMode = 0,
                        NonceToken = "",
                        LastUpdDT = DateTime.UtcNow
                    };

                    SetRequestIdModel _setRequestIdModel = new SetRequestIdModel() {
                        LicenseKey = "2AF5A105-84B9-4669-BD5E-8961DD623586", // license key for called started from PBX Api
                        RecType = "SFAPPS",
                        ProcessType = "IVR_APP",
                        AppsId = "",
                        DialCode = pRt.pCountryCode,
                        Tel = pRt.pTel,
                        AgentCodeIn = pRt.pAgentCodeIn,
                        AgentCodeIn_Auth = "",
                        ReferGuid = _guid,
                        PasswordType = "",
                        QueryStr = JsonConvert.SerializeObject(pRt),
                    };

                    List<Finance_SetRequestIdResult> _lst = _dc.Finance_SetRequestId(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, 'Y', ref _errCode, ref _errMsg).ToList();

                    if (_lst != null && _lst.Any() && _errCode == 0) {
                        long _requestId = _lst.Select(s => s.RequestId ?? 0).FirstOrDefault();

                        if (_requestId > 0) {
                            _otp = _dc.CISCO_GetOTP(_requestId).Select(s => s.OneTimePassword)?.FirstOrDefault() ?? "";
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            return _response;
        }

        public string SetAPIPinReset(SetAPIPinResetRt pRt, ref string pGuid, ref string pErrMsg) {
            string _response = "";
            string _url = "";
            string _apiKey = "";

            bool _newGuid = false;
            string _guid = "";

            if (!string.IsNullOrEmpty(pRt.pGuid))
                _guid = pRt.pGuid;
            else {
                _guid = Guid.NewGuid().ToString();
                _newGuid = true;
            }

            try {
                if (_newGuid) {
                    XElement pXML = null;

                    List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                    _lst.Add(new GetTelRequestResult() {
                        RowID = 0,
                        wKey = _guid.ToString(),
                        wAgentCodeIn = pRt.pAgentCodeIn,
                        wTelExt_In = pRt.pTelExt_In ?? "",
                        wTelExt_Out = pRt.pTelExt_Out ?? "",
                        wTelNo = "+" + pRt.pCountryCode + "-" + pRt.pTel,
                        wType = "PIN_" + pRt.pType,
                        wStatus = "",
                        wHasIVR = 'N',
                        wDuration = 0,
                        wUpdBy = 0
                    });

                    string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                        _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                    }

                    pGuid = _guid.ToString();

                    if (_msg != "") {
                        throw new Exception(_msg);
                    }
                } else {
                    using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                        GetTelRequestResult _tr = _dc.GetTelRequest(_guid).FirstOrDefault();
                        _tr.wAgentCodeIn = pRt.pAgentCodeIn;

                        XElement pXML = null;

                        List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                        _lst.Add(_tr);

                        string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        int? _code = -1;
                        string _msg = "";
                        long? _rsltRID = -1;

                        if (_tr != null) {
                            _dc.SetTelRequest(pXML, 'U', 0, "", ref _code, ref _msg, ref _rsltRID);
                        }
                    }
                }

                GetSysTable_IVRResult _sys_ClickToDial = new GetSysTable_IVRResult();
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    /*
                    _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).Select(s => s.wValue).FirstOrDefault() ?? "";
                    
                    if (string.IsNullOrEmpty(_url))
                        _url = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                    */

                    if (string.IsNullOrEmpty(pRt.pAppCode)) {
                        _sys_ClickToDial = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();
                    } else {
                        //OP#21393,APPS撥號用新的url
                        _sys_ClickToDial = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                    }
                    if (_sys_ClickToDial != null) {
                        _url = _sys_ClickToDial.wValue ?? "";
                    }

                    _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            try {
                //OP#21393,APPS撥號需要傳appcode
                if (string.IsNullOrEmpty(pRt.pAppCode)) {
                    _url += "/pin/reset" + "?guid=" + pRt.pGuid + "&language=" + pRt.pLang + "&api_key=" + _apiKey + "&type=" + pRt.pType.ToLower();
                } else {
                    _url += "/sunpbx/pin/reset" + "?guid=" + pRt.pGuid + "&language=" + pRt.pLang + "&api_key=" + _apiKey + "&type=" + pRt.pType.ToLower() + "&appcode=" + pRt.pAppCode;
                }

                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    XElement _XML = null;
                    string _XMLStr = "";

                    //Set ePushData
                    string _nextStatusCode = pRt.pType == "RESET" ? "0003" : "0010";
                    List<GetPushDataResult> _lst = new List<GetPushDataResult>();
                    GetPushDataResult _data = new GetPushDataResult();
                    _data.RowID = 0;
                    _data.wType = "CISCO";
                    _data.wTarget = pRt.pTelExt_In;
                    _data.wKey = _guid;
                    _data.wDetails = _url;
                    _data.wStatusCode = _nextStatusCode;
                    //call CISCO_GetLookUpLang because spq.GetLookUpLang is buggy
                    _data.wValue = "STATUS" + "|" + _guid + "|" + pRt.pTelExt_In + "|" + _nextStatusCode + "|" + "|" + _dc.CISCO_GetLookUpLang("CISCO_STATUS", _nextStatusCode, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "";

                    _lst.Add(_data);

                    _XMLStr = Transform.ToXML(_lst).InnerXml;
                    _XML = XElement.Parse(_XMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    _dc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                }

                if (_url == "")
                    return _response;

                _response = Utils.PostDataToRESTSimpleUrl(_url, 5000, true, "SetAPIPinReset");

                if (_response != null && _response.Contains("[Err]")) {
                    pErrMsg = _response;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                pErrMsg = _ex.Message;
            }

            return _response;
        }

        public List<GetPasswordByTokenResult> GetPasswordByToken(GetPasswordByTokenRt pRt, ref string pMsg) {
            List<GetPasswordByTokenResult> _rtnList = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_ivrConnectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPasswordByToken(pRt.bToken).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPasswordByToken_QueueResult> GetPasswordByToken_Queue(GetPasswordByToken_QueueRt pRt, ref string pMsg) {
            List<GetPasswordByToken_QueueResult> _rtnList = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_ivrConnectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetPasswordByToken_Queue(pRt.bToken).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetQueueMessageByTokenResult> GetQueueMessageByToken(GetQueueMessageByTokenRt pRt, ref string pMsg) {
            List<GetQueueMessageByTokenResult> _rtnList = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_ivrConnectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetQueueMessageByToken(pRt.bToken).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //Set   =============================================================================

        public List<Setdb_ivr1_bufferResult> Setdb_ivr1_buffer(Setdb_ivr1_bufferRt pRt, ref string pToken, ref int? pErrCode, ref string pMsg) {
            List<Setdb_ivr1_bufferResult> _rtnLst = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_ivrConnectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPasswordByTokenResult>(pRt.pIVRData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.Setdb_ivr1_buffer(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<Setdb_ivr_queueResult> Setdb_ivr_queue(Setdb_ivr_queueRt pRt, ref string pToken, ref int? pErrCode, ref string pMsg) {
            List<Setdb_ivr_queueResult> _rtnLst = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_ivrConnectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPasswordByToken_QueueResult>(pRt.pIVRData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.Setdb_ivr_queue(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetAppsLatestStatus(GetAppsLatestStatusRt pRt, ref List<SC_SetRequestIDResult> pSetRequestIDResult, ref string pMsg, ref string pGuid) {
            string _status = "A";
            string _processType = "";
            string _licenseKey = "";
            string _sunlicenseKey = "";
            string __errMsg = string.Empty;
            int? __errNo = 0;

            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    //Check Agent installed SunApp or not
                    string _sunAppAPI_URL = _dc.GetSysTable_ByItemCode_Base("APPIVR_URL").Select(s => s.wValue).FirstOrDefault();
                    string _sunAppAPI_TOKEN = _dc.GetSysTable_ByItemCode_Base("APPIVR_TOKEN").Select(s => s.wValue).FirstOrDefault();

                    int? __ApierrorCode = 0;
                    string __ApierrMsg = "";

                    Dictionary<string, string> _dict = new Dictionary<string, string>();
                    _dict.Add("token", _sunAppAPI_TOKEN);
                    _dict.Add("tel", pRt.pTelNo);
                    _dict.Add("tel_code", pRt.pCountryCode);
                    _dict.Add("agent_codein", pRt.pRequestAgentCodeIn);

                    string _response = Utils.SendPostRequest_SUNAPP(_sunAppAPI_URL + "/GetAppsLatestStatus", Utils.CreateFormattedPostRequest(_dict));

                    SUNAppResultModel _rsltModel = JsonConvert.DeserializeObject<SUNAppResultModel>(_response);

                    _dc.WriteApiLog(99, "apiSunApps", _sunAppAPI_URL + "/GetAppsLatestStatus", Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _response, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);

                    //if (_rsltModel == null || _rsltModel.code == "02") {
                    //    pMsg = _rsltModel == null ? "Failed to connect SunApp API" : (_rsltModel.message ?? "Failed to connect SunApp API");
                    //    return "T";
                    //}

                    if (string.IsNullOrEmpty(pRt.pGuid))
                        pRt.pGuid = Guid.NewGuid().ToString();

                    pGuid = pRt.pGuid;

                    switch (pRt.pAction) {
                        case "P":
                            _processType = IVRProcessType.IVR_PARTIAL.ToString();
                            break;
                        case "R":
                            _processType = IVRProcessType.IVR_RESET.ToString();
                            break;
                        case "C":
                            _processType = IVRProcessType.IVR_CHANGE.ToString();
                            break;
                    }

                    _licenseKey = _dc.GetSysTable_ByItemCode_Base("SUN_API_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault();

                    SetRequest _setRequest = new SetRequest();
                    List<SUN_APPIVR_Data> _appIVR_DataList = new List<SUN_APPIVR_Data>();
                    SUN_APPIVR_Data _appIVR_Data = new SUN_APPIVR_Data();
                    SetResetOTP _setResetOTP = new SetResetOTP();

                    _setRequest.license_key = _licenseKey;
                    _setRequest.sys_source = "SUN";
                    _setRequest.sys_function = _processType;
                    _setRequest.guid = pRt.pGuid;
                    _setRequest.agentcodein = pRt.pAgentCodeIn;
                    _setRequest.agentcodein_auth = pRt.pAgentCodeIn_Auth;
                    _setRequest.dial_code = pRt.pCountryCode;
                    _setRequest.tel = pRt.pTelNo;
                    _setRequest.verify_digits = pRt.pVerifyDigits;

                    _appIVR_Data.Ext_In = pRt.pExtIn;
                    _appIVR_Data.Ext_Out = pRt.pExtOut;
                    _appIVR_Data.action = pRt.pAction;

                    _setResetOTP.license_key = _licenseKey;
                    _setResetOTP.sys_source = "SUN";

                    _appIVR_DataList.Add(_appIVR_Data);
                    _setRequest.SUN_APPIVR_Data = _appIVR_DataList;

                    string _data = JsonConvert.SerializeObject(_setRequest);

                    List<SC_SetRequestIDResult> _resultLst = _dc.SC_SetRequestID(_licenseKey, "SUN", _processType, pRt.pAgentCodeIn, pRt.pAgentCodeIn_Auth, pRt.pGuid, _data, "", ref __errNo, ref __errMsg).ToList();

                    if (__errNo == 0 && _resultLst.Count > 0) {
                        //Set TelRequest
                        XElement pXML = null;

                        List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                        _lst.Add(new GetTelRequestResult() {
                            RowID = 0,
                            wKey = pRt.pGuid,
                            wAgentCodeIn = string.IsNullOrEmpty(pRt.pAgentCodeIn_Auth) ? pRt.pAgentCodeIn : pRt.pAgentCodeIn_Auth,
                            wTelExt_In = pRt.pExtIn ?? "",
                            wTelExt_Out = pRt.pExtOut ?? "",
                            wTelNo = pRt.pTelNo,
                            wType = _processType,
                            wStatus = "",
                            wHasIVR = 'N',
                            wDuration = 0
                        });

                        string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        int? _code = -1;
                        string _msg = "";
                        long? _rsltRID = -1;

                        _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);

                        //Set IVRAction
                        pSetRequestIDResult = _resultLst;

                        _sunlicenseKey = _dc.GetSysTable_ByItemCode_Base("APPIVR_TOKEN").Select(s => s.wValue).FirstOrDefault();

                        SetIVRAction _setIVRAction = new SetIVRAction();
                        _setIVRAction.token = _sunlicenseKey;
                        _setIVRAction.request_id = _resultLst.FirstOrDefault().wRequestID;
                        _setIVRAction.GUID = pRt.pGuid;
                        _setIVRAction.agent_codein = string.IsNullOrEmpty(pRt.pAgentCodeIn_Auth) ? pRt.pAgentCodeIn : pRt.pAgentCodeIn_Auth;
                        _setIVRAction.SMS_number = _resultLst.FirstOrDefault().wRequestID.ToString().Substring(6, 8);
                        _setIVRAction.action = pRt.pAction;
                        _setIVRAction.verify_digits = pRt.pVerifyDigits;
                        _setIVRAction.Tel_code = pRt.pCountryCode;
                        _setIVRAction.Tel = pRt.pTelNo;

                        string sctokenstr = "{\"requestId\":\"" + _resultLst.FirstOrDefault().wRequestID + "\" , "
                        + "\"ss\":\"SUN\" , "
                        + "\"sf\":\"" + _processType + "\" , "
                        + "\"agent\":\"" + pRt.pAgentCodeIn + "\" , "
                        + "\"vd\":\"" + pRt.pVerifyDigits + "\""
                        + "}";
                        _setIVRAction.sctoken = Share.Helper.API_Cryptography.Encrypt(__publickey_SCService, sctokenstr);

                        this.SetIVRAction(_setIVRAction);
                    } else {

                        pMsg = __errMsg;
                        return "T";
                    }
                }
                pMsg = "OK";
                return _status;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public void SetIVRAction(SetIVRAction _request) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            string pMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("APPIVR_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/SetIVRAction";

                    int _rtn = -1;

                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(_request), "SetIVRAction", 5000, true, "SetIVRAction");

                    if (!_res.StartsWith("[Err]")) {
                        ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                        if (_resObj != null) {
                            _rtn = _resObj.errCd;
                        }
                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }

                    _dc.WriteApiLog(99, "apiSunApps", _syncURL, JsonConvert.SerializeObject(_request), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SetApiAuthDoneResult> SetApiAuthDone(SetApiAuthDoneRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetApiAuthDoneResult> _rtnLst = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {

                    _rtnLst = _dc.SetApiAuthDone(pRt.pRequestID, pRt.pGUID, pRt.pIsSuccess, pRt.pQueryStr, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string PostAgentPasswordAction(PostAgentPasswordActionRt pRt, ref List<SC_SetRequestIDResult> pSetRequestIDResult, ref string pMsg, ref string pGuid) {
            string _status = "A";
            string _processType = "";
            string _licenseKey = "";
            string __errMsg = string.Empty;
            int? __errNo = 0;

            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    if (string.IsNullOrEmpty(pRt.pGuid))
                        pRt.pGuid = Guid.NewGuid().ToString();

                    pGuid = pRt.pGuid;

                    switch (pRt.pAction) {
                        case "P":
                            _processType = IVRProcessType.IVR_PARTIAL.ToString();
                            break;
                        case "R":
                            _processType = IVRProcessType.IVR_RESET.ToString();
                            break;
                        case "C":
                            //After checking call agent for RESET PW
                            _processType = IVRProcessType.IVR_PARTIAL_CHANGE.ToString();
                            break;
                    }

                    _licenseKey = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_API_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault();

                    SetRequest _setRequest = new SetRequest();
                    List<SUN_APPIVR_Data> _appIVR_DataList = new List<SUN_APPIVR_Data>();
                    SUN_APPIVR_Data _appIVR_Data = new SUN_APPIVR_Data();
                    SetResetOTP _setResetOTP = new SetResetOTP();

                    _setRequest.license_key = _licenseKey;
                    _setRequest.sys_source = "IPAD3BO";
                    _setRequest.sys_function = _processType;
                    _setRequest.guid = pRt.pGuid;
                    _setRequest.agentcodein = pRt.pAgentCodeIn;
                    _setRequest.agentcodein_auth = pRt.pAgentCodeIn_Auth;
                    _setRequest.tel = pRt.pTelNo;
                    _setRequest.verify_digits = pRt.pVerifyDigits;

                    _appIVR_Data.Ext_In = pRt.pExtIn;
                    _appIVR_Data.Ext_Out = pRt.pExtOut;
                    _appIVR_Data.Device = pRt.pDevice;
                    _appIVR_Data.action = pRt.pAction;

                    _setResetOTP.license_key = _licenseKey;
                    _setResetOTP.sys_source = "SUN";

                    _appIVR_DataList.Add(_appIVR_Data);
                    _setRequest.SUN_APPIVR_Data = _appIVR_DataList;

                    string _data = JsonConvert.SerializeObject(_setRequest);

                    List<SC_SetRequestIDResult> _resultLst = _dc.SC_SetRequestID(_licenseKey, "IPAD3BO", _processType, pRt.pAgentCodeIn, pRt.pAgentCodeIn_Auth, pRt.pGuid, _data, "", ref __errNo, ref __errMsg).ToList();

                    if (__errNo == 0 && _resultLst.Count > 0) {
                        //Set TelRequest
                        XElement pXML = null;

                        List<GetTelRequestResult> _lst = new List<GetTelRequestResult>();
                        _lst.Add(new GetTelRequestResult() {
                            RowID = 0,
                            wKey = pRt.pGuid,
                            wAgentCodeIn = string.IsNullOrEmpty(pRt.pAgentCodeIn_Auth) ? pRt.pAgentCodeIn : pRt.pAgentCodeIn_Auth,
                            wTelExt_In = pRt.pExtIn ?? "",
                            wTelExt_Out = pRt.pExtOut ?? "",
                            wTelNo = pRt.pTelNo,
                            wType = _processType,
                            wStatus = "",
                            wHasIVR = 'N',
                            wDuration = 0,
                            wUpdBy = pRt.pUpdBy
                        });

                        string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        int? _code = -1;
                        string _msg = "";
                        long? _rsltRID = -1;

                        _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);

                        //Set IVRAction
                        pSetRequestIDResult = _resultLst;

                        Ipad3Bo_PostAgentPasswordActionModel _postAgentPassword = new Ipad3Bo_PostAgentPasswordActionModel();
                        _postAgentPassword.ptoken = _resultLst.FirstOrDefault().wRequestID.ToString();
                        _postAgentPassword.pdevice = pRt.pDevice;
                        _postAgentPassword.pAction = pRt.pAction == "C" ? "P" : pRt.pAction;
                        _postAgentPassword.pverify_digits = pRt.pVerifyDigits;
                        _postAgentPassword.wAgentCode = pRt.pAgentCode;
                        _postAgentPassword.wAgentCodeIn = string.IsNullOrEmpty(pRt.pAgentCodeIn_Auth) ? pRt.pAgentCodeIn : pRt.pAgentCodeIn_Auth;
                        _postAgentPassword.wCName = pRt.pCName;
                        _postAgentPassword.wAccountType = pRt.pAccountType;
                        _postAgentPassword.wLanguage = pRt.pLanguage;

                        if (pRt.pSC_ON_OFF) {
                            _ipadUtils.SC_Ipad3Bo_PostAgentPasswordAction(_postAgentPassword, ref __errNo, ref __errMsg);
                        } else {
                            _ipadUtils.Ipad3Bo_PostAgentPasswordAction(_postAgentPassword, ref __errNo, ref __errMsg);
                        }

                        if (__errNo != 0) {
                            pMsg = __errMsg;
                            return "T";
                        }

                    } else {

                        pMsg = __errMsg;
                        return "T";
                    }
                }
                pMsg = "OK";
                return _status;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIVRActionVerifyRequestDtlResult> GetIVRActionVerifyRequestDtl(GetIVRActionVerifyRequestDtlRt pRt, ref string pMsg) {
            List<GetIVRActionVerifyRequestDtlResult> _rtnList = null;

            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _rtnList = _dc.GetIVRActionVerifyRequestDtl(pRt.pRowID, pRt.pIVRActionVerifyRequestRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIVRActionVerifyRequestDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessIVRActionVerifyRequestResult> SetProcessIVRActionVerifyRequest(SetProcessIVRActionVerifyRequestRt pRt, ref List<GetIVRActionVerifyRequestDtlResult> pDtlList, ref int? pErrCode, ref string pMsg) {
            List<SetProcessIVRActionVerifyRequestResult> _rtnLst = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    int? _errorCode = 0;
                    string _errorMsg = "";

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetIVRActionVerifyRequestModel>(pRt.pRequestLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pDtlXML = null;
                    string _pDtlXMLStr = Transform.ToXML<SetIVRActionVerifyRequestDtlModel>(pRt.pRequestDtlLst).InnerXml;
                    pDtlXML = XElement.Parse(_pDtlXMLStr);

                    _rtnLst = _dc.SetProcessIVRActionVerifyRequest(pXML, pDtlXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();

                    SetProcessIVRActionVerifyRequestResult _rtn = _rtnLst.FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode) && _rtn != null) {
                        List<GetIVRActionVerifyRequestDtlResult> _rtnList = _dc.GetIVRActionVerifyRequestDtl(-1, _rtn.RowID).ToList();
                        pDtlList = _rtnList;

                        try {

                            //下面要call api SetPlayActions
                            SetPlayActionRt _setPlayActionRt = new SetPlayActionRt();

                            List<SetPlayActionItem> _lisItem = new List<SetPlayActionItem>();
                            foreach (var item in _rtnList) {
                                SetPlayActionItem _actionitem = new SetPlayActionItem();
                                _actionitem.agent = item.wActionType != "TRANSFER" ? "" : (string.IsNullOrWhiteSpace(item.wToAgentCode_Old) ? item.wToAgentCode : item.wToAgentCode_Old);
                                _actionitem.from_agent = (string.IsNullOrWhiteSpace(item.wFrAgentCode_Old) ? item.wFrAgentCode : item.wFrAgentCode_Old);
                                _actionitem.to_agent = (string.IsNullOrWhiteSpace(item.wToAgentCode_Old) ? item.wToAgentCode : item.wToAgentCode_Old);
                                _actionitem.amount = item.wAmount;
                                _actionitem.currency = item.wCurrCode;
                                _actionitem.type = item.wActionType;
                                _actionitem.convert_amount = item.wSourceAmount;
                                _actionitem.convert_currency = item.wSourceCurrCode;

                                if (_actionitem.type == "MARKER_ROLL") {
                                    _actionitem.type = "MARKER";
                                } else if (_actionitem.type == "CHIPB_ROLL") {
                                    _actionitem.type = "DRAWCARD";
                                }
                                _lisItem.Add(_actionitem);
                            }
                            //var actionsJson = JsonConvert.SerializeObject(_lisItem);
                            SetIVRActionVerifyRequestModel _ivrItem = (pRt.pRequestLst != null && pRt.pRequestLst.Count() > 0) ? pRt.pRequestLst[0] : new SetIVRActionVerifyRequestModel();
                            string _apiKey = _dc.GetSysTable_IVR("CISCO_API_KEY", 0).Select(s => s.wValue).FirstOrDefault() ?? "";
                            string _language = "";
                            decimal _totAmt = 0;
                            string _totCurrCode = "";
                            decimal _ratio = 0;

                            switch (_ivrItem.wLang) {
                                case "MD":
                                    _language = "zh-CN";
                                    break;
                                case "EN":
                                    _language = "en";
                                    break;
                                case "KR":
                                    _language = "kr";
                                    break;
                                case "JP":
                                    _language = "jp";
                                    break;
                                case "TH":
                                    _language = "th";
                                    break;
                                case "VN":
                                    _language = "vn";
                                    break;
                                default:
                                    _language = "zh-HK";
                                    break;

                            }
                            if (_rtnList != null && _rtnList.Count() > 0) {
                                _totAmt = _rtnList.Select(s => s.wAmount).Sum();
                                _totCurrCode = _rtnList.Select(s => s.wCurrCode).Max();
                                _ratio = _rtnList.Select(s => s.wRatio).Max();
                            }

                            //要改為Json的方式  _url += "/setplayactions/notify" + "?guid=" + _guid.ToString() + "&language=" + language + "&api_key=" + _apiKey + "&actions=" + actionsJson;
                            _setPlayActionRt.pGuid = _ivrItem.wGuid;
                            _setPlayActionRt.pRequestRid = _rtn.RowID ?? 0;
                            _setPlayActionRt.pLanguage = _language;
                            _setPlayActionRt.pApiKey = _apiKey;
                            _setPlayActionRt.pActionItem = _lisItem;
                            _setPlayActionRt.pTotalAmount = _totAmt;
                            _setPlayActionRt.pTotalCurrency = _totCurrCode;
                            _setPlayActionRt.pRatio = _ratio;
                            string _url = "";
                            GetSysTable_IVRResult _sys_ClickToDial = new GetSysTable_IVRResult();
                            if (pRt.pIsAppSIP) {
                                //2018-10-08 21393 APPS也需要語音行動認證
                                _sys_ClickToDial = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                                if (_sys_ClickToDial != null) {
                                    _url = (_sys_ClickToDial.wValue ?? "") + "/sunpbx/cage/notify";//http://202.181.165.202/sunpbx/cage/notify
                                }
                            } else {
                                // 2018-08-01  SELECT * FROM dbo.mSysTable mst  WHERE mst.wItemCode LIKE 'CISCO_CLICK_TO_CALL_URL' 這個是IVR / CTD 使用的URL
                                //SetPlayAction 的URL 也想用這個方法去SET  分COMPNO / LOCATIONGRP
                                _sys_ClickToDial = _dc.GetSysTable_IVR("CISCO_CLICK_TO_CALL_URL", pRt.bMainCompNo).FirstOrDefault();
                                if (_sys_ClickToDial != null) {
                                    _url = _sys_ClickToDial.wValue ?? "";//http://10.201.102.70:8888/setplayactions/notify
                                    if (!_url.Contains("setplayactions")) {
                                        _url += "/setplayactions/notify";
                                    }
                                }
                            }

                            if (_url == "") {
                                pMsg = "Can Not Find The Set Action URL";
                            }

                            //要改為Json的方式  _url += "/setplayactions/notify" + "?guid=" + _guid.ToString() + "&language=" + language + "&api_key=" + _apiKey + "&actions=" + actionsJson;
                            SetPlayActionsRp rp = null;
                            string _responseStr = Utils.PostDataToRESTSimple(_url, JsonConvert.SerializeObject(_setPlayActionRt), "JSON2", 5000, true, "SetProcessIVRActionVerifyRequest");
                            if (!_responseStr.StartsWith("[Err]")) {
                                rp = JsonConvert.DeserializeObject<SetPlayActionsRp>(_responseStr);
                            }

                            byte[] bytes = Encoding.UTF8.GetBytes(JsonConvert.SerializeObject(_setPlayActionRt));
                            _dc.WriteApiLog(99, "SetPlayActions", _url, Encoding.Default.GetString(bytes)
                                , "O", "RollsMary", _responseStr, 0, _rtn.RowID, "C", DateTime.UtcNow.AddHours(8), "", ref _errorCode, ref _errorMsg);
                            if (rp == null || rp.status != "OK") {
                                pMsg = (rp == null ? "Set Action Error" : rp.message + "," + rp.error);
                            }
                        } catch (Exception _ex) {
                            pMsg = _ex.Message;
                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessIVRActionVerifyRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetIVRActionVerifyRequestByRowIDResult GetIVRActionVerifyRequestByRowID(GetByRowIdRt_IVR pRt, ref string pMsg) {
            GetIVRActionVerifyRequestByRowIDResult _rtn = null;

            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _rtn = _dc.GetIVRActionVerifyRequestByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIVRActionVerifyRequestByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetIVRActionVerifyRequestResult> SetIVRActionVerifyRequest(SetIVRActionVerifyRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetIVRActionVerifyRequestResult> _rtnList = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIVRActionVerifyRequestByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetIVRActionVerifyRequest(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIVRActionVerifyRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetApiLookUpRpModel> GetApiLookUp(GetApiLookUpRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetApiLookUpRpModel> _rtnLst = null;
            try {
                using (IVRDataContext _dc = new IVRDataContext(_connectionString)) {
                    List<ApiLookUpRequestModel> _dataLst = new List<ApiLookUpRequestModel>();
                    if (pRt.pDataLst != null) {
                        foreach (GetApiLookUpRtModel item in pRt.pDataLst) {
                            ApiLookUpRequestModel _data = new ApiLookUpRequestModel();
                            _data.agent_codein = item.wAgentCodeIn;
                            _data.tel_code = item.wDialCode?.Replace("+", "");
                            _data.tel = item.wTel?.Replace(item.wDialCode ?? "", "").Replace("-", "").Replace("+", "");

                            _dataLst.Add(_data);
                        }
                    }

                    string _url = "";
                    var _lookUpUrl = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_URL", 0).FirstOrDefault();
                    if (_lookUpUrl != null) {
                        _url = (_lookUpUrl.wValue ?? "") + "/sunpbx/sbc01/lookup";//http://202.181.165.202/sunpbx/sbc01/lookup
                    }

                    if (_url == "") {
                        pMsg = "Can Not Find The LookUp URL";
                    }

                    string _token = "";
                    var _lookToken = _dc.GetSysTable_IVR("APPSIP_LOOKUP_API_TOKEN", 0).FirstOrDefault();
                    if (_lookToken != null) {
                        _token = _lookToken.wValue ?? "";//2a667a11-ffa6-458a-a940-a46a6b07b60c
                    }

                    if (_token == "") {
                        pMsg = "Can Not Find The LookUp Token";
                    }

                    GetApiLookUpRequestModel _getApiLookUpRequest = new GetApiLookUpRequestModel();

                    _getApiLookUpRequest.token = _token;
                    _getApiLookUpRequest.data = _dataLst;

                    GetApiLookUpResponseModel _rp = null;
                    string _responseStr = Utils.PostDataToRESTSimple(_url, JsonConvert.SerializeObject(_getApiLookUpRequest), "JSON2", 5000, true, "GetApiLookUp");
                    if (!_responseStr.StartsWith("[Err]")) {
                        _rp = JsonConvert.DeserializeObject<GetApiLookUpResponseModel>(_responseStr);
                    }
                    if (_rp == null || _rp.code != 0) {
                        if (_rp != null && _rp.code != 0) {
                            pErrCode = _rp.code;
                        }
                        pMsg = (_rp == null ? "Call LookUp Error" : _rp.message + "," + _rp.detail);
                    } else {
                        if (_rp != null && _rp.result != null) {
                            _rtnLst = new List<GetApiLookUpRpModel>();
                            foreach (ApiLookUpResponseModel temp in _rp.result) {
                                GetApiLookUpRpModel _model = new GetApiLookUpRpModel() {
                                    wDialCode = temp.tel_code,
                                    wTel = temp.tel,
                                    wAgentCodeIn = temp.agent_codein,
                                    wExten = temp.exten,
                                    wStatus = temp.status,
                                    wCode = temp.code,
                                    wMessage = temp.message
                                };

                                _rtnLst.Add(_model);


                            }
                        }
                    }
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetApiLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }

    public class SetIVRAction {
        public string token { get; set; }
        public long request_id { get; set; }
        public string GUID { get; set; }
        public string agent_codein { get; set; }
        public string SMS_number { get; set; }
        public string action { get; set; }
        public string verify_digits { get; set; }
        public string Tel_code { get; set; }
        public string Tel { get; set; }
        public string sctoken { get; set; }
    }

    public class SetPlayActionsRp {
        public string status { get; set; }
        public string message { get; set; }
        public string error { get; set; }
    }

    public class SetPlayActionRt {
        [JsonProperty(PropertyName = "guid")]
        public string pGuid { get; set; }
        [JsonProperty(PropertyName = "request_rid")]
        public long pRequestRid { get; set; }
        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }
        [JsonProperty(PropertyName = "api_key")]
        public string pApiKey { get; set; }
        [JsonProperty(PropertyName = "actions")]
        public List<SetPlayActionItem> pActionItem { get; set; }
        [JsonProperty(PropertyName = "total_amount")]
        public decimal pTotalAmount { get; set; }
        [JsonProperty(PropertyName = "total_currency")]
        public string pTotalCurrency { get; set; }
        [JsonProperty(PropertyName = "percentage")]
        public decimal pRatio { get; set; }

    }

    public class SetPlayActionItem {
        public string type { get; set; }
        public string agent { get; set; }
        public string from_agent { get; set; }
        public string to_agent { get; set; }
        public decimal amount { get; set; }
        public string currency { get; set; }
        public decimal convert_amount { get; set; }
        public string convert_currency { get; set; }
    }
}