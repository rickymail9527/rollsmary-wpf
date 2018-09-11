using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class HotelSupplierSuggestionProvider : ISuggestionProvider {

        public HotelSupplierSuggestionProvider(ObservableCollection<Option> _travelAgencyList) {
            //var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            //if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
            //    _travelAgencyList.AddRange(_rp.wLst.Where(item => item.wIsHotel == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            SupplierLst = _travelAgencyList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;

            return SupplierLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SupplierLst { get; set; }
    }
}