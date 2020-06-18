using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Share.Global.OptionLst {
    public static class RoomAllotmentNameDeptLst {
        public static ObservableCollection<Option> Get() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "ROOMALLOTMENT_DEPARMENT").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle, IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }
    }
}
