using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class HotelRoomSuggestionProvider : ISuggestionProvider {
        public HotelRoomSuggestionProvider(IEnumerable<Option> roomLst) {
            this.RoomLst = roomLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RoomLst;

            if (RoomLst != null) {
                return RoomLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
            } else {
                return RoomLst = new List<Option>();
            }

        }

        public IEnumerable<Option> RoomLst { get; set; }
    }
}
