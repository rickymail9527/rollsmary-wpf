using CRM.Booking.Service;
using CRM.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class HeliRouteSuggestionProvider : ISuggestionProvider {

        public HeliRouteSuggestionProvider() {
            var repository = new BookingRepository();
            ObservableCollection<Option> _routeList = new ObservableCollection<Option>();
            //var _u = repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A" });
            var _u = Common.GetRouteLst();
            _routeList.Add(new Option { Title = string.Empty, Key = " " });
            //if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
            if (_u != null && _u.Count > 0) {
                //foreach (var result in _u.wLst.Where(x => x.wVehicle.ToLower() == "heli").ToList())
                foreach (var result in _u.Where(x => x.wVehicle.ToLower() == "heli").ToList())
                    _routeList.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
            }
            RouteLst = _routeList;
        }

        public HeliRouteSuggestionProvider(IEnumerable<Option> _routeList) {
            this.RouteLst = _routeList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RouteLst;

            return RouteLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RouteLst { get; set; }
    }
}