using CRM.Marketing.Service;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class AdviceRefNoSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> _adviceRefNoLst { get; set; }
        public AdviceRefNoSuggestionProvider() {
            this.LoadData();

        }
        private async void LoadData() {
            var repository = new MarketingRepository();
            var _list = new List<Option>();

            var _rp = await Task.Factory.StartNew(() => repository.GetAdviceRefNoLst());
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                _list.AddRange(_rp.wLst.Select(result => new Option { Title = result.wRefNo, Key = result.RowID.ToString() }));
            }

            _adviceRefNoLst = _list;
        }


        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return _adviceRefNoLst;

            return _adviceRefNoLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }

}
