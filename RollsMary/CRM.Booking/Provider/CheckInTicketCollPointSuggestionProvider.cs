using CRM.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class CheckInTicketCollPointSuggestionProvider : ISuggestionProvider {

        private IEnumerable<Option> __ticketCollectionPointLst;

        public CheckInTicketCollPointSuggestionProvider() {
            this.LoadData();
        }

        private async void LoadData() {
            var ticketCollectionPointList = new List<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            var lst = await Task.Factory.StartNew(() => Common.GetTicketCollectionPointLst());
            if (lst?.Count > 0)
                ticketCollectionPointList.AddRange(lst.Where(item => item.wHasCheckInService == 'Y').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));

            __ticketCollectionPointLst = ticketCollectionPointList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? __ticketCollectionPointLst : __ticketCollectionPointLst.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
        }
    }
}