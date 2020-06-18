using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Share.Global.OptionLst {
    public static class LookupLst {
        public static ObservableCollection<Option> Get(string type, bool includeEmptyOption = true, string parentCode = "", bool showCodeTitle = true) {
            var _lst = includeEmptyOption ? new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } } : new ObservableCollection<Option> { };

            if (showCodeTitle)
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == type && (string.IsNullOrEmpty(parentCode) || item.wParentCode == parentCode)).Select(item => new Option { Title = item.wCode + " - " + item.wTitle, Key = item.wCode, IsEnabled = item.wStatus == 'A' && item.wCanSelect == 'Y' }));
            else
                _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == type && (string.IsNullOrEmpty(parentCode) || item.wParentCode == parentCode)).Select(item => new Option { Title = item.wTitle, Key = item.wCode, IsEnabled = item.wStatus == 'A' && item.wCanSelect == 'Y' }));

            return _lst;
        }
    }
}
