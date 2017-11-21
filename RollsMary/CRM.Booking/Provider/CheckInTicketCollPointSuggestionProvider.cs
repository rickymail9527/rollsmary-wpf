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

    internal class CheckInTicketCollPointSuggestionProvider : ISuggestionProvider {

        public CheckInTicketCollPointSuggestionProvider() {
            var repository = new BookingRepository();
            ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>();
            var response = Common.TicketCollectionPointList;//repository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pBookingType = "CHECKINSERVICE", bPageSize = int.MaxValue });
            ticketCollectionPointList.Add(new Option { Title = string.Empty, Key = " ", wDescr = string.Empty });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var result in response.wLst)
                    if (result.wHasCheckInService == 'Y')
                        ticketCollectionPointList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.wCode.ToString(), wDescr = result.wAddress });
            }
            TicketCollectionPointLst = ticketCollectionPointList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return TicketCollectionPointLst;

            return TicketCollectionPointLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> TicketCollectionPointLst { get; set; }
    }
}