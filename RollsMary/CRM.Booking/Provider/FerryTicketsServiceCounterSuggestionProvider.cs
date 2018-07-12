using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class FerryTicketsServiceCounterSuggestionProvider : ISuggestionProvider {

        public FerryTicketsServiceCounterSuggestionProvider() {
            ObservableCollection<Option> strCounterList = new ObservableCollection<Option>();
            strCounterList.Add(new Option { Title = string.Empty, Key = " " });

            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel item in SysInfo.mServiceCounter) {
                    strCounterList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
            }
            StrCounterLst = strCounterList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return StrCounterLst;
            return StrCounterLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> StrCounterLst { get; set; }
    }
}