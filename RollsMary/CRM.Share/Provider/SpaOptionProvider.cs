using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class SpaOptionProvider : ISuggestionProvider {

        static SpaOptionProvider() {
            List<Option> _spaOptList = new List<Option>();
            IShareRepository _shareRepository = new ShareRepository();

            var _spaRp = _shareRepository.GetSpaList(new GetSpaList_ShareRt() {
                pStatus = string.Empty
            });

            List<GetSpaListResult> _spaList = _spaRp.wLst.ToList();

            if (_spaList != null && _spaList.Count > 0) {
                foreach (GetSpaListResult _result in _spaList)
                    _spaOptList.Add(new Option { Title = _result.wName, Key = _result.RowID.ToString() });
            }

            SpaTypeList = _spaOptList.OrderBy(ob => ob.Key);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SpaTypeList;
            return SpaTypeList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public static IEnumerable<Option> SpaTypeList { get; set; }
    }
}