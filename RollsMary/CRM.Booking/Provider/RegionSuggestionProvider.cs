using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class RegionSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> RegionList { get; set; }

        public RegionSuggestionProvider() {
            var _regionLst = new ObservableCollection<Option>();

            if (SysInfo.mCRMDBLookup?.Count > 0) {
                var list = SysInfo.mCRMDBLookup.Where(item => item.wType == "REGION");
                _regionLst.AddRange(list.Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wTitle.Trim(), Key = item.wCode }));
            }

            RegionList = _regionLst;
        }

        public RegionSuggestionProvider(IEnumerable<Option> regionLst) {
            this.RegionList = regionLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RegionList;
            return RegionList?
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }
    }
}