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

    internal class FerryRouteSuggestionProvider : ISuggestionProvider {

        public FerryRouteSuggestionProvider() {
            var repository = new BookingRepository();
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            // var response = repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A" });
            var response = Common.GetRouteLst();
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            //if (response.msg.Equals("OK") && response.wRecordCount > 0) {
            if (response != null && response.Count > 0) {
                //List<GetRoute_BookingResult> _ferryRouteLst = new List<GetRoute_BookingResult>();
                //var _q = response.Where(obj => obj.wVehicle == "FERRY").OrderBy(q => q.wRouteFromCode).ThenBy(q => q.wRouteTo);
                var _q = response.Where(obj => obj.wVehicle == "FERRY").OrderBy(q => q.wRouteFromCode).ThenBy(q => q.wRouteTo);
                //if (_q.Any()) {
                //    _ferryRouteLst = _q.ToList();
                //}
                if (_q.Any()) {
                    //foreach (var result in _ferryRouteLst) {
                    foreach (var result in _q) {
                        if (result.wIsTwoWay == 'Y')
                            routeList.Add(new Option { Title = result.wRouteFromCode + "<->" + result.wRouteToCode + ", " + result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                        else
                            routeList.Add(new Option { Title = result.wRouteFromCode + "->" + result.wRouteToCode + ", " + result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                    }
                }
            }
            RouteLst = routeList;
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