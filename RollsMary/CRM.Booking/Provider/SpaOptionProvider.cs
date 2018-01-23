using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class SpaOptionProvider : ISuggestionProvider {

        public SpaOptionProvider() {
            List<Option> _spaOptList = new List<Option>();
            IBookingRepository _bookingRepository = new BookingRepository();

            var _spaRp = _bookingRepository.GetSpaList(new GetSpaListRt() {
                pStatus = string.Empty,
                bIp = LoginInfo.wCurrentIp
            });

            List<GetSpaListResult> _spaList = _spaRp.wLst.ToList();

            if (_spaList != null && _spaList.Count > 0) {
                foreach (GetSpaListResult _result in _spaList)
                    _spaOptList.Add(new Option { Title = _result.wName, Key = _result.RowID.ToString() });
            }

            SpaTypeList = _spaOptList.OrderBy(ob => ob.Key);
        }

        public SpaOptionProvider(IEnumerable<GetSpaListResult> _spaList) {
            if (_spaList?.Count() > 0) {
                SpaTypeList = _spaList.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Key);
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SpaTypeList;
            return SpaTypeList?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SpaTypeList { get; set; }
    }
}