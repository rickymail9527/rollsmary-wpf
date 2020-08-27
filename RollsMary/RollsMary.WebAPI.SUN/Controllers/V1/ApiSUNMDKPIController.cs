using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.DataContext.SUNMDKPIDataContext;
using RollsMary.WebAPI.SUNMDKPI.Models;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web.Http;
using System.Web.Http.Cors;
using System.Web.Http.Results;


namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNMDKPIController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        //Client RSA
        private const string __clientRSAPublic = "<RSAKeyValue><Modulus>s61klONCfMHpPdDOV042OhNqwd8IAWQYiEKO5efWZRzIyNQ6i1Zf005+s31eUsHgMEPmi20REwWIrwfR9ZcQLoObgkHh4rw+Y4Vq69X29IYUDRoW+EQpDF/VbnuGECg8qaebmVgqQJ+tSeAjxOSsKPo/LycY/OyTRhJoMjXtgo0=</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";
        private const string __clientRSAPrivate = "<RSAKeyValue><Modulus>s61klONCfMHpPdDOV042OhNqwd8IAWQYiEKO5efWZRzIyNQ6i1Zf005+s31eUsHgMEPmi20REwWIrwfR9ZcQLoObgkHh4rw+Y4Vq69X29IYUDRoW+EQpDF/VbnuGECg8qaebmVgqQJ+tSeAjxOSsKPo/LycY/OyTRhJoMjXtgo0=</Modulus><Exponent>AQAB</Exponent><P>3omeRZOEJMEsVuhinoGcbaA2V+xTf0xX9eawXrl44SF3ZknOjUludoDw0abYlpcXP0Jpv7AOJM2mPf4cUUyGsw==</P><Q>zrHodQ3xU61lOXxNEXdJRvOgut2j0DJFXamgI9jAcIKeuSz52YMl9/H5B9J8nEJR7eY8ygJd/eccfh9iUCBxvw==</Q><DP>z4rnWho+9oxWTuNB/nQAsNjndc6I/ML1kfdI677sdoJgubwB8BDY/Zo5fj2t55wX6T6GI2kNd9N3xH82Z7gIMw==</DP><DQ>xQ9VApSCaja8dSwPBgHmOOD5cm7xSQNEouGfrc1u21WNIhrBMiEZR+TIei6xYwDPv7JsbmQHXJTE03H0d1QXXQ==</DQ><InverseQ>XzFRp5JTYN60l29ne+AbPR2GqDMt9GUkz2Cx1OtYWolK6MgF3JCogYIg2Tu/KGNK/ARYLI6mT5dVD0rn0rvDvQ==</InverseQ><D>GrV1tCQsJ/tzPnshkRzRNsTYI8WRnRNSCj9KmqZh2lnzBtd1dGz8hZ6veuLx+H9VYhdV1/f4h8lUzh/teAJipyee0PcD/roL1HwF1z8WiwFde6qOKcw04ZkDVTdCl/cCazvbrSuT7xrKQKf9Ael/GH/WD6zGKFO5vfA/3n3+tYk=</D></RSAKeyValue>";
        //Server RSA
        private const string __serverRSAPublic = "<RSAKeyValue><Modulus>xwqTfTZto7ntNQcm90D3Ckt6IxjimwuamULw84VFluI9f6jYvTb1Pzu4xt8BiohYz3Rf2D8R7n3fdfuyUA/bkXHBHzLMT8cqxuultxTq4uET2VU8oaQRdVgXCs1rlOw7l/Hm53ggKADiE9kf4wr5AzUUS5RxRVxrxdP1zFASccU=</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";
        private const string __serverRSAPrivate = "<RSAKeyValue><Modulus>xwqTfTZto7ntNQcm90D3Ckt6IxjimwuamULw84VFluI9f6jYvTb1Pzu4xt8BiohYz3Rf2D8R7n3fdfuyUA/bkXHBHzLMT8cqxuultxTq4uET2VU8oaQRdVgXCs1rlOw7l/Hm53ggKADiE9kf4wr5AzUUS5RxRVxrxdP1zFASccU=</Modulus><Exponent>AQAB</Exponent><P>2pPomHP16PNAMVcCIcXL8ha4WpIXqSujPz8TdLHX/w4VUZA+2JcKRxHSqfmAyYV+ePUKgjfx7yz8X0AE/3hiUw==</P><Q>6R5mbmf+Miz/WsW7mc1Vg3o1/+S09xIbgdaDNPzuM8Rbp7he8OnyMBMVXZGqao+8wKW5oUmxi+6PXG/6EOwIhw==</Q><DP>rsbekikHVYJMridYuRCkh6vLNgDjko4mNwiE0ibzBCuKuHGTDzWXLkT+IpQzevCXtLib8owxlIJwOunCFVV5qQ==</DP><DQ>HfJk0DwVwJZdO2j5X5msKZayhyv3P2IZHIXVFyKC6y2HZLVfpO04yoo5DWsgDE5ovgrMHPcdks9TpVlRM4lO0w==</DQ><InverseQ>QeL+W3/KQB8IrRl5IHgXKW8s/V32L6aCstaEabE5pezPkQ1y78lKuhU40NlPj91UcWiecXtA/s8y1WyVY8Zx4A==</InverseQ><D>EaOuTnp0XP4tN3Xazi7DtfXabSHXc0Yj/VEhaXN2J1kFejrMenhUY7Y3Oeipik1rEXeOxutP+4LMOviDZPUC0EjspyY9tuIYTMb6rJ5uWIXepFR1E9uy94uKZXCFWwyzdPCzlnQTRxh921RHicNRjHeM3aP0mLQPGBbumLH8CkE=</D></RSAKeyValue>";

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        #region Token and Encryption
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GenTokenRp> GenToken([FromBody]GenTokenRt pRt) {
            GenTokenRp _rp = new GenTokenRp();
            DateTime _rtDatetime = new DateTime(1990, 1, 1);
            RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider();

            // sample cypher generation
            // ** Becareful that the plain text cannot longer than 128 bytes for RSA, therefore use csv format rather than json
            //_rsa.FromXmlString(__serverRSAPublic);
            //pRt.pCypher = Convert.ToBase64String(_rsa.Encrypt(Encoding.UTF8.GetBytes("2019-12-05 16:16:16,1000002276,201812,127.0.0.1"), true));

            //_rsa.FromXmlString(__serverRSAPublic);
            //pRt.pCypher = Convert.ToBase64String(_rsa.Encrypt(Encoding.UTF8.GetBytes("2019-12-05 16:16:16,1000001669,201812,127.0.0.1"), true));

            //_rsa.FromXmlString(__serverRSAPublic);
            //pRt.pCypher = Convert.ToBase64String(_rsa.Encrypt(Encoding.UTF8.GetBytes("2020-08-11 17:16:16,1000002133,201807,127.0.0.1"), true));

            try {
                _rsa.FromXmlString(__serverRSAPrivate);
                string _requestParamStr = Encoding.UTF8.GetString(_rsa.Decrypt(Convert.FromBase64String(pRt.pCypher), true));
                string[] _requestParamAry = _requestParamStr.Split(',');
                KPIRequestContent _KPIRequest = new KPIRequestContent() {
                    pRequestDt = DateTime.Parse(_requestParamAry[0]),
                    pUsrID = long.Parse(_requestParamAry[1]),
                    pYearMth = _requestParamAry[2],
                    pIp = _requestParamAry[3]
                };

                if ((DateTime.UtcNow - _KPIRequest.pRequestDt).TotalHours >= 1) {
                    throw new Exception("Request timeout, over 1 hour.");
                }

                string _token = Guid.NewGuid().ToString();

                _rsa.FromXmlString(__clientRSAPublic);
                //_rp.cypher_token = Convert.ToBase64String(_rsa.Encrypt(Encoding.Unicode.GetBytes(_token), true));
                _rp.token = _token;

                string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();
                ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                IDatabase _redisDB = _redis.GetDatabase(2);
                string _redisKey = string.Format("KPIToken_{0}", _token);
                _redisDB.StringSet(_redisKey, JsonConvert.SerializeObject(_KPIRequest), new TimeSpan(1, 0, 0));

                //Test Get Token Info back
                //KPIRequestContent _testRtn = GetTokenInfomation(_token);

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        private KPIRequestContent GetTokenInfomation(string pToken, ref int pErrorCode, ref string pErrorMsg) {
            KPIRequestContent _rtn = new KPIRequestContent();
            string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

            ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
            IDatabase _redisDB = _redis.GetDatabase(2);
            string _redisKey = string.Format("KPIToken_{0}", pToken);
            if (_redisDB.KeyExists(_redisKey)) {
                _rtn = JsonConvert.DeserializeObject<KPIRequestContent>(_redisDB.StringGet(_redisKey));
            }

            if (_rtn.pUsrID == 0) {
                pErrorCode = 999;
                pErrorMsg = "UsrID不可是 0";
                return _rtn;
            }

            pErrorCode = 0;
            return _rtn;
        }

        static public byte[] RSAEncrypt(byte[] DataToEncrypt, RSAParameters RSAKeyInfo, bool DoOAEPPadding) {
            try {
                byte[] encryptedData;
                //Create a new instance of RSACryptoServiceProvider.
                using (RSACryptoServiceProvider RSA = new RSACryptoServiceProvider()) {

                    //Import the RSA Key information. This only needs
                    //toinclude the public key information.
                    RSA.ImportParameters(RSAKeyInfo);

                    //Encrypt the passed byte array and specify OAEP padding.  
                    //OAEP padding is only available on Microsoft Windows XP or
                    //later.  
                    encryptedData = RSA.Encrypt(DataToEncrypt, DoOAEPPadding);
                }
                return encryptedData;
            }
            //Catch and display a CryptographicException  
            //to the console.
            catch (CryptographicException e) {
                Console.WriteLine(e.Message);

                return null;
            }

        }

        static public byte[] RSADecrypt(byte[] DataToDecrypt, RSAParameters RSAKeyInfo, bool DoOAEPPadding) {
            try {
                byte[] decryptedData;
                //Create a new instance of RSACryptoServiceProvider.
                using (RSACryptoServiceProvider RSA = new RSACryptoServiceProvider()) {
                    //Import the RSA Key information. This needs
                    //to include the private key information.
                    RSA.ImportParameters(RSAKeyInfo);

                    //Decrypt the passed byte array and specify OAEP padding.  
                    //OAEP padding is only available on Microsoft Windows XP or
                    //later.  
                    decryptedData = RSA.Decrypt(DataToDecrypt, DoOAEPPadding);
                }
                return decryptedData;
            }
            //Catch and display a CryptographicException  
            //to the console.
            catch (CryptographicException e) {
                Console.WriteLine(e.ToString());

                return null;
            }

        }

        #endregion

        //1.2 GetAgentSummaryDetail
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        [HttpPost]
        public JsonResult<GetAgentSummaryDetailRp> GetAgentSummaryDetail([FromBody]GetAgentSummaryDetailRt pRt) {
            GetAgentSummaryDetailRp _rp = new GetAgentSummaryDetailRp();
            List<GetAgentSummaryDetailDataModel> _rp_wLst = new List<GetAgentSummaryDetailDataModel>();
            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = new KPIRequestContent();

            if (pRt.pUsrID != null) {
                _token_data = new KPIRequestContent() { pUsrID = pRt.pUsrID ?? 0, pYearMth = pRt.pYearMth, pRequestDt = DateTime.Now };
            } else {
                _token_data = GetTokenInfomation(pRt.pToken, ref _errorCode, ref _errorMsg);

                if (_errorCode != 0) {
                    _rp.wCode = _errorCode;
                    _rp.wSuccess = false;
                    _rp.wMessage = _errorMsg;
                    return Json(_rp);
                }
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    _dc.CommandTimeout = 300;
                    List<SetProcessMDKPICommResult> _data = _dc.SetProcessMDKPIComm(_token_data.pUsrID, _token_data.pYearMth, 'Y', "API", "N").ToList();

                    if (_data.Count == 0) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = "No Data";
                        return Json(_rp);
                    }

                    SetProcessMDKPICommResult _headerData = _data.Where(a => a.wRecordType == 'H').FirstOrDefault();
                    List<SetProcessMDKPICommResult> _DetailData_RollType = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "RollType").OrderBy(o => o.wType).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_Location = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "Location").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_Marker = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "Marker").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_DataMiss = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "DataMiss").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_ReturnMRatio = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "MRatio").ToList();


                    List<CommByDataModel> _CommM = new List<CommByDataModel>();
                    List<ActiveDataModel> _ActiveLst = new List<ActiveDataModel>();
                    List<CommByDataModel> _CommByType = new List<CommByDataModel>();
                    List<CommByDataModel> _CommByLocation = new List<CommByDataModel>();
                    List<AgentMissDataModel> _AgentMiss = new List<AgentMissDataModel>();
                    List<GetAgentMarkerDataModel> _MarkerHdrLst = new List<GetAgentMarkerDataModel>();
                    List<GetAgentMarkerDataModel> _MarkerDtlLst = new List<GetAgentMarkerDataModel>();
                    List<DataMissAgentModel> _DataMissAgentLst = new List<DataMissAgentModel>();
                    List<DataReturnMRatioModel> _DataReturnMRatioModel = new List<DataReturnMRatioModel>();

                    if (_headerData == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = "No Data";
                        return Json(_rp);
                    }

                    foreach (SetProcessMDKPICommResult rollType in _DetailData_RollType) {
                        CommByDataModel RollTypeData = new CommByDataModel() {
                            wHeader = rollType.wDetailTitle,
                            wColor = rgbStringToHex(rollType.wColor),
                            wRate = rollType.wDetailRate.GetValueOrDefault(),
                            wCommAmt = (rollType.wRollCashComm + rollType.wRollIOUComm).GetValueOrDefault(),
                            wCommWinAmt = (rollType.wRollCashWinComm + rollType.wRollIOUWinComm).GetValueOrDefault(),
                            wCommLossAmt = (rollType.wRollCashLossComm + rollType.wRollIOULossComm).GetValueOrDefault(),
                            wCommAmt_CNY = (rollType.wRollCNYComm).GetValueOrDefault(),
                            wCommAmt_HKD = (rollType.wRollHKDComm).GetValueOrDefault()
                        };
                        _CommByType.Add(RollTypeData);
                    }

                    foreach (SetProcessMDKPICommResult Location in _DetailData_Location) {
                        CommByDataModel LocationData = new CommByDataModel() {
                            wHeader = Location.wDetailTitle,
                            wColor = rgbStringToHex(Location.wColor),
                            wRate = Location.wDetailRate.GetValueOrDefault(),
                            wCommAmt = (Location.wRollCashComm + Location.wRollIOUComm).GetValueOrDefault(),
                            wCommWinAmt = (Location.wRollCashWinComm + Location.wRollIOUWinComm).GetValueOrDefault(),
                            wCommLossAmt = (Location.wRollCashLossComm + Location.wRollIOULossComm).GetValueOrDefault(),
                            wCommAmt_CNY = (Location.wRollCNYComm).GetValueOrDefault(),
                            wCommAmt_HKD = (Location.wRollHKDComm).GetValueOrDefault()
                        };
                        _CommByLocation.Add(LocationData);
                    }

                    foreach (SetProcessMDKPICommResult _markerData in _DetailData_Marker) {
                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "D",
                            wCommAmt = 0,
                            wAgentCodeIn = _markerData.wAgentCodeIn,
                            wAgentCode_Display = _markerData.wAgentCode_Display,
                            wAgentCName = _markerData.wAgentCName,
                            wAgentNickName = _markerData.wAgentNickName,
                            wRefNo = _markerData.wRefNo,
                            wAmount = _markerData.wMarkerAmt ?? 0,
                            wAmountHKD = _markerData.wMarkerAmtHKD ?? 0,
                            wCurrCode = _markerData.wCurrCode,
                            wOutStandingAmt = _markerData.wOutStandingAmt ?? 0,
                            wOutStandingAmtHKD = _markerData.wOutStandingAmtHKD ?? 0,
                            wCheckOutDateTime = _markerData.wCurDateTime ?? null,
                            wLatestReturnDateTime = _markerData.wUpdDt ?? null,
                            wStatus = _markerData.wStatus.ToString(),
                            wOutStandingComm = _markerData.wOutStandingComm ?? 0,
                            wIsCurMthIOU = "N",
                            wIsCurMthRTN = "N"
                        };
                        _MarkerDtlLst.Add(Data);

                        if (Data.wLatestReturnDateTime != null) {
                            Data.wYear = Data.wLatestReturnDateTime?.Year.ToString();
                        }
                    }


                    foreach (SetProcessMDKPICommResult ReturnMData in _DetailData_ReturnMRatio) {
                        DataReturnMRatioModel ReturnMRatioData = new DataReturnMRatioModel() {
                            wStart = (ReturnMData.wStartDate ?? DateTime.UtcNow.AddHours(8)).Year.ToString(),
                            wEnd = (ReturnMData.wEndDate ?? DateTime.UtcNow.AddHours(8)).Year.ToString(),
                            wCurrReturnMAmt = 0,
                            //wRate_CurrReturnM = 0,
                            wTtlReturnMAmt = ReturnMData.wSettleMarkerAmt.GetValueOrDefault(),
                            wRate_TtlReturnM = ReturnMData.wMarkerAmtHKD == null || ReturnMData.wMarkerAmtHKD == 0 ? 0 : ReturnMData.wSettleMarkerAmt.GetValueOrDefault() / ReturnMData.wMarkerAmtHKD.GetValueOrDefault() * 100,
                            wOutstandingM = ReturnMData.wOutStandingAmt.GetValueOrDefault(),
                            wRate_OutstandingM = ReturnMData.wMarkerAmtHKD == null || ReturnMData.wMarkerAmtHKD == 0 ? 0 : ReturnMData.wOutStandingAmt.GetValueOrDefault() / ReturnMData.wMarkerAmtHKD.GetValueOrDefault() * 100,
                            wTotalMAmt = ReturnMData.wMarkerAmtHKD.GetValueOrDefault(),
                        };
                        _DataReturnMRatioModel.Add(ReturnMRatioData);
                    }

                    foreach (string _agentCodeIn in _MarkerDtlLst.Select(s => s.wAgentCodeIn).Distinct()) {
                        GetAgentMarkerDataModel _MarkerDtl = _MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).FirstOrDefault();
                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "H",
                            wCommAmt = 0,
                            wAgentCodeIn = _MarkerDtl.wAgentCodeIn,
                            wAgentCode_Display = _MarkerDtl.wAgentCode_Display,
                            wAgentCName = _MarkerDtl.wAgentCName,
                            wAgentNickName = _MarkerDtl.wAgentNickName,
                            wRefNo = "",
                            wAmount = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmountHKD)), //API SUMMARY出HKD
                            wAmountHKD = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmountHKD)),
                            wCurrCode = "HKD",
                            wOutStandingAmt = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmtHKD)), //API SUMMARY出HKD
                            wOutStandingAmtHKD = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmtHKD)),
                            wOutStandingComm = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingComm)),
                            wCheckOutDateTime = null,
                            wLatestReturnDateTime = _MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Max(d => d.wLatestReturnDateTime) ?? null,
                            wStatus = "",
                            wIsCurMthIOU = "N",
                            wIsCurMthRTN = "N"
                        };

                        if (Data.wLatestReturnDateTime != null) {
                            Data.wYear = Data.wLatestReturnDateTime?.Year.ToString();
                        }

                        _MarkerHdrLst.Add(Data);
                    }

                    foreach (SetProcessMDKPICommResult _DataMiss in _DetailData_DataMiss) {


                        DataMissAgentModel Data = new DataMissAgentModel() {
                            wAgentCodeIn = _DataMiss.wAgentCodeIn,
                            wAgentCode_Display = _DataMiss.wAgentCode_Display,
                            wAgentCName = _DataMiss.wAgentCName,
                            wAgentNickName = _DataMiss.wAgentNickName,
                            wMDBossCName = _DataMiss.wMDBossCName,
                            wMDBossNickName = _DataMiss.wMDBossNickName,
                            wAccountType = _DataMiss.wAccountType,
                            wFollowTeam = _DataMiss.wTeamName,
                            wFollowMember = _DataMiss.wSalesUsrCName,
                            wDetailRemark = _DataMiss.wDetailRemark,
                            wMissAgentRollHKD = _DataMiss.wMissAgentRollHKD ?? 0
                        };
                        _DataMissAgentLst.Add(Data);
                    }

                    _CommM.Add(new CommByDataModel() {
                        wHeader = Lang.global_txtRollTypeCodeCash,
                        wColor = rgbStringToHex(_headerData.wCommC_RateColor),
                        wRate = _headerData.wCommC_Rate.GetValueOrDefault(),
                        wCommAmt = _headerData.wCommC_Amt.GetValueOrDefault(),
                        wCommWinAmt = _headerData.wCommC_Win_Amt.GetValueOrDefault(),
                        wCommLossAmt = _headerData.wCommC_Loss_Amt.GetValueOrDefault(),
                    });

                    _CommM.Add(new CommByDataModel() {
                        wHeader = Lang.global_txtIOUTraceIncl_IOU,
                        wColor = rgbStringToHex(_headerData.wCommM_RateColor),
                        wRate = _headerData.wCommM_Rate.GetValueOrDefault(),
                        wCommAmt = _headerData.wCommM_Amt.GetValueOrDefault(),
                        wCommWinAmt = _headerData.wCommM_Win_Amt.GetValueOrDefault(),
                        wCommLossAmt = _headerData.wCommM_Loss_Amt.GetValueOrDefault(),
                    });

                    // 本月有入場
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCheckInThisMonth,
                        wColor = "7266BA",//rgbStringToHex(_headerData.wActiveRateColor),
                        wRate = _headerData.wActiveRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wActiveCount.GetValueOrDefault(),
                    });

                    // 本月有入場而且轉碼達標 (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCreditRollingRatioStd,
                        wColor = "322584",//rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wRate = ((_headerData.wActiveCount.GetValueOrDefault() - _headerData.wCreditRatioTargetCount.GetValueOrDefault()) / _headerData.wActiveCount.GetValueOrDefault()) * 100,
                        wCommAmt = _headerData.wActiveCount.GetValueOrDefault() - _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                    });

                    // 本月有入場, 轉碼不達標
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCreditRollingRatioNonStd,
                        wColor = "AFABC7",//rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wRate = (_headerData.wCreditRatioTargetRate.GetValueOrDefault() / _headerData.wActiveCount.GetValueOrDefault()) * 100,
                        wCommAmt = _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                    });

                    // 本月無入場
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtNoCheckInThisMonth,
                        wColor = "17B498",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = 100 - _headerData.wActiveRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault(),
                    });
                    // 準流失[90日內有來過] (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtAgentLossing,
                        wColor = "0A594B",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = (((_headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault()) - _headerData.wLossCount.GetValueOrDefault()) / (_headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault())) * 100,
                        wCommAmt = (_headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault()) - _headerData.wLossCount.GetValueOrDefault(),
                    });

                    //90日流失[90日內無入場] (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtAgentLost,
                        wColor = "73B29F",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = (_headerData.wLossCount.GetValueOrDefault() / (_headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault())) * 100,//_headerData.wLossRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wLossCount.GetValueOrDefault() / (_headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault()),
                    });


                    _AgentMiss.Add(new AgentMissDataModel() {
                        wHeader = Lang.txtMissAgentData,
                        wColor = rgbStringToHex(_headerData.wMissAgentRateColor),
                        wRate = _headerData.wMissAgentRate.GetValueOrDefault(),
                        wCount = _headerData.wMissAgentCount.GetValueOrDefault(),
                        wRollAmt = _headerData.wMissAgentRollHKD.GetValueOrDefault()
                    });

                    _AgentMiss.Add(new AgentMissDataModel() {
                        wHeader = Lang.txtNonMissAgentData,
                        wColor = rgbStringToHex(_headerData.wNonMissAgentRateColor),
                        wRate = _headerData.wNonMissAgentRate.GetValueOrDefault(),
                        wCount = _headerData.wNonMissAgentCount.GetValueOrDefault(),
                        wRollAmt = _headerData.wNonMissAgentRollHKD.GetValueOrDefault()
                    });

                    GetAgentSummaryDetailDataModel data = new GetAgentSummaryDetailDataModel() {
                        wTotalCommAmt = _headerData.wTotalCommAmt.GetValueOrDefault(),
                        wTotalCommAmtRate = _headerData.wTotalCommAmtRate.GetValueOrDefault(),
                        wCommM_Rate = _headerData.wCommM_Rate.GetValueOrDefault(),
                        wCommM_RateColor = rgbStringToHex(_headerData.wCommM_RateColor),
                        wCommM_Amt = _headerData.wCommM_Amt.GetValueOrDefault(),
                        wCommM_Win_Amt = _headerData.wCommM_Win_Amt.GetValueOrDefault(),
                        wCommM_Loss_Amt = _headerData.wCommM_Loss_Amt.GetValueOrDefault(),
                        wCommC_Rate = _headerData.wCommC_Rate.GetValueOrDefault(),
                        wCommC_Amt = _headerData.wCommC_Amt.GetValueOrDefault(),
                        wCommC_Win_Amt = _headerData.wCommC_Win_Amt.GetValueOrDefault(),
                        wCommC_Loss_Amt = _headerData.wCommC_Loss_Amt.GetValueOrDefault(),
                        wTotalSettleMRate = _headerData.wTotalSettleMRate.GetValueOrDefault(),
                        wCommC_RateColor = rgbStringToHex(_headerData.wCommC_RateColor),
                        wOutStandingAmt = _headerData.wOutStandingAmt.GetValueOrDefault(),
                        wOutStandingComm = _headerData.wOutStandingComm.GetValueOrDefault(),
                        wMarkerAmt = _headerData.wMarkerAmt.GetValueOrDefault(),
                        wSettleMarkerAmt = _headerData.wSettleMarkerAmt.GetValueOrDefault(),
                        wTotalActiveRate = _headerData.wTotalActiveRate.GetValueOrDefault(),
                        wActiveRate = _headerData.wActiveRate.GetValueOrDefault(),
                        wActiveRateColor = rgbStringToHex(_headerData.wActiveRateColor),
                        wActiveCount = _headerData.wActiveCount.GetValueOrDefault(),
                        wLossRate = _headerData.wLossRate.GetValueOrDefault(),
                        wLossRateColor = rgbStringToHex(_headerData.wLossRateColor),
                        wLossCount = _headerData.wLossCount.GetValueOrDefault(),
                        wAgentCount = _headerData.wAgentCount.GetValueOrDefault(),
                        wCreditRatioTargetCount = _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                        wCreditRatioTargetRateColor = rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wCreditRatioTargetRate = _headerData.wCreditRatioTargetRate.GetValueOrDefault(),
                        //目標
                        wFinalRoleCommAmt = _headerData.wFinalRoleCommAmt.GetValueOrDefault(),
                        wNextTotalActiveRate = _headerData.wNextTotalActiveRate.GetValueOrDefault(),
                        wNextActiveCount = _headerData.wNextActiveCount.GetValueOrDefault(),
                        wNextLossCount = _headerData.wNextLossCount.GetValueOrDefault(),
                        wNextFinalRoleCommAmt = _headerData.wNextFinalRoleCommAmt.GetValueOrDefault(),

                        wAgentMiss = _AgentMiss,
                        wCommM = _CommM,
                        wCommByType = _CommByType,
                        wCommByLocation = _CommByLocation,
                        wActiveList = _ActiveLst,
                        wMarkerDtlLst = _MarkerDtlLst,
                        wMarkerHdrLst = _MarkerHdrLst,
                        wDataMissAgentLst = _DataMissAgentLst,

                        wCashRoleCommAmt = _headerData.wOrgCashRoleCommAmt.GetValueOrDefault(),
                        wRate_CashRoleCommAmt = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wOrgCashRoleCommAmt.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,
                        wCommM_Amt_Cur = _headerData.wCommM_Amt_Cur.GetValueOrDefault(),
                        wRate_CommM_Amt_Cur = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wCommM_Amt_Cur.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,
                        wCommM_Amt_Old = _headerData.wCommM_Amt_Old.GetValueOrDefault(),
                        wRate_CommM_Amt_Old = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wCommM_Amt_Old.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,

                    };
                    _rp_wLst.Add(data);
                    _rp.wLst = _rp_wLst;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        //1.2 GetAgentSummaryDetail
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        [HttpPost]
        public JsonResult<GetAgentSummaryDetailRp> GetAgentSummaryDetailV2([FromBody]GetAgentSummaryDetailRt pRt) {
            GetAgentSummaryDetailRp _rp = new GetAgentSummaryDetailRp();
            List<GetAgentSummaryDetailDataModel> _rp_wLst = new List<GetAgentSummaryDetailDataModel>();
            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = new KPIRequestContent();

            if (pRt.pUsrID != null) {
                _token_data = new KPIRequestContent() { pUsrID = pRt.pUsrID ?? 0, pYearMth = pRt.pYearMth, pRequestDt = DateTime.Now };
            } else {
                _token_data = GetTokenInfomation(pRt.pToken, ref _errorCode, ref _errorMsg);

                if (_errorCode != 0) {
                    _rp.wCode = _errorCode;
                    _rp.wSuccess = false;
                    _rp.wMessage = _errorMsg;
                    return Json(_rp);
                }
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    _dc.CommandTimeout = 300;
                    List<SetProcessMDKPICommResult> _data = _dc.SetProcessMDKPIComm(_token_data.pUsrID, _token_data.pYearMth, 'Y', "API", "N").ToList();

                    if (_data.Count == 0) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = "No Data";
                        return Json(_rp);
                    }

                    SetProcessMDKPICommResult _headerData = _data.Where(a => a.wRecordType == 'H').FirstOrDefault();
                    List<SetProcessMDKPICommResult> _DetailData_RollType = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "RollType").OrderBy(o => o.wType).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_Location = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "Location").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_Marker = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "Marker").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_DataMiss = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "DataMiss").OrderBy(o => o.wLocation).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_ReturnMRatio = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "MRatio").ToList();
                    List<SetProcessMDKPICommResult> _DetailData_YTACNYLst = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "YTACNYLst").ToList();
                    List<SetProcessMDKPICommResult> _DetailData_IOUSumYear = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "IOUSumYear").OrderByDescending(o => o.wDetailTitle).ToList();
                    List<SetProcessMDKPICommResult> _DetailData_IOUByAgent = _data.Where(a => a.wRecordType == 'D' && a.wApiDetailType == "IOUByAgent").ToList();


                    List<CommByDataModel> _CommM = new List<CommByDataModel>();
                    List<ActiveDataModel> _ActiveLst = new List<ActiveDataModel>();
                    List<CommByDataModel> _CommByType = new List<CommByDataModel>();
                    List<CommByDataModel> _CommByLocation = new List<CommByDataModel>();
                    List<AgentMissDataModel> _AgentMiss = new List<AgentMissDataModel>();
                    List<GetAgentMarkerDataModel> _MarkerHdrLst = new List<GetAgentMarkerDataModel>();
                    List<GetAgentMarkerDataModel> _MarkerDtlLst = new List<GetAgentMarkerDataModel>();
                    List<DataMissAgentModel> _DataMissAgentLst = new List<DataMissAgentModel>();
                    List<DataReturnMRatioModel> _DataReturnMRatioModel = new List<DataReturnMRatioModel>();
                    List<YTACNYRatioModel> _RollingCNYRatio = new List<YTACNYRatioModel>();
                    List<YTACNYRatioModel> _RollingYTARatio = new List<YTACNYRatioModel>();
                    List<RollingCNYRatioAgentModel> _CNYRatioAgentList = new List<RollingCNYRatioAgentModel>();
                    List<RollingYTARatioAgentModel> _YTARatioAgentList = new List<RollingYTARatioAgentModel>();
                    List<HistoricalMarkerSumbyYearModel> _HistoricalMarkerSumbyYearList = new List<HistoricalMarkerSumbyYearModel>();
                    List<HistoricalMarkerSumbyAgentnYearModel> _HistoricalMarkerSumbyAgentnYearList = new List<HistoricalMarkerSumbyAgentnYearModel>();

                    if (_headerData == null) {
                        _rp.wCode = 999;
                        _rp.wSuccess = false;
                        _rp.wMessage = "No Data";
                        return Json(_rp);
                    }

                    foreach (SetProcessMDKPICommResult rollType in _DetailData_RollType) {
                        CommByDataModel RollTypeData = new CommByDataModel() {
                            wHeader = rollType.wDetailTitle,
                            wColor = rgbStringToHex(rollType.wColor),
                            wRate = rollType.wDetailRate.GetValueOrDefault(),
                            wCommAmt = (rollType.wRollCashComm + rollType.wRollIOUComm).GetValueOrDefault(),
                            wCommWinAmt = (rollType.wRollCashWinComm + rollType.wRollIOUWinComm).GetValueOrDefault(),
                            wCommLossAmt = (rollType.wRollCashLossComm + rollType.wRollIOULossComm).GetValueOrDefault(),
                            wCommAmt_CNY = (rollType.wRollCNYComm).GetValueOrDefault(),
                            wCommAmt_HKD = (rollType.wRollHKDComm).GetValueOrDefault()
                        };
                        _CommByType.Add(RollTypeData);
                    }

                    foreach (SetProcessMDKPICommResult Location in _DetailData_Location) {
                        CommByDataModel LocationData = new CommByDataModel() {
                            wHeader = Location.wDetailTitle,
                            wColor = rgbStringToHex(Location.wColor),
                            wRate = Location.wDetailRate.GetValueOrDefault(),
                            wCommAmt = (Location.wRollCashComm + Location.wRollIOUComm).GetValueOrDefault(),
                            wCommWinAmt = (Location.wRollCashWinComm + Location.wRollIOUWinComm).GetValueOrDefault(),
                            wCommLossAmt = (Location.wRollCashLossComm + Location.wRollIOULossComm).GetValueOrDefault(),
                            wCommAmt_CNY = (Location.wRollCNYComm).GetValueOrDefault(),
                            wCommAmt_HKD = (Location.wRollHKDComm).GetValueOrDefault()
                        };
                        _CommByLocation.Add(LocationData);
                    }

                    decimal _TotalRolling = _DetailData_RollType.Select(s => s.wRollHKDComm + s.wRollCNYComm).Sum() ?? 0;

                    #region 人民幣/ 其他(非人民幣)的業績Bar Chart (人民幣轉碼比例)
                    YTACNYRatioModel _CNYRatio = new YTACNYRatioModel() {
                        wHeader = Lang.txtCNY,
                        wRollingAmtHKD = _DetailData_RollType.Sum(s => s.wRollCNYComm).GetValueOrDefault(),
                        wCount = _headerData.wCNYAgentCnt.GetValueOrDefault(),
                        wRate = _TotalRolling == 0 ? 0 : (_DetailData_RollType.Sum(s => s.wRollCNYComm).GetValueOrDefault() / _TotalRolling * 100)
                    };

                    YTACNYRatioModel _NonCNYRatio = new YTACNYRatioModel() {
                        wHeader = Lang.txtNonCNY,
                        wRollingAmtHKD = _DetailData_RollType.Sum(s => s.wRollHKDComm).GetValueOrDefault(),
                        wCount = _headerData.wNonCNYAgentCnt.GetValueOrDefault(),
                        wRate = _TotalRolling == 0 ? 0 : (_DetailData_RollType.Sum(s => s.wRollHKDComm).GetValueOrDefault() / _TotalRolling * 100)
                    };

                    _RollingCNYRatio.Add(_CNYRatio);
                    _RollingCNYRatio.Add(_NonCNYRatio);
                    #endregion

                    #region 營運 / 其他(非營運) 的業績Bar Chart (轉碼比例)
                    YTACNYRatioModel _YTARatio = new YTACNYRatioModel() {
                        wHeader = Lang.txtOperate,
                        wRollingAmtHKD = _DetailData_RollType.Where(m => m.wType == '3').Select(s => s.wRollHKDComm + s.wRollCNYComm).Sum().GetValueOrDefault(),
                        wCount = _headerData.wYTAAgentCnt.GetValueOrDefault(),
                        wRate = _TotalRolling == 0 ? 0 : (_DetailData_RollType.Where(m => m.wType == '3').Select(s => s.wRollHKDComm + s.wRollCNYComm).Sum().GetValueOrDefault() / _TotalRolling * 100)
                    };

                    YTACNYRatioModel _NonYTARatio = new YTACNYRatioModel() {
                        wHeader = Lang.txtNonYTA,
                        wRollingAmtHKD = _DetailData_RollType.Where(m => m.wType != '3').Select(s => s.wRollHKDComm + s.wRollCNYComm).Sum().GetValueOrDefault(),
                        wCount = _headerData.wNonYTAAgentCnt.GetValueOrDefault(),
                        wRate = _TotalRolling == 0 ? 0 : (_DetailData_RollType.Where(m => m.wType != '3').Select(s => s.wRollHKDComm + s.wRollCNYComm).Sum().GetValueOrDefault() / _TotalRolling * 100)
                    };

                    _RollingYTARatio.Add(_YTARatio);
                    _RollingYTARatio.Add(_NonYTARatio);
                    #endregion

                    #region RollingCNYRatioAgentList / RollingYTARatioAgentList
                    foreach (SetProcessMDKPICommResult _agent in _DetailData_YTACNYLst) {
                        RollingCNYRatioAgentModel CNYData = new RollingCNYRatioAgentModel() {
                            wAgentCodeIn = _agent.wAgentCodeIn,
                            wAgentCode_Display = _agent.wAgentCode_Display,
                            wAgentCName = _agent.wAgentCName,
                            wAgentNickName = _agent.wAgentNickName,
                            wMDBossCName = _agent.wMDBossCName,
                            wMDBossNickName = _agent.wMDBossNickName,
                            wAccountType = _agent.wAccountType,
                            wStayArea = _agent.wStayArea,
                            wLanguage = _agent.wLanguage,
                            wFollowTeam = _agent.wFollowTeam,
                            wFollowMember = _agent.wFollowMember,
                            wActivePeriodInDays = _agent.wActivePeriodInDays.GetValueOrDefault(),
                            wLatestCompCName = _agent.wLatestCompCName,
                            wLatestInDateTime = _agent.wLatestInDateTime,
                            wCNYRollingAmt = _agent.wCNYRollingAmt.GetValueOrDefault(),
                            wOtherRollingAmt = _agent.wNonCNYRollingAmt.GetValueOrDefault(),
                            wCNYRollingRatio = _agent.wCNYRollingRatio.GetValueOrDefault(),
                            wIsBossSpecial = _agent.wIsBossSpecial,
                            wIsCNYRolling = _agent.wIsCNYRolling.ToString()
                        };

                        RollingYTARatioAgentModel YTAData = new RollingYTARatioAgentModel() {
                            wAgentCodeIn = _agent.wAgentCodeIn,
                            wAgentCode_Display = _agent.wAgentCode_Display,
                            wAgentCName = _agent.wAgentCName,
                            wAgentNickName = _agent.wAgentNickName,
                            wMDBossCName = _agent.wMDBossCName,
                            wMDBossNickName = _agent.wMDBossNickName,
                            wAccountType = _agent.wAccountType,
                            wStayArea = _agent.wStayArea,
                            wLanguage = _agent.wLanguage,
                            wFollowTeam = _agent.wFollowTeam,
                            wFollowMember = _agent.wFollowMember,
                            wActivePeriodInDays = _agent.wActivePeriodInDays.GetValueOrDefault(),
                            wLatestCompCName = _agent.wLatestCompCName,
                            wLatestInDateTime = _agent.wLatestInDateTime,
                            wYTARollingAmt = _agent.wYTARollingAmt.GetValueOrDefault(),
                            wOtherRollingAmt = _agent.wNonYTARollingAmt.GetValueOrDefault(),
                            wYTARollingRatio = _agent.wYTARollingRatio.GetValueOrDefault(),
                            wIsBossSpecial = _agent.wIsBossSpecial,
                            wIsYTARolling = _agent.wIsYTARolling.ToString()
                        };

                        _CNYRatioAgentList.Add(CNYData);
                        _YTARatioAgentList.Add(YTAData);
                    }
                    #endregion

                    #region GetHistoricalMarkerSumbyYear
                    foreach (SetProcessMDKPICommResult _year in _DetailData_IOUSumYear) {
                        HistoricalMarkerSumbyYearModel Data = new HistoricalMarkerSumbyYearModel() {
                            wHeader = _year.wDetailTitle,
                            wCommAmt = _year.wOutStandingComm.GetValueOrDefault(),
                            wOutMarkerAmt = _year.wOutStandingAmtHKD.GetValueOrDefault(),
                            wMarkerSum = _year.wMarkerAmtHKD.GetValueOrDefault(),
                            wRate = _year.wMarkerAmtHKD.GetValueOrDefault() == 0 ? 0 : Math.Round(_year.wOutStandingAmtHKD.GetValueOrDefault() / _year.wMarkerAmtHKD.GetValueOrDefault() * 100, 2)
                        };
                        _HistoricalMarkerSumbyYearList.Add(Data);
                    }
                    #endregion

                    #region GetHistoricalMarkerSumbyAgentnYear 
                    foreach (SetProcessMDKPICommResult _agent in _DetailData_IOUByAgent) {
                        HistoricalMarkerSumbyAgentnYearModel Data = new HistoricalMarkerSumbyAgentnYearModel() {
                            wAgentCodeIn = _agent.wAgentCodeIn,
                            wAgentCode_Display = _agent.wAgentCode_Display,
                            wAgentCName = _agent.wAgentCName,
                            wAgentNickName = _agent.wAgentNickName,
                            wAmountHKD = _agent.wMarkerAmtHKD.GetValueOrDefault(),
                            wOutStandingAmtHKD = _agent.wOutStandingAmtHKD.GetValueOrDefault(),
                            wOutStandingComm = _agent.wOutStandingComm.GetValueOrDefault()
                        };
                        _HistoricalMarkerSumbyAgentnYearList.Add(Data);
                    }
                    #endregion

                    foreach (SetProcessMDKPICommResult _markerData in _DetailData_Marker) {
                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "D",
                            wCommAmt = 0,
                            wAgentCodeIn = _markerData.wAgentCodeIn,
                            wAgentCode_Display = _markerData.wAgentCode_Display,
                            wAgentCName = _markerData.wAgentCName,
                            wAgentNickName = _markerData.wAgentNickName,
                            wRefNo = _markerData.wRefNo,
                            wAmount = _markerData.wMarkerAmt ?? 0,
                            wAmountHKD = _markerData.wMarkerAmtHKD ?? 0,
                            wCurrCode = _markerData.wCurrCode,
                            wOutStandingAmt = _markerData.wOutStandingAmt ?? 0,
                            wOutStandingAmtHKD = _markerData.wOutStandingAmtHKD ?? 0,
                            wCheckOutDateTime = _markerData.wCurDateTime ?? null,
                            wLatestReturnDateTime = _markerData.wUpdDt ?? null,
                            wStatus = _markerData.wStatus.ToString(),
                            wOutStandingComm = _markerData.wOutStandingComm ?? 0,
                            wIsCurMthIOU = "N",
                            wIsCurMthRTN = "N"
                        };
                        _MarkerDtlLst.Add(Data);

                        if (Data.wLatestReturnDateTime != null) {
                            Data.wYear = Data.wLatestReturnDateTime?.Year.ToString();
                        }
                    }

                    #region 回M比例
                    foreach (SetProcessMDKPICommResult ReturnMData in _DetailData_ReturnMRatio) {
                        DataReturnMRatioModel ReturnMRatioData = new DataReturnMRatioModel() {
                            wStart = (ReturnMData.wStartDate ?? DateTime.UtcNow.AddHours(8)).Year.ToString(),
                            wEnd = (ReturnMData.wEndDate ?? DateTime.UtcNow.AddHours(8)).Year.ToString(),
                            wCurrReturnMAmt = _headerData.wSettleMarkerAmt.GetValueOrDefault(),
                            //wRate_CurrReturnM = 0,
                            wTtlReturnMAmt = ReturnMData.wSettleMarkerAmt.GetValueOrDefault(),
                            wRate_TtlReturnM = ReturnMData.wMarkerAmtHKD.GetValueOrDefault() == 0 ? 0 : ReturnMData.wSettleMarkerAmt.GetValueOrDefault() / ReturnMData.wMarkerAmtHKD.GetValueOrDefault() * 100,
                            wOutstandingM = ReturnMData.wOutStandingAmt.GetValueOrDefault(),
                            wRate_OutstandingM = ReturnMData.wMarkerAmtHKD.GetValueOrDefault() == 0 ? 0 : ReturnMData.wOutStandingAmt.GetValueOrDefault() / ReturnMData.wMarkerAmtHKD.GetValueOrDefault() * 100,
                            wTotalMAmt = ReturnMData.wMarkerAmtHKD.GetValueOrDefault(),
                        };
                        _DataReturnMRatioModel.Add(ReturnMRatioData);
                    }
                    #endregion

                    foreach (string _agentCodeIn in _MarkerDtlLst.Select(s => s.wAgentCodeIn).Distinct()) {
                        GetAgentMarkerDataModel _MarkerDtl = _MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).FirstOrDefault();
                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "H",
                            wCommAmt = 0,
                            wAgentCodeIn = _MarkerDtl.wAgentCodeIn,
                            wAgentCode_Display = _MarkerDtl.wAgentCode_Display,
                            wAgentCName = _MarkerDtl.wAgentCName,
                            wAgentNickName = _MarkerDtl.wAgentNickName,
                            wRefNo = "",
                            wAmount = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmountHKD)), //API SUMMARY出HKD
                            wAmountHKD = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmountHKD)),
                            wCurrCode = "HKD",
                            wOutStandingAmt = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmtHKD)), //API SUMMARY出HKD
                            wOutStandingAmtHKD = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmtHKD)),
                            wOutStandingComm = (_MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingComm)),
                            wCheckOutDateTime = null,
                            wLatestReturnDateTime = _MarkerDtlLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Max(d => d.wLatestReturnDateTime) ?? null,
                            wStatus = "",
                            wIsCurMthIOU = "N",
                            wIsCurMthRTN = "N"
                        };

                        if (Data.wLatestReturnDateTime != null) {
                            Data.wYear = Data.wLatestReturnDateTime?.Year.ToString();
                        }

                        _MarkerHdrLst.Add(Data);
                    }

                    foreach (SetProcessMDKPICommResult _DataMiss in _DetailData_DataMiss) {


                        DataMissAgentModel Data = new DataMissAgentModel() {
                            wAgentCodeIn = _DataMiss.wAgentCodeIn,
                            wAgentCode_Display = _DataMiss.wAgentCode_Display,
                            wAgentCName = _DataMiss.wAgentCName,
                            wAgentNickName = _DataMiss.wAgentNickName,
                            wMDBossCName = _DataMiss.wMDBossCName,
                            wMDBossNickName = _DataMiss.wMDBossNickName,
                            wAccountType = _DataMiss.wAccountType,
                            wFollowTeam = _DataMiss.wTeamName,
                            wFollowMember = _DataMiss.wSalesUsrCName,
                            wDetailRemark = _DataMiss.wDetailRemark,
                            wMissAgentRollHKD = _DataMiss.wMissAgentRollHKD ?? 0
                        };
                        _DataMissAgentLst.Add(Data);
                    }

                    _CommM.Add(new CommByDataModel() {
                        wHeader = Lang.global_txtRollTypeCodeCash,
                        wColor = rgbStringToHex(_headerData.wCommC_RateColor),
                        wRate = _headerData.wCommC_Rate.GetValueOrDefault(),
                        wCommAmt = _headerData.wCommC_Amt.GetValueOrDefault(),
                        wCommWinAmt = _headerData.wCommC_Win_Amt.GetValueOrDefault(),
                        wCommLossAmt = _headerData.wCommC_Loss_Amt.GetValueOrDefault(),
                    });

                    _CommM.Add(new CommByDataModel() {
                        wHeader = Lang.global_txtIOUTraceIncl_IOU,
                        wColor = rgbStringToHex(_headerData.wCommM_RateColor),
                        wRate = _headerData.wCommM_Rate.GetValueOrDefault(),
                        wCommAmt = _headerData.wCommM_Amt.GetValueOrDefault(),
                        wCommWinAmt = _headerData.wCommM_Win_Amt.GetValueOrDefault(),
                        wCommLossAmt = _headerData.wCommM_Loss_Amt.GetValueOrDefault(),
                    });

                    // 本月有入場
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCheckInThisMonth,
                        wColor = "7266BA",//rgbStringToHex(_headerData.wActiveRateColor),
                        wRate = _headerData.wActiveRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wActiveCount.GetValueOrDefault(),
                    });

                    // 本月有入場而且轉碼達標 (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCreditRollingRatioStd,
                        wColor = "322584",//rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wRate = _headerData.wActiveCount.GetValueOrDefault() == 0 ? 0 : ((_headerData.wActiveCount.GetValueOrDefault() - _headerData.wCreditRatioTargetCount.GetValueOrDefault()) / _headerData.wActiveCount.GetValueOrDefault()) * 100,
                        wCommAmt = _headerData.wActiveCount.GetValueOrDefault() - _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                    });

                    // 本月有入場, 轉碼不達標
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtCreditRollingRatioNonStd,
                        wColor = "AFABC7",//rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wRate = _headerData.wActiveCount.GetValueOrDefault() == 0 ? 0 : (_headerData.wCreditRatioTargetCount.GetValueOrDefault() / _headerData.wActiveCount.GetValueOrDefault()) * 100,
                        wCommAmt = _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                    });

                    decimal _NoChkInThisMthAmt = _headerData.wAgentCount.GetValueOrDefault() - _headerData.wActiveCount.GetValueOrDefault();

                    // 本月無入場
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtNoCheckInThisMonth,
                        wColor = "17b498",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = 100 - _headerData.wActiveRate.GetValueOrDefault(),
                        wCommAmt = _NoChkInThisMthAmt,
                    });
                    // 準流失 (今個月無入場 + < 30日冇入場 + 特批戶口) (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtAgentLossing,
                        wColor = "1eab15",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = _NoChkInThisMthAmt == 0 ? 0 : ((_NoChkInThisMthAmt - _headerData.wLossCount.GetValueOrDefault() - _headerData.wPreLost1Count.GetValueOrDefault() - _headerData.wPreLost2Count.GetValueOrDefault()) / _NoChkInThisMthAmt) * 100,
                        wCommAmt = _NoChkInThisMthAmt - _headerData.wLossCount.GetValueOrDefault() - _headerData.wPreLost1Count.GetValueOrDefault() - _headerData.wPreLost2Count.GetValueOrDefault(),
                    });

                    //30 - 59日流失
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txt30To59DaysLoss,
                        wColor = "9be3a8",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = _NoChkInThisMthAmt == 0 ? 0 : (_headerData.wPreLost1Count.GetValueOrDefault() / _NoChkInThisMthAmt) * 100,//_headerData.wLossRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wPreLost1Count.GetValueOrDefault(),
                    });
                    //60 - 89日流失
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txt60To89DaysLoss,
                        wColor = "0a594b",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = _NoChkInThisMthAmt == 0 ? 0 : (_headerData.wPreLost2Count.GetValueOrDefault() / _NoChkInThisMthAmt) * 100,//_headerData.wLossRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wPreLost2Count.GetValueOrDefault(),
                    });

                    //90日流失[90日內無入場] (incomplete)
                    _ActiveLst.Add(new ActiveDataModel() {
                        wHeader = Lang.txtAgentLost,
                        wColor = "73b29f",//rgbStringToHex(_headerData.wLossRateColor),
                        wRate = _NoChkInThisMthAmt == 0 ? 0 : (_headerData.wLossCount.GetValueOrDefault() / _NoChkInThisMthAmt) * 100,//_headerData.wLossRate.GetValueOrDefault(),
                        wCommAmt = _headerData.wLossCount.GetValueOrDefault(),
                    });


                    _AgentMiss.Add(new AgentMissDataModel() {
                        wHeader = Lang.txtMissAgentData,
                        wColor = rgbStringToHex(_headerData.wMissAgentRateColor),
                        wRate = _headerData.wMissAgentRate.GetValueOrDefault(),
                        wCount = _headerData.wMissAgentCount.GetValueOrDefault(),
                        wRollAmt = _headerData.wMissAgentRollHKD.GetValueOrDefault()
                    });

                    _AgentMiss.Add(new AgentMissDataModel() {
                        wHeader = Lang.txtNonMissAgentData,
                        wColor = rgbStringToHex(_headerData.wNonMissAgentRateColor),
                        wRate = _headerData.wNonMissAgentRate.GetValueOrDefault(),
                        wCount = _headerData.wNonMissAgentCount.GetValueOrDefault(),
                        wRollAmt = _headerData.wNonMissAgentRollHKD.GetValueOrDefault()
                    });

                    GetAgentSummaryDetailDataModel data = new GetAgentSummaryDetailDataModel() {
                        wTotalCommAmt = _headerData.wTotalCommAmt.GetValueOrDefault(),
                        wTotalCommAmtRate = _headerData.wTotalCommAmtRate.GetValueOrDefault(),
                        wCommM_Rate = _headerData.wCommM_Rate.GetValueOrDefault(),
                        wCommM_RateColor = rgbStringToHex(_headerData.wCommM_RateColor),
                        wCommM_Amt = _headerData.wCommM_Amt.GetValueOrDefault(),
                        wCommM_Win_Amt = _headerData.wCommM_Win_Amt.GetValueOrDefault(),
                        wCommM_Loss_Amt = _headerData.wCommM_Loss_Amt.GetValueOrDefault(),
                        wCommC_Rate = _headerData.wCommC_Rate.GetValueOrDefault(),
                        wCommC_Amt = _headerData.wCommC_Amt.GetValueOrDefault(),
                        wCommC_Win_Amt = _headerData.wCommC_Win_Amt.GetValueOrDefault(),
                        wCommC_Loss_Amt = _headerData.wCommC_Loss_Amt.GetValueOrDefault(),
                        wTotalSettleMRate = _headerData.wTotalSettleMRate.GetValueOrDefault(),
                        wCommC_RateColor = rgbStringToHex(_headerData.wCommC_RateColor),
                        wOutStandingAmt = _headerData.wOutStandingAmt.GetValueOrDefault(),
                        wOutStandingComm = _headerData.wOutStandingComm.GetValueOrDefault(),
                        wMarkerAmt = _headerData.wMarkerAmt.GetValueOrDefault(),
                        wSettleMarkerAmt = _headerData.wSettleMarkerAmt.GetValueOrDefault(),
                        wTotalActiveRate = _headerData.wTotalActiveRate.GetValueOrDefault(),
                        wActiveRate = _headerData.wActiveRate.GetValueOrDefault(),
                        wActiveRateColor = rgbStringToHex(_headerData.wActiveRateColor),
                        wActiveCount = _headerData.wActiveCount.GetValueOrDefault(),
                        wLossRate = _headerData.wLossRate.GetValueOrDefault(),
                        wLossRateColor = rgbStringToHex(_headerData.wLossRateColor),
                        wLossCount = _headerData.wLossCount.GetValueOrDefault(),
                        wAgentCount = _headerData.wAgentCount.GetValueOrDefault(),
                        wCreditRatioTargetCount = _headerData.wCreditRatioTargetCount.GetValueOrDefault(),
                        wCreditRatioTargetRateColor = rgbStringToHex(_headerData.wCreditRatioTargetRateColor),
                        wCreditRatioTargetRate = _headerData.wCreditRatioTargetRate.GetValueOrDefault(),
                        //目標
                        wFinalRoleCommAmt = _headerData.wFinalRoleCommAmt.GetValueOrDefault(),
                        wNextTotalActiveRate = _headerData.wNextTotalActiveRate.GetValueOrDefault(),
                        wNextActiveCount = _headerData.wNextActiveCount.GetValueOrDefault(),
                        wNextLossCount = _headerData.wNextLossCount.GetValueOrDefault(),
                        wNextFinalRoleCommAmt = _headerData.wNextFinalRoleCommAmt.GetValueOrDefault(),

                        wAgentMiss = _AgentMiss,
                        wCommM = _CommM,
                        wCommByType = _CommByType,
                        wCommByLocation = _CommByLocation,
                        wActiveList = _ActiveLst,
                        wMarkerDtlLst = _MarkerDtlLst,
                        wMarkerHdrLst = _MarkerHdrLst,
                        wDataMissAgentLst = _DataMissAgentLst,

                        wCashRoleCommAmt = _headerData.wOrgCashRoleCommAmt.GetValueOrDefault(),
                        wRate_CashRoleCommAmt = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wOrgCashRoleCommAmt.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,
                        wCommM_Amt_Cur = _headerData.wCommM_Amt_Cur.GetValueOrDefault(),
                        wRate_CommM_Amt_Cur = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wCommM_Amt_Cur.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,
                        wCommM_Amt_Old = _headerData.wCommM_Amt_Old.GetValueOrDefault(),
                        wRate_CommM_Amt_Old = (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) == 0 ? 0 : _headerData.wCommM_Amt_Old.GetValueOrDefault() / (_headerData.wOrgCashRoleCommAmt.GetValueOrDefault() + _headerData.wCommM_Amt_Cur.GetValueOrDefault() + _headerData.wCommM_Amt_Old.GetValueOrDefault()) * 100,

                        // OP#26459
                        wRollingCNYRatio = _RollingCNYRatio, //A
                        wRollingYTARatio = _RollingYTARatio, //A
                        wRollingCNYRatioAgentLst = _CNYRatioAgentList, //B
                        wRollingYTARatioAgentLst = _YTARatioAgentList, //C
                        wReturnMRatio = _DataReturnMRatioModel, //D
                        wHistoricalMarkerSumbyYearLst = _HistoricalMarkerSumbyYearList, //E
                        wHistoricalMarkerSumbyAgentnYearLst = _HistoricalMarkerSumbyAgentnYearList //F - Current Year ONLY
                    };
                    _rp_wLst.Add(data);
                    _rp.wLst = _rp_wLst;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        //1.3 出M,回M,全部
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetAgentMarkerRp> GetAgentMarker([FromBody]GetAgentMarkerRt pRt) {
            GetAgentMarkerRp _rp = new GetAgentMarkerRp();
            List<GetAgentMarkerDataModel> _rp_wLst = new List<GetAgentMarkerDataModel>();

            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = GetTokenInfomation(pRt.pToken, ref _errorCode, ref _errorMsg);

            if (_errorCode != 0) {
                _rp.wCode = _errorCode;
                _rp.wSuccess = false;
                _rp.wMessage = _errorMsg;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    List<SUNKPI_GetMarkerListResult> _dataLst = _dc.SUNKPI_GetMarkerList(_token_data.pUsrID, _token_data.pYearMth, "", "", 1, 50).ToList();
                    //List<SUNKPI_GetMarkerListResult> _dataLst = _dc.SUNKPI_GetMarkerList(_token_data.pUsrID, _token_data.pYearMth, pRt.pShowType, pRt.pSearchKey, pRt.pPageNum, pRt.pPageSize).ToList();

                    foreach (SUNKPI_GetMarkerListResult data in _dataLst) {


                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "D",
                            wCommAmt = 0,
                            wAgentCodeIn = data.wAgentCodeIn,
                            wAgentCode_Display = data.wAgentCode_Display,
                            wAgentCName = data.wAgentCName,
                            wAgentNickName = data.wAgentNickName,
                            wRefNo = data.wRefNo,
                            wAmount = data.wAmount ?? 0,
                            wAmountHKD = data.wAmountHKD ?? 0,
                            wCurrCode = data.wCurrCode,
                            wCurMthSetAmt = data.wCurMthSetAmt ?? 0,
                            wCurMthSetAmtHKD = data.wCurMthSetAmtHKD ?? 0,
                            wOutStandingAmt = data.wOutStandingAmt ?? 0,
                            wOutStandingAmtHKD = data.wOutStandingAmtHKD ?? 0,
                            wCheckOutDateTime = data.wCheckOutDateTime ?? null,
                            wLatestReturnDateTime = data.wLatestReturnDateTime ?? null,
                            wStatus = data.wStatus.ToString(),
                            wIsCurMthIOU = data.wIsCurMthIOU,
                            wIsCurMthRTN = data.wIsCurMthRTN
                        };
                        _rp_wLst.Add(Data);
                    }

                    foreach (string _agentCodeIn in _dataLst.Select(s => s.wAgentCodeIn).Distinct()) {
                        SUNKPI_GetMarkerListResult data = _dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).FirstOrDefault();
                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wRecordType = "H",
                            wCommAmt = 0,
                            wAgentCodeIn = data.wAgentCodeIn,
                            wAgentCode_Display = data.wAgentCode_Display,
                            wAgentCName = data.wAgentCName,
                            wAgentNickName = data.wAgentNickName,
                            wRefNo = "",
                            wAmount = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmount)) ?? 0,
                            wAmountHKD = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wAmountHKD)) ?? 0,
                            wCurrCode = "",
                            wCurMthSetAmt = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wCurMthSetAmt)) ?? 0,
                            wCurMthSetAmtHKD = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wCurMthSetAmtHKD)) ?? 0,
                            wOutStandingAmt = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmt)) ?? 0,
                            wOutStandingAmtHKD = (_dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Sum(d => d.wOutStandingAmtHKD)) ?? 0,
                            wCheckOutDateTime = null,
                            wLatestReturnDateTime = _dataLst.Where(s => s.wAgentCodeIn == _agentCodeIn).Max(d => d.wLatestReturnDateTime) ?? null,
                            wStatus = "",
                            wIsCurMthIOU = "",
                            wIsCurMthRTN = ""
                        };
                        _rp_wLst.Add(Data);
                    }

                    _rp.wLst = _rp_wLst;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        //1.4 入場,無入場,流失,轉碼不達標
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetAgentInLostRp> GetAgentInLostSunV2([FromBody]KPIRequestContent pRt) {
            GetAgentInLostRp _rp = new GetAgentInLostRp();
            List<GetAgentInLostDataModel> _rp_LstIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstCreditRollNonStd = new List<GetAgentInLostDataModel>();

            List<GetAgentInLostDataModel> _rp_LstNotIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_PreLost1 = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_PreLost2 = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstLost = new List<GetAgentInLostDataModel>();

            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = pRt;

            if (_errorCode != 0) {
                _rp.wCode = _errorCode;
                _rp.wSuccess = false;
                _rp.wMessage = _errorMsg;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    //string pYearMth = DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("00");
                    List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(_token_data.pUsrID, _token_data.pYearMth, "", "", 1, 50).ToList();
                    //List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(_token_data.pUsrID, _token_data.pYearMth, pRt.pShowType, pRt.pSearchKey, pRt.pPageNum, pRt.pPageSize).ToList();

                    foreach (SUNKPI_GetAgentInLostLstResult data in _dataLst) {
                        //本月有入場
                        if (data.wIsCurMth == "Y") {
                            if (data.wIsNonStdRolling == "Y") {
                                //轉碼倍數不達標
                                _rp_LstCreditRollNonStd.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                            } else {
                                //轉碼倍數達標
                                _rp_LstIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                            }
                        } else { //本月無入場
                            if (data.wIsLost == "Y") { //wIsBossSpecial 一定係 "N"
                                //本月無入場-90日以上流失
                                _rp_LstLost.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                            } else if (data.wIsBossSpecial == "N") {
                                decimal _DayDiff = data.wDaysNoRoll.GetValueOrDefault();

                                if (_DayDiff <= 30) {
                                    //本月無入場-準備流失 (今個月無入場 + < 30日冇入場) 
                                    _rp_LstNotIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                                } else if (_DayDiff >= 30 && _DayDiff < 60) {
                                    //本月無入場-30 - 59日流失
                                    _rp_PreLost1.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                                } else if (_DayDiff >= 60 && _DayDiff < 90) {
                                    //本月無入場-60 - 89日流
                                    _rp_PreLost2.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                                }
                            } else {
                                //本月無入場-準備流失 (特批戶口) 
                                _rp_LstNotIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                            }
                        }
                    }
                }

                _rp.wLst_In = _rp_LstIn;
                _rp.wLst_CreditRollNonStd = _rp_LstCreditRollNonStd;

                _rp.wLst_NotIn = _rp_LstNotIn;
                _rp.wLst_PreLost1 = _rp_PreLost1;
                _rp.wLst_PreLost2 = _rp_PreLost2;
                _rp.wLst_Lost = _rp_LstLost;

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        //1.5 戶口歷史借貸
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetHistoricalMarkerSumbyAgentnYearRp> GetHistoricalMarkerSumbyAgentnYear([FromBody]GetHistoricalMarkerSumbyAgentnYearRt pRt) {
            GetHistoricalMarkerSumbyAgentnYearRp _rp = new GetHistoricalMarkerSumbyAgentnYearRp();
            List<HistoricalMarkerSumbyAgentnYearModel> _rp_Lst = new List<HistoricalMarkerSumbyAgentnYearModel>();

            int _errorCode = 0;
            string _errorMsg = "";

            //KPIRequestContent _token_data = GetTokenInfomation(pRt.pToken, ref _errorCode, ref _errorMsg);

            if (_errorCode != 0) {
                _rp.wCode = _errorCode;
                _rp.wSuccess = false;
                _rp.wMessage = _errorMsg;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    List<SUNKPI_GetHistoricalMarkerSumbyAgentnYearResult> _dataLst = _dc.SUNKPI_GetHistoricalMarkerSumbyAgentnYear(pRt.pUsrID, pRt.pYear).ToList();

                    foreach (SUNKPI_GetHistoricalMarkerSumbyAgentnYearResult _agent in _dataLst) {
                        HistoricalMarkerSumbyAgentnYearModel Data = new HistoricalMarkerSumbyAgentnYearModel() {
                            wAgentCodeIn = _agent.wAgentCodeIn,
                            wAgentCode_Display = _agent.wAgentCode_Display,
                            wAgentCName = _agent.wAgentCName,
                            wAgentNickName = _agent.wAgentNickName,
                            wAmountHKD = _agent.wMarkerAmtHKD.GetValueOrDefault(),
                            wOutStandingAmtHKD = _agent.wOutStandingAmtHKD.GetValueOrDefault(),
                            wOutStandingComm = _agent.wOutStandingComm.GetValueOrDefault()
                        };
                        _rp_Lst.Add(Data);
                    }
                }

                _rp.wLst = _rp_Lst;

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        //1.6 入場,無入場,流失,轉碼不達標
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetAgentInLostRp> GetAgentInLostSun([FromBody]KPIRequestContent pRt) {
            GetAgentInLostRp _rp = new GetAgentInLostRp();
            List<GetAgentInLostDataModel> _rp_LstIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstNotIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstLost = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstCreditRollNonStd = new List<GetAgentInLostDataModel>();

            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = pRt;

            if (_errorCode != 0) {
                _rp.wCode = _errorCode;
                _rp.wSuccess = false;
                _rp.wMessage = _errorMsg;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    _dc.CommandTimeout = 300;
                    //string pYearMth = DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("00");
                    List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(_token_data.pUsrID, _token_data.pYearMth, "", "", 1, 50).ToList();
                    //List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(_token_data.pUsrID, _token_data.pYearMth, pRt.pShowType, pRt.pSearchKey, pRt.pPageNum, pRt.pPageSize).ToList();

                    foreach (SUNKPI_GetAgentInLostLstResult data in _dataLst) {
                        if (data.wIsLost == "Y") {
                            _rp_LstLost.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                        if (data.wIsCurMth == "Y") {
                            _rp_LstIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        } else if (data.wIsCurMth == "N") {
                            _rp_LstNotIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                        if (data.wIsNonStdRolling == "Y") {
                            _rp_LstCreditRollNonStd.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                    }
                    _rp.wLst_In = _rp_LstIn;
                    _rp.wLst_NotIn = _rp_LstNotIn;
                    _rp.wLst_Lost = _rp_LstLost;
                    _rp.wLst_CreditRollNonStd = _rp_LstCreditRollNonStd;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }


        //GetMDTeamList 
        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetMDTeamListRp> GetMDTeamList([FromBody]KPIRequestContent pRt) {

            GetMDTeamListRp _rp = new GetMDTeamListRp();
            List<GetMDTeamManagerListDataModel> ManagerList = new List<GetMDTeamManagerListDataModel>();
            List<GetMDTeamListDataModel> wTeamList;

            int _errorCode = 0;
            string _errorMsg = "";

            KPIRequestContent _token_data = pRt;

            if (_errorCode != 0) {
                _rp.wCode = _errorCode;
                _rp.wSuccess = false;
                _rp.wMessage = _errorMsg;
                return Json(_rp);
            }

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    _dc.CommandTimeout = 300;
                    //string pYearMth = DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("00");

                    List<SUNKPI_GetTeamMemberList_byUsrIdResult> _TeamMemberList = _dc.SUNKPI_GetTeamMemberList_byUsrId(_token_data.pUsrID, _token_data.pYearMth).ToList();
                    string UsrRole = _TeamMemberList.Where(w => w.wUsrRID == _token_data.pUsrID).Select(w => w.wRole).FirstOrDefault();
                    _rp.wType = UsrRole;
                    List<long> ManagerUsrRIDList = _TeamMemberList.Where(w => w.wRole == "MANAGER").Select(w => w.wUsrRID).Distinct().ToList();


                    Array TeamListArray = _TeamMemberList.GroupBy(w => w.wTeamRID).ToArray();

                    if (UsrRole != "MEMBER") {

                        for (int i = 0; i < ManagerUsrRIDList.Count; i++) {
                            GetMDTeamManagerListDataModel ManagerItem = new GetMDTeamManagerListDataModel();
                            //  if (UsrRole == "MANAGEMENT" || UsrRole == "MANAGER") {
                            ManagerItem.wADAccount = _TeamMemberList.Where(w => w.wUsrRID == ManagerUsrRIDList[i]).Select(w => w.wADAccount).FirstOrDefault();
                            //     }
                            ManagerItem.wCName_Manager = _TeamMemberList.Where(w => w.wUsrRID == ManagerUsrRIDList[i]).Select(w => w.wCName).FirstOrDefault();
                            ManagerItem.wUsrRId = ManagerUsrRIDList[i].ToString();

                            List<GetMDTeamListDataModel> ManagerTeamList = new List<GetMDTeamListDataModel>();

                            List<long> ManagerTeamRIDList = _TeamMemberList.Where(w => w.wRole == "MANAGER" && w.wUsrRID == ManagerUsrRIDList[i]).Select(w => w.wTeamRID).ToList();
                            for (int a = 0; a < ManagerTeamRIDList.Count; a++) {
                                GetMDTeamListDataModel ManagerTeamItem = new GetMDTeamListDataModel();


                                List<GetMDTeamMemberListDataModel> wTeamLeaderList = new List<GetMDTeamMemberListDataModel>();
                                wTeamLeaderList = _TeamMemberList.Where(w => w.wTeamRID == ManagerTeamRIDList[a] && w.wRole == "LEADER").Select(w => new GetMDTeamMemberListDataModel { wCName = w.wCName, wADAccount = w.wADAccount, wUsrRId = w.wUsrRID.ToString() }).ToList();

                                List<GetMDTeamMemberListDataModel> wTeamMemberList = new List<GetMDTeamMemberListDataModel>();
                                wTeamMemberList = _TeamMemberList.Where(w => w.wTeamRID == ManagerTeamRIDList[a] && w.wRole == "MEMBER").Select(w => new GetMDTeamMemberListDataModel { wCName = w.wCName, wADAccount = w.wADAccount, wUsrRId = w.wUsrRID.ToString() }).ToList();

                                ManagerTeamItem.wTeam = _TeamMemberList.Where(w => w.wTeamRID == ManagerTeamRIDList[a]).Select(w => w.wTeamName).FirstOrDefault();
                                ManagerTeamItem.wTeamLeaderList = wTeamLeaderList;
                                ManagerTeamItem.wTeamMemberList = wTeamMemberList;

                                ManagerTeamList.Add(ManagerTeamItem);
                            }


                            ManagerItem.wTeamList = ManagerTeamList;


                            ManagerList.Add(ManagerItem);
                        }
                    }
                    /*
                    GetMDTeamManagerListDataModel nonManagerItem = new GetMDTeamManagerListDataModel();

                    List<GetMDTeamListDataModel> nonManagerTeamList = new List<GetMDTeamListDataModel>();


                    List<long> haveManagerTeamRIDList = _TeamMemberList.Where(w => w.wRole == "MANAGER").Select(w => w.wTeamRID).Distinct().ToList();
                    List<long> allManagerTeamRIDList = _TeamMemberList.Select(w => w.wTeamRID).Distinct().ToList();


                    List<long> nonManagerTeamRIDList = allManagerTeamRIDList.Except(haveManagerTeamRIDList).ToList();

                    for (int a = 0; a < nonManagerTeamRIDList.Count; a++) {
                        GetMDTeamListDataModel ManagerTeamItem = new GetMDTeamListDataModel();


                        List<GetMDTeamMemberListDataModel> wTeamLeaderList = new List<GetMDTeamMemberListDataModel>();
                        wTeamLeaderList = _TeamMemberList.Where(w => w.wTeamRID == nonManagerTeamRIDList[a] && w.wRole == "LEADER").Select(w => new GetMDTeamMemberListDataModel { wCName = w.wCName, wADAccount = w.wADAccount, wUsrRId = w.wUsrRID.ToString() }).ToList();

                        List<GetMDTeamMemberListDataModel> wTeamMemberList = new List<GetMDTeamMemberListDataModel>();
                        wTeamMemberList = _TeamMemberList.Where(w => w.wTeamRID == nonManagerTeamRIDList[a] && w.wRole == "MEMBER").Select(w => new GetMDTeamMemberListDataModel { wCName = w.wCName, wADAccount = w.wADAccount, wUsrRId = w.wUsrRID.ToString() }).ToList();

                        ManagerTeamItem.wTeam = _TeamMemberList.Where(w => w.wTeamRID == nonManagerTeamRIDList[a]).Select(w => w.wTeamName).FirstOrDefault();
                        ManagerTeamItem.wTeamLeaderList = wTeamLeaderList;
                        ManagerTeamItem.wTeamMemberList = wTeamMemberList;

                        nonManagerTeamList.Add(ManagerTeamItem);
                    }


                    nonManagerItem.wTeamList = nonManagerTeamList;


                    ManagerList.Add(nonManagerItem);

        */

                    //List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(_token_data.pUsrID, _token_data.pYearMth, pRt.pShowType, pRt.pSearchKey, pRt.pPageNum, pRt.pPageSize).ToList();
                    _rp.wManager = ManagerList;

                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }





        private string rgbStringToHex(string pRGBString) {
            try {
                if (pRGBString.IndexOf("rgb(") >= 0) {
                    pRGBString = pRGBString.Replace("rgb(", "").Replace(")", "").Replace(" ", "");
                    string[] _rgbAry = pRGBString.Split(",".ToCharArray());

                    return string.Format("{0:X2}{1:X2}{2:X2}", int.Parse(_rgbAry[0]), int.Parse(_rgbAry[1]), int.Parse(_rgbAry[2]));
                } else
                    return string.Empty;
            } catch {
                return string.Empty;
            }
        }

    }

}
