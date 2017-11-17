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

    internal class ShowTicketCollPointSuggestionProvider : ISuggestionProvider {

        public ShowTicketCollPointSuggestionProvider() {
            var respository = new BookingRepository();
            ObservableCollection<Option> ticketCollectionPointList = new ObservableCollection<Option>();
            var response = respository.GetTicketCollectionPoint(new GetTicketCollectionPointRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, pwCode = String.Empty, pName = String.Empty, bPageNum = 1, bPageSize = int.MaxValue });
            ticketCollectionPointList.Add(new Option { Title = string.Empty, Key = " ", wDescr = string.Empty });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var item in response.wLst) {
                    if (item.wHasShowTic == 'Y') {
                        ticketCollectionPointList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress });
                    }
                }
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