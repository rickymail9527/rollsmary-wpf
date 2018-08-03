using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.Helper.OptionLst {
    public static class RoomAllotmentNameDeptLst {
        public static ObservableCollection<Option> Get(bool includeNullOption = false) {
            var _deptLst = new ObservableCollection<Option>();
            _deptLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "ROOMALLOTMENT_DEPARMENT").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return _deptLst;
        }
    }
}
