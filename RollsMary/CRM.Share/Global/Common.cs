using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global {
    public static class Common {
        #region 航線
        private static List<RouteModel> __routeLst;
        public static void ClearRouteLst() {
            __routeLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<RouteModel> GetRouteLst() {
            if (__routeLst?.Any() != true) {
                try {
                    var _rt = new GetRoute_ShareRt {
                        bPageSize = int.MaxValue,
                        pwLangCd = LoginInfo.wUsrSysLang,
                        pwStatus = null,
                        pwVehicle = null,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _shareRepository = new ShareRepository();
                    var _rp = _shareRepository.GetRoute(_rt);
                    __routeLst = (_rp.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst.Select(item => item.CastWithPropertyNames<RouteModel>()).ToList() : null;
                } catch { }
            }
            return __routeLst;
        }
        #endregion

        #region 機場
        private static List<GetAirportListForShareResult> __airportLst;
        public static void ClearAirportLst() {
            __airportLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<GetAirportListForShareResult> GetAirportLst() {
            if (__airportLst?.Any() != true) {
                try {
                    var _shareRepository = new ShareRepository();
                    var _rp = _shareRepository.GetAirportList(new GetAirportListForShareRt() { bIp = LoginInfo.wCurrentIp });
                    __airportLst = (_rp.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst.ToList() : new List<GetAirportListForShareResult>();
                } catch { }
            }

            return __airportLst;
        }
        #endregion

        #region 取票地點
        private static List<GetTicketCollectionPointResult> __ticketCollectionPointLst;
        // 清空緩存，重新Get db數據
        public static void ClearTicketCollectionPointLst() {
            __ticketCollectionPointLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<GetTicketCollectionPointResult> GetTicketCollectionPointLst() {
            if (__ticketCollectionPointLst?.Any() != true) {
                try {
                    var _rt = new GetTicketCollectionPoint_ShareRt() {
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        pwCode = string.Empty,
                        pName = string.Empty,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _shareRepository = new ShareRepository();
                    var _rp = _shareRepository.GetTicketCollectionPoint(_rt);
                    __ticketCollectionPointLst = (_rp.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst.ToList() : null;
                } catch { }
            }

            return __ticketCollectionPointLst;
        }
        #endregion

        #region 部門同事
        private static Dictionary<string, List<GetUsers_ByDeptResult>> __deptStaffLst = new Dictionary<string, List<GetUsers_ByDeptResult>>();
        // 清空緩存部門員工，重新Get db數據
        public static void ClearDeptUsers() {
            __deptStaffLst.Clear();
        }

        // 線程同步，防止同時多次同一部門Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<GetUsers_ByDeptResult> GetUsers_ByDept(string pDeptCd, string pStatus, string pLangCd) {
            pDeptCd = string.IsNullOrWhiteSpace(pDeptCd) ? string.Empty : pDeptCd;

            if (!__deptStaffLst.Keys.Contains(pDeptCd)) {
                var _shareRepository = new ShareRepository();
                var _rp = _shareRepository.GetUsers_ByDept(new GetUsers_ByDept_ShareRt { pDept = pDeptCd, pStatus = pStatus, bLangCd = pLangCd, bIp = LoginInfo.wCurrentIp });
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    // 如果是返回所有部門同事，添加一條全部同事的記錄
                    if (string.IsNullOrWhiteSpace(pDeptCd)) {
                        __deptStaffLst.Remove(pDeptCd);
                        __deptStaffLst.Add(pDeptCd, _rp.wLst.ToList());
                    }

                    // 當pDeptCd = NULL 時，返回所有部門同事，此處應分組
                    foreach (var group in _rp.wLst.Foreach(item => item.wDept = item.wDept ?? string.Empty).GroupBy(item => item.wDept)) {
                        // 刪除舊數據后再添加新數據
                        __deptStaffLst.Remove(group.Key);
                        __deptStaffLst.Add(group.Key, group.ToList());
                    }
                }
            }

            return (__deptStaffLst.FirstOrDefault(item => item.Key == pDeptCd).Value ?? new List<GetUsers_ByDeptResult>()).Where(item => string.IsNullOrWhiteSpace(pStatus) || item.wStatus == pStatus).ToList();
        }
        #endregion

        #region 酒店
        private static ObservableCollection<Option> __hotelList;
        public static void ClearHotelLst() {
            __hotelList = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelLst(string wRegionCode = "ALL") {
            ObservableCollection<Option> tmphotelList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            if (__hotelList?.Any() != true) {
                __hotelList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

                var _rt = new GetHotel_ShareRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _repository = new ShareRepository();
                var _rp = _repository.GetHotel(_rt);
                if (_rp?.wLst?.Length > 0) {
                    __hotelList.AddRange(_rp.wLst.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.wCode, wDescr = result.wRegionCode }));
                }
            }
            if (wRegionCode != "ALL") {
                tmphotelList.AddRange(__hotelList.Where(result => result.wDescr == wRegionCode));
            } else {
                tmphotelList = __hotelList;
            }
            return tmphotelList;
        }

        #endregion

        #region 供应商
        private static GetTravelAgencyListForShareResult[] __travelAgencyList;
        public static void ClearTravelAgencyList() {
            __travelAgencyList = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetTravelAgencyListForShareResult[] GetTravelAgencyList() {
            if (__travelAgencyList?.Any() != true) {
                var _rt = new GetTravelAgencyList_ShareRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _repository = new ShareRepository();
                var rp = _repository.GetTravelAgencyList(_rt);
                __travelAgencyList = rp.wLst;
            }
            return __travelAgencyList;
        }


        public static ObservableCollection<Option> GetHotelTravelAgency() {
            GetTravelAgencyList();
            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _travelAgencyList.AddRange(__travelAgencyList.Where(result => result.wIsHotel == 'Y').Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.wCode }));

            return _travelAgencyList;
        }

        public static ObservableCollection<Option> GetShowTicketTravelAgency() {
            GetTravelAgencyList();
            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _travelAgencyList.AddRange(__travelAgencyList.Where(result => result.wIsShowTic == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _travelAgencyList;
        }

        #endregion

        #region 获取所有的服務櫃台
        private static GetServiceCounterResult[] __serviceCounterAllList;
        public static void ClearServiceCounterAllList() {
            __serviceCounterAllList = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetServiceCounterResult[] GetServiceCounterAllList() {
            if (__serviceCounterAllList?.Any() != true) {
                var _repository = new ShareRepository();
                var _rp = _repository.GetServiceCounterAllList();
                __serviceCounterAllList = _rp?.wLst;
            }
            return __serviceCounterAllList;
        }
        #endregion

        #region 获取所有的活动代码

        private static GetEventCodeListResult[] __eventCodeAllList;
        public static void ClearEventCodeAllList() {
            __eventCodeAllList = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetEventCodeListResult[] GetEvenCodeAllList() {
            if (__eventCodeAllList?.Any() != true) {
                var _repository = new ShareRepository();
                var _rt = new GetEventCodeList_ShareRt() {
                    pStatus = null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = _repository.GetEventCodeList(_rt);
                __eventCodeAllList = (_rp != null && _rp.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst : null;
            }

            return __eventCodeAllList;
        }
        #endregion
    }
}
