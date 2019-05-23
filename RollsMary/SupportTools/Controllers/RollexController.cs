using System;
using System.Globalization;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using System.Web;
using System.Web.Mvc;
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using Microsoft.Owin.Security;
using RollexSupportTools.Models;
using RollexSupportTools.Models.ModelsCali;
using RollexSupportTools.Models.ModelsSuncity;
using System.Collections.Generic;
using System.Web.Routing;
using RollexSupportTools.Helpers;


namespace RollexSupportTools.Controllers {
    public class RollexController : Controller {

        protected struct RequestValue {
            public const string AgentCode = "AgentCode";
            public const string PrefixNew = "PrefixNew";
            public const string PrefixOld = "PrefixOld";
            public const string UpperLineAgentCode = "UpperLineAgentCode";
            public const string CompNo = "CompNo";
            public const string StartDateTime = "StartDateTime";
        }

        protected struct PDataValue {
            public const string RollingCheckIn = "rollingCheckIn";
            public const string PlaceCheckIn = "placeCheckIn";
        }

        private RollexCaliDataContext caliContext;
        private RollexSuncityDataContext suncityContext;

        private Utils helperUtils;
        private string __agentCode, __prefixNew, __prefixOld, __upperLineAgentCode;
        private string __changeLineSubmitCrl = "disabled";
        private string __reCalSubmitCrl = "disabled";
        private string __databaseName = "";
        private string __serverName = "";
        public RollexController() {
            caliContext = new RollexCaliDataContext();
            suncityContext = new RollexSuncityDataContext();
            helperUtils = new Utils();
            __agentCode = __prefixNew = __prefixOld = __upperLineAgentCode = "";
        }

        public void SelectedDatabase(string pSelected) {
            ViewData[Utils.ViewData.SelectCali] = "";
            ViewData[Utils.ViewData.SelectSuncity] = "";
            switch (pSelected) {
                case Utils.DatabaseName.ROLLEX_SUNCITY:
                    ViewData[Utils.ViewData.SelectSuncity] = "Selected";
                    __databaseName = "Suncity";
                    __serverName = "V2";
                    break;
                case Utils.DatabaseName.ROLLEX_CALI:
                    ViewData[Utils.ViewData.SelectCali] = "Selected";
                    __databaseName = "Cali";
                    __serverName = "V2";
                    break;
            }
        }

        public void CheckDatabaseAccess() {
            string _disabled = "disabled";
            string[] _dbList = helperUtils.GetDBList(Session["DBLst"].ToString());
            if (!_dbList.Contains("SUNCITYLIVE"))
                ViewData[Utils.ViewData.HiddenSuncity] = _disabled;
            if (!_dbList.Contains("CALILIVE"))
                ViewData[Utils.ViewData.HiddenCali] = _disabled;
            //ViewData[Utils.ViewData.HiddenJiuDing] = hidden;
        }

        public ActionResult AgentChangeLine() {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<AgentChangeLineModel> _spzChangeAgentLine_AllModel = new List<AgentChangeLineModel>();
                ViewData["ChangeLineSubmitCrl"] = __changeLineSubmitCrl;

                _spzChangeAgentLine_AllModel = new List<AgentChangeLineModel>();
                return View(_spzChangeAgentLine_AllModel);
            }
        }

        [HttpPost]
        public ActionResult AgentChangeLine(AgentChangeLineModel model, string button, FormCollection pData) {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<AgentChangeLineModel> _spzChangeAgentLine_AllModel = new List<AgentChangeLineModel>();

                __agentCode = Request[RequestValue.AgentCode].ToString();
                __prefixNew = Request[RequestValue.PrefixNew].ToString();
                __prefixOld = Request[RequestValue.PrefixOld].ToString();
                __upperLineAgentCode = Request[RequestValue.UpperLineAgentCode].ToString();

                int? rtnCode = 0;
                string rtnMsg = "";
                SelectedDatabase(pData["dbConnect"]);
                if (button == "Preview") {
                    try {
                        //List<spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = context.spzChangeAgentLine_All("AA01091", "AA", "AA", "AA0109", DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();
                        List<Models.ModelsCali.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllCaliList = new List<Models.ModelsCali.spzChangeAgentLine_AllResult>();
                        List<Models.ModelsSuncity.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllSuncityList = new List<Models.ModelsSuncity.spzChangeAgentLine_AllResult>();
                        var query = _spzChangeAgentLine_AllCaliList.Select(x => new AgentChangeLineModel());
                        if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_CALI) {
                            _spzChangeAgentLine_AllCaliList = caliContext.spzChangeAgentLine_All(__agentCode, __prefixOld, __prefixNew, __upperLineAgentCode, DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();

                            query = _spzChangeAgentLine_AllCaliList.Select(x => new AgentChangeLineModel() {
                                wAgentCodeIn = x.wAgentCodeIn,
                                wEffYearMth = x.wEffYearMth,
                                wNewAgentCode = x.wNewAgentCode,
                                wNewAgentCodeUpper = x.wNewAgentCodeUpper,
                                //wNewAgentLevel = x.wNewAgentLevel,
                                wNewShareLevel = (int)x.wNewShareLevel,
                                wOldAgentCode = x.wOldAgentCode
                            });
                        }
                        else if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_SUNCITY) {
                            _spzChangeAgentLine_AllSuncityList = suncityContext.spzChangeAgentLine_All(__agentCode, __prefixOld, __prefixNew, __upperLineAgentCode, DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();

                            query = _spzChangeAgentLine_AllSuncityList.Select(x => new AgentChangeLineModel() {
                                wAgentCodeIn = x.wAgentCodeIn,
                                wEffYearMth = x.wEffYearMth,
                                wNewAgentCode = x.wNewAgentCode,
                                wNewAgentCodeUpper = x.wNewAgentCodeUpper,
                                wNewAgentLevel = x.wNewAgentLevel,
                                wNewShareLevel = (int)x.wNewShareLevel,
                                wOldAgentCode = x.wOldAgentCode
                            });
                        }

                        __changeLineSubmitCrl = "";
                        _spzChangeAgentLine_AllModel = query.ToList();
                        ViewData["PrefixOld"] = __prefixOld;
                        ViewData["PrefixNew"] = __prefixNew;
                        ViewData["AgentCode"] = __agentCode;
                        ViewData["UpperAgent"] = __upperLineAgentCode;
                        ViewData["ChangeLineSubmitCrl"] = __changeLineSubmitCrl;

                        return View(_spzChangeAgentLine_AllModel);
                        //return RedirectToAction("Index");
                    }
                    catch(Exception ex) {

						string _s = ex.Message;
                        return View(_spzChangeAgentLine_AllModel);
                    }
                }
                else if (button == "Submit") {
                    string _yearMth = DateTime.Now.ToString("yyyyMM");
                    string _script = string.Format("exec util.spzChangeAgentLine_All '{0}', '{1}', '{2}', '{3}', '{4}', '{5}', 0,''", __agentCode, __prefixOld, __prefixNew, __upperLineAgentCode, _yearMth, "N");
                    string _userId = (Session["User"] != null) ? Session["User"].ToString() : "";
                    string _functionName = Utils.FunctionName.CHANGE_AGENT_LINE.ToString();

                    try {
                        if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_CALI) {
                            List<Models.ModelsCali.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllCaliList = caliContext.spzChangeAgentLine_All(__agentCode, __prefixOld, __prefixNew, __upperLineAgentCode, _yearMth, "N", ref rtnCode, ref rtnMsg).ToList();
                        }
                        else if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_SUNCITY) {
                            List<Models.ModelsSuncity.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllSuncityList = suncityContext.spzChangeAgentLine_All(__agentCode, __prefixOld, __prefixNew, __upperLineAgentCode, _yearMth, "N", ref rtnCode, ref rtnMsg).ToList();
                        }
                        //Add Function Log
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'S', _script, __databaseName, __serverName, "");
                    }
                    catch {
                        //Add Function Log
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'F', _script, __databaseName, __serverName, "");
                    }
                }
                return View(_spzChangeAgentLine_AllModel);
                //return RedirectToActionPermanent("AgentChangeLineList", "Rollex", model);
                //return View(model);
            }
        }

        public ActionResult ReCalAgentBal() {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<ReCalAgentBalModel> reCalAgentBalModel = new List<ReCalAgentBalModel>();
                ViewData["ReCalSubmitCrl"] = __reCalSubmitCrl;

                reCalAgentBalModel = new List<ReCalAgentBalModel>();
                return View(reCalAgentBalModel);
            }
        }

        [HttpPost]
        public ActionResult ReCalAgentBal(AgentChangeLineModel model, string button, FormCollection pData) {
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<ReCalAgentBalModel> reCalAgentBalModel = new List<ReCalAgentBalModel>();

                SelectedDatabase(pData["dbConnect"]);
                if (button == "Preview") {
                    try {
                        List<Models.ModelsCali.spzRecalAgentBalResult> _spzRecalAgentBalCaliList = new List<Models.ModelsCali.spzRecalAgentBalResult>();
                        List<Models.ModelsSuncity.spzRecalAgentBalResult> _spzReCalAgentBalSuncityList = new List<Models.ModelsSuncity.spzRecalAgentBalResult>();
                        var query = _spzRecalAgentBalCaliList.Select(x => new ReCalAgentBalModel());
                        if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_CALI) {
                            _spzRecalAgentBalCaliList = caliContext.spzRecalAgentBal("N").ToList();

                            query = _spzRecalAgentBalCaliList.Select(x => new ReCalAgentBalModel() {
                                wAgentCodeIn = x.wAgentCodeIn,
                                wCompNo = (int)x.wCompNo,
                                wCurrency = "HKD",
                                oldCapitalAmt = (double)x.wCapitalAmt,
                                oldFreezeAmt = (double)x.wFreezeAmt,
                                oldHoldChip = (double)x.wHoldChipAmt,
                                oldMthInterestAmt = (double)x.wMthInterestAmt,
                                oldOperateAmt = (double)x.wOperateAmt,
                                oldStoreCashChip = (double)x.wStoreCashChip,
                                oldYellowAmt = (double)x.wYellowAmt,
                                wSep = "    ",
                                newCapitalAmt = (double)x.wNewCapitalAmt,
                                wBal = (double)x.wNewBal,
                                newFreezeAmt = (double)x.wNewFreezeAmt,
                                newHoldChipAmt = (double)x.wNewHoldChipAmt,
                                newMthInterestAmt = (double)x.wNewMthInterestAmt,
                                newYellowAmt = (double)x.wNewYellowAmt
                            });
                        }
                        else if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_SUNCITY) {
                            _spzReCalAgentBalSuncityList = suncityContext.spzRecalAgentBal("N").ToList();

                            query = _spzReCalAgentBalSuncityList.Select(x => new ReCalAgentBalModel() {
                                wAgentCodeIn = x.wAgentCodeIn,
                                wCompNo = (int)x.wCompNo,
                                wCurrency = x.wCurrCode,
                                oldCapitalAmt = (double)x.wCapitalAmt,
                                oldFreezeAmt = (double)x.wFreezeAmt,
                                oldHoldChip = (double)x.wHoldChipAmt,
                                oldMthInterestAmt = (double)x.wMthInterestAmt,
                                oldOperateAmt = (double)x.wOperateAmt,
                                oldStoreCashChip = (double)x.wStoreCashChip,
                                oldYellowAmt = (double)x.wYellowAmt,
                                wSep = "  ",
                                newCapitalAmt = (double)x.wCapitalAmt_Cal,
                                wBal = (double)x.wBal_Cal,
                                newFreezeAmt = (double)x.wFreezeAmt_Cal,
                                newHoldChipAmt = (double)x.wHoldChipAmt_Cal,
                                newMthInterestAmt = (double)x.wMthInterestAmt_Cal,
                                newYellowAmt = (double)x.wYellowAmt_Cal
                            });
                        }
                        __reCalSubmitCrl = "";
                        reCalAgentBalModel = query.ToList();

                        return View(reCalAgentBalModel);
                        //return RedirectToAction("Index");
                    }
                    catch {
                        return View(reCalAgentBalModel);
                    }
                }
                else if (button == "Submit") {
                    string _script = string.Format("exec util.spzRecalAgentBalV2 '{0}'", "N");
                    string _userId = (Session["User"] != null) ? Session["User"].ToString() : "";
                    string _functionName = Utils.FunctionName.CHANGE_AGENT_LINE.ToString();

                    try {
                        if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_CALI) {
                            List<Models.ModelsCali.spzRecalAgentBalResult> _spzRecalAgentBalCaliList = caliContext.spzRecalAgentBal("Y").ToList();
                        }
                        else if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_SUNCITY) {
                            List<Models.ModelsSuncity.spzRecalAgentBalResult> _spzRecalAgentBalSuncityList = suncityContext.spzRecalAgentBal("Y").ToList();
                        }
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'S', _script, __databaseName, __serverName, "");
                        return View(reCalAgentBalModel);
                    }
                    catch {
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'F', _script, __databaseName, __serverName, "");
                        return View(reCalAgentBalModel);
                    }
                }
                return View(reCalAgentBalModel);
            }
            //return RedirectToActionPermanent("AgentChangeLineList", "Rollex", model);
            //return View(model);
        }

        public ActionResult RollingCheckIn(string id) {
            ViewData[RequestValue.StartDateTime] = DateTime.Now.AddMinutes(-30).ToString("dd-MM-yyyy HH:mm:ss");
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<RollingCheckInModel> rollingCheckInModel = new List<RollingCheckInModel>();
                //ViewData["ChangeLineSubmitCrl"] = __changeLineSubmitCrl;

                rollingCheckInModel = new List<RollingCheckInModel>();
                return View(rollingCheckInModel);
            }
        }

        [HttpPost]
        public ActionResult RollingCheckIn(RollingCheckInModel item, string button, FormCollection pData, string id) {
            string _agentCode = "";
            int _compNo = 0;
            DateTime _startdateTime = DateTime.Now;
            if (Session["User"] == null) {
                return RedirectToAction("Index", "Home");
            }
            else {
                CheckDatabaseAccess();
                IList<RollingCheckInModel> _rollingCheckInModel = new List<RollingCheckInModel>();

                _agentCode = Request[RequestValue.AgentCode].ToString();
                Int32.TryParse(Request[RequestValue.CompNo].ToString(), out _compNo);
                DateTime.TryParse(Request[RequestValue.StartDateTime].ToString(), out _startdateTime);

                SelectedDatabase(pData["dbConnect"]);
                if (pData[PDataValue.RollingCheckIn] != null || pData[PDataValue.PlaceCheckIn] != null) {
                    string _rollingCheckIn = "C";
                    string _placeCheckIn = "C";
                    string _rollTranID = "";
                    if (pData[PDataValue.RollingCheckIn] != null) {
                        _rollingCheckIn = "O";
                        _placeCheckIn = "O";
                        _rollTranID = pData[PDataValue.RollingCheckIn];
                    }
                    else {
                        _placeCheckIn = "O";
                        _rollTranID = pData[PDataValue.PlaceCheckIn];
                    }

                    string _script = string.Format("exec util.spaRollTranStatusUpdate '{0}', '{1}', '{2}'", _rollTranID, _rollingCheckIn, _placeCheckIn);
                    string _userId = (Session["User"] != null) ? Session["User"].ToString() : "";
                    string _functionName = Utils.FunctionName.CHANGE_AGENT_LINE.ToString();

                    try {
                        if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_CALI) {
                            caliContext.spaRollTranStatusUpdate(_rollTranID, _rollingCheckIn, _placeCheckIn);
                        }
                        else if (pData["dbConnect"] == Utils.DatabaseName.ROLLEX_SUNCITY) {
                            suncityContext.spaRollTranStatusUpdate(_rollTranID, _rollingCheckIn, _placeCheckIn);
                        }
                        //Add Function Log
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'S', _script, __databaseName, __serverName, "");
                    }
                    catch {
                        //Add Function Log
                        helperUtils.InsertFunctionLog(_userId, _functionName, 'F', _script, __databaseName, __serverName, "");
                    }
                }
                _rollingCheckInModel = GetRollingCheckInModelList(_compNo, _agentCode, _startdateTime, pData["dbConnect"]);
                ViewData[RequestValue.CompNo] = _compNo.ToString();
                ViewData[RequestValue.StartDateTime] = _startdateTime.ToString("dd-MM-yyyy HH:mm:ss");
                ViewData[RequestValue.AgentCode] = _agentCode;
                return View(_rollingCheckInModel);
            }
        }

        public IList<RollingCheckInModel> GetRollingCheckInModelList(int pCompNo, string pAgentCode, DateTime pStartdateTime, string pDB) {
            IList<RollingCheckInModel> _rollingCheckInModel = new List<RollingCheckInModel>();

            try {
                //List<spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = context.spzChangeAgentLine_All("AA01091", "AA", "AA", "AA0109", DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();
                List<Models.ModelsCali.spqGetPlaceQuitRollTranResult> _spqGetPlaceQuitRollTranCaliList = new List<Models.ModelsCali.spqGetPlaceQuitRollTranResult>();
                List<Models.ModelsSuncity.spqGetPlaceQuitRollTranResult> _spqGetPlaceQuitRollTranSuncityList = new List<Models.ModelsSuncity.spqGetPlaceQuitRollTranResult>();
                //List<Models.ModelsSuncity.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllSuncityList = new List<Models.ModelsSuncity.spzChangeAgentLine_AllResult>();
                var query = _spqGetPlaceQuitRollTranCaliList.Select(x => new RollingCheckInModel());
                if (pDB == Utils.DatabaseName.ROLLEX_CALI) {
                    _spqGetPlaceQuitRollTranCaliList = caliContext.spqGetPlaceQuitRollTran(pCompNo, pAgentCode, pStartdateTime, DateTime.Now, 'N').ToList();

                    query = _spqGetPlaceQuitRollTranCaliList.Select(x => new RollingCheckInModel() {
                        wCompNo = (int)x.wCompNo,
                        wAgentCodeIn = x.wAgentCodeIn,
                        wAgentCode = x.wAgentCode,
                        wCName = x.wCName,
                        wCageCodeIn = x.wCageCodeIn,
                        wTranNo = x.wTranNo,
                        wInDateTime = ((DateTime)x.wInDateTime).ToString(),
                        wOutDateTime = (x.wOutDateTime == null ? "" : ((DateTime)x.wOutDateTime).ToString()),
                        wRolling = (double)x.wRolling,
                        wStatus = x.wStatus,
                        wStatus_Place = x.wStatus_Place
                    });
                }
                else if (pDB == Utils.DatabaseName.ROLLEX_SUNCITY) {
                    _spqGetPlaceQuitRollTranSuncityList = suncityContext.spqGetPlaceQuitRollTran(pCompNo, pAgentCode, pStartdateTime, DateTime.Now, 'N').ToList();

                    query = _spqGetPlaceQuitRollTranSuncityList.Select(x => new RollingCheckInModel() {
                        wCompNo = (int)x.wCompNo,
                        wAgentCodeIn = x.wAgentCodeIn,
                        wAgentCode = x.wAgentCode,
                        wCName = x.wCName,
                        wCageCodeIn = x.wCageCodeIn,
                        wTranNo = x.wTranNo,
                        wInDateTime = ((DateTime)x.wInDateTime).ToString(),
                        wOutDateTime = (x.wOutDateTime == null ? "" : ((DateTime)x.wOutDateTime).ToString()),
                        wRolling = (double)x.wRolling,
                        wStatus = x.wStatus,
                        wStatus_Place = x.wStatus_Place
                    });
                }
                _rollingCheckInModel = query.ToList();
                return _rollingCheckInModel;
            }
            catch {
                return _rollingCheckInModel;
            }
        }

        public ActionResult AgentChangeLineList(AgentChangeLineModel model, string url) {
            //string _agentCode = string.Empty;
            //string _prefixNew = string.Empty;
            //string _prefixOld = string.Empty;
            //string _upperLineAgentCode = string.Empty;
            //if (routeDict.ContainsKey(RouteValue.AgentCode))
            //    _agentCode = routeDict[RouteValue.AgentCode].ToString();
            //if (routeDict.ContainsKey(RouteValue.PrefixNew))
            //    _prefixNew = routeDict[RouteValue.PrefixNew].ToString();
            //if (routeDict.ContainsKey(RouteValue.PrefixOld))
            //    _prefixOld = routeDict[RouteValue.PrefixOld].ToString();
            //if (routeDict.ContainsKey(RouteValue.UpperLineAgentCode))
            //    _upperLineAgentCode = routeDict[RouteValue.UpperLineAgentCode].ToString();

            //AgentChangeLineModel model = new AgentChangeLineModel() { AgentCode = _agentCode, PrefixNew = _prefixNew, PrefixOld = _prefixOld, UpperLineAgentCode = _upperLineAgentCode };

            try {
                int? rtnCode = 0;
                string rtnMsg = "";

                //List<spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = context.spzChangeAgentLine_All("AA01091", "AA", "AA", "AA0109", DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();


                List<Models.ModelsCali.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = caliContext.spzChangeAgentLine_All(model.AgentCode, model.PrefixOld, model.PrefixNew, model.UpperLineAgentCode, DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();
                //context.SubmitChanges();

                var query = _spzChangeAgentLine_AllList.Select(x => new AgentChangeLineModel() {
                    wAgentCodeIn = x.wAgentCodeIn,
                    wEffYearMth = x.wEffYearMth,
                    wNewAgentCode = x.wNewAgentCode,
                    wNewAgentCodeUpper = x.wNewAgentCodeUpper,
                    //wNewAgentLevel = x.wNewAgentLevel,
                    wNewShareLevel = (int)x.wNewShareLevel,
                    wOldAgentCode = x.wOldAgentCode
                });

                IList<AgentChangeLineModel> _spzChangeAgentLine_AllModel = query.ToList();
                return View(_spzChangeAgentLine_AllModel);
                //return RedirectToAction("Index");
            }
            catch {
                return View(model);
            }
        }

        [HttpPost]
        public ActionResult AgentChangeLineList(AgentChangeLineModel model) {
            try {
                int? rtnCode = 0;
                string rtnMsg = "";

                //List<spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = context.spzChangeAgentLine_All("AA01091", "AA", "AA", "AA0109", DateTime.Now.ToString("yyyyMM"), "Y", ref rtnCode, ref rtnMsg).ToList();


                List<Models.ModelsCali.spzChangeAgentLine_AllResult> _spzChangeAgentLine_AllList = caliContext.spzChangeAgentLine_All(model.AgentCode, model.PrefixOld, model.PrefixNew, model.UpperLineAgentCode, DateTime.Now.ToString("yyyyMM"), "N", ref rtnCode, ref rtnMsg).ToList();
                //context.SubmitChanges();

                return View();
                //return RedirectToAction("Index");
            }
            catch {
                return View(model);
            }
        }
    }
}