using CRM.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class FerryRouteSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> RouteLst { get; set; }

        public void LoadData() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            var list = Common.GetRouteLst();
            if (list?.Count > 0) {
                foreach (var item in list.Where(item => item.wVehicle == "FERRY").OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo))
                    routeList.Add(new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() });
            }

            RouteLst = routeList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RouteLst;

            return RouteLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }


    }
}