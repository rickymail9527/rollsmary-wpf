using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace CRM.Booking.Helper.OptionLst {
    public static class RequestRoomDeptLst {
        public static ObservableCollection<Option> Get() {
            return new ObservableCollection<Option> {
                new Option { Key = "DEVELOP", Title = Lang.txtMDDeptTitle },
                new Option { Key = "ROOM", Title = Lang.txtCSDeptTitle }
            };
        }
    }
}
