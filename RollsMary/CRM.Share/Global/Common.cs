using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Share.Global {
    public static class Common {
        private static List<RouteModel> _mCRMRouteList;
        public static List<RouteModel> mCRMRouteList {
            get {
                if (_mCRMRouteList == null) {
                    _mCRMRouteList = new List<RouteModel>();
                    IShareRepository _shareRepository = new ShareRepository();
                    GetRoute_ShareRp _u = _shareRepository.GetRoute(new GetRoute_ShareRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", pwVehicle = null });
                    List<RouteModel> _convertList = new List<RouteModel>();
                    if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                        if (_u.wLst != null)
                            _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RouteModel>()));
                    } else {
                        _convertList = null;
                    }
                    _mCRMRouteList = _convertList;
                }
                return _mCRMRouteList;
            }
            set { _mCRMRouteList = value; }
        }

        private static GetAirportListForShareRp _airportList;
        public static GetAirportListForShareRp AirportList {
            get {
                if (_airportList == null) {
                    _airportList = new GetAirportListForShareRp();
                    IShareRepository _shareRepository = new ShareRepository();
                    GetAirportListForShareRp _u = _shareRepository.GetAirportList(new GetAirportListForShareRt());
                    if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                        _airportList = _u;
                    } else {
                        _airportList = null;
                    }
                }
                return _airportList;
            }
            set { _airportList = value; }
        }

        private static GetTicketCollectionPoint_ShareRp _ticketCollectionPointList;
        public static GetTicketCollectionPoint_ShareRp TicketCollectionPointList {
            get {
                if (_ticketCollectionPointList == null) {
                    _ticketCollectionPointList = new GetTicketCollectionPoint_ShareRp();
                    IShareRepository _shareRepository = new ShareRepository();
                    var _u = _shareRepository.GetTicketCollectionPoint(new GetTicketCollectionPoint_ShareRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pwCode = String.Empty, pName = String.Empty, bPageNum = 1, bPageSize = int.MaxValue });
                    if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                        _ticketCollectionPointList = _u;
                    } else {
                        _ticketCollectionPointList = null;
                    }
                }
                return _ticketCollectionPointList;
            }
            set { _ticketCollectionPointList = value; }

        }

        public static Dictionary<string, List<GetUsers_ByDeptResult>> allStaffList = new Dictionary<string, List<GetUsers_ByDeptResult>>();
        public static List<GetUsers_ByDeptResult> GetUsers_ByDept(string sDept, string sStatus, string sLangCd) {
            List<GetUsers_ByDeptResult> temp = new List<GetUsers_ByDeptResult>();
            if (allStaffList.Any(x => x.Key == sDept)) {
                foreach (var p in allStaffList) {
                    if (p.Key == sDept) {
                        return temp = p.Value;
                    }
                }
            } else {
                IShareRepository _shareRepository = new ShareRepository();
                if (!string.IsNullOrEmpty(sDept)) {
                    var rep = _shareRepository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = sDept, pStatus = sStatus, bLangCd = sLangCd });
                    if (rep.msg.Equals("OK") && rep.wLst.Count() > 0) {
                        temp = rep.wLst.ToList();
                        allStaffList.Add(sDept, rep.wLst.ToList());
                    }
                }
            }
            return temp;
        }

    }
}
