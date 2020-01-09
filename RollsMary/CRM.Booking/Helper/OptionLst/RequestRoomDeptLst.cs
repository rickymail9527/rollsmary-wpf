using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class RequestRoomDeptLst {
        private static ObservableCollection<Option> __deptLst;

        public static ObservableCollection<Option> Get(bool pSelectedAll = false) {
            if (__deptLst?.Any() != true) {
                __deptLst = new ObservableCollection<Option>();
                __deptLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTREQROOM_DEPARMENT").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle, IsEnabled = item.wCanSelect == 'Y' }));
            }

            var _deptLst = new ObservableCollection<Option>();
            _deptLst.AddRange(__deptLst.Where(item => pSelectedAll || item.IsEnabled));

            return _deptLst;
        }
    }
}
