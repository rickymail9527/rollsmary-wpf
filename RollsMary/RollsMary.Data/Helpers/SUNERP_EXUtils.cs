using Newtonsoft.Json;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Models.SUNERP_EX;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Data.RequestModels.Others;
using RollsMary.Share.Helper;

namespace RollsMary.Data.Helpers {

    public class SUNERP_EXUtils {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public List<GetRptRemittanceTranModel> SUNERP_EX_GetRptRemittanceTran(GetRptRemittanceTranRt _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";
            List<GetRptRemittanceTranModel> _rtn = new List<GetRptRemittanceTranModel>();
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            var settings = new JsonSerializerSettings {
                DateFormatString = "yyyy-MM-ddTH:mm:ss.fffZ",
                DateTimeZoneHandling = DateTimeZoneHandling.Utc
            };
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request, settings));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("SUNERP_EX_SERVER_URL").Select(s => s.wValue).FirstOrDefault();
                    //_syncURL += "/api/v3/remittance/GetRemittanceTranExchange";


                    SUNERP_EX_ApiResponseObj _apiRtn = Utils.CallApi_JsonStr<SUNERP_EX_ApiResponseObj>(_syncURL, "/api/v3/remittance/GetRptRemittanceTran", JsonConvert.SerializeObject(_request), 60000);


                    if (_apiRtn.baseRp.errCode == 0) {
                        _rtn = JsonConvert.DeserializeObject<List<GetRptRemittanceTranModel>>(_apiRtn.result);
                    } else {
                        pErrCode = _apiRtn.baseRp.errCode;
                        pErrMsg = _apiRtn.baseRp.errmsg;
                    }
                    
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(99, 99, "SUNERP_EX_GetRptRemittanceTran", _ex.Message.ToString() + _syncURL, ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to SUNERP_EX ");
            }
        }
        public List<GetRptRemittanceTranCageModel> SUNERP_EX_GetRptRemittanceTranCage(GetRptRemittanceTranCageRt _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";
            List<GetRptRemittanceTranCageModel> _rtn = new List<GetRptRemittanceTranCageModel>();
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            var settings = new JsonSerializerSettings {
                DateFormatString = "yyyy-MM-ddTH:mm:ss.fffZ",
                DateTimeZoneHandling = DateTimeZoneHandling.Utc
            };
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request, settings));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("SUNERP_EX_SERVER_URL").Select(s => s.wValue).FirstOrDefault();
                    //_syncURL += "/api/v3/remittance/GetRemittanceTranExchange";


                    SUNERP_EX_ApiResponseObj _apiRtn = Utils.CallApi_JsonStr<SUNERP_EX_ApiResponseObj>(_syncURL, "/api/v3/remittance/GetRptRemittanceTranCage", JsonConvert.SerializeObject(_request), 60000);


                    if (_apiRtn.baseRp.errCode == 0) {
                        _rtn = JsonConvert.DeserializeObject<List<GetRptRemittanceTranCageModel>>(_apiRtn.result);
                    } else {
                        pErrCode = _apiRtn.baseRp.errCode;
                        pErrMsg = _apiRtn.baseRp.errmsg;
                    }

                    return _rtn;
                }
            } catch (System.Exception _ex) {

                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(99, 99, "SUNERP_EX_GetRptRemittanceTranCage", _ex.Message.ToString() + _syncURL, ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to SUNERP_EX ");
            }
        }

        public List<GetRemittanceTranExchangeModel> SUNERP_EX_GetRemittanceTranExchange(GetRemittanceTranExchangeRt _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";
            List<GetRemittanceTranExchangeModel> _rtn = new List<GetRemittanceTranExchangeModel>();
            int ? __ApierrorCode = 0;
            string __ApierrMsg = "";

            var settings = new JsonSerializerSettings {
                DateFormatString = "yyyy-MM-ddTH:mm:ss.fffZ",
                DateTimeZoneHandling = DateTimeZoneHandling.Utc
            };
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request, settings));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("SUNERP_EX_SERVER_URL").Select(s => s.wValue).FirstOrDefault();
                    //_syncURL += "/api/v3/remittance/GetRemittanceTranExchange";


                    SUNERP_EX_ApiResponseObj _apiRtn = Utils.CallApi_JsonStr<SUNERP_EX_ApiResponseObj>(_syncURL, "/api/v3/remittance/GetRemittanceTranExchange", JsonConvert.SerializeObject(_request), 10000);


                    if (_apiRtn.baseRp.errCode == 0) {                        
                        _rtn = JsonConvert.DeserializeObject<List<GetRemittanceTranExchangeModel>>(_apiRtn.result);       
                    } else {
                        pErrCode = _apiRtn.baseRp.errCode;
                        pErrMsg = _apiRtn.baseRp.errmsg;
                    }

                    //_dc.WriteApiLog(99, "SUNERP_EX_GetRemittanceTranExchange", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);

                    return _rtn;
                }
            } catch (System.Exception _ex) {
                //using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    //_dc.WriteApiLog(99, "SUNERP_EX_GetRemittanceTranExchange", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "SUNERP_EX " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                //}
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(99, 99, "SUNERP_EX_GetRemittanceTranExchange", _ex.Message.ToString() + _syncURL, ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to SUNERP_EX ");
            }
        }
   

        public class SUNERP_EX_ApiResponseObj {
            public SUNERP_EX_BaseRp baseRp { get; set; }
            public string result { get; set; }
        }

        public class SUNERP_EX_BaseRp {
            public int errCode { get; set; }
            public string errmsg { get; set; }
        }


        public string ConvertErrMsg(string pErrMsg, string pPath) {
            if (pErrMsg.Contains("The operation has timed") ||
                pErrMsg.Contains("Bad Gateway")) {
                return "Cannot connect to SUNERP_EX \r\n\r\n" + pPath + "\r\n\r\n" + pErrMsg;
            } else {
                return pErrMsg;
            }

        }
    }
}
