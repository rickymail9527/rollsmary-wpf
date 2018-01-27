using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Newtonsoft.Json;
using RollsMary.Web.Models;
using RollsMary.Web.Helpers;
using RollsMary.Share.Helper;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Web.Api_For_QLine {
    public partial class CaliCustomer : System.Web.UI.Page {
        ApiResult _result = new ApiResult { Code = "-1", Datetime = DateTime.Now };
        ApiCustomer _customer = null;
        string _customerJson = string.Empty;
        bool _isTest =  SysUtil.GetIsLogForTest();

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();

            try {
                string _action = string.Empty;
                string _msg = string.Empty;
                if (!IsPostBack) {
                    if (Request.Form.Count > 0) {
                        foreach (string _key in Request.Form.AllKeys) {
                            if (_key == "data") {
                                _customerJson = Request.Form.GetValues(_key)[0];
                                _customer = JsonConvert.DeserializeObject<ApiCustomer>(_customerJson);
                            } else if (_key == "action") {
                                _action = Request.Form.GetValues(_key)[0];
                            }
                        }

                        //test data,Only for test
                        if (_isTest) {
                            SysUtil.WriteErrorLog(0, 0, "ApiCustomer_test", _customerJson);
                        }

                        //write to db
                        if (_customer != null) {
                            SyncApi _api = new SyncApi();
                            _result = _api.Process_ApiCustomerFromQLine(_customer, _action);
                        }

                    }
                }
                //Response
                SysUtil.AddHostNameToResponse(_result);
                Response.Write(JsonConvert.SerializeObject(_result));
                if (_isTest) {
                    SysUtil.WriteErrorLog(0, 0, "ApiCustomer_test", JsonConvert.SerializeObject(_result));
                }

                //Log
                _logUtil.LogApi("CaliCustomer", __startCallDate, Request.Form, _result);
            } catch (Exception ex) {
                //error
                _result.Code = "-1";
                _result.Datetime = DateTime.Now;
                _result.Msg = ex.Message;
                SysUtil.AddHostNameToResponse(_result);

                string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                _logUtil.LogApi("CaliCustomer", __startCallDate, Request.Form, string.Empty, ex);

                Response.Write(JsonConvert.SerializeObject(_result));

                //log error
                SysUtil.WriteWcfErrorLog(ex, "CaliCustomerPhoto", _customerJson);
            }

        }
    }
}