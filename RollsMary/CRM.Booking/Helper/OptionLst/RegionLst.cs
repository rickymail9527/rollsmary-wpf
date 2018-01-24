using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class RegionLst {
        private static ObservableCollection<Option> __regionLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __regionLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get() {
            if (__regionLst?.Any() != true) {
                __regionLst = SysInfo.mCRMDBLookup?.Count > 0 ? new ObservableCollection<Option>(SysInfo.mCRMDBLookup.Where(item => item.wType == "REGION").Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wTitle.Trim(), Key = item.wCode })) : null;
                __regionLst.Insert(0, new Option { Title = string.Empty, Key = string.Empty });
            }

            return __regionLst;
        }
    }
}
