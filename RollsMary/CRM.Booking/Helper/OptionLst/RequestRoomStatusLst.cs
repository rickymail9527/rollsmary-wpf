using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class RequestRoomStatusLst {
        private static ObservableCollection<Option> __statusLst;

        public static ObservableCollection<Option> Get() {
            if (__statusLst?.Any() != true) {
                __statusLst = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup?.Count > 0)
                    __statusLst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "DEPTRESPONSEROOM_STATUS").Select(item => new Option { Key = item.wCode, Title = item.wTitle }));
            }

            return __statusLst;
        }
    }
}
