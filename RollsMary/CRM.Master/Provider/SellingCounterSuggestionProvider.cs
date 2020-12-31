using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class SellingCounterSuggestionProvider : ISuggestionProvider {
        private IMasterRepository __repository;
        public SellingCounterSuggestionProvider() {
            __repository = new MasterRepository();
            ObservableCollection<Option> list = new ObservableCollection<Option>();
            GetServiceCounterRp _u = __repository.GetServiceCounter(new GetServiceCounterRt() {
                @pDefaultHotelCode = "",
                @pName = "",
                @pStatus = ' ',
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetServiceCounterResult result in _u.wLst.Where(x => x.wStatus.Equals('A')))
                    list.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            CounterLst = list;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return CounterLst;
            return CounterLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> CounterLst { get; set; }
    }
}
