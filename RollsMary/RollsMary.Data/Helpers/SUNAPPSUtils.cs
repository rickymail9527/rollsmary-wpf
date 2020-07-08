using Newtonsoft.Json;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.Helpers {

    public class SUNAPPSUtils {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public string SUNAPPS_GetQRCodeData(string QrCodeID, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            //SUNAppQRCodeModel _resObj = new SUNAppQRCodeModel();
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("SUNAPPS_QRCODE_DATA_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += QrCodeID;
                    _syncURL += "/getV2QrCodeData";

                    //Try 5 times for network issue
                    int _tryCnt = 5;
                    int _tryIdx = 1;

                    while (_tryIdx <= _tryCnt) {
                        pErrCode = 0;
                        pErrMsg = "";

                        _res = Utils.GetResponse(_syncURL, "", 3000);

                        if (!_res.Contains("\"status_code\":404") && !_res.StartsWith("[Err]")) {

                            pErrCode = 0;
                            pErrMsg = "";

                            _tryIdx = _tryCnt + 1;
                            continue;                            
                        } else {
                            pErrCode = 999;
                            pErrMsg = ConvertErrMsg(_res, _syncURL);

                        }

                        _tryIdx = _tryIdx + 1;

                        //_dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                    }


                }
            } catch (System.Exception _ex) {
                //using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                //    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                //}

                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }

            return _res;
        }
        


        public string ConvertErrMsg(string pErrMsg, string pPath) {
            if (pErrMsg.Contains("The operation has timed") ||
                pErrMsg.Contains("Bad Gateway")) {
                return "Cannot connect to ipad3Bo \r\n\r\n" + pPath + "\r\n\r\n" + pErrMsg;
            } else {
                return pErrMsg;
            }

        }
    }
}
