using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class RegionLst {
        public static ObservableCollection<Option> Get(bool includeAllRegion = true) {
            var _regionLst = SysInfo.mCRMDBLookup?.Count > 0 ? new ObservableCollection<Option>(SysInfo.mCRMDBLookup.Where(item => item.wType == "REGION").Select(item => new Option { Key = item.wCode, Title = item.wTitle.Trim() }).OrderBy(item => item.Key).ThenBy(item => item.Title)) : null;
            if (includeAllRegion)
                _regionLst.Insert(0, new Option { Key = string.Empty, Title = Lang.txtAllRegionTitle });

            return _regionLst;
        }
    }
}
