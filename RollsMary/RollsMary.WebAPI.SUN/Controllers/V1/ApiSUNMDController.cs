using AcsFabric.Data.Helper;
using RollsMary.Data.Infos.SMS;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.WebAPI.SUN.DataContext.SUNMDDataContext;
using RollsMary.WebAPI.SUN.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Cors;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNMDController : ApiController {

        SMSInfo _smsInfo = new SMSInfo();

        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        public string __cs_API_SUNERP = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;

        private string __logStringFormat = "Result:{0} {1}, User_id: {2}, agent_codein: {3}";

        [HttpPost]
        public string GetVersion() {

            return "V1";

        }

        //1.1
        [HttpPost]
        public JsonResult<GetAgentFollowListRp> GetAgentFollowList([FromBody] GetAgentFollowListRt pRt) {
            GetAgentFollowListRp _rp = new GetAgentFollowListRp();

            if (string.IsNullOrEmpty(pRt.pUserID)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.wLst = new List<AgentFollowListDataModel>();
                    List<SUNMD_GetAgentFollowListResult> _lst = new List<SUNMD_GetAgentFollowListResult>();

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                        _lst = _dc.SUNMD_GetAgentFollowList(pRt.pUserID).ToList();
                    }
                    if (_lst.Any()) {
                        _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<AgentFollowListDataModel>()));
                    }
                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //1.2
        [HttpPost]
        public JsonResult<CheckAccessRightByUserRp> CheckAccessRightByUser([FromBody] CheckAccessRightByUserRt pRt) {
            CheckAccessRightByUserRp _rp = new CheckAccessRightByUserRp();

            string _msg = "";
            int? _errCode = 0;
            if (string.IsNullOrEmpty(pRt.pUserID)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.wResult = new AccessRightByUserRpDataModel();
                    _rp.wResult.wAccessList = new List<AccessRightByUserRtDataModel>();
                    _rp.wResult.wdenyList = new List<AccessRightByUserRtDataModel>();
                    List<AccessRightByUserRtDataModel> _denyList = new List<AccessRightByUserRtDataModel>();
                    List<AccessRightByUserRtDataModel> _accessList = new List<AccessRightByUserRtDataModel>();

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                        XElement pXMLAgentCodeIn = null;
                        string _pXMLAgentCodeInStr = Transform.ToXML<AccessRightByUserRtDataModel>(pRt.pCheckAgentList).InnerXml;
                        pXMLAgentCodeIn = XElement.Parse(_pXMLAgentCodeInStr);

                        List<SUNMD_CheckAccessRightByUserResult> _lst = _dc.SUNMD_CheckAccessRightByUser(pRt.pUserID, pXMLAgentCodeIn, ref _errCode, ref _msg).ToList();
                        foreach (var item in _lst) {
                            if (item.wHasAccessRight == "Y") {
                                _accessList.Add(new AccessRightByUserRtDataModel { wAgentCodeIn = item.wAgentCodeIn });
                            } else {
                                _denyList.Add(new AccessRightByUserRtDataModel { wAgentCodeIn = item.wAgentCodeIn });
                            }
                        }
                    }
                    if (pRt.pCheckAgentList.Any()) {
                        // Temp set all agent is allow access.
                        _rp.wResult.wdenyList = _denyList;
                        _rp.wResult.wAccessList = _accessList;

                    }
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //1.3
        [HttpPost]
        public JsonResult<GetAgentMDInfoRp> GetAgentMDInfo([FromBody] GetAgentMDInfoRt pRt) {
            GetAgentMDInfoRp _rp = new GetAgentMDInfoRp();

            if (!pRt.pAgentList.Any() || pRt.pStartDatetime == null || pRt.pEndDatetime == null) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.wAgentMDInfoData = new GetAgentMDInfoDataModel();
                    _rp.wAgentMDInfoData.wTripList = new List<TripDataModel>();
                    _rp.wAgentMDInfoData.wEventList = new List<EventDataModel>();
                    _rp.wAgentMDInfoData.wActivityList = new List<ActivityDataModel>();
                    List<SUNMD_GetAgentTripLstResult> _tripLst = new List<SUNMD_GetAgentTripLstResult>();
                    List<SUNMD_GetAgentEventLstResult> _eventLst = new List<SUNMD_GetAgentEventLstResult>();
                    List<SUNMD_GetAgentActivityLstResult> _activitylst = new List<SUNMD_GetAgentActivityLstResult>();

                    XElement pXMLAgentCodeIn = null;
                    string _pXMLAgentCodeInStr = Transform.ToXML<GetAgentMDInfoRtDataModel>(pRt.pAgentList).InnerXml;
                    pXMLAgentCodeIn = XElement.Parse(_pXMLAgentCodeInStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                        _tripLst = _dc.SUNMD_GetAgentTripLst(pXMLAgentCodeIn, pRt.pStartDatetime, pRt.pEndDatetime).ToList();
                        _eventLst = _dc.SUNMD_GetAgentEventLst(pXMLAgentCodeIn, pRt.pStartDatetime, pRt.pEndDatetime).ToList();
                        _activitylst = _dc.SUNMD_GetAgentActivityLst(pXMLAgentCodeIn, pRt.pStartDatetime, pRt.pEndDatetime).ToList();
                    }
                    if (_tripLst.Any()) {
                        _tripLst.ForEach(e => _rp.wAgentMDInfoData.wTripList.Add(e.CastWithPropertyNames<TripDataModel>()));
                    }
                    if (_eventLst.Any()) {
                        _eventLst.ForEach(e => _rp.wAgentMDInfoData.wEventList.Add(e.CastWithPropertyNames<EventDataModel>()));
                    }
                    if (_activitylst.Any()) {
                        _activitylst.ForEach(e => _rp.wAgentMDInfoData.wActivityList.Add(e.CastWithPropertyNames<ActivityDataModel>()));
                    }

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        // 1.4
        [HttpPost]
        public JsonResult<SetTripRp> SetTrip([FromBody] SetTripRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetTripRp _rp = new SetTripRp();
            _rp.result = new SetTripResultModel();

            SUNMD_SetTripResult _rtn = new SUNMD_SetTripResult();

            List<SetTripRt> _wLst = new List<SetTripRt>();
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTripRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetTrip(pXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.result.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        // 1.5
        [HttpPost]
        public JsonResult<SetTripEventRp> SetTripEvent([FromBody] SetTripEventRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetTripEventRp _rp = new SetTripEventRp();
            _rp.result = new SetTripEventResultModel();

            SUNMD_SetTripEventResult _rtn = new SUNMD_SetTripEventResult();

            List<SetTripEventRt> _wLst = new List<SetTripEventRt>();
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTripEventRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetTripEvent(pXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.result.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        // 1.6
        [HttpPost]
        public JsonResult<EditActivityRp> EditActivity([FromBody] EditActivityRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            EditActivityRp _rp = new EditActivityRp();

            SUNMD_EditActivityResult _rtn = new SUNMD_EditActivityResult();

            List<EditActivityRt> _wLst = new List<EditActivityRt>();
            pRt.wReminderDt = pRt.wReminder == "N" ? null : pRt.wReminderDt;
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<EditActivityRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_EditActivity(pXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        // 1.7
        [HttpPost]
        public JsonResult<GetRptRollingSumRp> GetRptRollingSum([FromBody] GetRptRollingSumRt pRt) {
            GetRptRollingSumRp _rp = new GetRptRollingSumRp();

            if (pRt.pStartDate == null || pRt.pEndDate == null) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.wLst = new List<RptRollingSumModel>();
                    List<SUNMD_GetRptRollingSumResult> _lst = new List<SUNMD_GetRptRollingSumResult>();

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                        _lst = _dc.SUNMD_GetRptRollingSum(pRt.pStartDate, pRt.pEndDate).ToList();
                    }
                    if (_lst.Any()) {
                        _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<RptRollingSumModel>()));
                    }
                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        // 1.8 
        [HttpPost]
        public JsonResult<GetAgentActivityByDateRp> GetAgentActivityByDate([FromBody] GetAgentActivityByDateRt pRt) {
            GetAgentActivityByDateRp _rp = new GetAgentActivityByDateRp();
            _rp.wAgentActivityByDateLst = new List<GetAgentActivityByDateDataModel>();
            try {
                List<SUNMD_GetAgentActivityByDateResult> _lstOrg = new List<SUNMD_GetAgentActivityByDateResult>();
                List<TripRidModel> _tripRidlst = new List<TripRidModel>();
                List<SUNMD_GetAgentActivityInfoByAgentResult> _agentInfoLst = new List<SUNMD_GetAgentActivityInfoByAgentResult>();
                List<SUNMD_GetAgentTripLstByRowIDResult> _tripInfolst = new List<SUNMD_GetAgentTripLstByRowIDResult>();

                XElement pXMLAgentCodeIn = null;
                string _pXMLAgentCodeInStr = Transform.ToXML<AgentModel>(pRt.pAgentList).InnerXml;
                pXMLAgentCodeIn = XElement.Parse(_pXMLAgentCodeInStr);

                //Get Data
                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                    _lstOrg = _dc.SUNMD_GetAgentActivityByDate(pXMLAgentCodeIn, pRt.pFromDate, pRt.pToDate).ToList();

                    _agentInfoLst = _dc.SUNMD_GetAgentActivityInfoByAgent(pXMLAgentCodeIn).ToList();

                    _lstOrg.ForEach(e => _tripRidlst.Add(e.CastWithPropertyNames<TripRidModel>()));
                    XElement pXMLTripRid = null;
                    string _pXMLTripRidStr = Transform.ToXML<TripRidModel>(_tripRidlst).InnerXml;
                    pXMLTripRid = XElement.Parse(_pXMLTripRidStr);

                    _tripInfolst = _dc.SUNMD_GetAgentTripLstByRowID(pXMLTripRid).ToList();
                }

                //Data Binding
                foreach (var _agent in pRt.pAgentList) {
                    GetAgentActivityByDateDataModel _data = new GetAgentActivityByDateDataModel();
                    SUNMD_GetAgentActivityInfoByAgentResult _agentInfo = new SUNMD_GetAgentActivityInfoByAgentResult();
                    _agentInfo = _agentInfoLst.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn).FirstOrDefault();
                    _data.wAgentCodeIn = _agentInfo.wAgentCodeIn;
                    _data.wAgentCode_Display = _agentInfo.wAgentCode_Display;
                    _data.wAgentCName = _agentInfo.wAgentCName;
                    _data.wAgentMDBossCName = _agentInfo.wMDBossCName;
                    _data.wIsOnfloor = _agentInfo.wIsOnFloor;

                    // TripList
                    List<SUNMD_GetAgentTripLstByRowIDResult> _curAgentTripInfoLst = new List<SUNMD_GetAgentTripLstByRowIDResult>();
                    _curAgentTripInfoLst = _tripInfolst.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn).ToList();

                    List<TripModel> _tripList = new List<TripModel>();
                    foreach (var _agentTripInfo in _curAgentTripInfoLst) {
                        _tripList.Add(new TripModel() {
                            RowID = _agentTripInfo.RowID,
                            wStartDatetime = _agentTripInfo.wStartDateTime,
                            wEndDatetime = _agentTripInfo.wEndDateTime,
                            wTripTitle = _agentTripInfo.wTripTitle,
                            wTripType = _agentTripInfo.wTripType,
                            wLocation = _agentTripInfo.wLocation,
                            wCreateByCName = _agentTripInfo.wCreateByCName
                        });
                    }
                    _data.wTripList = _tripList;

                    // Task List
                    List<SUNMD_GetAgentActivityByDateResult> _curAgentActivityByDateLst = new List<SUNMD_GetAgentActivityByDateResult>();
                    _curAgentActivityByDateLst = _lstOrg.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn && w.wDataType == "ACTIVITY").ToList();

                    List<ActivityModel> _activityList = new List<ActivityModel>();
                    foreach (var _agentActivityByDate in _curAgentActivityByDateLst) {
                        List<RegionModel> regionLst = new List<RegionModel>();
                        string[] _regions = _agentActivityByDate.wRegionCDLstStr.Split(',');
                        foreach (string region in _regions) {
                            regionLst.Add(new RegionModel { wRegion = region });
                        }

                        _activityList.Add(new ActivityModel() {
                            wActivityRowId = _agentActivityByDate.wActivityRid,
                            wIsFullControlBySunpeople = _agentActivityByDate.wIsFullControlBySunpeople,
                            wReminder = _agentActivityByDate.wReminder,
                            wReminderDt = _agentActivityByDate.wReminderDatetime,
                            wCategoryType = _agentActivityByDate.wCategoryType,
                            wCategoryDetailType = _agentActivityByDate.wCategoryDetailType,
                            wDate = _agentActivityByDate.wDate,
                            wStartDatetime = _agentActivityByDate.wStartDateTime,
                            wEndDatetime = _agentActivityByDate.wEndDateTime,
                            wWholeDay = _agentActivityByDate.wWholeDay,
                            wRegionList = regionLst,
                            wCategoryName = _agentActivityByDate.wCategoryName,
                            wLocationName = _agentActivityByDate.wLocationName,
                            wShortRemark = _agentActivityByDate.wShortRemark,
                            wRemark = _agentActivityByDate.wRemark,
                            wStatus = _agentActivityByDate.wStatus,
                            wTripRowID = _agentActivityByDate.wTripRid,
                            wTripName = _agentActivityByDate.wTripTitle
                        });
                    }

                    _data.wActivityLst = _activityList;

                    _rp.wAgentActivityByDateLst.Add(_data);
                }
            } catch (Exception _ex) {
            }
            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetAgentActivityByDateRp> GetAgentActivityByDateV2([FromBody] GetAgentActivityByDateRt pRt) {
            GetAgentActivityByDateRp _rp = new GetAgentActivityByDateRp();
            _rp.wAgentActivityByDateLst = new List<GetAgentActivityByDateDataModel>();
            try {
                List<SUNMD_GetAgentActivityByDateResult> _lstOrg = new List<SUNMD_GetAgentActivityByDateResult>();
                List<TripRidModel> _tripRidlst = new List<TripRidModel>();
                List<SUNMD_GetAgentActivityInfoByAgentResult> _agentInfoLst = new List<SUNMD_GetAgentActivityInfoByAgentResult>();
                List<SUNMD_GetAgentTripLstByRowIDResult> _tripInfolst = new List<SUNMD_GetAgentTripLstByRowIDResult>();

                XElement pXMLAgentCodeIn = null;
                string _pXMLAgentCodeInStr = Transform.ToXML<AgentModel>(pRt.pAgentList).InnerXml;
                pXMLAgentCodeIn = XElement.Parse(_pXMLAgentCodeInStr);

                //Get Data
                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _lstOrg = _dc.SUNMD_GetAgentActivityByDate(pXMLAgentCodeIn, pRt.pDate, pRt.pDate).ToList();

                    _agentInfoLst = _dc.SUNMD_GetAgentActivityInfoByAgent(pXMLAgentCodeIn).ToList();

                    _lstOrg.ForEach(e => _tripRidlst.Add(e.CastWithPropertyNames<TripRidModel>()));
                    XElement pXMLTripRid = null;
                    string _pXMLTripRidStr = Transform.ToXML<TripRidModel>(_tripRidlst).InnerXml;
                    pXMLTripRid = XElement.Parse(_pXMLTripRidStr);

                    _tripInfolst = _dc.SUNMD_GetAgentTripLstByRowID(pXMLTripRid).ToList();
                }

                //Data Binding
                foreach (var _agent in pRt.pAgentList) {
                    GetAgentActivityByDateDataModel _data = new GetAgentActivityByDateDataModel();
                    SUNMD_GetAgentActivityInfoByAgentResult _agentInfo = new SUNMD_GetAgentActivityInfoByAgentResult();
                    _agentInfo = _agentInfoLst.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn).FirstOrDefault();
                    _data.wAgentCodeIn = _agentInfo.wAgentCodeIn;
                    _data.wAgentCode_Display = _agentInfo.wAgentCode_Display;
                    _data.wAgentCName = _agentInfo.wAgentCName;
                    _data.wAgentMDBossCName = _agentInfo.wMDBossCName;
                    _data.wIsOnfloor = _agentInfo.wIsOnFloor;

                    // TripList
                    List<SUNMD_GetAgentTripLstByRowIDResult> _curAgentTripInfoLst = new List<SUNMD_GetAgentTripLstByRowIDResult>();
                    _curAgentTripInfoLst = _tripInfolst.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn).ToList();

                    List<TripModel> _tripList = new List<TripModel>();
                    foreach (var _agentTripInfo in _curAgentTripInfoLst) {
                        _tripList.Add(new TripModel() {
                            RowID = _agentTripInfo.RowID,
                            wStartDatetime = _agentTripInfo.wStartDateTime,
                            wEndDatetime = _agentTripInfo.wEndDateTime,
                            wTripTitle = _agentTripInfo.wTripTitle,
                            wTripType = _agentTripInfo.wTripType,
                            wLocation = _agentTripInfo.wLocation,
                            wCreateByCName = _agentTripInfo.wCreateByCName
                        });
                    }
                    _data.wTripList = _tripList;

                    // Task List
                    List<SUNMD_GetAgentActivityByDateResult> _curAgentActivityByDateLst = new List<SUNMD_GetAgentActivityByDateResult>();
                    _curAgentActivityByDateLst = _lstOrg.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn && w.wDataType == "ACTIVITY").ToList();

                    List<ActivityModel> _activityList = new List<ActivityModel>();
                    foreach (var _agentActivityByDate in _curAgentActivityByDateLst) {
                        List<RegionModel> regionLst = new List<RegionModel>();
                        string[] _regions = _agentActivityByDate.wRegionCDLstStr.Split(',');
                        foreach (string region in _regions) {
                            regionLst.Add(new RegionModel { wRegion = region });
                        }

                        _activityList.Add(new ActivityModel() {
                            wActivityRowId = _agentActivityByDate.wActivityRid,
                            wIsFullControlBySunpeople = _agentActivityByDate.wIsFullControlBySunpeople,
                            wReminder = _agentActivityByDate.wReminder,
                            wReminderDt = _agentActivityByDate.wReminderDatetime,
                            wCategoryType = _agentActivityByDate.wCategoryType,
                            wCategoryDetailType = _agentActivityByDate.wCategoryDetailType,
                            wDate = _agentActivityByDate.wDate,
                            wStartDatetime = _agentActivityByDate.wStartDateTime,
                            wEndDatetime = _agentActivityByDate.wEndDateTime,
                            wWholeDay = _agentActivityByDate.wWholeDay,
                            wRegionList = regionLst,
                            wCategoryName = _agentActivityByDate.wCategoryName,
                            wLocationName = _agentActivityByDate.wLocationName,
                            wShortRemark = _agentActivityByDate.wShortRemark,
                            wRemark = _agentActivityByDate.wRemark,
                            wStatus = _agentActivityByDate.wStatus,
                            wTripRowID = _agentActivityByDate.wTripRid,
                            wTripName = _agentActivityByDate.wTripTitle
                        });
                    }

                    _data.wActivityLst = _activityList;

                    _rp.wAgentActivityByDateLst.Add(_data);
                }
            } catch (Exception _ex) {
            }
            return Json(_rp);
        }

        // 1.9
        [HttpPost]
        public JsonResult<SetCustomEventRp> SetCustomEvent([FromBody] SetCustomEventRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            long? _rtnActivitiesRid = null;
            long? _rtnTripRid = null;
            long? _rtnTripDtlRid = null;

            SetCustomEventRp _rp = new SetCustomEventRp();
            _rp.result = new SetCustomEventResultModel();

            SUNMD_SetCustomEventResult _rtn = new SUNMD_SetCustomEventResult();

            List<SetCustomEventRt> _wLst = new List<SetCustomEventRt>();
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetCustomEventRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetCustomEvent(pXML, ref _rtnActivitiesRid, ref _rtnTripRid, ref _rtnTripDtlRid, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.result.wActivityRowID = _rtnActivitiesRid;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.1
        [HttpPost]
        public JsonResult<GetCurActiveRollTranRp> GetCurActiveRollTran(GetCurActiveRollTranRt pRt) {
            GetCurActiveRollTranRp _rp = new GetCurActiveRollTranRp();

            try {
                _rp.wLst = new List<GetCurActiveRollTranDataModel>();
                List<SUNMD_GetCurActiveRollTranResult> _lst = new List<SUNMD_GetCurActiveRollTranResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                    _lst = _dc.SUNMD_GetCurActiveRollTran(pRt.pAgentCodeIn).ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<GetCurActiveRollTranDataModel>()));
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //2.2
        [HttpPost]
        public JsonResult<GetMDContactNoteOptionListRp> GetMDContactNoteOptionList() {
            GetMDContactNoteOptionListRp _rp = new GetMDContactNoteOptionListRp();

            try {
                _rp.wFlst = new List<MDContactNoteOptionModel>();
                _rp.wOlst = new List<MDContactNoteOptionModel>();

                List<SUNMD_GetMDContactNoteOptionListResult> _lst = new List<SUNMD_GetMDContactNoteOptionListResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetMDContactNoteOptionList().ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wFlst.Add(e.CastWithPropertyNames<MDContactNoteOptionModel>()));
                    _lst.ForEach(e => _rp.wOlst.Add(e.CastWithPropertyNames<MDContactNoteOptionModel>()));

                    _rp.wFlst.RemoveAll(i => i.wType == "MD_TRANFOLLOW");
                    _rp.wOlst.RemoveAll(i => i.wType == "MD_SWITCHEDCOMM");
                }
            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //2.3
        [HttpPost]
        public JsonResult<GetMDContactNotesByRowIDRp> GetMDContactNotesByRowID([FromBody] GetMDContactNotesByRowIDRt pRt) {
            GetMDContactNotesByRowIDRp _rp = new GetMDContactNotesByRowIDRp();

            if (pRt.pRowID == 0) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.result = new MDContactNoteDataModel();
                    SUNMD_GetMDContactNotesByRowIDResult _rtn = new SUNMD_GetMDContactNotesByRowIDResult();
                    List<SUNMD_GetMDContactNotesDtlByRowIDResult> _rtndtl = new List<SUNMD_GetMDContactNotesDtlByRowIDResult>();

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                        _rtndtl = _dc.SUNMD_GetMDContactNotesDtlByRowID(pRt.pRollTranNo, pRt.pRowID).ToList();
                    }

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                        _rtn = _dc.SUNMD_GetMDContactNotesByRowID(pRt.pRollTranNo, pRt.pRowID).FirstOrDefault();
                    }
                    if (_rtn != null) {
                        _rp.result = _rtn.CastWithPropertyNames<MDContactNoteDataModel>();
                        _rp.result.wMDContactNoteDtl = new List<MDContactNoteDtlDataModel>();
                    }
                    if (_rtndtl.Any()) {
                        _rtndtl.ForEach(e => _rp.result.wMDContactNoteDtl.Add(e.CastWithPropertyNames<MDContactNoteDtlDataModel>()));
                    }
                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.4
        [HttpPost]
        public JsonResult<SetProcessMDContactNotesRp> SetProcessMDContactNotes([FromBody] SetProcessMDContactNotesRt pRt) {
            SetProcessMDContactNotesRp _rp = new SetProcessMDContactNotesRp();
            _rp.result = new SetTripEventResultModel();

            string _msg = "";
            int? _errCode = 0;

            SUNMD_SetProcessMDContactNotesResult _rtn = new SUNMD_SetProcessMDContactNotesResult();

            List<SetMDContactNotesDataModel> _wHeader = new List<SetMDContactNotesDataModel>();
            _wHeader.Add(pRt.wHeader);

            List<MDContactNoteDtlDataModel> _wDtl = new List<MDContactNoteDtlDataModel>();
            _wDtl.AddRange(pRt.wDtl);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    XElement pDtlXML = null;
                    string _pXMLStr = Transform.ToXML<SetMDContactNotesDataModel>(_wHeader).InnerXml;
                    string _pDtlXMLStr = Transform.ToXML<MDContactNoteDtlDataModel>(_wDtl).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    pDtlXML = XElement.Parse(_pDtlXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetProcessMDContactNotes(pXML, pDtlXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.result.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                    //if (_rp.wSuccess == true && _rp.result.RowID != 0) {
                    //    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                    //        long? _pTripRid = 0;

                    //        List<GetSMSCustWinLossTripResult> _WLTripLst = _dc.GetSMSCustWinLossTrip(_rp.result.RowID, "eMDContactNotes", ref _pTripRid).ToList();

                    //        if (_WLTripLst.Count > 0) {
                    //            SetTransferSMSRt _smsRt = new SetTransferSMSRt() {
                    //                pSMSType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2,
                    //                pRowID = _rp.result.RowID,
                    //                pCompNo = 95,
                    //                pTripTableName = "eMDContactNotes"
                    //            };
                    //            string _smsResultMsg = "";
                    //            _smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                    //        }
                    //    }
                    //}

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.5
        [HttpPost]
        public JsonResult<GetAgentDatingByRowIDRp> GetAgentDatingByRowID(GetAgentDatingByRowIDRt pRt) {
            GetAgentDatingByRowIDRp _rp = new GetAgentDatingByRowIDRp();

            try {
                SUNMD_GetAgentDatingByRowIDResult _result = new SUNMD_GetAgentDatingByRowIDResult();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _result = _dc.SUNMD_GetAgentDatingByRowID(pRt.pRowID, "zh-TW").FirstOrDefault();


                    if (_result != null) {
                        _rp.wResult = new AgentDatingModel();
                        _rp.wResult = _result.CastWithPropertyNames<AgentDatingModel>();

                        List<SUNMD_GetAgentDatingTaskSheetLstResult> _ts_result = new List<SUNMD_GetAgentDatingTaskSheetLstResult>();
                        List<SUNMD_GetAgentDatingParticipantLstResult> _p_result = new List<SUNMD_GetAgentDatingParticipantLstResult>();
                        List<SUNMD_GetAgentDatingUsrLstResult> _u_result = new List<SUNMD_GetAgentDatingUsrLstResult>();

                        _ts_result = _dc.SUNMD_GetAgentDatingTaskSheetLst(pRt.pRowID, "zh-TW").ToList();
                        _p_result = _dc.SUNMD_GetAgentDatingParticipantLst(pRt.pRowID, "zh-TW").ToList();
                        _u_result = _dc.SUNMD_GetAgentDatingUsrLst(pRt.pRowID, "zh-TW").ToList();

                        if (!string.IsNullOrEmpty(_result.wCategoryCd)) {
                            string[] arrCategoryCd = _result.wCategoryCd.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                            string[] arrCategoryName = _result.wCategoryName.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                            _rp.wResult.wCategory = new List<Models.AgentDatingCategoryModel>();

                            int _length = Math.Min(arrCategoryCd.Length, arrCategoryName.Length);
                            for (int i = 0; i < _length; i++) {
                                _rp.wResult.wCategory.Add(new Models.AgentDatingCategoryModel() { wCategoryCd = arrCategoryCd[i], wCategoryName = arrCategoryName[i] });
                            }
                        }
                        if (!string.IsNullOrEmpty(_result.wSubCategoryCd)) {
                            string[] arrSubCategoryCd = _result.wSubCategoryCd.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                            string[] arrSubCategoryName = _result.wSubCategoryName.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                            _rp.wResult.wSubCategory = new List<Models.AgentDatingSubCategoryModel>();

                            int _length = Math.Min(arrSubCategoryCd.Length, arrSubCategoryName.Length);
                            for (int i = 0; i < _length; i++) {
                                _rp.wResult.wSubCategory.Add(new Models.AgentDatingSubCategoryModel() { wSubCategoryCd = arrSubCategoryCd[i], wSubCategoryName = arrSubCategoryName[i] });
                            }
                        }

                        if (_ts_result.Any()) {
                            _rp.wResult.wTaskSheetLst = new List<AgentDatingTaskSheetModel>();
                            _ts_result.ForEach(e => _rp.wResult.wTaskSheetLst.Add(e.CastWithPropertyNames<AgentDatingTaskSheetModel>()));

                            foreach (AgentDatingTaskSheetModel _ts in _rp.wResult.wTaskSheetLst) {
                                List<SUNMD_GetAgentDatingTaskSheetUsrLstResult> _tsu_result = new List<SUNMD_GetAgentDatingTaskSheetUsrLstResult>();
                                _tsu_result = _dc.SUNMD_GetAgentDatingTaskSheetUsrLst(_ts.RowID, "zh-TW").ToList();

                                if (_tsu_result.Any()) {
                                    _ts.wTaskSheetUsrLst = new List<AgentDatingTaskSheetUsrModel>();
                                    _tsu_result.ForEach(e => _ts.wTaskSheetUsrLst.Add(e.CastWithPropertyNames<AgentDatingTaskSheetUsrModel>()));
                                }
                            }
                        }

                        if (_p_result.Any()) {
                            _rp.wResult.wParticipantLst = new List<AgentDatingParticipantModel>();
                            _p_result.ForEach(e => _rp.wResult.wParticipantLst.Add(e.CastWithPropertyNames<AgentDatingParticipantModel>()));
                        }

                        if (_u_result.Any()) {
                            _rp.wResult.wUsrLst = new List<AgentDatingUsrModel>();
                            _u_result.ForEach(e => _rp.wResult.wUsrLst.Add(e.CastWithPropertyNames<AgentDatingUsrModel>()));
                        }
                    }
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //2.6
        [HttpPost]
        public JsonResult<GetAgentContactByRowIDRp> GetAgentContactByRowID(GetAgentContactByRowIDRt pRt) {
            GetAgentContactByRowIDRp _rp = new GetAgentContactByRowIDRp();

            try {
                SUNMD_GetAgentContactByRowIDResult _result = new SUNMD_GetAgentContactByRowIDResult();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _result = _dc.SUNMD_GetAgentContactByRowID(pRt.pRowID).FirstOrDefault();
                }

                if (_result != null) {
                    _rp.wResult = new AgentContactModel();
                    _rp.wResult = _result.CastWithPropertyNames<AgentContactModel>();
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //2.7
        [HttpPost]
        public JsonResult<SetAgentDatingProcessRp> SetAgentDatingProcess([FromBody] SetAgentDatingProcessRt pRt) {
            string _msg = "";
            int? _errCode = 0;
            long? _rtnRid = 0;

            SetAgentDatingProcessRp _rp = new SetAgentDatingProcessRp();
            _rp.wResult = new SetAgentDatingProcessResultModel();

            SUNMD_SetAgentDatingProcessResult _rtn = new SUNMD_SetAgentDatingProcessResult();

            List<SetAgentDatingRt> _wHeaderLst = new List<SetAgentDatingRt>();
            _wHeaderLst.Add(pRt.wDatingHeader);

            foreach (var _t in _wHeaderLst) {
                if (_t.wCategory?.Count > 0) {
                    _t.wCategoryCd = string.Join(",", _t.wCategory.Select(obj => obj.wCategoryCd));
                    _t.wCategory = null;
                }
            }
            foreach (var _t in _wHeaderLst) {
                if (_t.wSubCategory?.Count > 0) {
                    _t.wSubCategoryCd = string.Join(",", _t.wSubCategory.Select(obj => obj.wSubCategoryCd));
                    _t.wSubCategory = null;
                }
            }

            List<SetAgentDatingParticipantRt> _wParticipantLst = new List<SetAgentDatingParticipantRt>();
            _wParticipantLst.AddRange(pRt.wDatingParticipantLst);

            List<SetAgentDatingUsrRt> _wUsrLst = new List<SetAgentDatingUsrRt>();
            _wUsrLst.AddRange(pRt.wDatingUsrLst);

            List<SetAgentDatingTaskSheetRt> _wTaskSheetLst = new List<SetAgentDatingTaskSheetRt>();
            _wTaskSheetLst.AddRange(pRt.wDatingTaskSheetLst);

            foreach (SetAgentDatingTaskSheetRt _t in _wTaskSheetLst) {
                string _pTaskSheetUsrLstXML = Transform.ToXML<SetAgentDatingTaskSheetUsrRt>(_t.wTaskSheetUsrLst).InnerXml;
                _t.wTaskSheetUsrLstXML = XElement.Parse(_pTaskSheetUsrLstXML);
                _t.wTaskSheetUsrLst = null;
            }

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pHeaderXML = null;
                    string _pHeaderXMLStr = Transform.ToXML<SetAgentDatingRt>(_wHeaderLst).InnerXml;
                    pHeaderXML = XElement.Parse(_pHeaderXMLStr);

                    XElement pUsrXML = null;
                    string _pUsrXMLStr = Transform.ToXML<SetAgentDatingUsrRt>(_wUsrLst).InnerXml;
                    pUsrXML = XElement.Parse(_pUsrXMLStr);

                    XElement pParticipantXML = null;
                    string _pParticipantXMLStr = Transform.ToXML<SetAgentDatingParticipantRt>(_wParticipantLst).InnerXml;
                    pParticipantXML = XElement.Parse(_pParticipantXMLStr);

                    XElement pTaskSheetXML = null;
                    string _pTaskSheetXMLStr = Transform.ToXML<SetAgentDatingTaskSheetRt>(_wTaskSheetLst).InnerXml;
                    pTaskSheetXML = XElement.Parse(_pTaskSheetXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetAgentDatingProcess(pHeaderXML, pParticipantXML, pUsrXML, pTaskSheetXML, ref _rtnRid, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.wResult.RowID = _rtnRid;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.8
        [HttpPost]
        public JsonResult<SetAgentContactRp> SetAgentContact([FromBody] SetAgentContactRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetAgentContactRp _rp = new SetAgentContactRp();
            _rp.wResult = new SetAgentContactResultModel();

            SUNMD_SetAgentContactResult _rtn = new SUNMD_SetAgentContactResult();

            List<SetAgentContactRt> _wLst = new List<SetAgentContactRt>();
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentContactRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetAgentContact(pXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.9
        [HttpPost]
        public JsonResult<GetAgentContactDatingOptionListRp> GetAgentContactDatingOptionList() {
            GetAgentContactDatingOptionListRp _rp = new GetAgentContactDatingOptionListRp();

            try {
                _rp.wClst = new List<AgentContactDatingOptionModel>();
                _rp.wDlst = new List<AgentContactDatingOptionModel>();

                //Options from option list
                //Agent Contact
                _rp.wClst.AddRange(AgentContactMethodLst.Options.Select(o =>
                                           new AgentContactDatingOptionModel {
                                               wType = "CONTACT_METHOD",
                                               wTitle = o.Title,
                                               wCode = o.Key
                                           }).ToList());

                _rp.wClst.AddRange(AgentContactCategoryLst.Options.Select(o =>
                                           new AgentContactDatingOptionModel {
                                               wType = "CONTACT_CATEGORY",
                                               wTitle = o.Title,
                                               wCode = o.Key
                                           }).ToList());
                //Agent Dating
                _rp.wDlst.AddRange(DepartmentLst.OptionsForRealDept.Select(o =>
                                           new AgentContactDatingOptionModel {
                                               wType = "DEPARTMENT",
                                               wTitle = o.Title,
                                               wCode = o.Key
                                           }).ToList());

                _rp.wDlst.AddRange(CRMStatusOptionLst.Options.Select(o =>
                                           new AgentContactDatingOptionModel {
                                               wType = "CRM_STATUS",
                                               wTitle = o.Title,
                                               wCode = o.Key
                                           }).ToList());

                List<SUNMD_GetAgentDatingOptionListResult> _lst = new List<SUNMD_GetAgentDatingOptionListResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetAgentDatingOptionList("zh-TW").ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wDlst.Add(e.CastWithPropertyNames<AgentContactDatingOptionModel>()));

                    _lst.Where(o => o.wType == "CURR_CODE").ToList().ForEach((e => _rp.wClst.Add(e.CastWithPropertyNames<AgentContactDatingOptionModel>())));
                }
            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //[HttpPost]
        //public JsonResult<SetAgentDatingRp> SetAgentDating([FromBody] SetAgentDatingRt pRt) {
        //    string _msg = "";
        //    int? _errCode = 0;

        //    SetAgentDatingRp _rp = new SetAgentDatingRp();
        //    _rp.wResult = new SetAgentDatingResultModel();

        //    SUNMD_SetAgentDatingResult _rtn = new SUNMD_SetAgentDatingResult();

        //    List<SetAgentDatingRt> _wLst = new List<SetAgentDatingRt>();
        //    _wLst.Add(pRt);

        //    if (!ModelState.IsValid) {
        //        _rp.wCode = 1000;
        //        _rp.wSuccess = false;
        //        _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
        //    } else {
        //        try {
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<SetAgentDatingRt>(_wLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //                _rtn = _dc.SUNMD_SetAgentDating(pXML, ref _errCode, ref _msg).FirstOrDefault();
        //            }

        //            _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
        //            _rp.wCode = _errCode ?? 0;
        //            _rp.wSuccess = _errCode == 0 ? true : false;
        //            _rp.wMessage = _msg;

        //        } catch (Exception _ex) {
        //            _rp.wCode = 999;
        //            _rp.wSuccess = false;
        //            _rp.wMessage = _ex.Message;
        //        }
        //    }
        //    return Json(_rp);
        //}

        //[HttpPost]
        //public JsonResult<SetAgentDatingParticipantRp> SetAgentDatingParticipant([FromBody] SetAgentDatingParticipantRt pRt) {
        //    string _msg = "";
        //    int? _errCode = 0;

        //    SetAgentDatingParticipantRp _rp = new SetAgentDatingParticipantRp();
        //    _rp.wResult = new SetAgentDatingParticipantResultModel();

        //    SUNMD_SetAgentDatingParticipantResult _rtn = new SUNMD_SetAgentDatingParticipantResult();

        //    List<SetAgentDatingParticipantRt> _wLst = new List<SetAgentDatingParticipantRt>();
        //    _wLst.Add(pRt);

        //    if (!ModelState.IsValid) {
        //        _rp.wCode = 1000;
        //        _rp.wSuccess = false;
        //        _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
        //    } else {
        //        try {
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<SetAgentDatingParticipantRt>(_wLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //                _rtn = _dc.SUNMD_SetAgentDatingParticipant(pXML, ref _errCode, ref _msg).FirstOrDefault();
        //            }

        //            _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
        //            _rp.wCode = _errCode ?? 0;
        //            _rp.wSuccess = _errCode == 0 ? true : false;
        //            _rp.wMessage = _msg;

        //        } catch (Exception _ex) {
        //            _rp.wCode = 999;
        //            _rp.wSuccess = false;
        //            _rp.wMessage = _ex.Message;
        //        }
        //    }
        //    return Json(_rp);
        //}

        //[HttpPost]
        //public JsonResult<SetAgentDatingUsrRp> SetAgentDatingUsr([FromBody] SetAgentDatingUsrRt pRt) {
        //    string _msg = "";
        //    int? _errCode = 0;

        //    SetAgentDatingUsrRp _rp = new SetAgentDatingUsrRp();
        //    _rp.wResult = new SetAgentDatingUsrResultModel();

        //    SUNMD_SetAgentDatingUsrResult _rtn = new SUNMD_SetAgentDatingUsrResult();

        //    List<SetAgentDatingUsrRt> _wLst = new List<SetAgentDatingUsrRt>();
        //    _wLst.Add(pRt);

        //    if (!ModelState.IsValid) {
        //        _rp.wCode = 1000;
        //        _rp.wSuccess = false;
        //        _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
        //    } else {
        //        try {
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<SetAgentDatingUsrRt>(_wLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //                _rtn = _dc.SUNMD_SetAgentDatingUsr(pXML, ref _errCode, ref _msg).FirstOrDefault();
        //            }

        //            _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
        //            _rp.wCode = _errCode ?? 0;
        //            _rp.wSuccess = _errCode == 0 ? true : false;
        //            _rp.wMessage = _msg;

        //        } catch (Exception _ex) {
        //            _rp.wCode = 999;
        //            _rp.wSuccess = false;
        //            _rp.wMessage = _ex.Message;
        //        }
        //    }
        //    return Json(_rp);
        //}

        //[HttpPost]
        //public JsonResult<SetAgentDatingTaskSheetRp> SetAgentDatingTaskSheet([FromBody] SetAgentDatingTaskSheetRt pRt) {
        //    string _msg = "";
        //    int? _errCode = 0;

        //    SetAgentDatingTaskSheetRp _rp = new SetAgentDatingTaskSheetRp();
        //    _rp.wResult = new SetAgentDatingTaskSheetResultModel();

        //    SUNMD_SetAgentDatingTaskSheetResult _rtn = new SUNMD_SetAgentDatingTaskSheetResult();

        //    List<SetAgentDatingTaskSheetRt> _wLst = new List<SetAgentDatingTaskSheetRt>();
        //    _wLst.Add(pRt);

        //    if (!ModelState.IsValid) {
        //        _rp.wCode = 1000;
        //        _rp.wSuccess = false;
        //        _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
        //    } else {
        //        try {
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<SetAgentDatingTaskSheetRt>(_wLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //                _rtn = _dc.SUNMD_SetAgentDatingTaskSheet(pXML, ref _errCode, ref _msg).FirstOrDefault();
        //            }

        //            _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
        //            _rp.wCode = _errCode ?? 0;
        //            _rp.wSuccess = _errCode == 0 ? true : false;
        //            _rp.wMessage = _msg;

        //        } catch (Exception _ex) {
        //            _rp.wCode = 999;
        //            _rp.wSuccess = false;
        //            _rp.wMessage = _ex.Message;
        //        }
        //    }
        //    return Json(_rp);
        //}

        //[HttpPost]
        //public JsonResult<SetAgentDatingTaskSheetUsrRp> SetAgentDatingTaskSheetUsr([FromBody] SetAgentDatingTaskSheetUsrRt pRt) {
        //    string _msg = "";
        //    int? _errCode = 0;

        //    SetAgentDatingTaskSheetUsrRp _rp = new SetAgentDatingTaskSheetUsrRp();
        //    _rp.wResult = new SetAgentDatingTaskSheetUsrResultModel();

        //    SUNMD_SetAgentDatingTaskSheetUsrResult _rtn = new SUNMD_SetAgentDatingTaskSheetUsrResult();

        //    List<SetAgentDatingTaskSheetUsrRt> _wLst = new List<SetAgentDatingTaskSheetUsrRt>();
        //    _wLst.Add(pRt);

        //    if (!ModelState.IsValid) {
        //        _rp.wCode = 1000;
        //        _rp.wSuccess = false;
        //        _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
        //    } else {
        //        try {
        //            XElement pXML = null;
        //            string _pXMLStr = Transform.ToXML<SetAgentDatingTaskSheetUsrRt>(_wLst).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);

        //            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //                _rtn = _dc.SUNMD_SetAgentDatingTaskSheetUsr(pXML, ref _errCode, ref _msg).FirstOrDefault();
        //            }

        //            _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
        //            _rp.wCode = _errCode ?? 0;
        //            _rp.wSuccess = _errCode == 0 ? true : false;
        //            _rp.wMessage = _msg;

        //        } catch (Exception _ex) {
        //            _rp.wCode = 999;
        //            _rp.wSuccess = false;
        //            _rp.wMessage = _ex.Message;
        //        }
        //    }
        //    return Json(_rp);
        //}



        #region //3.0 GetHasActivityAgentCountByDate
        [HttpPost]
        public JsonResult<GetHasActivityAgentCountByDateRp> GetHasActivityAgentCountByDate(GetHasActivityAgentCountByDateRt pRt) {
            GetHasActivityAgentCountByDateRp _rp = new GetHasActivityAgentCountByDateRp();

            try {
                List<SUNMD_GetHasActivityAgentCountByDateResult> _result = new List<SUNMD_GetHasActivityAgentCountByDateResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                    XElement pXML = null;
                    if (pRt.wAgentCodeInLst != null) {
                        string _pXMLStr = Transform.ToXML<AgentCodeInModel>(pRt.wAgentCodeInLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                    }

                    _result = _dc.SUNMD_GetHasActivityAgentCountByDate(pXML, pRt.wFmDate, pRt.wToDate).ToList();
                }

                if (_result != null && _result.Count() > 0) {
                    _rp.wResult = (from o in _result.Where(r => r.wDataType == "Group")
                                   where o.wDate != null
                                   select new HasActivityAgentCountByDateModel {
                                       wDate = o.wDate.Value.ToString("yyyy-MM-dd"),
                                       wHasActivityAgentCount = o.wHasActivityAgentCount ?? 0,
                                       wAgentCodeInList = GetSubHasActivityAgent(_result.Where(r => r.wDataType == "AgentList").ToList(), o.wDate.Value)
                                   }).ToList();


                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        private List<AgentCodeInModel> GetSubHasActivityAgent(List<SUNMD_GetHasActivityAgentCountByDateResult> pList, DateTime pDate) {
            List<AgentCodeInModel> _rtnList = new List<AgentCodeInModel>();
            if (pList != null) {
                _rtnList = (from o in pList
                            where o.wDataType == "AgentList" && o.wDate != null && o.wDate.Value == Convert.ToDateTime(pDate)
                            select new AgentCodeInModel {
                                wAgentCodeIn = o.wAgentCodeIn
                            }).ToList();
            }

            return _rtnList;
        }


        #endregion

        #region 

        [HttpPost]
        public JsonResult<GetManagementMonitorListRp> GetManagementMonitorList(GetManagementMonitorListRt pRt) {
            GetManagementMonitorListRp _rp = new GetManagementMonitorListRp();

            try {
                List<GetManagementMonitorListV4Result> _result = new List<GetManagementMonitorListV4Result>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _result = _dc.GetManagementMonitorListV4(DateTime.UtcNow.AddHours(8), pRt.pUsrId).ToList();
                }

                if (_result != null) {
                    _rp.wResult = new List<GetManagementMonitorListResultModel>();
                    _result.ForEach(e => _rp.wResult.Add(e.CastWithPropertyNames<GetManagementMonitorListResultModel>()));
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetManagementCategoryRp> GetManagementCategory() {
            GetManagementCategoryRp _rp = new GetManagementCategoryRp();

            try {
                List<SUNMD_GetManagementCategoryResult> _result = new List<SUNMD_GetManagementCategoryResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _result = _dc.SUNMD_GetManagementCategory().ToList();
                }

                if (_result != null) {
                    _rp.wResult = new List<GetManagementCategoryResultModel>();
                    _result.ForEach(e => _rp.wResult.Add(e.CastWithPropertyNames<GetManagementCategoryResultModel>()));
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetManagementMonitorListV2Rp> GetManagementMonitorListV2(GetManagementMonitorListRt pRt) {
            GetManagementMonitorListV2Rp _rp = new GetManagementMonitorListV2Rp();
            _rp.wResult = new List<GetManagementMonitorListV2ResultModel>();

            List<string> _typeLst = new List<string> { "DINNER", "MEETING", "ENTERTAIN" };

            try {
                List<GetManagementMonitorListV4Result> _result = new List<GetManagementMonitorListV4Result>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _result = _dc.GetManagementMonitorListV4(DateTime.UtcNow.AddHours(8), pRt.pUsrId).ToList(); // CHANGE the testing DateTime back to NOW
                }

                if (_result != null) {
                    var _tmpLst = _result.GroupBy(g => new { g.wMDContactCategory, g.wReferRid, g.wAgentCodeIn }, g => g, (Key, Lst) => new { wKey = Key, wLst = Lst });

                    foreach (var _item in _tmpLst) {
                        GetManagementMonitorListV4Result _baseInfo = _item.wLst.Where(m => m.wTypePriority == _item.wLst.Min(i => i.wTypePriority)).FirstOrDefault();
                        GetManagementMonitorListV2ResultModel _model = new GetManagementMonitorListV2ResultModel();

                        _model = _baseInfo.CastWithPropertyNames<GetManagementMonitorListV2ResultModel>();

                        _model.wCategoryList = new List<CategoryItemModel>();
                        _model.wCategoryList = _item.wLst.Select(s => new CategoryItemModel { wCategory = s.wCategory, wSubCategory = s.wSubCategory }).ToList();

                        if (_typeLst.Contains(_model.wType)) {
                            _model.wTheme = _item.wLst.Where(m => m.wSorting == _item.wLst.Min(i => i.wSorting)).Select(s => s.wSubCategoryName).FirstOrDefault() ?? "";
                        }

                        _model.wAgentFollowList = new List<AgentFollowModel>();
                        AgentFollowModel _follow = _item.wLst.Select(s => new AgentFollowModel {
                            wDeptCode = s.wDeptCode,
                            wGroupID = s.wGroupID,
                            wTeamName = s.wTeamName,
                            wTeamRid = s.wTeamRid,
                            wUsrCName = s.wUsrCName,
                            wUsrRid = s.wUsrRid
                        }).FirstOrDefault();
                        _model.wAgentFollowList.Add(_follow);

                        _rp.wResult.Add(_model);
                    }
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        #endregion

        // 3.1
        [HttpPost]
        public JsonResult<GetTeamListRp> GetTeamList() {
            var _rp = new GetTeamListRp();

            try {
                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    var _result = _dc.SUNMD_GetTeamList();
                    if (_result != null) {
                        _rp.wResult = new List<GetTeamListResultModel>();
                        _rp.wResult.AddRange(_result.Select(item => item.CastWithPropertyNames<GetTeamListResultModel>()));
                    }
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

        #region 指定飯局名單

        [HttpPost]
        public JsonResult<SetAppointDinnerRp> SetAppointDinner([FromBody] SetAppointDinnerRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetAppointDinnerRp _rp = new SetAppointDinnerRp();
            _rp.wResult = new SetAppointDinnerResultModel();

            List<SetAppointDinnerRt> _wLst = new List<SetAppointDinnerRt>();
            _wLst.Add(pRt);

            SUNMD_SetAppointDinnerResult _rtn = new SUNMD_SetAppointDinnerResult();

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAppointDinnerRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetAppointDinner(pXML, 'I', 95, "", ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetAppointDinnerRp> GetAppointDinner([FromBody] GetAppointDinnerRt pRt) {
            var _rp = new GetAppointDinnerRp();

            try {
                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    SUNMD_GetAppointDinnerResult _result = _dc.SUNMD_GetAppointDinner(pRt.RowID).FirstOrDefault();
                    if (_result != null) {
                        _rp.wResult = new GetAppointDinnerResultModel();
                        _rp.wResult = _result.CastWithPropertyNames<GetAppointDinnerResultModel>();
                    }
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

        #endregion

        //2.10   Get Current Active Rolling V2
        #region 

        public List<SUNMD_GetCurActiveRollTranV2Result> SUNMD_GetCurActiveRollTranV2(string pType, int? pCompNo, string pRollTranNo, string pAgentCodeIn, string pIpAddress, decimal? pLatitude, decimal? pLongitude) {
            List<SUNMD_GetCurActiveRollTranV2Result> result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                result = _dc.SUNMD_GetCurActiveRollTranV2(pType, pCompNo, pRollTranNo, pAgentCodeIn, pIpAddress, pLatitude ?? 0, pLongitude ?? 0).ToList();
            }

            return result;
        }

        public List<SUNMD_GetCurActiveRollTranV2_LabelResult> SUNMD_GetCurActiveRollTranV2_Label(string pType, int? pCompNo, string pRollTranNo, string pAgentCodeIn, string pIpAddress, decimal? pLatitude, decimal? pLongitude) {
            List<SUNMD_GetCurActiveRollTranV2_LabelResult> result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                result = _dc.SUNMD_GetCurActiveRollTranV2_Label(pType, pCompNo, pRollTranNo, pAgentCodeIn, pIpAddress, pLatitude, pLongitude).ToList();
            }

            return result;
        }

        public List<SUNMD_GetCurActiveRollTranV2_LocationResult> SUNMD_GetCurActiveRollTranV2_Location(string pType, int? pCompNo, string pRollTranNo, string pAgentCodeIn, string pIpAddress, decimal? pLatitude, decimal? pLongitude) {
            List<SUNMD_GetCurActiveRollTranV2_LocationResult> result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                result = _dc.SUNMD_GetCurActiveRollTranV2_Location(pType, pCompNo, pRollTranNo, pAgentCodeIn, pIpAddress, pLatitude, pLongitude).ToList();
            }

            return result;
        }



        public List<SUNMD_GetCurActiveRollTranV2_RollingKeyDtlResult> SUNMD_GetCurActiveRollTranV2_RollingKeyDtl(string pType, int? pCompNo, string pRollTranNo, string pAgentCodeIn, string pIpAddress, decimal? pLatitude, decimal? pLongitude) {
            List<SUNMD_GetCurActiveRollTranV2_RollingKeyDtlResult> result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                result = _dc.SUNMD_GetCurActiveRollTranV2_RollingKeyDtl(pType, pCompNo, pRollTranNo, pAgentCodeIn, pIpAddress, pLatitude, pLongitude).ToList();
            }

            return result;
        }

        [HttpPost]
        public JsonResult<GetCurActiveRollTranV2Rp> GetCurActiveRollTranV2(GetCurActiveRollTranV2Rt pRt) {
            int? _compNo = 0;
            string _rollTranNo = "";
            string _agentCodeIn = "";
            string _ipAddress = "";
            decimal? _latitude = 0;
            decimal? _longitude = 0;
            string _type = pRt.pType;
            if (pRt.pByCompNo != null && pRt.pType == "COMPNO")
                _compNo = pRt.pByCompNo.pCompNo;
            if (pRt.pByRollTranNo != null && pRt.pType == "ROLLTRANNO")
                _rollTranNo = pRt.pByRollTranNo.pRollTranNo ?? "";
            if (pRt.pByAgentCodeIn != null && pRt.pType == "AGENTCODEIN")
                _agentCodeIn = pRt.pByAgentCodeIn.pAgentCodeIn ?? "";
            if (pRt.pByIPGPS != null && pRt.pType == "IPGPS") {
                _ipAddress = pRt.pByIPGPS.pIpAddress ?? "";
                _latitude = pRt.pByIPGPS.pLatitude ?? 0;
                _longitude = pRt.pByIPGPS.pLongitude ?? 0;
            }


            GetCurActiveRollTranV2Rp _rp = new GetCurActiveRollTranV2Rp();
            List<GetCurActiveRollTranDataModelV2> _Model = new List<GetCurActiveRollTranDataModelV2>();

            bool _isValid = true;
            try {

                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.pType)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: type; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "IPGPS" && String.IsNullOrEmpty(_ipAddress)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ipAddress; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "IPGPS" && (_latitude ?? 0) == 0) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: latitude; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "IPGPS" && (_longitude ?? 0) == 0) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: longitude; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "AGENTCODEIN" && String.IsNullOrEmpty(_agentCodeIn)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: agentCodeIn; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "COMPNO" && (_compNo ?? 0) == 0) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: compNo; ";
                        _isValid = false;
                    }

                    if (pRt.pType == "ROLLTRANNO" && String.IsNullOrEmpty(_rollTranNo)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: rollTranNo; ";
                        _isValid = false;
                    }

                } else {

                    _isValid = false;
                }
                if (_isValid) {
                    var Task1 = new Task<List<SUNMD_GetCurActiveRollTranV2Result>>(() => SUNMD_GetCurActiveRollTranV2(_type, _compNo, _rollTranNo, _agentCodeIn, _ipAddress, _latitude, _longitude).ToList());
                    var Task2 = new Task<List<SUNMD_GetCurActiveRollTranV2_LabelResult>>(() => SUNMD_GetCurActiveRollTranV2_Label(_type, _compNo, _rollTranNo, _agentCodeIn, _ipAddress, _latitude, _longitude).ToList());
                    var Task3 = new Task<List<SUNMD_GetCurActiveRollTranV2_LocationResult>>(() => SUNMD_GetCurActiveRollTranV2_Location(_type, _compNo, _rollTranNo, _agentCodeIn, _ipAddress, _latitude, _longitude).ToList());
                    var Task4 = new Task<List<SUNMD_GetCurActiveRollTranV2_RollingKeyDtlResult>>(() => SUNMD_GetCurActiveRollTranV2_RollingKeyDtl(_type, _compNo, _rollTranNo, _agentCodeIn, _ipAddress, _latitude, _longitude).ToList());

                    Task1.Start();
                    Task2.Start();
                    Task3.Start();
                    Task4.Start();

                    Task.WaitAll(Task1, Task2, Task3, Task4);

                    List<SUNMD_GetCurActiveRollTranV2Result> _lst = Task1.Result;
                    List<SUNMD_GetCurActiveRollTranV2_LabelResult> _lst_Label = Task2.Result;
                    List<SUNMD_GetCurActiveRollTranV2_LocationResult> _lst_Loc = Task3.Result;
                    List<SUNMD_GetCurActiveRollTranV2_RollingKeyDtlResult> _lst_RollKey = Task4.Result;

                    foreach (var item in _lst) {
                        List<GetCurActiveRollTranDataModelV2_Location> _LocList = GetAcriveRollTranModel_Location(_lst_Loc, item.wAgentCodeIn, item.wTranNo);

                        if (_LocList.Count > 0) {
                            _Model.Add(new GetCurActiveRollTranDataModelV2 {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCodeDisplay = item.wAgentCode_Display,
                                wAgentCName = item.wAgentCName,
                                wAgentLevel = Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key == item.wAgentLevel.ToString()).Select(x => x.Title).FirstOrDefault(),
                                wagentLevelBgColor = item.wAgentLevelBgColor,
                                wAgentLevelFontColor = item.wAgentLevelTxtColor,
                                wAgentType = Share.Global.OptionLst.AgentIdentityDtlLst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault(),
                                wAgentTypeBgColor = Share.Global.OptionLst.AgentIdentityDtlLst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.wDescr).FirstOrDefault(),
                                wAgentTypeFontColor = "#ffffff",
                                wCompCName = item.wCompCName,
                                wCompNo = item.wCompNo ?? 0,
                                wCurrCode = item.wCurrCode,
                                wHasFollowRecord = Convert.ToChar(item.wHasFollowRecord),
                                wHasOnsiteRecord = Convert.ToChar(item.wHasOnsiteRecord),
                                wInDateTime = item.wInDateTime.Value,
                                wNickName = item.wNickName,
                                wOutDateTime = item.wOutDateTime,
                                wRolling = item.wTotalRolling ?? 0,
                                wRollingKey = item.wRollingKey ?? 0,
                                wTranNo = item.wTranNo,
                                wWinLoss = item.wWinLoss ?? 0,
                                wAgentIdLst = GetAcriveRollTranModel_Agent(_lst_Label, item.wAgentCodeIn),
                                wRollingKeyLst = GetAcriveRollTranModel_KeyDtl(_lst_RollKey, item.wAgentCodeIn, item.wTranNo),
                                wLocationLst = _LocList


                            });
                        }
                    }

                    _rp.wLst = _Model;

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";
                }

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        private List<GetCurActiveRollTranDataModelV2_Location> GetAcriveRollTranModel_Location(List<SUNMD_GetCurActiveRollTranV2_LocationResult> pRst, string pAgentCodeIn, string pTranNo) {

            List<GetCurActiveRollTranDataModelV2_Location> _Model = new List<GetCurActiveRollTranDataModelV2_Location>();

            foreach (var item in pRst.Where(x => x.wAgentCodeIn == pAgentCodeIn && x.wTranNo == pTranNo)) {
                _Model.Add(new GetCurActiveRollTranDataModelV2_Location {
                    wCustomerIdentityName = item.wAgentType,
                    wCustomerName = item.wCustName,
                    wSeatID = item.wSeatID.ToString(),
                    wTableCName = item.wTableCName,
                    wStatus = item.wStatus


                });
            }

            return _Model;
        }

        private List<GetCurActiveRollTranDataModelV2_KeyDtl> GetAcriveRollTranModel_KeyDtl(List<SUNMD_GetCurActiveRollTranV2_RollingKeyDtlResult> pRst, string pAgentCodeIn, string pTranNo) {

            List<GetCurActiveRollTranDataModelV2_KeyDtl> _Model = new List<GetCurActiveRollTranDataModelV2_KeyDtl>();

            foreach (var item in pRst.Where(x => x.wAgentCodeIn == pAgentCodeIn && x.wTranNo == pTranNo)) {
                _Model.Add(new GetCurActiveRollTranDataModelV2_KeyDtl {
                    wRollRatio = item.wRollRatio ?? 0,
                    wRollTypeCode = item.wRollTypeCode,
                    wTypeName = Share.Global.OptionLst.RollTypeCodeLst.Options.Where(x => x.Key == item.wRollTypeCode).Select(x => x.Title).FirstOrDefault()

                });
            }

            return _Model;
        }

        private List<GetCurActiveRollTranDataModelV2_Agent> GetAcriveRollTranModel_Agent(List<SUNMD_GetCurActiveRollTranV2_LabelResult> pRst, string pAgentCodeIn) {

            List<GetCurActiveRollTranDataModelV2_Agent> _Model_Agent = new List<GetCurActiveRollTranDataModelV2_Agent>();

            foreach (var item in pRst.Where(x => x.wAgentCodeIn == pAgentCodeIn)) {
                _Model_Agent.Add(new GetCurActiveRollTranDataModelV2_Agent {
                    wAgentType = item.wType,
                    wAgentTypeName = item.wLabelTitle,
                    wBackgroundColor = item.wBackGroundColorA,
                    wDeptCode = item.wCode,
                    wTextColor = item.wForeGroundColor

                });
            }

            return _Model_Agent;
        }


        #endregion


        //public List<GetAgentAuthByCodeInResult> GetAgentAuthByCodeIn(string p) {
        //    List<GetAgentAuthByCodeInResult> result = null;

        //    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
        //        result = _dc.GetAgentAuthByCodeIn(pType, pCompNo, pRollTranNo, pAgentCodeIn, pIpAddress, pLatitude, pLongitude).ToList();
        //    }

        //    return result;
        //}



        public SUNMD_GetMDContactNotesByRowIDResult SUNMD_GetMDContactNotesByRowID(string pTranNo) {
            SUNMD_GetMDContactNotesByRowIDResult result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                result = _dc.SUNMD_GetMDContactNotesByRowID(pTranNo, 0).FirstOrDefault();
            }

            return result;
        }

        public List<SUNMD_GetMDContactNotesDtlByRowIDResult> SUNMD_GetMDContactNotesDtlByRowID(string pTranNo) {
            List<SUNMD_GetMDContactNotesDtlByRowIDResult> result = null;

            using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                result = _dc.SUNMD_GetMDContactNotesDtlByRowID(pTranNo, 0).ToList();
            }

            return result;
        }

        // 2.12   GetMDContactNotesByRollTranNo
        [HttpPost]
        public JsonResult<GetMDContactNotesByRollTranNoRp> GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt) {

            GetMDContactNotesByRollTranNoRp _rp = new GetMDContactNotesByRollTranNoRp();
            GetMDContactNotesByRollTranNoResultModel _RstModel = new GetMDContactNotesByRollTranNoResultModel();
            bool _isValid = true;
            try {

                if (String.IsNullOrEmpty(pRt.pRollTranNo)) {
                    _rp.wSuccess = false;
                    _rp.wMessage += "Missing parameter: rollTranNo; ";
                    _isValid = false;
                }

                if (_isValid) {
                    var Task1 = new Task<SUNMD_GetMDContactNotesByRowIDResult>(() => SUNMD_GetMDContactNotesByRowID(pRt.pRollTranNo));
                    var Task2 = new Task<List<SUNMD_GetMDContactNotesDtlByRowIDResult>>(() => SUNMD_GetMDContactNotesDtlByRowID(pRt.pRollTranNo).ToList());


                    Task1.Start();
                    Task2.Start();


                    Task.WaitAll(Task1, Task2);

                    SUNMD_GetMDContactNotesByRowIDResult _lstHdr = Task1.Result;
                    List<SUNMD_GetMDContactNotesDtlByRowIDResult> _lstDtl = Task2.Result;



                    List<GetMDContactNotesByRollTranNoAuthModel> _authModel = new List<GetMDContactNotesByRollTranNoAuthModel>();
                    List<GetMDContactNotesByRollTranNoDtlModel> _dtlModel = new List<GetMDContactNotesByRollTranNoDtlModel>();
                    GetMDContactNotesByRollTranNoHdrModel _HdrModel = new GetMDContactNotesByRollTranNoHdrModel();


                    _authModel.Add(new GetMDContactNotesByRollTranNoAuthModel {
                        wIdentity = "AGENT",
                        wNickname = _lstHdr.wNickName

                    });

                    if (!string.IsNullOrEmpty(_lstHdr.wMDAgentCodeIn)) {
                        _authModel.Add(new GetMDContactNotesByRollTranNoAuthModel {
                            wIdentity = "MDBOSS",
                            wNickname = _lstHdr.wMDNickName

                        });
                    }

                    foreach (var item in _lstDtl) {
                        _dtlModel.Add(new GetMDContactNotesByRollTranNoDtlModel {
                            wCategory = item.wCategory,
                            wOption = item.wOption,
                            wTitle = item.wTitle,
                            wValue = item.wValue

                        });
                    }

                    //if (_dtlModel.Count == 0) {
                    //    _dtlModel.Add(new GetMDContactNotesByRollTranNoDtlModel() { });
                    //}

                    _HdrModel.wTranNo = _lstHdr.wRollTranNo;
                    _HdrModel.wHasFollowRecord = _lstHdr.wFollowBy == 0 ? 'N' : 'Y';
                    _HdrModel.wHasOnsiteRecord = _lstHdr.wOnSiteContactBy == 0 ? 'N' : 'Y';
                    _HdrModel.wContactRemark = _lstHdr.wContactRemark;
                    _HdrModel.wOnSiteRemark = _lstHdr.wOnSiteRemark;
                    _HdrModel.wAuthIdentity = _lstHdr.wAuthIdentity;
                    //_HdrModel.wAuthNickName = _lstAuth.Where(x => x.wAuthIdentity == _lstHdr.wAuthIdentity).Select(x => x.wNickName).FirstOrDefault();
                    _HdrModel.wAuthNickName = _lstHdr.wAuthIdentity == "MDBOSS" ? _lstHdr.wMDNickName : (_lstHdr.wAuthIdentity == "AGENT" ? _lstHdr.wNickName : "");
                    _HdrModel.wMDAgentType = _lstHdr.wMDAgentType;
                    _HdrModel.wAuthModel = _authModel;


                    _RstModel.wHdrModel = _HdrModel;
                    _RstModel.wDtlModel = _dtlModel;





                    // }



                    _rp.wLst = _RstModel;


                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";
                }

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }
        //2.11   Set MD Contact Note V2
        [HttpPost]
        public JsonResult<SetProcessMDContactNotesV2Rp> SetProcessMDContactNotesV2([FromBody] SetProcessMDContactNotesV2Rt pRt) {
            SetProcessMDContactNotesV2Rp _rp = new SetProcessMDContactNotesV2Rp();
            _rp.result = new SetTripEventResultModel();

            string _msg = "";
            int? _errCode = 0;

            SUNMD_SetProcessMDContactNotesV2Result _rtn = new SUNMD_SetProcessMDContactNotesV2Result();

            List<SetMDContactNotesDataV2Model> _wHeader = new List<SetMDContactNotesDataV2Model>();
            _wHeader.Add(pRt.wHeader);

            List<MDContactNoteDtlDataModel> _wDtl = new List<MDContactNoteDtlDataModel>();
            _wDtl.AddRange(pRt.wDtl);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    XElement pDtlXML = null;
                    string _pXMLStr = Transform.ToXML<SetMDContactNotesDataV2Model>(_wHeader).InnerXml;
                    string _pDtlXMLStr = Transform.ToXML<MDContactNoteDtlDataModel>(_wDtl).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    pDtlXML = XElement.Parse(_pDtlXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetProcessMDContactNotesV2(pXML, pDtlXML, ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.result.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //2.13   Get MD Contact Note Option List V2
        [HttpPost]
        public JsonResult<GetMDContactNoteOptionListV2Rp> GetMDContactNoteOptionListV2() {
            GetMDContactNoteOptionListV2Rp _rp = new GetMDContactNoteOptionListV2Rp();

            try {
                _rp.wFlst = new List<MDContactNoteOptionModel>();


                List<SUNMD_GetMDContactNoteOptionListResult> _lst = new List<SUNMD_GetMDContactNoteOptionListResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetMDContactNoteOptionList().ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wFlst.Add(e.CastWithPropertyNames<MDContactNoteOptionModel>()));

                    //_rp.wFlst.RemoveAll(i => i.wType == "MD_TRANFOLLOW" || i.wType == "MD_SWITCHEDCOMM");

                }
            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        private NameValueCollection __valCollect = new NameValueCollection();
        public NameValueCollection ValCollect {
            get {
                return __valCollect;
            }
            set {
                __valCollect = value;
            }
        }

        [HttpPost]
        public JsonResult<GetAgentMDWinLossV3Rp> GetRptMDWinLossInfoV3([FromBody] GetAgentMDWinLossV3Rt pRt) {
            var _rp = new GetAgentMDWinLossV3Rp();

            bool _isValid = true;
            try {
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.wAgentCodeIn)) {

                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AgentCodeIn; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wIncludeSubAgentFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ShowSubLevel; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProfileFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProfileFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProvideServiceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProvideServiceFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wCreditFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: CreditFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wAssetsFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AssetsFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wPerformanceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: PerformanceFlag; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    ValCollect["pAgentCodeIn"] = pRt.wAgentCodeIn;
                    ValCollect["pShowSubLevel"] = pRt.wIncludeSubAgentFlag;
                    ValCollect["pProfileFlag"] = pRt.wProfileFlag;
                    ValCollect["pProvideServiceFlag"] = pRt.wProvideServiceFlag;
                    ValCollect["pCreditFlag"] = pRt.wCreditFlag;
                    ValCollect["pAssetsFlag"] = pRt.wAssetsFlag;
                    ValCollect["pPerformanceFlag"] = pRt.wPerformanceFlag;
                    ValCollect["pRequestFlag"] = pRt.wProvideServiceFlag;
                    ValCollect["pLineGrp"] = "";
                    ValCollect["pLocation"] = "";
                    ValCollect["pIncludeDecimal"] = "N";
                    ValCollect["pUsrRid"] = pRt.wUsrID.ToString();
                    //byte[] pdfReportByte = File.ReadAllBytes(AppDomain.CurrentDomain.BaseDirectory + "\\MDV3.pdf");
                    byte[] pdfReportByte = new Data.Infos.Report.OtherReport.ExRptMDWinLossV3(ValCollect, "PDF").ExportExcelReport();
                    _rp.wResult = Convert.ToBase64String(pdfReportByte, 0, pdfReportByte.Length);
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            SetUserEnquiryLog(UserEnquiryType.AGENT, "RMDWINLOSSRPTV3", "RMDWINLOSSRPTV3", "REPORT", string.Format(__logStringFormat, _rp.wCode, _rp.wMessage/*, string.IsNullOrEmpty(token) ? "--" : token*/
            , string.IsNullOrEmpty(pRt.wUsrID.ToString()) ? "--" : pRt.wUsrID.ToString(), string.IsNullOrEmpty(pRt.wAgentCodeIn) ? "--" : pRt.wAgentCodeIn), pRt.wUsrID, pRt.wAgentCodeIn);
            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetAgentMDWinLossV4Rp> GetRptMDWinLossInfoV4([FromBody] GetAgentMDWinLossV4Rt pRt) {
            var _rp = new GetAgentMDWinLossV4Rp();

            bool _isValid = true;
            try {
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.wAgentCodeIn)) {

                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AgentCodeIn; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wIncludeSubAgentFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ShowSubLevel; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProfileFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProfileFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wRequestFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: RequestFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wPerformanceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: PerformanceFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wCheckInFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: CheckInFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wCreditFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: CreditFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wAssetsFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AssetsFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wExpensesFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ExpensesFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProvideServiceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProvideServiceFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wPreferenceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: PreferenceFlag; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    ValCollect["pAgentCodeIn"] = pRt.wAgentCodeIn;
                    ValCollect["pShowSubLevel"] = pRt.wIncludeSubAgentFlag;
                    ValCollect["pProfileFlag"] = pRt.wProfileFlag;
                    ValCollect["pRequestFlag"] = pRt.wRequestFlag;
                    ValCollect["pPerformanceFlag"] = pRt.wPerformanceFlag;
                    ValCollect["pCheckInFlag"] = pRt.wCheckInFlag;
                    ValCollect["pCreditFlag"] = pRt.wCreditFlag;
                    ValCollect["pAssetsFlag"] = pRt.wAssetsFlag;
                    ValCollect["pExpensesFlag"] = pRt.wExpensesFlag;
                    ValCollect["pProvideServiceFlag"] = pRt.wProvideServiceFlag;
                    ValCollect["pPreferenceFlag"] = pRt.wPreferenceFlag;
                    ValCollect["pLineGrp"] = "";
                    ValCollect["pLocation"] = "";
                    ValCollect["pIncludeDecimal"] = "N";
                    ValCollect["pUsrRid"] = pRt.wUsrID.ToString();
                    //byte[] pdfReportByte = File.ReadAllBytes(AppDomain.CurrentDomain.BaseDirectory + "\\MDV3.pdf");
                    byte[] pdfReportByte = new Data.Infos.Report.OtherReport.ExRptMDWinLossV4(ValCollect, "PDF").ExportExcelReport();
                    _rp.wResult = Convert.ToBase64String(pdfReportByte, 0, pdfReportByte.Length);
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            SetUserEnquiryLog(UserEnquiryType.AGENT, "RMDWINLOSSRPTV4", "RMDWINLOSSRPTV4", "REPORT", string.Format(__logStringFormat, _rp.wCode, _rp.wMessage/*, string.IsNullOrEmpty(token) ? "--" : token*/
            , string.IsNullOrEmpty(pRt.wUsrID.ToString()) ? "--" : pRt.wUsrID.ToString(), string.IsNullOrEmpty(pRt.wAgentCodeIn) ? "--" : pRt.wAgentCodeIn), pRt.wUsrID, pRt.wAgentCodeIn);
            return Json(_rp);
        }

        [HttpPost]
        [EnableCors(origins: "*", headers: "*", methods: "*")]
        public JsonResult<GetAgentMDWinLossV5Rp> GetRptMDWinLossInfoV5([FromBody] GetAgentMDWinLossV5Rt pRt) {
            var _rp = new GetAgentMDWinLossV5Rp();

            bool _isValid = true;
            try {
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.wAgentCodeIn)) {

                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AgentCodeIn; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wIncludeSubAgentFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ShowSubLevel; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProfileFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProfileFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wRequestFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: RequestFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wPerformanceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: PerformanceFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wCheckInFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: CheckInFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wCreditFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: CreditFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wAssetsFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: AssetsFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wExpensesFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ExpensesFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wProvideServiceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: ProvideServiceFlag; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(pRt.wPreferenceFlag)) {
                        _rp.wSuccess = false;
                        _rp.wMessage += "Missing parameter: PreferenceFlag; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    ValCollect["pAgentCodeIn"] = pRt.wAgentCodeIn;
                    ValCollect["pShowSubLevel"] = pRt.wIncludeSubAgentFlag;
                    ValCollect["pProfileFlag"] = pRt.wProfileFlag;
                    ValCollect["pRequestFlag"] = pRt.wRequestFlag;
                    ValCollect["pPerformanceFlag"] = pRt.wPerformanceFlag;
                    ValCollect["pCheckInFlag"] = pRt.wCheckInFlag;
                    ValCollect["pCreditFlag"] = pRt.wCreditFlag;
                    ValCollect["pAssetsFlag"] = pRt.wAssetsFlag;
                    ValCollect["pExpensesFlag"] = pRt.wExpensesFlag;
                    ValCollect["pProvideServiceFlag"] = pRt.wProvideServiceFlag;
                    ValCollect["pPreferenceFlag"] = pRt.wPreferenceFlag;
                    ValCollect["pLoyaltyRatingFlag"] = pRt.wpLoyaltyRatingFlag;
                    ValCollect["pLineGrp"] = "";
                    ValCollect["pLocation"] = "";
                    ValCollect["pIncludeDecimal"] = "N";
                    ValCollect["pUsrRid"] = pRt.wUsrID.ToString();
                    //byte[] pdfReportByte = File.ReadAllBytes(AppDomain.CurrentDomain.BaseDirectory + "\\MDV3.pdf");
                    byte[] pdfReportByte = new Data.Infos.Report.OtherReport.ExRptMDWinLossV5(ValCollect, "PDF").ExportExcelReport();
                    _rp.wResult = Convert.ToBase64String(pdfReportByte, 0, pdfReportByte.Length);
                }

                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            SetUserEnquiryLog(UserEnquiryType.AGENT, "RMDWINLOSSRPTV5", "RMDWINLOSSRPTV5", "REPORT", string.Format(__logStringFormat, _rp.wCode, _rp.wMessage/*, string.IsNullOrEmpty(token) ? "--" : token*/
            , string.IsNullOrEmpty(pRt.wUsrID.ToString()) ? "--" : pRt.wUsrID.ToString(), string.IsNullOrEmpty(pRt.wAgentCodeIn) ? "--" : pRt.wAgentCodeIn), pRt.wUsrID, pRt.wAgentCodeIn);
            return Json(_rp);
        }

        // 4.1
        [HttpPost]
        public JsonResult<GetComplaintRequestListRp> GetComplaintRequestList([FromBody]GetComplaintRequestListRt pRt) {
            var _rp = new GetComplaintRequestListRp();

            try {

                var _errCode = default(int?);
                var _errMsg = string.Empty;
                SUNMD_GetComplaintRequestListResult[] _lst = null;

                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetComplaintRequestList(pRt.pADAccount, ref _errCode, ref _errMsg).ToArray();
                }

                if (_lst?.Length > 0 && _lst[0].wValue != null) {
                    var _result = $"<{nameof(GetComplaintRequestListRp)}>{_lst[0].wValue.ToString()}</{nameof(GetComplaintRequestListRp)}>";

                    var _serializer = new XmlSerializer(typeof(GetComplaintRequestListRp));
                    _rp.wResult = ((GetComplaintRequestListRp)_serializer.Deserialize(new StringReader(_result))).wResult;
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wSuccess = _errCode == 0;
                _rp.wMessage = _errMsg;
            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        // 4.2
        [HttpPost]
        public JsonResult<GetAssistantMonitorSummaryRp> GetAssistantMonitorSummary([FromBody]GetAssistantMonitorSummaryRt pRt) {
            var _rp = new GetAssistantMonitorSummaryRp();

            try {

                var _errCode = default(int?);
                var _errMsg = string.Empty;
                SUNMD_GetAssistantMonitorSummaryResult[] _lst = null;

                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    if (pRt?.pRequestFigureLst?.Length > 0) {
                        var _str = string.Join("", pRt.pRequestFigureLst.Select(item => {
                            using (var _ms = new MemoryStream()) {
                                var _ns = new XmlSerializerNamespaces() { };
                                _ns.Add("", ""); // 刪掉命名
                                var _xml = new XmlSerializer(typeof(RequestFigureModel));
                                //序列化对象  
                                _xml.Serialize(_ms, item, _ns);
                                _ms.Position = 0;
                                using (var _sr = new StreamReader(_ms)) {
                                    // 不要xml的頭
                                    return XElement.Parse(_sr.ReadToEnd()).ToString();
                                }
                            }
                        }));

                        _str = $"<DataSet>{_str}</DataSet>";

                        _lst = _dc.SUNMD_GetAssistantMonitorSummary(pRt.pADAccount, XElement.Parse(_str), ref _errCode, ref _errMsg).ToArray();
                    }
                }

                if (_lst?.Length > 0) {
                    _rp.wResult = _lst?.Select(item => new GetAssistantMonitorSummaryModel {
                        wFunction = item.wFunction,
                        wCount = item.wCount
                    }).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wSuccess = _errCode == 0;
                _rp.wMessage = _errMsg;
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        //4.3
        [HttpPost]
        public JsonResult<GetMDAgentTypeApproveListRp> GetMDAgentTypeApproveList([FromBody] GetMDAgentTypeApproveListRt pRt) {
            string _msg = "";
            int _errCode = 0;
            GetMDAgentTypeApproveListRp _rp = new GetMDAgentTypeApproveListRp();

            try {
                _rp.wLst = new List<GetMDAgentTypeApproveListModel>();
                List<SUNMD_GetMDAgentTypeApproveListResult> _lst = new List<SUNMD_GetMDAgentTypeApproveListResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                    _lst = _dc.SUNMD_GetMDAgentTypeApproveList(pRt.pRecStatus).ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<GetMDAgentTypeApproveListModel>()));
                }
                _rp.wCode = _errCode;
                _rp.wSuccess = true;
                _rp.wMessage = _msg;

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        //4.4
        [HttpPost]
        public JsonResult<SetMDAgentTypeApproveAgentTypeRp> SetMDAgentTypeApproveAgentType([FromBody] SetMDAgentTypeApproveAgentTypeRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetMDAgentTypeApproveAgentTypeRp _rp = new SetMDAgentTypeApproveAgentTypeRp();
            _rp.wResult = new SetMDAgentTypeApproveAgentTypeModel();

            SUNMD_SetMDAgentTypeApproveAgentTypeResult _rtn = new SUNMD_SetMDAgentTypeApproveAgentTypeResult();



            if (pRt.pRequestRID == 0 || pRt.pUpdBy == 0) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                        _rtn = _dc.SUNMD_SetMDAgentTypeApproveAgentType(pRt.pRequestRID, pRt.pAgentType, pRt.pAgentCodeIn, pRt.pUpdBy, 0, "", ref _errCode, ref _msg).FirstOrDefault();
                    }

                    _rp.wResult.RowID = _rtn != null ? _rtn.RowID ?? 0 : 0;
                    _rp.wCode = _errCode ?? 0;
                    _rp.wSuccess = _errCode == 0 ? true : false;
                    _rp.wMessage = _msg;

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        //4.5
        [HttpPost]
        public JsonResult<GetMDAgentTeamListRp> GetMDAgentTeamList([FromBody] GetMDAgentTeamListRt pRt) {
            string _msg = "";
            int _errCode = 0;
            GetMDAgentTeamListRp _rp = new GetMDAgentTeamListRp();

            try {
                _rp.wLst = new List<GetMDAgentTeamListModel>();
                List<SUNMD_GetMDAgentTeamListResult> _lst = new List<SUNMD_GetMDAgentTeamListResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs_API_SUNERP)) {
                    _lst = _dc.SUNMD_GetMDAgentTeamList(pRt.pTeamName).ToList();
                }
                if (_lst.Any()) {
                    _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<GetMDAgentTeamListModel>()));
                }
                _rp.wCode = _errCode;
                _rp.wSuccess = true;
                _rp.wMessage = _msg;

            } catch (Exception _ex) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = _ex.Message;
            }

            return Json(_rp);
        }

        #region Api Log
        public void SetUserEnquiryLog(UserEnquiryType pUserEnquiryType, string pPage, string pPageName, string pActionType, string pActionDesc, long pUserRID = 0, string pAgentCodeIn = "") {
            string pMsg = string.Empty;
            int? pErrCode = 0;

            try {
                List<SetUserEnquiryLogResult> _rtn = SetUserEnquiryLog(new List<Share.Models.UserEnquiryLogModel>() {
                    new Share.Models.UserEnquiryLogModel() {
                        wRecordType = pUserEnquiryType.ToString()
                        ,wComputerName = "APISUNMD"
                        ,wAgentCodeIn =  pAgentCodeIn
                        ,wPage = pPage
                        ,wPageName = pPageName
                        ,wAction = pActionType
                        ,wImgType = ""
                        ,wCompNo = Share.Global.LoginInfo.wCompMainNo
                        ,wUserRID = pUserRID
                        ,wDateTime = DateTime.UtcNow.AddHours(8)
                        ,wMacAddress = Share.Global.SysInfo.MacAddress
                        ,wActionDesc = pActionDesc
                    }
                }.ToList(), 'I', Share.Global.LoginInfo.wCompMainNo, "", ref pErrCode, ref pMsg);

            } catch (Exception ex) {
                throw ex;
            }
            #endregion


        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(List<Share.Models.UserEnquiryLogModel> pLst, char? pActionType, int? pMainCompNo, string pNonceToken, ref int? pErrCode, ref string pMsg) {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try {
                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    _dc.CommandTimeout = 180;
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUserEnquiryLog(pXML, pActionType, pMainCompNo, pNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static bool IsOutputMessageOK(string pMsg, int? pErrCode = 0) {
            if (pErrCode == null || pErrCode == 0) {
                if (string.IsNullOrEmpty(pMsg)) {
                    return true;
                } else if (pMsg.ToUpper() == "OK") {
                    return true;
                }
            }

            return false;
        }

    }
}
