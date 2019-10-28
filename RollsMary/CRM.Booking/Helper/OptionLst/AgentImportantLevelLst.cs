using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class AgentImportantLevelLst {
        private static ReadOnlyObservableCollection<Option> _lst;

        public static ObservableCollection<Option> Get(bool pEmptyOption) {
            if (_lst?.Any() != true) {
                _lst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option> {
                    new Option{ Key = string.Empty, Title = string.Empty },
                    new Option{ Key = "1", Title = "1" },
                    new Option{ Key = "2", Title = "2" },
                    new Option{ Key = "3", Title = "3" },
                    new Option{ Key = "4", Title = "4" },
                    new Option{ Key = "5", Title = "5" },
                    new Option{ Key = "6", Title = "6" },
                });
            }

            return new ObservableCollection<Option>(_lst.Where(item => pEmptyOption || item.Key != string.Empty));
        }
    }
}
