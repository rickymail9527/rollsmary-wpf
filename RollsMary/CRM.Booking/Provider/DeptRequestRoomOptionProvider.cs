using RollsMary.Share.Models;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public sealed class DeptRequestRoomOptionProvider : ISuggestionProvider {
        public IEnumerable<Option> ItemsSource { get; }

        public DeptRequestRoomOptionProvider(IEnumerable<Option> lst) {
            this.ItemsSource = lst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? this.ItemsSource : this.ItemsSource?.Where(item => item.Title.ToUpper().Contains(filter.ToUpper()) || item.Key.ToUpper().Contains(filter.ToUpper()));
        }
    }
}
