using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.Helper.OptionLst {
    public static class BedTypeLst {
        private static ReadOnlyObservableCollection<Option> _bedtypeLst;

        public static ReadOnlyObservableCollection<Option> Get() {
            if (!(_bedtypeLst?.Count > 0)) {
                var _lst = new ObservableCollection<Option>();
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "BOOKING_BED_TYPE").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wCode + " - " + item.wTitle, IsEnabled = item.wStatus == 'A' }));

                _bedtypeLst = new ReadOnlyObservableCollection<Option>(_lst);
            }

            return _bedtypeLst;
        }
    }
}
