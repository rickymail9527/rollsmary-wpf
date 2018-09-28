using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class TravelAgencyList {
        private static GetTravelAgencyListForShareResult[] __travelAgencyLst;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __travelAgencyLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private static GetTravelAgencyListForShareResult[] Get() {
            if ((__travelAgencyLst?.Length ?? 0) <= 0) {
                var _rt = new GetTravelAgencyList_ShareRt() {
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _repository = new ShareRepository();
                var _rp = _repository.GetTravelAgencyList(_rt);
                if (string.Compare(_rp?.msg, "OK", true) == 0)
                    __travelAgencyLst = _rp.wLst;
            }

            return __travelAgencyLst;
        }

        private static ObservableCollection<Option> GetTravelAgencyLst(Func<GetTravelAgencyListForShareResult, bool> predicate, bool includeTerminate = false) {
            var _travelAgencyLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0", IsEnabled = true } };

            var _list = Get();
            if (_list?.Length > 0) {
                var _lst = _list.Where(result => predicate.Invoke(result) && (includeTerminate || result.wStatus == 'A'));
                _travelAgencyLst.AddRange(_lst.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.RowID.ToString(), IsEnabled = result.wStatus == 'A' }));
            }

            return _travelAgencyLst;
        }

        public static ObservableCollection<Option> GetTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => true, includeTerminate);
        }

        public static ObservableCollection<Option> GetHotelTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsHotel == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetShowTicketTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsShowTic == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetAirTicketTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsAirTic == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetTourGuideTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsTourGuide == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetLeadingTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsLeading == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetPickupTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsPickup == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetFerryTicketTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsShip == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetHeliTicTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsHelicopter == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetPrivatePlaneTicTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsPrivatePlane == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetRestaurantTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsRestaurant == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetCheckInTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsCheckIn == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetVisaTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsVisa == 'Y', includeTerminate);
        }

        public static ObservableCollection<Option> GetTravelPkgTravelAgencyLst(bool includeTerminate = false) {
            return GetTravelAgencyLst(result => result.wIsTravelPac == 'Y', includeTerminate);
        }
    }
}
