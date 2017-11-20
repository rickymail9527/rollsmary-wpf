using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMCommonStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __passengerBookingStatus = new List<Option>();
        private static List<Option> __restaurantBookingStatus = new List<Option>();

        static CRMCommonStatusOptLst() {
            List<Option> list = new List<Option>();
            foreach (mCRMLookupModel m in SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("COMMON_STATUS") && x.wStatus == 'A'))
                __lst.Add(new Option { Key = m.wCode, Title = m.wTitle });

            foreach (mCRMLookupModel m in SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("PASSENGER_STATUS") && x.wStatus == 'A'))
                __passengerBookingStatus.Add(new Option { Key = m.wCode, Title = m.wTitle });

            foreach (mCRMLookupModel m in SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("RESTAURANT_BOOKING_STATUS") && x.wStatus == 'A'))
                __restaurantBookingStatus.Add(new Option { Key = m.wCode, Title = m.wTitle });

            __lstAll = __lst;
            __lstAll.AddRange(__passengerBookingStatus);
            __lstAll.AddRange(__restaurantBookingStatus);
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = "0" });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> PassengerBookingOptions { get { return __passengerBookingStatus; } }

        public static List<Option> RestaurantBookingStatus { get { return __restaurantBookingStatus; } }
    }

}
