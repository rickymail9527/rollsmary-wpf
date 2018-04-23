using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class ServiceCounterSuggestionProvider : ISuggestionProvider {

        public ServiceCounterSuggestionProvider() {
            this.LoadData();
        }

        private async void LoadData() {
            var _serviceCountList = new List<Option>();
            await Task.Factory.StartNew(() => {
                if (SysInfo.mServiceCounter?.Count > 0) {
                    _serviceCountList.AddRange(SysInfo.mServiceCounter.Select(result => new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() }));
                }
            });

            ServiceCounterLst = _serviceCountList;
        }

        public ServiceCounterSuggestionProvider(IEnumerable<Option> serviceCountList) {
            ServiceCounterLst = serviceCountList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ServiceCounterLst;
            return ServiceCounterLst?
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> ServiceCounterLst { get; set; }
    }
}