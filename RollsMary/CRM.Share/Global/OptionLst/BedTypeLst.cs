using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Share.Global.OptionLst {
    public static class BedTypeLst {
        public static ObservableCollection<Option> Get() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "BOOKING_BED_TYPE").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wCode + " - " + item.wTitle, IsEnabled = item.wStatus == 'A' && item.wCanSelect == 'Y' }));

            return _lst;
        }
    }
}
