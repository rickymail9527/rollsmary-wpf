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
        private static GetTravelAgencyList_ShareRp __rp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __rp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private static GetTravelAgencyList_ShareRp Get() {
            if (__rp == null) {
                var _rt = new GetTravelAgencyList_ShareRt() {
                    bIp = LoginInfo.wCurrentIp
                };

                __rp = new ShareRepository().GetTravelAgencyList(_rt);

                if (__rp?.msg != "OK")
                    __rp = null;
            }

            return __rp;
        }

        private static ObservableCollection<Option> GetTravelAgencyLst(Func<GetTravelAgencyList_ShareResult, bool> predicate) {
            var _rp = Get();

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + "-" + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' && predicate.Invoke(item) }));

            return _lst;
        }

        public static ObservableCollection<Option> GetAddExpTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsOtherExp == 'Y');
        }

        public static ObservableCollection<Option> GetHotelTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsHotel == 'Y');
        }

        public static ObservableCollection<Option> GetShowTicketTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsShowTic == 'Y');
        }

        public static ObservableCollection<Option> GetAirTicketTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsAirTic == 'Y');
        }

        public static ObservableCollection<Option> GetTourGuideTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsTourGuide == 'Y');
        }

        public static ObservableCollection<Option> GetLeadingTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsLeading == 'Y');
        }

        public static ObservableCollection<Option> GetPickupTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsPickup == 'Y');
        }

        public static ObservableCollection<Option> GetFerryTicketTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsShip == 'Y');
        }

        public static ObservableCollection<Option> GetHeliTicTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsHelicopter == 'Y');
        }

        public static ObservableCollection<Option> GetPrivatePlaneTicTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsPrivatePlane == 'Y');
        }

        public static ObservableCollection<Option> GetRestaurantTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsRestaurant == 'Y');
        }

        public static ObservableCollection<Option> GetCheckInTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsCheckIn == 'Y');
        }

        public static ObservableCollection<Option> GetVisaTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsVisa == 'Y');
        }

        public static ObservableCollection<Option> GetTravelPkgTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsTravelPac == 'Y');
        }
        //2024-07-18 Osborn add , OP#1306
        public static ObservableCollection<Option> GetGolfCoursTravelAgencyLst() {
            return GetTravelAgencyLst(item => item.wIsGolfCourse == 'Y');
        }
    }
}
