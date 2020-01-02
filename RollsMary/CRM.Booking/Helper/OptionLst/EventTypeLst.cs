using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class EventTypeLst {
        private static ObservableCollection<Option> __lst;

        public static ObservableCollection<Option> Get() {
            if (__lst?.Any() != true) {
                __lst = new ObservableCollection<Option>();
                __lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTREQROOM_EVENT_TYPE").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));
            }

            var _lst = new ObservableCollection<Option>();

            _lst.AddRange(__lst.Select(item => new Option { Key = item.Key, Title = item.Title }));

            return _lst;
        }
    }
}
