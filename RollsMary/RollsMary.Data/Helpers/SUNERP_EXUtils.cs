using Newtonsoft.Json;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Data.RequestModels.Others;

namespace RollsMary.Data.Helpers {

    public class SUNERP_EXUtils {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public void SUNERP_EX_GetRemittanceTranExchange(GetRemittanceTranExchangeRt _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("SUNERP_EX_CLIENT_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/GetRemittanceTranExchange";

                    _res = Utils.PostDataToRESTSimple(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        SUNERP_EX_ApiResponseObj _resObj = JsonConvert.DeserializeObject<SUNERP_EX_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.baseRp.errCode == 1 ? 0 : 999;
                            pErrMsg = _resObj.baseRp.errmsg;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "SUNERP_EX_GetRemittanceTranExchange", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "SUNERP_EX_GetRemittanceTranExchange", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "SUNERP_EX " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
                throw new Exception("Cannot connect to SUNERP_EX " + _syncURL);
            }
        }
   

        public class SUNERP_EX_ApiResponseObj {
            public SUNERP_EX_BaseRp baseRp { get; set; }
            public object result { get; set; }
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
