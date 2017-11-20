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
//RollsMary.Web.Api_For_QLine.CaliAgent
namespace RollsMary.Web.Api_For_QLine {
    public partial class CaliAgent : System.Web.UI.Page {
        ApiResult _result = new ApiResult { Code = "-1", Datetime = DateTime.Now };
        string _agentJson = string.Empty;
        ApiAgent _agent = null;
        bool _isTest = SysUtil.GetIsLogForTest();
        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            try {
                string _action = string.Empty;
                if (_isTest) {
                    SysUtil.WriteErrorLog(0, 0, "agent_test", "Start");
                }
                string _msg = string.Empty;
                if (!IsPostBack) {
                    if (Request.Form.Count > 0) {
                        foreach (string _key in Request.Form.AllKeys) {
                            if (_key == "data") {
                                _agentJson = Request.Form.GetValues(_key)[0];
                                _agent = JsonConvert.DeserializeObject<ApiAgent>(_agentJson);
                            }
                            else if (_key == "action") {
                                _action = Request.Form.GetValues(_key)[0];
                            }
                        }
                        //test data,Only for test
                        if (_isTest) {
                            SysUtil.WriteErrorLog(0, 0, "agent_test", _agentJson);
                        }

                        //write to db
                        if (_agent != null) {
                            SyncApi _api = new SyncApi();
                            _result = _api.Process_ApiAgentFromQLine(_agent, _action);
                        }
                    }
                }
                //Response
                if (_isTest) {
                    SysUtil.WriteErrorLog(0, 0, "agent_test Result", JsonConvert.SerializeObject(_result));
                }
                SysUtil.AddHostNameToResponse(_result);
                //Log
                _logUtil.LogApi("CaliAgent", __startCallDate, Request.Form, _result);
                Response.Write(JsonConvert.SerializeObject(_result));
            }
            catch (Exception ex) {
                //error
                _result.Code = "-1";
                _result.Datetime = DateTime.Now;

                _result.Msg = ex.Message;
                SysUtil.AddHostNameToResponse(_result);

                string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                _logUtil.LogApi("CaliAgent", __startCallDate, Request.Form, string.Empty, ex);


                Response.Write(JsonConvert.SerializeObject(_result));
                //log error
                SysUtil.WriteWcfErrorLog(ex, "CaliAgent", _agentJson);
            }
        }
    }
}