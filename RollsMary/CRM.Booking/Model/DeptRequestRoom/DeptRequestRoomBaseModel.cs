using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public abstract class DeptRequestRoomBaseModel : MvvmObserver {
        private static ReadOnlyCollection<Event> __eventLst;
        [JsonIgnore]
        public ReadOnlyCollection<Event> EventLst {
            get { return __eventLst ?? (__eventLst = DeptRoomOptions.GetEventLst()); }
        }

        // 酒店（酒店所有Record都是一樣的，只需要Get一次就可以了）
        private static ReadOnlyCollection<Option> __hotelLst;
        [JsonIgnore]
        public ReadOnlyCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = DeptRoomOptions.GetHotelLst(null, false, true)); }
        }

        // 要求人
        private static ReadOnlyCollection<Option> __applyStaffLst;
        [JsonIgnore]
        public ReadOnlyCollection<Option> ApplyStaffLst {
            get { return __applyStaffLst ?? (__applyStaffLst = DeptRoomOptions.GetStaffLst()); }
        }

        // 跟進人
        private static ReadOnlyCollection<Option> __followedStaffLst;
        [JsonIgnore]
        public ReadOnlyCollection<Option> FollowedStaffLst {
            get {
                if (__followedStaffLst == null) {
                    // 跟進人
                    // 跟進人只能是房務部（IsEnabled=true）, 市場部、VIP部（IsEnabled = false），凈喺為佐舊數據Load出來可以正常顯示，但喺界面唔比User揀到呢D人）
                    //********************************************************
                    var _csStaffLst = DeptRoomOptions.GetStaffLst("ROOM");
                    var _mdStaffLst = DeptRoomOptions.GetStaffLst("DEVELOP").Foreach(item => item.IsEnabled = false);
                    var _vipStaffLst = DeptRoomOptions.GetStaffLst("HOUSEKEEPER").Foreach(item => item.IsEnabled = false);

                    var _staffLst = new List<Option>();
                    _staffLst.AddRange(_csStaffLst);
                    _staffLst.AddRange(_mdStaffLst);
                    _staffLst.AddRange(_vipStaffLst);

                    __followedStaffLst = new ReadOnlyCollection<Option>(_staffLst);
                    //********************************************************
                }

                return __followedStaffLst;
            }
        }

        public static void CleanUp() {
            __eventLst = null;
            __hotelLst = null;
            __applyStaffLst = null;
            __followedStaffLst = null;
        }
    }
}
