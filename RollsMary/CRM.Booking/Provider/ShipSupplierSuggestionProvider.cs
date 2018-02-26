using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class ShipSupplierSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> SupplierLst { get; set; }

        public void LoadData() {
            var _travelAgencyList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

            var repository = new BookingRepository();
            var _rt = new GetTravelAgencyListRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = repository.GetTravelAgencyList(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0)
                _travelAgencyList.AddRange(_rp.wLst.Where(item => item.wIsShip == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            SupplierLst = _travelAgencyList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;

            return SupplierLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}