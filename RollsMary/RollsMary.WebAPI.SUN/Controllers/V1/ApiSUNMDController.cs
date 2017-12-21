using AcsFabric.Data.Helper;
using RollsMary.Share;
using RollsMary.WebAPI.SUN.DataContext;
using RollsMary.WebAPI.SUN.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNMDController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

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

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

            if (string.IsNullOrEmpty(pRt.pUserID)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    _rp.wResult = new AccessRightByUserRpDataModel();
                    _rp.wResult.wAccessList = new List<AccessRightByUserRtDataModel>();
                    _rp.wResult.wdenyList = new List<AccessRightByUserRtDataModel>();

                    if (pRt.pCheckAgentList.Any()) {
                        // Temp set all agent is allow access.
                        _rp.wResult.wAccessList = pRt.pCheckAgentList;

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

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

        //2.1
        [HttpPost]
        public JsonResult<GetCurActiveRollTranRp> GetCurActiveRollTran(GetCurActiveRollTranRt pRt) {
            GetCurActiveRollTranRp _rp = new GetCurActiveRollTranRp();

            try {
                _rp.wLst = new List<GetCurActiveRollTranDataModel>();
                List<SUNMD_GetCurActiveRollTranResult> _lst = new List<SUNMD_GetCurActiveRollTranResult>();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_GetMDContactNotesByRowID(pRt.pRollTranNo, pRt.pRowID).FirstOrDefault();
                        _rtndtl = _dc.SUNMD_GetMDContactNotesDtlByRowID(pRt.pRollTranNo, pRt.pRowID).ToList();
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

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetAgentContactByRowIDRp> GetAgentContactByRowID(GetAgentContactByRowIDRt pRt) {
            GetAgentContactByRowIDRp _rp = new GetAgentContactByRowIDRp();

            try {
                SUNMD_GetAgentContactByRowIDResult _result = new SUNMD_GetAgentContactByRowIDResult();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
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

        [HttpPost]
        public JsonResult<GetAgentDatingByRowIDRp> GetAgentDatingByRowID(GetAgentDatingByRowIDRt pRt) {
            GetAgentDatingByRowIDRp _rp = new GetAgentDatingByRowIDRp();

            try {
                SUNMD_GetAgentDatingByRowIDResult _result = new SUNMD_GetAgentDatingByRowIDResult();

                using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                    _result = _dc.SUNMD_GetAgentDatingByRowID(pRt.pRowID, "zh-TW").FirstOrDefault();
                }

                if (_result != null) {
                    _rp.wResult = new AgentDatingModel();
                    _rp.wResult = _result.CastWithPropertyNames<AgentDatingModel>();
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

        public JsonResult<SetAgentDatingRp> SetAgentDating([FromBody] SetAgentDatingRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            SetAgentDatingRp _rp = new SetAgentDatingRp();
            _rp.wResult = new SetAgentDatingResultModel();

            SUNMD_SetAgentDatingResult _rtn = new SUNMD_SetAgentDatingResult();

            List<SetAgentDatingRt> _wLst = new List<SetAgentDatingRt>();
            _wLst.Add(pRt);

            if (!ModelState.IsValid) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentDatingRt>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _rtn = _dc.SUNMD_SetAgentDating(pXML, ref _errCode, ref _msg).FirstOrDefault();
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
    }
}