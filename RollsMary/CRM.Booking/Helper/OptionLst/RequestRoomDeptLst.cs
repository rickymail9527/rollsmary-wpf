using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class RequestRoomDeptLst {
        private static ObservableCollection<Option> __deptLst;

        public static ObservableCollection<Option> Get(bool includeNullOption = false) {
            if (__deptLst?.Any() != true) {
                __deptLst = new ObservableCollection<Option>();
                __deptLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTREQROOM_DEPARMENT").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));
            }

            var _deptLst = new ObservableCollection<Option>();
            if (includeNullOption)
                _deptLst.Add(new Option { Key = null, Title = null });

            _deptLst.AddRange(__deptLst);

            return _deptLst;
        }
    }
}
